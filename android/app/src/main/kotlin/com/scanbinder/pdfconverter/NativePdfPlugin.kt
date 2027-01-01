package com.scanbinder.pdfconverter

import android.app.Activity
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.pdf.PdfRenderer
import android.media.ExifInterface
import android.os.Build
import android.os.Environment
import android.os.ParcelFileDescriptor
import android.provider.MediaStore
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions.RESULT_FORMAT_JPEG
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions.SCANNER_MODE_FULL
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import com.tom_roush.pdfbox.android.PDFBoxResourceLoader
import com.tom_roush.pdfbox.io.MemoryUsageSetting
import com.tom_roush.pdfbox.multipdf.PDFMergerUtility
import com.tom_roush.pdfbox.pdmodel.PDDocument
import com.tom_roush.pdfbox.pdmodel.PDPage
import com.tom_roush.pdfbox.pdmodel.PDPageContentStream
import com.tom_roush.pdfbox.pdmodel.common.PDRectangle
import com.tom_roush.pdfbox.pdmodel.encryption.AccessPermission
import com.tom_roush.pdfbox.pdmodel.encryption.InvalidPasswordException
import com.tom_roush.pdfbox.pdmodel.encryption.StandardProtectionPolicy
import com.tom_roush.pdfbox.pdmodel.graphics.image.JPEGFactory
import com.tom_roush.pdfbox.pdmodel.graphics.image.LosslessFactory
import com.tom_roush.pdfbox.rendering.ImageType
import com.tom_roush.pdfbox.rendering.PDFRenderer
import com.tom_roush.pdfbox.util.Matrix as PdfBoxMatrix
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.util.UUID
import kotlin.math.abs
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

private class NativePdfPluginException(
    val code: String,
    override val message: String,
) : Exception(message)

private data class OverlayStampPayload(
    val pageIndex: Int,
    val normalizedLeft: Float,
    val normalizedTop: Float,
    val normalizedWidth: Float,
    val normalizedHeight: Float,
    val pngBytes: ByteArray,
    val rotationDegrees: Double,
)

class NativePdfPlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler,
    ActivityAware,
    PluginRegistry.ActivityResultListener {

    companion object {
        const val METHOD_CHANNEL_NAME = "com.scanbinder.pdfconverter/native_pdf"
        const val PROGRESS_CHANNEL_NAME = "com.scanbinder.pdfconverter/native_pdf_progress"

        private const val REQ_MLKIT_SCAN = 48120

        private const val ERR_INVALID_ARGS = "INVALID_ARGS"
        private const val ERR_FILE_NOT_FOUND = "FILE_NOT_FOUND"
        private const val ERR_PASSWORD_REQUIRED = "PASSWORD_REQUIRED"
        private const val ERR_INVALID_PASSWORD = "INVALID_PASSWORD"
        private const val ERR_CORRUPT_PDF = "CORRUPT_PDF"
        private const val ERR_SCANNER_UNAVAILABLE = "SCANNER_UNAVAILABLE"
        private const val ERR_CANCELLED = "CANCELLED"
        private const val ERR_IO_ERROR = "IO_ERROR"
    }

    private lateinit var appContext: Context
    private var methodChannel: MethodChannel? = null
    private var progressChannel: EventChannel? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var activity: Activity? = null

    @Volatile
    private var eventSink: EventChannel.EventSink? = null

    private var pendingScanResult: MethodChannel.Result? = null
    private var pendingScanMaxPages: Int = 24

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    // MARK: - FlutterPlugin & ActivityAware Lifecycle

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        PDFBoxResourceLoader.init(appContext)

        methodChannel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
        progressChannel = EventChannel(binding.binaryMessenger, PROGRESS_CHANNEL_NAME).also {
            it.setStreamHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        progressChannel?.setStreamHandler(null)
        progressChannel = null
        eventSink = null
        scope.cancel()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    // MARK: - EventChannel.StreamHandler

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    private fun emitProgress(value: Double) {
        val safe = if (value.isNaN()) 0.0 else value.coerceIn(0.0, 1.0)
        scope.launch(Dispatchers.Main.immediate) {
            eventSink?.success(safe)
        }
    }

    // MARK: - MethodChannel Dispatch

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val args = (call.arguments as? Map<*, *>) ?: emptyMap<String, Any?>()

        when (call.method) {
            "scanDocumentsWithCamera" -> {
                val maxPages = (args["maxPages"] as? Number)?.toInt() ?: 24
                handleScanDocumentsWithCamera(maxPages, result)
            }
            "inspectPdf" -> runIoOperation(result) { handleInspectPdf(args) }
            "renderPageThumbnail" -> runIoOperation(result) { handleRenderPageThumbnail(args) }
            "imagesToPdf" -> runIoOperation(result) { handleImagesToPdf(args) }
            "compressPdf" -> runIoOperation(result) { handleCompressPdf(args) }
            "mergePdfs" -> runIoOperation(result) { handleMergePdfs(args) }
            "organizePdf" -> runIoOperation(result) { handleOrganizePdf(args) }
            "pdfToImages" -> runIoOperation(result) { handlePdfToImages(args) }
            "burnInOverlays" -> runIoOperation(result) { handleBurnInOverlays(args) }
            "lockPdfWithPassword" -> runIoOperation(result) { handleLockPdfWithPassword(args) }
            "unlockPdfWithPassword" -> runIoOperation(result) { handleUnlockPdfWithPassword(args) }
            "saveImagesToGallery" -> runIoOperation(result) { handleSaveImagesToGallery(args) }
            else -> result.error(
                ERR_INVALID_ARGS,
                "Unsupported native PDF method: ${call.method}",
                null,
            )
        }
    }

    private fun runIoOperation(
        result: MethodChannel.Result,
        block: suspend () -> Any,
    ) {
        scope.launch {
            try {
                val payload = withContext(Dispatchers.IO) { block() }
                result.success(payload)
            } catch (pdfErr: NativePdfPluginException) {
                result.error(pdfErr.code, pdfErr.message, null)
            } catch (oom: OutOfMemoryError) {
                System.gc()
                result.error(
                    ERR_IO_ERROR,
                    "Insufficient device memory while processing PDF: ${oom.message ?: "OOM"}",
                    null,
                )
            } catch (err: Throwable) {
                result.error(
                    ERR_IO_ERROR,
                    err.localizedMessage ?: "Native PDF operation failed.",
                    null,
                )
            }
        }
    }

    // MARK: - 1. ML Kit Document Scanner

    private fun handleScanDocumentsWithCamera(
        maxPages: Int,
        result: MethodChannel.Result,
    ) {
        if (maxPages < 1) {
            result.error(ERR_INVALID_ARGS, "maxPages must be >= 1.", null)
            return
        }
        val currentActivity = activity
        if (currentActivity == null || currentActivity.isFinishing) {
            result.error(
                ERR_SCANNER_UNAVAILABLE,
                "No foreground Activity available to launch document scanner.",
                null,
            )
            return
        }
        if (pendingScanResult != null) {
            result.error(
                ERR_SCANNER_UNAVAILABLE,
                "Another document scan session is already in progress.",
                null,
            )
            return
        }

        pendingScanResult = result
        pendingScanMaxPages = maxPages

        val options = GmsDocumentScannerOptions.Builder()
            .setGalleryImportAllowed(true)
            .setPageLimit(maxPages.coerceAtLeast(1))
            .setResultFormats(RESULT_FORMAT_JPEG)
            .setScannerMode(SCANNER_MODE_FULL)
            .build()

        GmsDocumentScanning.getClient(options)
            .getStartScanIntent(currentActivity)
            .addOnSuccessListener { intentSender ->
                try {
                    currentActivity.startIntentSenderForResult(
                        intentSender,
                        REQ_MLKIT_SCAN,
                        null,
                        0,
                        0,
                        0,
                    )
                } catch (sendErr: IntentSender.SendIntentException) {
                    finishPendingScanError(
                        ERR_SCANNER_UNAVAILABLE,
                        sendErr.localizedMessage ?: "Failed to launch ML Kit scanner intent.",
                    )
                }
            }
            .addOnFailureListener { err ->
                finishPendingScanError(
                    ERR_SCANNER_UNAVAILABLE,
                    err.localizedMessage ?: "Google Play Services document scanner unavailable.",
                )
            }
    }

    private fun finishPendingScanError(code: String, message: String) {
        val callback = pendingScanResult ?: return
        pendingScanResult = null
        callback.error(code, message, null)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQ_MLKIT_SCAN) return false

        val callback = pendingScanResult ?: return false
        val maxPages = pendingScanMaxPages.coerceAtLeast(1)
        pendingScanResult = null

        when (resultCode) {
            Activity.RESULT_OK -> {
                val scanResult = GmsDocumentScanningResult.fromActivityResultIntent(data)
                val pages = scanResult?.pages.orEmpty().take(maxPages)
                if (pages.isEmpty()) {
                    callback.error(ERR_CANCELLED, "No pages returned from scanner.", null)
                    return true
                }

                scope.launch {
                    try {
                        val exportedPaths = withContext(Dispatchers.IO) {
                            val scansDir = File(appContext.cacheDir, "scans").apply { mkdirs() }
                            val stamp = System.currentTimeMillis()
                            val paths = ArrayList<String>(pages.size)

                            pages.forEachIndexed { idx, page ->
                                val outFile = File(scansDir, "scan_${stamp}_${idx + 1}.jpg")
                                appContext.contentResolver.openInputStream(page.imageUri)?.use { input ->
                                    FileOutputStream(outFile).use { output ->
                                        input.copyTo(output)
                                    }
                                } ?: throw NativePdfPluginException(
                                    ERR_IO_ERROR,
                                    "Failed to read scanned image URI at index $idx.",
                                )
                                paths.add(outFile.absolutePath)
                                emitProgress((idx + 1).toDouble() / pages.size.toDouble())
                            }
                            paths
                        }
                        callback.success(exportedPaths)
                    } catch (pdfErr: NativePdfPluginException) {
                        callback.error(pdfErr.code, pdfErr.message, null)
                    } catch (err: Throwable) {
                        callback.error(
                            ERR_IO_ERROR,
                            err.localizedMessage ?: "Failed to copy scanned document images.",
                            null,
                        )
                    }
                }
            }
            Activity.RESULT_CANCELED -> {
                callback.error(ERR_CANCELLED, "Document scan cancelled by user.", null)
            }
            else -> {
                callback.error(
                    ERR_SCANNER_UNAVAILABLE,
                    "Document scanner exited with code $resultCode.",
                    null,
                )
            }
        }
        return true
    }

    // MARK: - 2. Inspect PDF

    private fun handleInspectPdf(args: Map<*, *>): Map<String, Any> {
        val path = (args["path"] as? String)?.trim().orEmpty()
        if (path.isEmpty()) {
            throw NativePdfPluginException(ERR_INVALID_ARGS, "inspectPdf requires non-empty path.")
        }
        val password = args["password"] as? String
        val file = requireExistingFile(path)

        return openPdDocument(file, password).use { doc ->
            if (doc.numberOfPages <= 0) {
                throw NativePdfPluginException(ERR_CORRUPT_PDF, "PDF contains zero pages.")
            }
            val wasEncrypted = doc.isEncrypted
            buildDocumentInfoMap(doc, file, isEncryptedOverride = wasEncrypted)
        }
    }

    // MARK: - 3. Render Page Thumbnail

    private fun handleRenderPageThumbnail(args: Map<*, *>): ByteArray {
        val path = (args["path"] as? String)?.trim().orEmpty()
        val pageIndex = (args["pageIndex"] as? Number)?.toInt() ?: -1
        val requestedWidth = (args["widthPx"] as? Number)?.toInt() ?: 360
        val password = args["password"] as? String

        if (path.isEmpty() || pageIndex < 0 || requestedWidth <= 0) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "renderPageThumbnail requires valid path, pageIndex >= 0, and widthPx > 0.",
            )
        }

        val file = requireExistingFile(path)
        val targetWidth = requestedWidth.coerceIn(1, 4096)

        // Fast hardware path via android.graphics.pdf.PdfRenderer when unencrypted.
        if (password.isNullOrEmpty()) {
            try {
                ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY).use { pfd ->
                    PdfRenderer(pfd).use { renderer ->
                        if (pageIndex >= renderer.pageCount) {
                            throw NativePdfPluginException(
                                ERR_INVALID_ARGS,
                                "pageIndex $pageIndex out of range for ${renderer.pageCount}-page PDF.",
                            )
                        }
                        renderer.openPage(pageIndex).use { page ->
                            val aspect = page.height.toFloat() / max(1, page.width).toFloat()
                            val targetHeight = max(1, (targetWidth * aspect).roundToInt())
                            val bitmap = Bitmap.createBitmap(
                                targetWidth,
                                targetHeight,
                                Bitmap.Config.ARGB_8888,
                            )
                            try {
                                bitmap.eraseColor(Color.WHITE)
                                page.render(
                                    bitmap,
                                    null,
                                    null,
                                    PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY,
                                )
                                return encodeBitmapToPng(bitmap)
                            } finally {
                                bitmap.recycle()
                            }
                        }
                    }
                }
            } catch (_: SecurityException) {
                // Fall through to PdfBox encrypted renderer below.
            } catch (pdfErr: NativePdfPluginException) {
                throw pdfErr
            } catch (_: IOException) {
                // Fall through to PdfBox parser which distinguishes CORRUPT_PDF vs encryption.
            }
        }

        // Encrypted or fallback path via PdfBox-Android PDFRenderer.
        return openPdDocument(file, password).use { doc ->
            if (pageIndex >= doc.numberOfPages) {
                throw NativePdfPluginException(
                    ERR_INVALID_ARGS,
                    "pageIndex $pageIndex out of range for ${doc.numberOfPages}-page PDF.",
                )
            }
            val pdPage = doc.getPage(pageIndex)
            val (visualW, _) = visualPageSizePt(pdPage)
            val scale = (targetWidth.toFloat() / max(1f, visualW)).coerceIn(0.1f, 6.0f)
            val pdfBoxRenderer = PDFRenderer(doc)
            val bitmap = pdfBoxRenderer.renderImage(pageIndex, scale, ImageType.RGB)
            try {
                encodeBitmapToPng(bitmap)
            } finally {
                bitmap.recycle()
            }
        }
    }

    // MARK: - 4. Images / Scans to PDF

    private fun handleImagesToPdf(args: Map<*, *>): Map<String, Any> {
        val rawPages = args["pages"] as? List<*>
        if (rawPages.isNullOrEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "imagesToPdf requires at least one page item.",
            )
        }

        val paperSizeKey = (args["paperSize"] as? String) ?: "a4"
        val marginPresetKey = (args["marginPreset"] as? String) ?: "compact"
        val marginPt = ((args["marginPt"] as? Number)?.toFloat())
            ?: marginPointsForPreset(marginPresetKey)
        val outputFileName = (args["outputFileName"] as? String) ?: "scan_document.pdf"

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        try {
            PDDocument(MemoryUsageSetting.setupMixed(32L * 1024L * 1024L)).use { doc ->
                val total = rawPages.size
                rawPages.forEachIndexed { index, rawItem ->
                    val item = rawItem as? Map<*, *>
                        ?: throw NativePdfPluginException(
                            ERR_INVALID_ARGS,
                            "Invalid page specification at index $index.",
                        )
                    val sourcePath = (item["sourcePath"] as? String)?.trim().orEmpty()
                    if (sourcePath.isEmpty()) {
                        throw NativePdfPluginException(
                            ERR_INVALID_ARGS,
                            "Empty sourcePath at page $index.",
                        )
                    }
                    val imgFile = requireExistingFile(sourcePath)
                    val filterKey = (item["filter"] as? String) ?: "original"
                    val quarterTurns =
                        (((item["rotationQuarterTurns"] as? Number)?.toInt() ?: 0) % 4 + 4) % 4
                    val rawQuad = item["cropQuadNormalized"] as? List<*>

                    val processedBitmap = decodeAndProcessPageBitmap(
                        imageFile = imgFile,
                        filterKey = filterKey,
                        quarterTurns = quarterTurns,
                        rawQuad = rawQuad,
                    )

                    val imgW: Float
                    val imgH: Float
                    val jpegBytes: ByteArray
                    try {
                        imgW = processedBitmap.width.toFloat()
                        imgH = processedBitmap.height.toFloat()
                        val baos = ByteArrayOutputStream()
                        processedBitmap.compress(Bitmap.CompressFormat.JPEG, 88, baos)
                        jpegBytes = baos.toByteArray()
                    } finally {
                        processedBitmap.recycle()
                    }

                    val pageRect = resolvePaperRectangle(paperSizeKey, imgW, imgH)
                    val page = PDPage(pageRect)
                    doc.addPage(page)

                    val pdImage = JPEGFactory.createFromStream(
                        doc,
                        ByteArrayInputStream(jpegBytes),
                    )

                    val safeMargin = min(marginPt, min(pageRect.width, pageRect.height) * 0.35f)
                    val boxX = safeMargin
                    val boxY = safeMargin
                    val boxW = max(1f, pageRect.width - safeMargin * 2f)
                    val boxH = max(1f, pageRect.height - safeMargin * 2f)

                    val fitScale = min(boxW / max(1f, imgW), boxH / max(1f, imgH))
                    val drawW = imgW * fitScale
                    val drawH = imgH * fitScale
                    val drawX = boxX + (boxW - drawW) / 2f
                    val drawY = boxY + (boxH - drawH) / 2f

                    PDPageContentStream(doc, page).use { stream ->
                        stream.drawImage(pdImage, drawX, drawY, drawW, drawH)
                    }

                    emitProgress((index + 1).toDouble() / total.toDouble())
                }

                doc.save(stagedFile)
            }

            commitStagedFile(stagedFile, finalFile)
            return openPdDocument(finalFile, null).use { saved ->
                buildDocumentInfoMap(saved, finalFile, isEncryptedOverride = false)
            }
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    private fun decodeAndProcessPageBitmap(
        imageFile: File,
        filterKey: String,
        quarterTurns: Int,
        rawQuad: List<*>?,
    ): Bitmap {
        val boundsOpts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(imageFile.absolutePath, boundsOpts)
        if (boundsOpts.outWidth <= 0 || boundsOpts.outHeight <= 0) {
            throw NativePdfPluginException(
                ERR_IO_ERROR,
                "Unable to decode source image dimensions: ${imageFile.path}",
            )
        }

        var sampleSize = 1
        while (max(boundsOpts.outWidth / sampleSize, boundsOpts.outHeight / sampleSize) > 3200) {
            sampleSize *= 2
        }

        val decodeOpts = BitmapFactory.Options().apply {
            inSampleSize = sampleSize
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        var current = BitmapFactory.decodeFile(imageFile.absolutePath, decodeOpts)
            ?: throw NativePdfPluginException(
                ERR_IO_ERROR,
                "Failed to decode source image: ${imageFile.path}",
            )

        // 1. Apply EXIF camera orientation
        current = applyExifOrientation(imageFile, current)

        // 2. 4-Corner Perspective Rectification (Matrix.setPolyToPoly)
        if (rawQuad != null && rawQuad.size == 4 && isNonDefaultCropQuad(rawQuad)) {
            current = applyPerspectiveCrop(current, rawQuad)
        }

        // 3. Clockwise 90-degree Quarter-Turn Rotation
        if (quarterTurns != 0) {
            val rotMatrix = Matrix().apply { postRotate(quarterTurns * 90f) }
            val rotated = Bitmap.createBitmap(
                current,
                0,
                0,
                current.width,
                current.height,
                rotMatrix,
                true,
            )
            if (rotated !== current) {
                current.recycle()
                current = rotated
            }
        }

        // 4. Cap longest edge to 3200 px
        val longest = max(current.width, current.height)
        if (longest > 3200) {
            val ratio = 3200f / longest.toFloat()
            val scaledW = max(1, (current.width * ratio).roundToInt())
            val scaledH = max(1, (current.height * ratio).roundToInt())
            val scaled = Bitmap.createScaledBitmap(current, scaledW, scaledH, true)
            if (scaled !== current) {
                current.recycle()
                current = scaled
            }
        }

        // 5. Apply Document Enhancement Filter
        if (filterKey != "original") {
            current = applyDocumentFilter(current, filterKey)
        }

        return current
    }

    private fun applyExifOrientation(file: File, bitmap: Bitmap): Bitmap {
        val exifMatrix = Matrix()
        try {
            val exif = ExifInterface(file.absolutePath)
            when (
                exif.getAttributeInt(
                    ExifInterface.TAG_ORIENTATION,
                    ExifInterface.ORIENTATION_NORMAL,
                )
            ) {
                ExifInterface.ORIENTATION_ROTATE_90 -> exifMatrix.postRotate(90f)
                ExifInterface.ORIENTATION_ROTATE_180 -> exifMatrix.postRotate(180f)
                ExifInterface.ORIENTATION_ROTATE_270 -> exifMatrix.postRotate(270f)
                ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> exifMatrix.preScale(-1f, 1f)
                ExifInterface.ORIENTATION_FLIP_VERTICAL -> exifMatrix.preScale(1f, -1f)
                else -> return bitmap
            }
        } catch (_: IOException) {
            return bitmap
        }

        val transformed = Bitmap.createBitmap(
            bitmap,
            0,
            0,
            bitmap.width,
            bitmap.height,
            exifMatrix,
            true,
        )
        if (transformed !== bitmap) {
            bitmap.recycle()
        }
        return transformed
    }

    private fun applyPerspectiveCrop(source: Bitmap, rawQuad: List<*>): Bitmap {
        val srcW = source.width.toFloat()
        val srcH = source.height.toFloat()

        fun readPoint(idx: Int): Pair<Float, Float> {
            val map = rawQuad[idx] as? Map<*, *>
            val nx = ((map?.get("x") as? Number)?.toFloat() ?: 0f).coerceIn(0f, 1f)
            val ny = ((map?.get("y") as? Number)?.toFloat() ?: 0f).coerceIn(0f, 1f)
            return Pair(nx * srcW, ny * srcH)
        }

        val (tlX, tlY) = readPoint(0)
        val (trX, trY) = readPoint(1)
        val (brX, brY) = readPoint(2)
        val (blX, blY) = readPoint(3)

        val topWidth = hypot((trX - tlX).toDouble(), (trY - tlY).toDouble())
        val bottomWidth = hypot((brX - blX).toDouble(), (brY - blY).toDouble())
        val leftHeight = hypot((blX - tlX).toDouble(), (blY - tlY).toDouble())
        val rightHeight = hypot((brX - trX).toDouble(), (brY - trY).toDouble())

        val outW = max(topWidth, bottomWidth).roundToInt().coerceIn(16, 3200)
        val outH = max(leftHeight, rightHeight).roundToInt().coerceIn(16, 3200)

        val srcPts = floatArrayOf(tlX, tlY, trX, trY, brX, brY, blX, blY)
        val dstPts = floatArrayOf(
            0f,
            0f,
            outW.toFloat(),
            0f,
            outW.toFloat(),
            outH.toFloat(),
            0f,
            outH.toFloat(),
        )

        val polyMatrix = Matrix()
        if (!polyMatrix.setPolyToPoly(srcPts, 0, dstPts, 0, 4)) {
            return source
        }

        val rectified = Bitmap.createBitmap(outW, outH, Bitmap.Config.ARGB_8888)
        rectified.eraseColor(Color.WHITE)
        val canvas = Canvas(rectified)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        canvas.drawBitmap(source, polyMatrix, paint)
        source.recycle()
        return rectified
    }

    private fun applyDocumentFilter(source: Bitmap, filterKey: String): Bitmap {
        val colorMatrix = when (filterKey) {
            "grayscale" -> ColorMatrix().apply { setSaturation(0f) }
            "magicContrast" -> {
                val sat = ColorMatrix().apply { setSaturation(1.08f) }
                val c = 1.28f
                val t = 10f
                val contrast = ColorMatrix(
                    floatArrayOf(
                        c, 0f, 0f, 0f, t,
                        0f, c, 0f, 0f, t,
                        0f, 0f, c, 0f, t,
                        0f, 0f, 0f, 1f, 0f,
                    ),
                )
                sat.apply { postConcat(contrast) }
            }
            "crispBw" -> {
                val gray = ColorMatrix().apply { setSaturation(0f) }
                val c = 2.60f
                val t = -185f
                val threshold = ColorMatrix(
                    floatArrayOf(
                        c, 0f, 0f, 0f, t,
                        0f, c, 0f, 0f, t,
                        0f, 0f, c, 0f, t,
                        0f, 0f, 0f, 1f, 0f,
                    ),
                )
                gray.apply { postConcat(threshold) }
            }
            else -> return source
        }

        val filtered = Bitmap.createBitmap(source.width, source.height, Bitmap.Config.ARGB_8888)
        filtered.eraseColor(Color.WHITE)
        val canvas = Canvas(filtered)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            colorFilter = ColorMatrixColorFilter(colorMatrix)
        }
        canvas.drawBitmap(source, 0f, 0f, paint)
        source.recycle()
        return filtered
    }

    // MARK: - 5. 3-Tier Smart Offline PDF Compressor

    private fun handleCompressPdf(args: Map<*, *>): Map<String, Any> {
        val inputPath = (args["inputPath"] as? String)?.trim().orEmpty()
        if (inputPath.isEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "compressPdf requires non-empty inputPath.",
            )
        }
        val tier = (args["tier"] as? String) ?: "balanced140DpiPortal"
        val outputFileName = (args["outputFileName"] as? String) ?: "compressed.pdf"

        val inputFile = requireExistingFile(inputPath)
        val beforeBytes = inputFile.length()

        // Verify PDF integrity and ensure it is not user-password encrypted.
        val pageCount = openPdDocument(inputFile, null).use { doc ->
            if (doc.isEncrypted) {
                throw NativePdfPluginException(
                    ERR_PASSWORD_REQUIRED,
                    "Unlock encrypted PDF before compressing.",
                )
            }
            if (doc.numberOfPages <= 0) {
                throw NativePdfPluginException(ERR_CORRUPT_PDF, "PDF contains zero pages.")
            }
            doc.numberOfPages
        }

        val (primaryDpi, primaryQuality) = when (tier) {
            "light200Dpi" -> Pair(200f, 78)
            "max96Dpi" -> Pair(96f, 45)
            else -> Pair(140f, 62)
        }

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        val isPortalTier = (tier == "balanced140DpiPortal")
        try {
            runCompressionPass(
                inputFile = inputFile,
                dpi = primaryDpi,
                jpegQuality = primaryQuality,
                outFile = stagedFile,
                progressStart = 0.0,
                progressEnd = if (isPortalTier) 0.80 else 1.0,
            )

            // Smart < 2 MB Portal Adaptive Pass
            if (isPortalTier && stagedFile.length() > 2_000_000L && pageCount <= 25) {
                val portalPassFile = File(
                    appContext.cacheDir,
                    "portal_pass_${UUID.randomUUID()}.pdf",
                )
                try {
                    runCompressionPass(
                        inputFile = inputFile,
                        dpi = 108f,
                        jpegQuality = 48,
                        outFile = portalPassFile,
                        progressStart = 0.80,
                        progressEnd = 1.0,
                    )
                    if (portalPassFile.exists() && portalPassFile.length() < stagedFile.length()) {
                        portalPassFile.copyTo(stagedFile, overwrite = true)
                    }
                } finally {
                    if (portalPassFile.exists()) portalPassFile.delete()
                }
            } else if (isPortalTier) {
                emitProgress(1.0)
            }

            // Size Regression Guard: guarantee afterBytes <= beforeBytes
            if (stagedFile.length() >= beforeBytes) {
                inputFile.copyTo(stagedFile, overwrite = true)
            }

            commitStagedFile(stagedFile, finalFile)
            val afterBytes = finalFile.length()

            return mapOf(
                "outputPath" to finalFile.absolutePath,
                "beforeBytes" to beforeBytes,
                "afterBytes" to afterBytes,
                "pageCount" to pageCount,
            )
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    private fun runCompressionPass(
        inputFile: File,
        dpi: Float,
        jpegQuality: Int,
        outFile: File,
        progressStart: Double,
        progressEnd: Double,
    ) {
        try {
            ParcelFileDescriptor.open(inputFile, ParcelFileDescriptor.MODE_READ_ONLY).use { pfd ->
                PdfRenderer(pfd).use { renderer ->
                    PDDocument(MemoryUsageSetting.setupMixed(32L * 1024L * 1024L)).use { outDoc ->
                        val total = max(1, renderer.pageCount)
                        for (i in 0 until renderer.pageCount) {
                            renderer.openPage(i).use { page ->
                                val pageWidthPt = page.width.toFloat()
                                val pageHeightPt = page.height.toFloat()
                                var pxW = max(1, (pageWidthPt * dpi / 72f).roundToInt())
                                var pxH = max(1, (pageHeightPt * dpi / 72f).roundToInt())

                                val longest = max(pxW, pxH)
                                if (longest > 3600) {
                                    val clamp = 3600f / longest.toFloat()
                                    pxW = max(1, (pxW * clamp).roundToInt())
                                    pxH = max(1, (pxH * clamp).roundToInt())
                                }

                                val bitmap = Bitmap.createBitmap(
                                    pxW,
                                    pxH,
                                    Bitmap.Config.ARGB_8888,
                                )
                                val jpegBytes: ByteArray
                                try {
                                    bitmap.eraseColor(Color.WHITE)
                                    page.render(
                                        bitmap,
                                        null,
                                        null,
                                        PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY,
                                    )
                                    val baos = ByteArrayOutputStream()
                                    bitmap.compress(Bitmap.CompressFormat.JPEG, jpegQuality, baos)
                                    jpegBytes = baos.toByteArray()
                                } finally {
                                    bitmap.recycle()
                                }

                                val pdPage = PDPage(PDRectangle(pageWidthPt, pageHeightPt))
                                outDoc.addPage(pdPage)
                                val pdImage = JPEGFactory.createFromStream(
                                    outDoc,
                                    ByteArrayInputStream(jpegBytes),
                                )
                                PDPageContentStream(outDoc, pdPage).use { stream ->
                                    stream.drawImage(pdImage, 0f, 0f, pageWidthPt, pageHeightPt)
                                }
                            }
                            val frac = (i + 1).toDouble() / total.toDouble()
                            emitProgress(progressStart + (progressEnd - progressStart) * frac)
                        }
                        outDoc.save(outFile)
                    }
                }
            }
        } catch (_: SecurityException) {
            throw NativePdfPluginException(
                ERR_PASSWORD_REQUIRED,
                "This PDF is password-protected.",
            )
        }
    }

    // MARK: - 6. Merge PDFs

    private fun handleMergePdfs(args: Map<*, *>): Map<String, Any> {
        val rawPaths = args["inputPaths"] as? List<*>
        if (rawPaths == null || rawPaths.size < 2) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "mergePdfs requires at least 2 input PDF paths.",
            )
        }
        val outputFileName = (args["outputFileName"] as? String) ?: "merged.pdf"

        val inputFiles = rawPaths.mapIndexed { idx, entry ->
            val path = (entry as? String)?.trim().orEmpty()
            if (path.isEmpty()) {
                throw NativePdfPluginException(ERR_INVALID_ARGS, "Empty input path at index $idx.")
            }
            val file = requireExistingFile(path)
            openPdDocument(file, null).use { checkDoc ->
                if (checkDoc.isEncrypted) {
                    throw NativePdfPluginException(
                        ERR_PASSWORD_REQUIRED,
                        "Cannot merge password-protected PDF: ${file.name}",
                    )
                }
                if (checkDoc.numberOfPages <= 0) {
                    throw NativePdfPluginException(
                        ERR_CORRUPT_PDF,
                        "Input PDF has zero pages: ${file.name}",
                    )
                }
            }
            emitProgress(((idx + 1).toDouble() / rawPaths.size.toDouble()) * 0.5)
            file
        }

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        try {
            val merger = PDFMergerUtility()
            merger.destinationFileName = stagedFile.absolutePath
            inputFiles.forEach { merger.addSource(it) }
            merger.mergeDocuments(MemoryUsageSetting.setupMixed(32L * 1024L * 1024L))
            emitProgress(1.0)

            commitStagedFile(stagedFile, finalFile)
            return openPdDocument(finalFile, null).use { merged ->
                buildDocumentInfoMap(merged, finalFile, isEncryptedOverride = false)
            }
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    // MARK: - 7. Organize / Split / Rotate Pages

    private fun handleOrganizePdf(args: Map<*, *>): Map<String, Any> {
        val inputPath = (args["inputPath"] as? String)?.trim().orEmpty()
        val keptPages = args["keptPages"] as? List<*>
        if (inputPath.isEmpty() || keptPages.isNullOrEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "organizePdf requires inputPath and non-empty keptPages.",
            )
        }
        val outputFileName = (args["outputFileName"] as? String) ?: "organized.pdf"
        val inputFile = requireExistingFile(inputPath)

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        try {
            // Keep srcDoc open until outDoc.save completes so lazy COSStreams remain valid.
            openPdDocument(inputFile, null).use { srcDoc ->
                if (srcDoc.isEncrypted) {
                    throw NativePdfPluginException(
                        ERR_PASSWORD_REQUIRED,
                        "Unlock encrypted PDF before organizing pages.",
                    )
                }

                PDDocument(MemoryUsageSetting.setupMixed(32L * 1024L * 1024L)).use { outDoc ->
                    val total = keptPages.size
                    keptPages.forEachIndexed { idx, rawSpec ->
                        val spec = rawSpec as? Map<*, *>
                            ?: throw NativePdfPluginException(
                                ERR_INVALID_ARGS,
                                "Invalid page manipulation spec at index $idx.",
                            )
                        val sourceIndex = (spec["sourcePageIndex"] as? Number)?.toInt() ?: -1
                        if (sourceIndex < 0 || sourceIndex >= srcDoc.numberOfPages) {
                            throw NativePdfPluginException(
                                ERR_INVALID_ARGS,
                                "sourcePageIndex $sourceIndex out of bounds (0..${srcDoc.numberOfPages - 1}).",
                            )
                        }
                        val addedRotation = (spec["rotationDegrees"] as? Number)?.toInt() ?: 0
                        val imported = outDoc.importPage(srcDoc.getPage(sourceIndex))
                        imported.rotation =
                            (((imported.rotation + addedRotation) % 360) + 360) % 360
                        emitProgress((idx + 1).toDouble() / total.toDouble())
                    }
                    outDoc.save(stagedFile)
                }
            }

            commitStagedFile(stagedFile, finalFile)
            return openPdDocument(finalFile, null).use { organized ->
                buildDocumentInfoMap(organized, finalFile, isEncryptedOverride = false)
            }
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    // MARK: - 8. High-DPI PDF to Images

    private fun handlePdfToImages(args: Map<*, *>): Map<String, Any> {
        val inputPath = (args["inputPath"] as? String)?.trim().orEmpty()
        if (inputPath.isEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "pdfToImages requires non-empty inputPath.",
            )
        }
        val inputFile = requireExistingFile(inputPath)

        // Pre-validate encryption & page count
        val docPageCount = openPdDocument(inputFile, null).use { doc ->
            if (doc.isEncrypted) {
                throw NativePdfPluginException(
                    ERR_PASSWORD_REQUIRED,
                    "Unlock encrypted PDF before exporting images.",
                )
            }
            if (doc.numberOfPages <= 0) {
                throw NativePdfPluginException(ERR_CORRUPT_PDF, "PDF contains zero pages.")
            }
            doc.numberOfPages
        }

        val dpiKey = (args["dpi"] as? String) ?: "dpi150"
        val explicitDpi = (args["dpiValue"] as? Number)?.toFloat()
        val dpi = explicitDpi ?: if (dpiKey == "dpi300") 300f else 150f
        val formatKey = ((args["format"] as? String) ?: "jpg").lowercase()
        val isPng = formatKey == "png"
        val ext = if (isPng) "png" else "jpg"
        val compressFormat = if (isPng) Bitmap.CompressFormat.PNG else Bitmap.CompressFormat.JPEG
        val quality = if (isPng) 100 else 92

        val rawIndices = args["pageIndices"] as? List<*>
        val targetIndices: List<Int> = if (rawIndices.isNullOrEmpty()) {
            (0 until docPageCount).toList()
        } else {
            rawIndices.map {
                (it as? Number)?.toInt()
                    ?: throw NativePdfPluginException(ERR_INVALID_ARGS, "Invalid page index.")
            }
        }

        for (idx in targetIndices) {
            if (idx < 0 || idx >= docPageCount) {
                throw NativePdfPluginException(
                    ERR_INVALID_ARGS,
                    "pageIndex $idx out of bounds (0..${docPageCount - 1}).",
                )
            }
        }

        val batchDir = File(
            ensureExportsDirectory(),
            "images_${UUID.randomUUID().toString().take(8)}",
        ).apply { mkdirs() }

        val outputPaths = ArrayList<String>(targetIndices.size)
        val scale = dpi / 72f

        try {
            ParcelFileDescriptor.open(inputFile, ParcelFileDescriptor.MODE_READ_ONLY).use { pfd ->
                PdfRenderer(pfd).use { renderer ->
                    targetIndices.forEachIndexed { offset, pageIndex ->
                        renderer.openPage(pageIndex).use { page ->
                            var pxW = max(1, (page.width * scale).roundToInt())
                            var pxH = max(1, (page.height * scale).roundToInt())
                            val longest = max(pxW, pxH)
                            if (longest > 4096) {
                                val clamp = 4096f / longest.toFloat()
                                pxW = max(1, (pxW * clamp).roundToInt())
                                pxH = max(1, (pxH * clamp).roundToInt())
                            }

                            val bitmap = Bitmap.createBitmap(
                                pxW,
                                pxH,
                                Bitmap.Config.ARGB_8888,
                            )
                            val outFile = File(
                                batchDir,
                                String.format(
                                    "page_%03d_%ddpi.%s",
                                    pageIndex + 1,
                                    dpi.roundToInt(),
                                    ext,
                                ),
                            )
                            try {
                                bitmap.eraseColor(Color.WHITE)
                                page.render(
                                    bitmap,
                                    null,
                                    null,
                                    PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY,
                                )
                                FileOutputStream(outFile).use { fos ->
                                    bitmap.compress(compressFormat, quality, fos)
                                }
                            } finally {
                                bitmap.recycle()
                            }
                            outputPaths.add(outFile.absolutePath)
                        }
                        emitProgress((offset + 1).toDouble() / targetIndices.size.toDouble())
                    }
                }
            }
        } catch (_: SecurityException) {
            throw NativePdfPluginException(
                ERR_PASSWORD_REQUIRED,
                "This PDF is password-protected.",
            )
        }

        return mapOf("imagePaths" to outputPaths)
    }

    // MARK: - 9. Transparent Vector Signature & Japanese Hanko Burn-In

    private fun handleBurnInOverlays(args: Map<*, *>): Map<String, Any> {
        val inputPath = (args["inputPath"] as? String)?.trim().orEmpty()
        val rawOverlays = args["overlays"] as? List<*>
        if (inputPath.isEmpty() || rawOverlays.isNullOrEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "burnInOverlays requires inputPath and non-empty overlays.",
            )
        }
        val outputFileName = (args["outputFileName"] as? String) ?: "signed.pdf"
        val inputFile = requireExistingFile(inputPath)

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        try {
            openPdDocument(inputFile, null).use { doc ->
                if (doc.isEncrypted) {
                    throw NativePdfPluginException(
                        ERR_PASSWORD_REQUIRED,
                        "Unlock encrypted PDF before burning in signatures or Hanko seals.",
                    )
                }

                val overlaysByPage = HashMap<Int, MutableList<OverlayStampPayload>>()
                rawOverlays.forEachIndexed { idx, rawItem ->
                    val map = rawItem as? Map<*, *>
                        ?: throw NativePdfPluginException(
                            ERR_INVALID_ARGS,
                            "Invalid overlay specification at index $idx.",
                        )
                    val pageIndex = (map["pageIndex"] as? Number)?.toInt() ?: -1
                    if (pageIndex < 0 || pageIndex >= doc.numberOfPages) {
                        throw NativePdfPluginException(
                            ERR_INVALID_ARGS,
                            "Overlay pageIndex $pageIndex out of bounds.",
                        )
                    }
                    val pngBytes = when (val rawBytes = map["pngBytes"]) {
                        is ByteArray -> rawBytes
                        is List<*> -> ByteArray(rawBytes.size) { i ->
                            ((rawBytes[i] as? Number)?.toInt() ?: 0).toByte()
                        }
                        else -> throw NativePdfPluginException(
                            ERR_INVALID_ARGS,
                            "Overlay[$idx] is missing valid pngBytes.",
                        )
                    }

                    val stamp = OverlayStampPayload(
                        pageIndex = pageIndex,
                        normalizedLeft = (map["normalizedLeft"] as? Number)?.toFloat() ?: 0f,
                        normalizedTop = (map["normalizedTop"] as? Number)?.toFloat() ?: 0f,
                        normalizedWidth = (map["normalizedWidth"] as? Number)?.toFloat() ?: 0.2f,
                        normalizedHeight = (map["normalizedHeight"] as? Number)?.toFloat() ?: 0.1f,
                        pngBytes = pngBytes,
                        rotationDegrees = (map["rotationDegrees"] as? Number)?.toDouble() ?: 0.0,
                    )
                    overlaysByPage.getOrPut(pageIndex) { ArrayList() }.add(stamp)
                }

                val totalGroups = max(1, overlaysByPage.size)
                var processedGroups = 0

                for ((pageIndex, stamps) in overlaysByPage) {
                    val page = doc.getPage(pageIndex)
                    val mediaBox = page.mediaBox
                    val rotation = (((page.rotation % 360) + 360) % 360)
                    val (visualW, visualH) = visualPageSizePt(page)

                    PDPageContentStream(
                        doc,
                        page,
                        PDPageContentStream.AppendMode.APPEND,
                        true,
                        true,
                    ).use { stream ->
                        for (stamp in stamps) {
                            val decodeOpts = BitmapFactory.Options().apply {
                                inPreferredConfig = Bitmap.Config.ARGB_8888
                            }
                            val decodedBitmap = BitmapFactory.decodeByteArray(
                                stamp.pngBytes,
                                0,
                                stamp.pngBytes.size,
                                decodeOpts,
                            ) ?: throw NativePdfPluginException(
                                ERR_INVALID_ARGS,
                                "Unable to decode overlay PNG bytes on page $pageIndex.",
                            )

                            val pdImage = try {
                                LosslessFactory.createFromImage(doc, decodedBitmap)
                            } finally {
                                decodedBitmap.recycle()
                            }

                            val w = max(1f, stamp.normalizedWidth * visualW)
                            val h = max(1f, stamp.normalizedHeight * visualH)
                            val x = stamp.normalizedLeft * visualW
                            val y = visualH - (stamp.normalizedTop * visualH) - h

                            stream.saveGraphicsState()
                            applyPageRotationToVisualSpace(stream, mediaBox, rotation)
                            stream.transform(
                                PdfBoxMatrix.getTranslateInstance(x + w / 2f, y + h / 2f),
                            )
                            if (abs(stamp.rotationDegrees) > 0.001) {
                                stream.transform(
                                    PdfBoxMatrix.getRotateInstance(
                                        Math.toRadians(-stamp.rotationDegrees),
                                        0f,
                                        0f,
                                    ),
                                )
                            }
                            stream.drawImage(pdImage, -w / 2f, -h / 2f, w, h)
                            stream.restoreGraphicsState()
                        }
                    }

                    processedGroups += 1
                    emitProgress(processedGroups.toDouble() / totalGroups.toDouble())
                }

                doc.save(stagedFile)
            }

            commitStagedFile(stagedFile, finalFile)
            return openPdDocument(finalFile, null).use { saved ->
                buildDocumentInfoMap(saved, finalFile, isEncryptedOverride = false)
            }
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    private fun applyPageRotationToVisualSpace(
        stream: PDPageContentStream,
        mediaBox: PDRectangle,
        rotation: Int,
    ) {
        val llx = mediaBox.lowerLeftX
        val lly = mediaBox.lowerLeftY
        val rawW = mediaBox.width
        val rawH = mediaBox.height

        when (rotation) {
            90 -> {
                stream.transform(PdfBoxMatrix.getTranslateInstance(llx + rawW, lly))
                stream.transform(PdfBoxMatrix.getRotateInstance(Math.PI / 2.0, 0f, 0f))
            }
            180 -> {
                stream.transform(PdfBoxMatrix.getTranslateInstance(llx + rawW, lly + rawH))
                stream.transform(PdfBoxMatrix.getRotateInstance(Math.PI, 0f, 0f))
            }
            270 -> {
                stream.transform(PdfBoxMatrix.getTranslateInstance(llx, lly + rawH))
                stream.transform(PdfBoxMatrix.getRotateInstance(-Math.PI / 2.0, 0f, 0f))
            }
            else -> {
                if (llx != 0f || lly != 0f) {
                    stream.transform(PdfBoxMatrix.getTranslateInstance(llx, lly))
                }
            }
        }
    }

    // MARK: - 10. AES Password Lock

    private fun handleLockPdfWithPassword(args: Map<*, *>): Map<String, Any> {
        val inputPath = (args["inputPath"] as? String)?.trim().orEmpty()
        val userPassword = (args["userPassword"] as? String).orEmpty()
        if (inputPath.isEmpty() || userPassword.isEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "lockPdfWithPassword requires inputPath and non-empty userPassword.",
            )
        }
        val rawOwner = args["ownerPassword"] as? String
        val effectiveOwner = if (!rawOwner.isNullOrEmpty()) rawOwner else userPassword
        val outputFileName = (args["outputFileName"] as? String) ?: "locked.pdf"
        val inputFile = requireExistingFile(inputPath)

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        try {
            var pageCount = 0
            var firstW = 595.28
            var firstH = 841.89

            openPdDocument(inputFile, null).use { doc ->
                if (doc.isEncrypted) {
                    throw NativePdfPluginException(
                        ERR_PASSWORD_REQUIRED,
                        "PDF is already encrypted.",
                    )
                }
                pageCount = doc.numberOfPages
                if (pageCount > 0) {
                    val (vw, vh) = visualPageSizePt(doc.getPage(0))
                    firstW = vw.toDouble()
                    firstH = vh.toDouble()
                }

                emitProgress(0.4)
                val accessPermission = AccessPermission()
                val policy = StandardProtectionPolicy(
                    effectiveOwner,
                    userPassword,
                    accessPermission,
                ).apply {
                    setEncryptionKeyLength(128)
                    setPreferAES(true)
                }
                doc.protect(policy)
                doc.save(stagedFile)
            }

            commitStagedFile(stagedFile, finalFile)
            emitProgress(1.0)

            return mapOf(
                "path" to finalFile.absolutePath,
                "pageCount" to pageCount,
                "fileSizeBytes" to finalFile.length(),
                "isEncrypted" to true,
                "firstPageWidthPt" to firstW,
                "firstPageHeightPt" to firstH,
            )
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    // MARK: - 11. Unlock Password-Protected PDF

    private fun handleUnlockPdfWithPassword(args: Map<*, *>): Map<String, Any> {
        val inputPath = (args["inputPath"] as? String)?.trim().orEmpty()
        val password = (args["password"] as? String).orEmpty()
        if (inputPath.isEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "unlockPdfWithPassword requires non-empty inputPath.",
            )
        }
        if (password.isEmpty()) {
            throw NativePdfPluginException(
                ERR_PASSWORD_REQUIRED,
                "Password is required to unlock this PDF.",
            )
        }
        val outputFileName = (args["outputFileName"] as? String) ?: "unlocked.pdf"
        val inputFile = requireExistingFile(inputPath)

        val (stagedFile, finalFile) = prepareStagedAndFinalFiles(outputFileName)
        try {
            openPdDocument(inputFile, password).use { doc ->
                emitProgress(0.5)
                doc.setAllSecurityToBeRemoved(true)
                doc.save(stagedFile)
            }

            commitStagedFile(stagedFile, finalFile)
            emitProgress(1.0)

            return openPdDocument(finalFile, null).use { cleanDoc ->
                buildDocumentInfoMap(cleanDoc, finalFile, isEncryptedOverride = false)
            }
        } finally {
            if (stagedFile.exists()) stagedFile.delete()
        }
    }

    // MARK: - 12. Save Exported Images to MediaStore Photos Gallery

    private fun handleSaveImagesToGallery(args: Map<*, *>): Int {
        val rawPaths = args["imagePaths"] as? List<*>
        if (rawPaths.isNullOrEmpty()) {
            throw NativePdfPluginException(
                ERR_INVALID_ARGS,
                "saveImagesToGallery requires at least one image path.",
            )
        }

        val files = rawPaths.mapIndexed { idx, entry ->
            val path = (entry as? String)?.trim().orEmpty()
            if (path.isEmpty()) {
                throw NativePdfPluginException(ERR_INVALID_ARGS, "Empty image path at index $idx.")
            }
            requireExistingFile(path)
        }

        val resolver = appContext.contentResolver
        var savedCount = 0

        files.forEachIndexed { idx, file ->
            val isPng = file.extension.lowercase() == "png"
            val mimeType = if (isPng) "image/png" else "image/jpeg"
            val displayName = file.name

            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, displayName)
                put(MediaStore.Images.Media.MIME_TYPE, mimeType)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    put(
                        MediaStore.Images.Media.RELATIVE_PATH,
                        "${Environment.DIRECTORY_PICTURES}/PDFConverter",
                    )
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
            }

            val insertedUri = resolver.insert(
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                values,
            ) ?: throw NativePdfPluginException(
                ERR_IO_ERROR,
                "Failed to allocate MediaStore image entry for ${file.name}.",
            )

            try {
                resolver.openOutputStream(insertedUri)?.use { out ->
                    file.inputStream().use { input ->
                        input.copyTo(out)
                    }
                } ?: throw NativePdfPluginException(
                    ERR_IO_ERROR,
                    "Failed to open MediaStore output stream for ${file.name}.",
                )

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    val completeValues = ContentValues().apply {
                        put(MediaStore.Images.Media.IS_PENDING, 0)
                    }
                    resolver.update(insertedUri, completeValues, null, null)
                }
                savedCount += 1
            } catch (err: Throwable) {
                resolver.delete(insertedUri, null, null)
                throw err
            }

            emitProgress((idx + 1).toDouble() / files.size.toDouble())
        }

        return savedCount
    }

    // MARK: - Shared File & PdfBox Helpers

    private fun requireExistingFile(path: String): File {
        val file = File(path)
        if (!file.exists() || !file.isFile) {
            throw NativePdfPluginException(
                ERR_FILE_NOT_FOUND,
                "File does not exist at path: $path",
            )
        }
        return file
    }

    private fun openPdDocument(file: File, password: String?): PDDocument {
        try {
            return if (password.isNullOrEmpty()) {
                PDDocument.load(
                    file,
                    "",
                    MemoryUsageSetting.setupMixed(32L * 1024L * 1024L),
                )
            } else {
                PDDocument.load(
                    file,
                    password,
                    MemoryUsageSetting.setupMixed(32L * 1024L * 1024L),
                )
            }
        } catch (_: InvalidPasswordException) {
            if (password.isNullOrEmpty()) {
                throw NativePdfPluginException(
                    ERR_PASSWORD_REQUIRED,
                    "This PDF is password-protected.",
                )
            } else {
                throw NativePdfPluginException(
                    ERR_INVALID_PASSWORD,
                    "Incorrect PDF password.",
                )
            }
        } catch (ioErr: IOException) {
            throw NativePdfPluginException(
                ERR_CORRUPT_PDF,
                "Unable to parse PDF file: ${ioErr.localizedMessage ?: file.name}",
            )
        }
    }

    private fun visualPageSizePt(page: PDPage): Pair<Float, Float> {
        val box = page.mediaBox ?: PDRectangle.A4
        val rot = (((page.rotation % 360) + 360) % 360)
        val sideways = (rot == 90 || rot == 270)
        val w = max(1f, if (sideways) box.height else box.width)
        val h = max(1f, if (sideways) box.width else box.height)
        return Pair(w, h)
    }

    private fun buildDocumentInfoMap(
        doc: PDDocument,
        file: File,
        isEncryptedOverride: Boolean? = null,
    ): Map<String, Any> {
        val (firstW, firstH) = if (doc.numberOfPages > 0) {
            visualPageSizePt(doc.getPage(0))
        } else {
            Pair(595.28f, 841.89f)
        }
        return mapOf(
            "path" to file.absolutePath,
            "pageCount" to doc.numberOfPages,
            "fileSizeBytes" to file.length(),
            "isEncrypted" to (isEncryptedOverride ?: doc.isEncrypted),
            "firstPageWidthPt" to firstW.toDouble(),
            "firstPageHeightPt" to firstH.toDouble(),
        )
    }

    private fun encodeBitmapToPng(bitmap: Bitmap): ByteArray {
        val baos = ByteArrayOutputStream()
        if (!bitmap.compress(Bitmap.CompressFormat.PNG, 100, baos)) {
            throw NativePdfPluginException(
                ERR_IO_ERROR,
                "Failed to encode rendered page bitmap to PNG.",
            )
        }
        return baos.toByteArray()
    }

    private fun ensureExportsDirectory(): File {
        return File(appContext.filesDir, "exports").apply {
            if (!exists()) mkdirs()
        }
    }

    private fun prepareStagedAndFinalFiles(outputFileName: String): Pair<File, File> {
        val exportsDir = ensureExportsDirectory()
        val sanitized = sanitizePdfFileName(outputFileName)
        val stem = sanitized.removeSuffix(".pdf").removeSuffix(".PDF")
        val finalName = "${stem}_${System.currentTimeMillis()}.pdf"

        val stagedFile = File(appContext.cacheDir, "staged_${UUID.randomUUID()}.pdf")
        val finalFile = File(exportsDir, finalName)
        return Pair(stagedFile, finalFile)
    }

    private fun commitStagedFile(stagedFile: File, finalFile: File) {
        if (finalFile.exists()) {
            finalFile.delete()
        }
        if (!stagedFile.renameTo(finalFile)) {
            stagedFile.copyTo(finalFile, overwrite = true)
            stagedFile.delete()
        }
    }

    private fun sanitizePdfFileName(raw: String): String {
        val leaf = File(raw).name
        val cleaned = leaf.replace(Regex("[/\\\\:*?\"<>|]"), "_").trim()
        val nonEmpty = cleaned.ifEmpty { "document.pdf" }
        return if (nonEmpty.lowercase().endsWith(".pdf")) nonEmpty else "$nonEmpty.pdf"
    }

    private fun marginPointsForPreset(key: String): Float = when (key) {
        "none" -> 0f
        "standard" -> 36f
        else -> 18f
    }

    private fun resolvePaperRectangle(
        paperSizeKey: String,
        imageWidthPx: Float,
        imageHeightPx: Float,
    ): PDRectangle {
        return when (paperSizeKey) {
            "usLetter" -> PDRectangle(612f, 792f)
            "fitImage" -> {
                val safeW = max(1f, imageWidthPx)
                val safeH = max(1f, imageHeightPx)
                val normW = 595.28f
                val normH = max(72f, normW * (safeH / safeW))
                PDRectangle(normW, normH)
            }
            else -> PDRectangle(595.28f, 841.89f)
        }
    }

    private fun isNonDefaultCropQuad(rawQuad: List<*>): Boolean {
        val expected = arrayOf(
            Pair(0.0, 0.0),
            Pair(1.0, 0.0),
            Pair(1.0, 1.0),
            Pair(0.0, 1.0),
        )
        for (i in expected.indices) {
            val map = rawQuad[i] as? Map<*, *> ?: return false
            val px = (map["x"] as? Number)?.toDouble() ?: expected[i].first
            val py = (map["y"] as? Number)?.toDouble() ?: expected[i].second
            if (abs(px - expected[i].first) > 0.001 || abs(py - expected[i].second) > 0.001) {
                return true
            }
        }
        return false
    }
}
