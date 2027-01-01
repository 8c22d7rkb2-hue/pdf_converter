import CoreGraphics
import CoreImage
import Flutter
import Foundation
import ImageIO
import PDFKit
import Photos
import UIKit
import VisionKit

private struct NativePdfError: Error {
  let code: String
  let message: String

  var flutterError: FlutterError {
    FlutterError(code: code, message: message, details: nil)
  }

  static let errInvalidArgs = "INVALID_ARGS"
  static let errFileNotFound = "FILE_NOT_FOUND"
  static let errPasswordRequired = "PASSWORD_REQUIRED"
  static let errInvalidPassword = "INVALID_PASSWORD"
  static let errCorruptPdf = "CORRUPT_PDF"
  static let errScannerUnavailable = "SCANNER_UNAVAILABLE"
  static let errPermissionDenied = "PERMISSION_DENIED"
  static let errCancelled = "CANCELLED"
  static let errIoError = "IO_ERROR"
}

private struct ParsedOverlaySpec {
  let pageIndex: Int
  let normalizedLeft: CGFloat
  let normalizedTop: CGFloat
  let normalizedWidth: CGFloat
  let normalizedHeight: CGFloat
  let pngData: Data
  let rotationDegrees: CGFloat
}

final class NativePdfPlugin: NSObject, FlutterPlugin, FlutterStreamHandler,
  VNDocumentCameraViewControllerDelegate
{
  static let methodChannelName = "com.scanbinder.pdfconverter/native_pdf"
  static let progressChannelName = "com.scanbinder.pdfconverter/native_pdf_progress"

  private var eventSink: FlutterEventSink?
  private var pendingScanResult: FlutterResult?
  private var pendingScanMaxPages: Int = 24
  private let workerQueue = DispatchQueue.global(qos: .userInitiated)

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = NativePdfPlugin()

    let methodChannel = FlutterMethodChannel(
      name: methodChannelName,
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    let progressChannel = FlutterEventChannel(
      name: progressChannelName,
      binaryMessenger: registrar.messenger()
    )
    progressChannel.setStreamHandler(instance)
  }

  // MARK: - FlutterStreamHandler

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }

  private func emitProgress(_ value: Double) {
    let clamped = min(1.0, max(0.0, value.isNaN ? 0.0 : value))
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(clamped)
    }
  }

  // MARK: - MethodChannel Dispatch

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]

    switch call.method {
    case "scanDocumentsWithCamera":
      let maxPages = (args["maxPages"] as? NSNumber)?.intValue ?? 24
      handleScanDocumentsWithCamera(maxPages: maxPages, result: result)

    case "inspectPdf":
      runInBackground(result) {
        try self.handleInspectPdf(args)
      }

    case "renderPageThumbnail":
      runInBackground(result) {
        try self.handleRenderPageThumbnail(args)
      }

    case "imagesToPdf":
      runInBackground(result) {
        try self.handleImagesToPdf(args)
      }

    case "compressPdf":
      runInBackground(result) {
        try self.handleCompressPdf(args)
      }

    case "mergePdfs":
      runInBackground(result) {
        try self.handleMergePdfs(args)
      }

    case "organizePdf":
      runInBackground(result) {
        try self.handleOrganizePdf(args)
      }

    case "pdfToImages":
      runInBackground(result) {
        try self.handlePdfToImages(args)
      }

    case "burnInOverlays":
      runInBackground(result) {
        try self.handleBurnInOverlays(args)
      }

    case "lockPdfWithPassword":
      runInBackground(result) {
        try self.handleLockPdfWithPassword(args)
      }

    case "unlockPdfWithPassword":
      runInBackground(result) {
        try self.handleUnlockPdfWithPassword(args)
      }

    case "saveImagesToGallery":
      handleSaveImagesToGallery(args, result: result)

    default:
      result(
        FlutterError(
          code: NativePdfError.errInvalidArgs,
          message: "Unsupported native PDF method: \(call.method)",
          details: nil
        )
      )
    }
  }

  private func runInBackground(
    _ result: @escaping FlutterResult,
    work: @escaping () throws -> Any
  ) {
    workerQueue.async {
      do {
        let output = try work()
        DispatchQueue.main.async {
          result(output)
        }
      } catch let pdfError as NativePdfError {
        DispatchQueue.main.async {
          result(pdfError.flutterError)
        }
      } catch {
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: NativePdfError.errIoError,
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      }
    }
  }

  // MARK: - 1. VisionKit Document Camera Scanner

  private func handleScanDocumentsWithCamera(
    maxPages: Int,
    result: @escaping FlutterResult
  ) {
    guard maxPages >= 1 else {
      result(
        FlutterError(
          code: NativePdfError.errInvalidArgs,
          message: "maxPages must be >= 1.",
          details: nil
        )
      )
      return
    }

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }

      guard VNDocumentCameraViewController.isSupported else {
        result(
          FlutterError(
            code: NativePdfError.errScannerUnavailable,
            message: "Document camera scanning is not supported on this device.",
            details: nil
          )
        )
        return
      }

      guard self.pendingScanResult == nil else {
        result(
          FlutterError(
            code: NativePdfError.errScannerUnavailable,
            message: "A document camera scan session is already active.",
            details: nil
          )
        )
        return
      }

      guard let presenter = self.findTopViewController() else {
        result(
          FlutterError(
            code: NativePdfError.errScannerUnavailable,
            message: "Unable to locate active presenter view controller.",
            details: nil
          )
        )
        return
      }

      self.pendingScanResult = result
      self.pendingScanMaxPages = maxPages

      let scanner = VNDocumentCameraViewController()
      scanner.delegate = self
      presenter.present(scanner, animated: true)
    }
  }

  func documentCameraViewController(
    _ controller: VNDocumentCameraViewController,
    didFinishWith scan: VNDocumentCameraScan
  ) {
    let callback = pendingScanResult
    let maxPages = max(1, pendingScanMaxPages)
    pendingScanResult = nil

    controller.dismiss(animated: true) { [weak self] in
      guard let self = self, let callback = callback else { return }

      self.workerQueue.async {
        do {
          let scansDir = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("scans", isDirectory: true)
          try FileManager.default.createDirectory(
            at: scansDir,
            withIntermediateDirectories: true
          )

          let count = min(scan.pageCount, maxPages)
          if count == 0 {
            DispatchQueue.main.async {
              callback([String]())
            }
            return
          }

          let sessionId = UUID().uuidString.prefix(8)
          var exportedPaths: [String] = []
          exportedPaths.reserveCapacity(count)

          for index in 0..<count {
            try autoreleasepool {
              let image = scan.imageOfPage(at: index)
              guard let jpegData = image.jpegData(compressionQuality: 0.92) else {
                throw NativePdfError(
                  code: NativePdfError.errIoError,
                  message: "Failed to encode scanned page \(index + 1) as JPEG."
                )
              }
              let pageUrl = scansDir.appendingPathComponent(
                "scan_\(sessionId)_\(index + 1).jpg"
              )
              try jpegData.write(to: pageUrl, options: .atomic)
              exportedPaths.append(pageUrl.path)
              self.emitProgress(Double(index + 1) / Double(count))
            }
          }

          DispatchQueue.main.async {
            callback(exportedPaths)
          }
        } catch let pdfError as NativePdfError {
          DispatchQueue.main.async {
            callback(pdfError.flutterError)
          }
        } catch {
          DispatchQueue.main.async {
            callback(
              FlutterError(
                code: NativePdfError.errIoError,
                message: error.localizedDescription,
                details: nil
              )
            )
          }
        }
      }
    }
  }

  func documentCameraViewControllerDidCancel(
    _ controller: VNDocumentCameraViewController
  ) {
    let callback = pendingScanResult
    pendingScanResult = nil
    controller.dismiss(animated: true) {
      callback?(
        FlutterError(
          code: NativePdfError.errCancelled,
          message: "Document scan cancelled by user.",
          details: nil
        )
      )
    }
  }

  func documentCameraViewController(
    _ controller: VNDocumentCameraViewController,
    didFailWithError error: Error
  ) {
    let callback = pendingScanResult
    pendingScanResult = nil
    controller.dismiss(animated: true) {
      callback?(
        FlutterError(
          code: NativePdfError.errIoError,
          message: error.localizedDescription,
          details: nil
        )
      )
    }
  }

  private func findTopViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
    let activeScene =
      scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first
    let rootWindow =
      activeScene?.windows.first(where: { $0.isKeyWindow })
      ?? activeScene?.windows.first
    var top = rootWindow?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  // MARK: - 2. Inspect PDF

  private func handleInspectPdf(_ args: [String: Any]) throws -> [String: Any] {
    guard let path = args["path"] as? String, !path.trimmingCharacters(in: .whitespaces).isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "inspectPdf requires a non-empty file path."
      )
    }
    let password = args["password"] as? String
    let (doc, url, wasEncrypted) = try openUnlockedPdf(path: path, password: password)
    return try buildDocumentInfoMap(doc: doc, url: url, isEncrypted: wasEncrypted)
  }

  // MARK: - 3. Render Page Thumbnail

  private func handleRenderPageThumbnail(
    _ args: [String: Any]
  ) throws -> FlutterStandardTypedData {
    guard let path = args["path"] as? String, !path.trimmingCharacters(in: .whitespaces).isEmpty,
      let pageIndex = (args["pageIndex"] as? NSNumber)?.intValue, pageIndex >= 0
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "renderPageThumbnail requires valid path and non-negative pageIndex."
      )
    }
    let requestedWidth = (args["widthPx"] as? NSNumber)?.intValue ?? 360
    guard requestedWidth > 0 else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "widthPx must be > 0."
      )
    }
    let password = args["password"] as? String
    let (doc, _, _) = try openUnlockedPdf(path: path, password: password)

    guard pageIndex < doc.pageCount, let page = doc.page(at: pageIndex) else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "pageIndex \(pageIndex) out of bounds for \(doc.pageCount)-page PDF."
      )
    }

    let visualSize = visualPageDimensions(of: page)
    let targetW = max(1, min(requestedWidth, 4096))
    let aspect = visualSize.height / max(1.0, visualSize.width)
    let targetH = max(1, Int(round(CGFloat(targetW) * aspect)))

    let cgImage = try renderPdfPageToCGImage(page: page, widthPx: targetW, heightPx: targetH)
    guard let pngData = UIImage(cgImage: cgImage).pngData() else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to encode rendered PDF page thumbnail as PNG."
      )
    }
    return FlutterStandardTypedData(bytes: pngData)
  }

  // MARK: - 4. Images / Camera Scans to PDF

  private func handleImagesToPdf(_ args: [String: Any]) throws -> [String: Any] {
    guard let rawPages = args["pages"] as? [[String: Any]], !rawPages.isEmpty else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "imagesToPdf requires at least one page specification."
      )
    }

    let paperSizeKey = (args["paperSize"] as? String) ?? "a4"
    let marginPresetKey = (args["marginPreset"] as? String) ?? "compact"
    let explicitMargin = (args["marginPt"] as? NSNumber)?.doubleValue
    let marginPt: CGFloat = CGFloat(
      explicitMargin ?? Self.marginPoints(forPreset: marginPresetKey)
    )
    let outputFileName = (args["outputFileName"] as? String) ?? "scan_document.pdf"

    let ciContext = CIContext(options: [.useSoftwareRenderer: false])
    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    let defaultBounds = CGRect(x: 0, y: 0, width: 595.28, height: 841.89)
    let pdfRenderer = UIGraphicsPDFRenderer(bounds: defaultBounds)
    let totalPages = rawPages.count
    var processingFailure: Error?

    try pdfRenderer.writePDF(to: stagedUrl) { rendererContext in
      for (index, spec) in rawPages.enumerated() {
        if processingFailure != nil { break }
        autoreleasepool {
          do {
            guard let sourcePath = spec["sourcePath"] as? String,
              !sourcePath.isEmpty
            else {
              throw NativePdfError(
                code: NativePdfError.errInvalidArgs,
                message: "Page \(index) has an empty sourcePath."
              )
            }
            guard FileManager.default.fileExists(atPath: sourcePath) else {
              throw NativePdfError(
                code: NativePdfError.errFileNotFound,
                message: "Source image does not exist: \(sourcePath)"
              )
            }

            let filterKey = (spec["filter"] as? String) ?? "original"
            let quarterTurns =
              (((spec["rotationQuarterTurns"] as? NSNumber)?.intValue ?? 0) % 4 + 4) % 4
            let rawQuad = spec["cropQuadNormalized"] as? [[String: Any]]

            let processedImage = try self.loadAndProcessSourceImage(
              path: sourcePath,
              filterKey: filterKey,
              quarterTurns: quarterTurns,
              rawQuad: rawQuad,
              ciContext: ciContext
            )

            let imgPixelW = CGFloat(processedImage.width)
            let imgPixelH = CGFloat(processedImage.height)
            let pageSize = Self.resolvePaperPageSize(
              paperSizeKey: paperSizeKey,
              imageWidthPx: imgPixelW,
              imageHeightPx: imgPixelH
            )
            let pageRect = CGRect(origin: .zero, size: pageSize)
            rendererContext.beginPage(withBounds: pageRect, pageInfo: [:])

            let cgCtx = rendererContext.cgContext
            cgCtx.setFillColor(UIColor.white.cgColor)
            cgCtx.fill(pageRect)

            let safeMargin = min(
              marginPt,
              min(pageRect.width, pageRect.height) * 0.35
            )
            let contentBox = pageRect.insetBy(dx: safeMargin, dy: safeMargin)
            let drawRect = Self.aspectFitRect(
              imageSize: CGSize(width: imgPixelW, height: imgPixelH),
              inside: contentBox
            )

            // Compress processed CGImage to JPEG (0.88) so PDF embeds compact DCT stream.
            let uiSnapshot = UIImage(cgImage: processedImage)
            if let jpegData = uiSnapshot.jpegData(compressionQuality: 0.88),
              let compactUiImage = UIImage(data: jpegData)
            {
              compactUiImage.draw(in: drawRect)
            } else {
              uiSnapshot.draw(in: drawRect)
            }

            self.emitProgress(Double(index + 1) / Double(totalPages))
          } catch {
            processingFailure = error
          }
        }
      }
    }

    if let failure = processingFailure {
      throw failure
    }

    try commitStagedFile(from: stagedUrl, to: finalUrl)
    let (writtenDoc, _, _) = try openUnlockedPdf(path: finalUrl.path, password: nil)
    return try buildDocumentInfoMap(doc: writtenDoc, url: finalUrl, isEncrypted: false)
  }

  private func loadAndProcessSourceImage(
    path: String,
    filterKey: String,
    quarterTurns: Int,
    rawQuad: [[String: Any]]?,
    ciContext: CIContext
  ) throws -> CGImage {
    let url = URL(fileURLWithPath: path)
    guard var ciImage = CIImage(
      contentsOf: url,
      options: [.applyOrientationProperty: true]
    ) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Unable to decode image file at \(path)"
      )
    }

    // 1. 4-Corner Perspective Rectification (if quad differs from full unit square)
    if let quad = rawQuad, quad.count == 4, Self.isNonDefaultCropQuad(quad) {
      let ext = ciImage.extent
      func toCoreImagePoint(_ pointMap: [String: Any]) -> CGPoint {
        let nx = CGFloat((pointMap["x"] as? NSNumber)?.doubleValue ?? 0.0)
        let ny = CGFloat((pointMap["y"] as? NSNumber)?.doubleValue ?? 0.0)
        return CGPoint(
          x: ext.minX + min(1.0, max(0.0, nx)) * ext.width,
          y: ext.minY + (1.0 - min(1.0, max(0.0, ny))) * ext.height
        )
      }

      if let perspective = CIFilter(name: "CIPerspectiveCorrection") {
        perspective.setValue(ciImage, forKey: kCIInputImageKey)
        perspective.setValue(CIVector(cgPoint: toCoreImagePoint(quad[0])), forKey: "inputTopLeft")
        perspective.setValue(CIVector(cgPoint: toCoreImagePoint(quad[1])), forKey: "inputTopRight")
        perspective.setValue(
          CIVector(cgPoint: toCoreImagePoint(quad[2])),
          forKey: "inputBottomRight"
        )
        perspective.setValue(
          CIVector(cgPoint: toCoreImagePoint(quad[3])),
          forKey: "inputBottomLeft"
        )
        if let corrected = perspective.outputImage, !corrected.extent.isEmpty {
          ciImage = corrected
        }
      }
    }

    // 2. Clockwise 90-degree Quarter-Turn Rotation
    switch quarterTurns {
    case 1:
      ciImage = ciImage.oriented(.right)
    case 2:
      ciImage = ciImage.oriented(.down)
    case 3:
      ciImage = ciImage.oriented(.left)
    default:
      break
    }

    if ciImage.extent.origin != .zero {
      ciImage = ciImage.transformed(
        by: CGAffineTransform(
          translationX: -ciImage.extent.origin.x,
          y: -ciImage.extent.origin.y
        )
      )
    }

    // 3. Document Enhancement Filters
    switch filterKey {
    case "grayscale":
      if let controls = CIFilter(name: "CIColorControls") {
        controls.setValue(ciImage, forKey: kCIInputImageKey)
        controls.setValue(0.0, forKey: kCIInputSaturationKey)
        controls.setValue(1.05, forKey: kCIInputContrastKey)
        if let out = controls.outputImage { ciImage = out }
      }

    case "magicContrast":
      if let controls = CIFilter(name: "CIColorControls") {
        controls.setValue(ciImage, forKey: kCIInputImageKey)
        controls.setValue(1.05, forKey: kCIInputSaturationKey)
        controls.setValue(1.28, forKey: kCIInputContrastKey)
        controls.setValue(0.04, forKey: kCIInputBrightnessKey)
        if let out = controls.outputImage { ciImage = out }
      }
      if let sharpen = CIFilter(name: "CISharpenLuminance") {
        sharpen.setValue(ciImage, forKey: kCIInputImageKey)
        sharpen.setValue(0.55, forKey: kCIInputSharpnessKey)
        if let out = sharpen.outputImage { ciImage = out }
      }

    case "crispBw":
      if let controls = CIFilter(name: "CIColorControls") {
        controls.setValue(ciImage, forKey: kCIInputImageKey)
        controls.setValue(0.0, forKey: kCIInputSaturationKey)
        controls.setValue(1.85, forKey: kCIInputContrastKey)
        controls.setValue(0.10, forKey: kCIInputBrightnessKey)
        if let out = controls.outputImage { ciImage = out }
      }
      if let exposure = CIFilter(name: "CIExposureAdjust") {
        exposure.setValue(ciImage, forKey: kCIInputImageKey)
        exposure.setValue(0.35, forKey: kCIInputEVKey)
        if let out = exposure.outputImage { ciImage = out }
      }

    default:
      break
    }

    // 4. Cap maximum edge at 3200 px for memory safety
    let longestEdge = max(ciImage.extent.width, ciImage.extent.height)
    if longestEdge > 3200.0 {
      let scale = 3200.0 / longestEdge
      ciImage = ciImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
    }

    let renderExtent = ciImage.extent.integral
    guard !renderExtent.isEmpty,
      let cgImage = ciContext.createCGImage(ciImage, from: renderExtent)
    else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to rasterize processed image page."
      )
    }
    return cgImage
  }

  // MARK: - 5. 3-Tier Smart Offline PDF Compressor

  private func handleCompressPdf(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPath = args["inputPath"] as? String,
      !inputPath.trimmingCharacters(in: .whitespaces).isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "compressPdf requires a non-empty inputPath."
      )
    }

    let tier = (args["tier"] as? String) ?? "balanced140DpiPortal"
    let outputFileName = (args["outputFileName"] as? String) ?? "compressed.pdf"

    let (srcDoc, inputUrl, _) = try openUnlockedPdf(path: inputPath, password: nil)
    let beforeBytes = try fileSizeInBytes(url: inputUrl)
    let pageCount = srcDoc.pageCount

    let (primaryDpi, primaryQuality): (CGFloat, CGFloat) = {
      switch tier {
      case "light200Dpi":
        return (200.0, 0.78)
      case "max96Dpi":
        return (96.0, 0.45)
      default:
        return (140.0, 0.62)
      }
    }()

    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    let isPortalTier = (tier == "balanced140DpiPortal")
    try reencodePdfPages(
      doc: srcDoc,
      dpi: primaryDpi,
      jpegQuality: primaryQuality,
      to: stagedUrl,
      progressStart: 0.0,
      progressEnd: isPortalTier ? 0.80 : 1.0
    )

    var afterBytes = try fileSizeInBytes(url: stagedUrl)

    // Smart < 2 MB Job/Government Portal Adaptive Pass
    if isPortalTier && afterBytes > 2_000_000 && pageCount <= 25 {
      let secondPassUrl = stagedUrl.deletingLastPathComponent()
        .appendingPathComponent("portal_pass_\(UUID().uuidString).pdf")
      defer { try? FileManager.default.removeItem(at: secondPassUrl) }

      try reencodePdfPages(
        doc: srcDoc,
        dpi: 108.0,
        jpegQuality: 0.48,
        to: secondPassUrl,
        progressStart: 0.80,
        progressEnd: 1.0
      )
      let secondBytes = try fileSizeInBytes(url: secondPassUrl)
      if secondBytes < afterBytes {
        try? FileManager.default.removeItem(at: stagedUrl)
        try FileManager.default.moveItem(at: secondPassUrl, to: stagedUrl)
        afterBytes = secondBytes
      }
    } else if isPortalTier {
      emitProgress(1.0)
    }

    // Size Regression Guard: never output a file larger than the original input.
    if afterBytes >= beforeBytes {
      try? FileManager.default.removeItem(at: stagedUrl)
      try FileManager.default.copyItem(at: inputUrl, to: stagedUrl)
      afterBytes = try fileSizeInBytes(url: stagedUrl)
    }

    try commitStagedFile(from: stagedUrl, to: finalUrl)

    return [
      "outputPath": finalUrl.path,
      "beforeBytes": beforeBytes,
      "afterBytes": afterBytes,
      "pageCount": pageCount,
    ]
  }

  private func reencodePdfPages(
    doc: PDFDocument,
    dpi: CGFloat,
    jpegQuality: CGFloat,
    to outUrl: URL,
    progressStart: Double,
    progressEnd: Double
  ) throws {
    var defaultBox = CGRect(x: 0, y: 0, width: 595.28, height: 841.89)
    guard let pdfCtx = CGContext(outUrl as CFURL, mediaBox: &defaultBox, nil) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to initialize CoreGraphics PDF output context."
      )
    }

    let total = max(1, doc.pageCount)
    let scaleFactor = dpi / 72.0

    for pageIdx in 0..<doc.pageCount {
      try autoreleasepool {
        guard let page = doc.page(at: pageIdx) else { return }
        let visual = self.visualPageDimensions(of: page)
        var targetW = max(1, Int(round(visual.width * scaleFactor)))
        var targetH = max(1, Int(round(visual.height * scaleFactor)))

        let longest = max(targetW, targetH)
        if longest > 3600 {
          let clampScale = 3600.0 / Double(longest)
          targetW = max(1, Int(round(Double(targetW) * clampScale)))
          targetH = max(1, Int(round(Double(targetH) * clampScale)))
        }

        let rasterCg = try self.renderPdfPageToCGImage(
          page: page,
          widthPx: targetW,
          heightPx: targetH
        )
        guard let jpegData = UIImage(cgImage: rasterCg).jpegData(
          compressionQuality: jpegQuality
        ),
          let provider = CGDataProvider(data: jpegData as CFData),
          let dctImage = CGImage(
            jpegDataProviderSource: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
          )
        else {
          throw NativePdfError(
            code: NativePdfError.errIoError,
            message: "Failed to JPEG-encode page \(pageIdx + 1) during compression."
          )
        }

        var pageBox = CGRect(origin: .zero, size: visual)
        let boxData = withUnsafeBytes(of: &pageBox) { Data($0) as CFData }
        pdfCtx.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
        pdfCtx.interpolationQuality = .high
        pdfCtx.draw(dctImage, in: pageBox)
        pdfCtx.endPDFPage()

        let fraction = Double(pageIdx + 1) / Double(total)
        self.emitProgress(progressStart + (progressEnd - progressStart) * fraction)
      }
    }

    pdfCtx.closePDF()
  }

  // MARK: - 6. Merge PDFs

  private func handleMergePdfs(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPaths = args["inputPaths"] as? [String], inputPaths.count >= 2 else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "mergePdfs requires at least 2 input PDF paths."
      )
    }
    let outputFileName = (args["outputFileName"] as? String) ?? "merged.pdf"

    let mergedDoc = PDFDocument()
    var insertionIndex = 0
    let totalInputs = inputPaths.count

    for (fileIdx, path) in inputPaths.enumerated() {
      try autoreleasepool {
        let (srcDoc, _, _) = try self.openUnlockedPdf(path: path, password: nil)
        for pIdx in 0..<srcDoc.pageCount {
          guard let page = srcDoc.page(at: pIdx),
            let copied = page.copy() as? PDFPage
          else {
            continue
          }
          mergedDoc.insert(copied, at: insertionIndex)
          insertionIndex += 1
        }
        self.emitProgress(Double(fileIdx + 1) / Double(totalInputs))
      }
    }

    guard mergedDoc.pageCount > 0 else {
      throw NativePdfError(
        code: NativePdfError.errCorruptPdf,
        message: "Merged PDF resulted in 0 valid pages."
      )
    }

    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    guard mergedDoc.write(to: stagedUrl) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to write merged PDF file."
      )
    }

    try commitStagedFile(from: stagedUrl, to: finalUrl)
    return try buildDocumentInfoMap(doc: mergedDoc, url: finalUrl, isEncrypted: false)
  }

  // MARK: - 7. Organize / Split / Rotate Pages

  private func handleOrganizePdf(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPath = args["inputPath"] as? String,
      !inputPath.trimmingCharacters(in: .whitespaces).isEmpty,
      let keptPages = args["keptPages"] as? [[String: Any]],
      !keptPages.isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "organizePdf requires inputPath and non-empty keptPages."
      )
    }
    let outputFileName = (args["outputFileName"] as? String) ?? "organized.pdf"

    let (srcDoc, _, _) = try openUnlockedPdf(path: inputPath, password: nil)
    let outDoc = PDFDocument()
    let total = keptPages.count

    for (idx, item) in keptPages.enumerated() {
      guard let sourceIndex = (item["sourcePageIndex"] as? NSNumber)?.intValue,
        sourceIndex >= 0, sourceIndex < srcDoc.pageCount,
        let srcPage = srcDoc.page(at: sourceIndex),
        let pageCopy = srcPage.copy() as? PDFPage
      else {
        throw NativePdfError(
          code: NativePdfError.errInvalidArgs,
          message: "Invalid sourcePageIndex at keptPages[\(idx)]."
        )
      }

      let addedRotation = (item["rotationDegrees"] as? NSNumber)?.intValue ?? 0
      pageCopy.rotation = (((pageCopy.rotation + addedRotation) % 360) + 360) % 360
      outDoc.insert(pageCopy, at: idx)
      emitProgress(Double(idx + 1) / Double(total))
    }

    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    guard outDoc.write(to: stagedUrl) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to save organized PDF file."
      )
    }

    try commitStagedFile(from: stagedUrl, to: finalUrl)
    return try buildDocumentInfoMap(doc: outDoc, url: finalUrl, isEncrypted: false)
  }

  // MARK: - 8. High-DPI PDF to Images

  private func handlePdfToImages(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPath = args["inputPath"] as? String,
      !inputPath.trimmingCharacters(in: .whitespaces).isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "pdfToImages requires a non-empty inputPath."
      )
    }

    let (srcDoc, _, _) = try openUnlockedPdf(path: inputPath, password: nil)

    let dpiKey = (args["dpi"] as? String) ?? "dpi150"
    let explicitDpi = (args["dpiValue"] as? NSNumber)?.doubleValue
    let dpiValue: CGFloat = CGFloat(explicitDpi ?? (dpiKey == "dpi300" ? 300.0 : 150.0))
    let formatKey = ((args["format"] as? String) ?? "jpg").lowercased()
    let isPng = (formatKey == "png")
    let ext = isPng ? "png" : "jpg"

    let targetIndices: [Int]
    if let requested = args["pageIndices"] as? [NSNumber], !requested.isEmpty {
      targetIndices = requested.map { $0.intValue }
    } else {
      targetIndices = Array(0..<srcDoc.pageCount)
    }

    for pageIndex in targetIndices {
      if pageIndex < 0 || pageIndex >= srcDoc.pageCount {
        throw NativePdfError(
          code: NativePdfError.errInvalidArgs,
          message: "pageIndex \(pageIndex) out of range (0..<\(srcDoc.pageCount))."
        )
      }
    }

    let exportsRoot = try ensureExportsDirectory()
    let batchFolder = exportsRoot.appendingPathComponent(
      "images_\(UUID().uuidString.prefix(8))",
      isDirectory: true
    )
    try FileManager.default.createDirectory(
      at: batchFolder,
      withIntermediateDirectories: true
    )

    var outputPaths: [String] = []
    outputPaths.reserveCapacity(targetIndices.count)
    let scaleFactor = dpiValue / 72.0
    let total = max(1, targetIndices.count)

    for (offset, pageIndex) in targetIndices.enumerated() {
      try autoreleasepool {
        guard let page = srcDoc.page(at: pageIndex) else { return }
        let visual = self.visualPageDimensions(of: page)
        var targetW = max(1, Int(round(visual.width * scaleFactor)))
        var targetH = max(1, Int(round(visual.height * scaleFactor)))

        let longest = max(targetW, targetH)
        if longest > 4096 {
          let clamp = 4096.0 / Double(longest)
          targetW = max(1, Int(round(Double(targetW) * clamp)))
          targetH = max(1, Int(round(Double(targetH) * clamp)))
        }

        let cgImage = try self.renderPdfPageToCGImage(
          page: page,
          widthPx: targetW,
          heightPx: targetH
        )
        let uiImage = UIImage(cgImage: cgImage)
        let encodedData: Data? =
          isPng
          ? uiImage.pngData()
          : uiImage.jpegData(compressionQuality: 0.92)

        guard let data = encodedData else {
          throw NativePdfError(
            code: NativePdfError.errIoError,
            message: "Failed to encode page \(pageIndex + 1) as \(ext.uppercased())."
          )
        }

        let fileUrl = batchFolder.appendingPathComponent(
          String(format: "page_%03d_%ddpi.%@", pageIndex + 1, Int(dpiValue), ext)
        )
        try data.write(to: fileUrl, options: .atomic)
        outputPaths.append(fileUrl.path)
        self.emitProgress(Double(offset + 1) / Double(total))
      }
    }

    return ["imagePaths": outputPaths]
  }

  // MARK: - 9. Vector-Preserving Signature & Japanese Hanko Burn-In

  private func handleBurnInOverlays(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPath = args["inputPath"] as? String,
      !inputPath.trimmingCharacters(in: .whitespaces).isEmpty,
      let rawOverlays = args["overlays"] as? [[String: Any]],
      !rawOverlays.isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "burnInOverlays requires inputPath and non-empty overlays."
      )
    }
    let outputFileName = (args["outputFileName"] as? String) ?? "signed.pdf"

    let (srcDoc, _, _) = try openUnlockedPdf(path: inputPath, password: nil)

    var groupedOverlays: [Int: [ParsedOverlaySpec]] = [:]
    for (idx, item) in rawOverlays.enumerated() {
      guard let pageIndex = (item["pageIndex"] as? NSNumber)?.intValue,
        pageIndex >= 0, pageIndex < srcDoc.pageCount
      else {
        throw NativePdfError(
          code: NativePdfError.errInvalidArgs,
          message: "Overlay[\(idx)] has out-of-range pageIndex."
        )
      }

      let pngData: Data
      if let typed = item["pngBytes"] as? FlutterStandardTypedData {
        pngData = typed.data
      } else if let byteList = item["pngBytes"] as? [UInt8] {
        pngData = Data(byteList)
      } else {
        throw NativePdfError(
          code: NativePdfError.errInvalidArgs,
          message: "Overlay[\(idx)] is missing valid pngBytes."
        )
      }

      let spec = ParsedOverlaySpec(
        pageIndex: pageIndex,
        normalizedLeft: CGFloat((item["normalizedLeft"] as? NSNumber)?.doubleValue ?? 0.0),
        normalizedTop: CGFloat((item["normalizedTop"] as? NSNumber)?.doubleValue ?? 0.0),
        normalizedWidth: CGFloat((item["normalizedWidth"] as? NSNumber)?.doubleValue ?? 0.2),
        normalizedHeight: CGFloat((item["normalizedHeight"] as? NSNumber)?.doubleValue ?? 0.1),
        pngData: pngData,
        rotationDegrees: CGFloat((item["rotationDegrees"] as? NSNumber)?.doubleValue ?? 0.0)
      )
      groupedOverlays[pageIndex, default: []].append(spec)
    }

    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    var defaultBox = CGRect(x: 0, y: 0, width: 595.28, height: 841.89)
    guard let pdfCtx = CGContext(stagedUrl as CFURL, mediaBox: &defaultBox, nil) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Unable to create CoreGraphics PDF output stream."
      )
    }

    let total = max(1, srcDoc.pageCount)
    for pageIdx in 0..<srcDoc.pageCount {
      try autoreleasepool {
        guard let pdfPage = srcDoc.page(at: pageIdx) else { return }
        let visual = self.visualPageDimensions(of: pdfPage)
        var pageBox = CGRect(origin: .zero, size: visual)
        let boxData = withUnsafeBytes(of: &pageBox) { Data($0) as CFData }

        pdfCtx.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)

        // Preserve original vector text, fonts, and line art on the PDF page.
        pdfCtx.saveGState()
        pdfPage.draw(with: .mediaBox, to: pdfCtx)
        pdfCtx.restoreGState()

        if let pageStamps = groupedOverlays[pageIdx] {
          for stamp in pageStamps {
            guard let stampUiImage = UIImage(data: stamp.pngData),
              let stampCgImage = stampUiImage.cgImage
            else {
              throw NativePdfError(
                code: NativePdfError.errInvalidArgs,
                message: "Unable to decode PNG bytes for overlay stamp on page \(pageIdx)."
              )
            }

            let w = max(1.0, stamp.normalizedWidth * visual.width)
            let h = max(1.0, stamp.normalizedHeight * visual.height)
            let x = stamp.normalizedLeft * visual.width
            let y = visual.height - (stamp.normalizedTop * visual.height) - h

            pdfCtx.saveGState()
            pdfCtx.interpolationQuality = .high
            pdfCtx.translateBy(x: x + w / 2.0, y: y + h / 2.0)
            pdfCtx.rotate(by: -stamp.rotationDegrees * .pi / 180.0)
            pdfCtx.draw(
              stampCgImage,
              in: CGRect(x: -w / 2.0, y: -h / 2.0, width: w, height: h)
            )
            pdfCtx.restoreGState()
          }
        }

        pdfCtx.endPDFPage()
        self.emitProgress(Double(pageIdx + 1) / Double(total))
      }
    }

    pdfCtx.closePDF()
    try commitStagedFile(from: stagedUrl, to: finalUrl)

    let (outDoc, _, _) = try openUnlockedPdf(path: finalUrl.path, password: nil)
    return try buildDocumentInfoMap(doc: outDoc, url: finalUrl, isEncrypted: false)
  }

  // MARK: - 10. AES Password Lock

  private func handleLockPdfWithPassword(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPath = args["inputPath"] as? String,
      !inputPath.trimmingCharacters(in: .whitespaces).isEmpty,
      let userPassword = args["userPassword"] as? String,
      !userPassword.isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "lockPdfWithPassword requires inputPath and non-empty userPassword."
      )
    }

    let rawOwner = args["ownerPassword"] as? String
    let effectiveOwner = (rawOwner?.isEmpty == false) ? rawOwner! : userPassword
    let outputFileName = (args["outputFileName"] as? String) ?? "locked.pdf"

    let (srcDoc, _, wasEncrypted) = try openUnlockedPdf(path: inputPath, password: nil)
    if wasEncrypted {
      throw NativePdfError(
        code: NativePdfError.errPasswordRequired,
        message: "PDF is already encrypted."
      )
    }

    let pageCount = srcDoc.pageCount
    let firstSize = srcDoc.page(at: 0).map { visualPageDimensions(of: $0) }
      ?? CGSize(width: 595.28, height: 841.89)

    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    emitProgress(0.35)
    let writeOk = srcDoc.write(
      to: stagedUrl,
      withOptions: [
        PDFDocumentWriteOption.userPasswordOption: userPassword,
        PDFDocumentWriteOption.ownerPasswordOption: effectiveOwner,
      ]
    )

    guard writeOk else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "PDFKit failed to write password-protected PDF."
      )
    }

    try commitStagedFile(from: stagedUrl, to: finalUrl)
    let encryptedBytes = try fileSizeInBytes(url: finalUrl)
    emitProgress(1.0)

    return [
      "path": finalUrl.path,
      "pageCount": pageCount,
      "fileSizeBytes": encryptedBytes,
      "isEncrypted": true,
      "firstPageWidthPt": Double(firstSize.width),
      "firstPageHeightPt": Double(firstSize.height),
    ]
  }

  // MARK: - 11. Unlock Password-Protected PDF

  private func handleUnlockPdfWithPassword(_ args: [String: Any]) throws -> [String: Any] {
    guard let inputPath = args["inputPath"] as? String,
      !inputPath.trimmingCharacters(in: .whitespaces).isEmpty
    else {
      throw NativePdfError(
        code: NativePdfError.errInvalidArgs,
        message: "unlockPdfWithPassword requires a non-empty inputPath."
      )
    }
    guard let password = args["password"] as? String, !password.isEmpty else {
      throw NativePdfError(
        code: NativePdfError.errPasswordRequired,
        message: "Password is required to unlock this PDF."
      )
    }
    let outputFileName = (args["outputFileName"] as? String) ?? "unlocked.pdf"

    let (unlockedDoc, _, _) = try openUnlockedPdf(path: inputPath, password: password)

    let (stagedUrl, finalUrl) = try prepareStagedAndFinalOutputUrls(
      outputFileName: outputFileName
    )
    defer { try? FileManager.default.removeItem(at: stagedUrl) }

    // Rewrite every page into a fresh unencrypted CoreGraphics PDF stream so
    // PDFKit encryption dictionaries are completely stripped.
    var defaultBox = CGRect(x: 0, y: 0, width: 595.28, height: 841.89)
    guard let pdfCtx = CGContext(stagedUrl as CFURL, mediaBox: &defaultBox, nil) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Unable to create output PDF stream while unlocking."
      )
    }

    let total = max(1, unlockedDoc.pageCount)
    for pageIdx in 0..<unlockedDoc.pageCount {
      autoreleasepool {
        guard let page = unlockedDoc.page(at: pageIdx) else { return }
        let visual = self.visualPageDimensions(of: page)
        var pageBox = CGRect(origin: .zero, size: visual)
        let boxData = withUnsafeBytes(of: &pageBox) { Data($0) as CFData }

        pdfCtx.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
        pdfCtx.saveGState()
        page.draw(with: .mediaBox, to: pdfCtx)
        pdfCtx.restoreGState()
        pdfCtx.endPDFPage()

        self.emitProgress(Double(pageIdx + 1) / Double(total))
      }
    }
    pdfCtx.closePDF()

    try commitStagedFile(from: stagedUrl, to: finalUrl)
    let (cleanDoc, _, _) = try openUnlockedPdf(path: finalUrl.path, password: nil)
    return try buildDocumentInfoMap(doc: cleanDoc, url: finalUrl, isEncrypted: false)
  }

  // MARK: - 12. Save Exported Images to Photos Library

  private func handleSaveImagesToGallery(
    _ args: [String: Any],
    result: @escaping FlutterResult
  ) {
    guard let imagePaths = args["imagePaths"] as? [String], !imagePaths.isEmpty else {
      result(
        FlutterError(
          code: NativePdfError.errInvalidArgs,
          message: "saveImagesToGallery requires at least one image path.",
          details: nil
        )
      )
      return
    }

    let requestAndSave: (PHAuthorizationStatus) -> Void = { [weak self] status in
      guard let self = self else { return }
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: NativePdfError.errPermissionDenied,
              message: "Photo library add permission was denied.",
              details: nil
            )
          )
        }
        return
      }

      self.runInBackground(result) {
        var fileUrls: [URL] = []
        fileUrls.reserveCapacity(imagePaths.count)
        for path in imagePaths {
          guard FileManager.default.fileExists(atPath: path) else {
            throw NativePdfError(
              code: NativePdfError.errFileNotFound,
              message: "Image file not found at path: \(path)"
            )
          }
          fileUrls.append(URL(fileURLWithPath: path))
        }

        try PHPhotoLibrary.shared().performChangesAndWait {
          for url in fileUrls {
            PHAssetChangeRequest.creationRequestForAssetFromImage(atFileURL: url)
          }
        }
        self.emitProgress(1.0)
        return fileUrls.count
      }
    }

    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      requestAndSave(status)
    }
  }

  // MARK: - Shared PDF & Geometry Helpers

  private func openUnlockedPdf(
    path: String,
    password: String?
  ) throws -> (PDFDocument, URL, Bool) {
    guard FileManager.default.fileExists(atPath: path) else {
      throw NativePdfError(
        code: NativePdfError.errFileNotFound,
        message: "PDF file not found at path: \(path)"
      )
    }
    let url = URL(fileURLWithPath: path)
    guard let doc = PDFDocument(url: url) else {
      throw NativePdfError(
        code: NativePdfError.errCorruptPdf,
        message: "Unable to parse PDF structure at \(path)"
      )
    }

    let wasEncrypted = doc.isEncrypted || doc.isLocked
    if doc.isLocked {
      guard let pwd = password, !pwd.isEmpty else {
        throw NativePdfError(
          code: NativePdfError.errPasswordRequired,
          message: "This PDF is password-protected."
        )
      }
      guard doc.unlock(withPassword: pwd) else {
        throw NativePdfError(
          code: NativePdfError.errInvalidPassword,
          message: "Invalid PDF password."
        )
      }
    } else if doc.isEncrypted, let pwd = password, !pwd.isEmpty {
      if !doc.unlock(withPassword: pwd) {
        throw NativePdfError(
          code: NativePdfError.errInvalidPassword,
          message: "Invalid PDF password."
        )
      }
    }

    guard doc.pageCount > 0 else {
      throw NativePdfError(
        code: NativePdfError.errCorruptPdf,
        message: "PDF contains zero pages."
      )
    }

    return (doc, url, wasEncrypted)
  }

  private func renderPdfPageToCGImage(
    page: PDFPage,
    widthPx: Int,
    heightPx: Int
  ) throws -> CGImage {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.noneSkipLast.rawValue
    guard let ctx = CGContext(
      data: nil,
      width: widthPx,
      height: heightPx,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: colorSpace,
      bitmapInfo: bitmapInfo
    ) else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to allocate CoreGraphics bitmap buffer (\(widthPx)x\(heightPx))."
      )
    }

    let targetRect = CGRect(x: 0, y: 0, width: CGFloat(widthPx), height: CGFloat(heightPx))
    ctx.setFillColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))
    ctx.fill(targetRect)
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    let visual = visualPageDimensions(of: page)
    ctx.saveGState()
    ctx.scaleBy(
      x: CGFloat(widthPx) / max(1.0, visual.width),
      y: CGFloat(heightPx) / max(1.0, visual.height)
    )
    page.draw(with: .mediaBox, to: ctx)
    ctx.restoreGState()

    guard let image = ctx.makeImage() else {
      throw NativePdfError(
        code: NativePdfError.errIoError,
        message: "Failed to extract CGImage from rendered PDF context."
      )
    }
    return image
  }

  private func visualPageDimensions(of page: PDFPage) -> CGSize {
    let rawBox = page.bounds(for: .mediaBox)
    let rot = (((page.rotation % 360) + 360) % 360)
    let sideways = (rot == 90 || rot == 270)
    let width = max(1.0, sideways ? rawBox.height : rawBox.width)
    let height = max(1.0, sideways ? rawBox.width : rawBox.height)
    return CGSize(width: width, height: height)
  }

  private func buildDocumentInfoMap(
    doc: PDFDocument,
    url: URL,
    isEncrypted: Bool
  ) throws -> [String: Any] {
    let bytes = try fileSizeInBytes(url: url)
    let firstSize = doc.page(at: 0).map { visualPageDimensions(of: $0) }
      ?? CGSize(width: 595.28, height: 841.89)

    return [
      "path": url.path,
      "pageCount": doc.pageCount,
      "fileSizeBytes": bytes,
      "isEncrypted": isEncrypted,
      "firstPageWidthPt": Double(firstSize.width),
      "firstPageHeightPt": Double(firstSize.height),
    ]
  }

  private func fileSizeInBytes(url: URL) throws -> Int {
    let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
    return (attrs[.size] as? NSNumber)?.intValue ?? 0
  }

  private func ensureExportsDirectory() throws -> URL {
    let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let exportsDir = docsDir.appendingPathComponent("exports", isDirectory: true)
    try FileManager.default.createDirectory(
      at: exportsDir,
      withIntermediateDirectories: true
    )
    return exportsDir
  }

  private func prepareStagedAndFinalOutputUrls(
    outputFileName: String
  ) throws -> (staged: URL, final: URL) {
    let exportsDir = try ensureExportsDirectory()
    let sanitizedBase = Self.sanitizePdfFileName(outputFileName)
    let uniqueStamp = Int(Date().timeIntervalSince1970 * 1000)
    let stem = (sanitizedBase as NSString).deletingPathExtension
    let finalName = "\(stem)_\(uniqueStamp).pdf"

    let stagedUrl = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
      .appendingPathComponent("staged_\(UUID().uuidString).pdf")
    let finalUrl = exportsDir.appendingPathComponent(finalName)
    return (stagedUrl, finalUrl)
  }

  private func commitStagedFile(from stagedUrl: URL, to finalUrl: URL) throws {
    if FileManager.default.fileExists(atPath: finalUrl.path) {
      try FileManager.default.removeItem(at: finalUrl)
    }
    try FileManager.default.moveItem(at: stagedUrl, to: finalUrl)
  }

  private static func sanitizePdfFileName(_ raw: String) -> String {
    let baseName = (raw as NSString).lastPathComponent
    let invalidChars = CharacterSet(charactersIn: "/\\:*?\"<>|")
    let cleaned = baseName
      .components(separatedBy: invalidChars)
      .joined(separator: "_")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let nonEmpty = cleaned.isEmpty ? "document.pdf" : cleaned
    return nonEmpty.lowercased().hasSuffix(".pdf") ? nonEmpty : "\(nonEmpty).pdf"
  }

  private static func marginPoints(forPreset key: String) -> Double {
    switch key {
    case "none":
      return 0.0
    case "standard":
      return 36.0
    default:
      return 18.0
    }
  }

  private static func resolvePaperPageSize(
    paperSizeKey: String,
    imageWidthPx: CGFloat,
    imageHeightPx: CGFloat
  ) -> CGSize {
    switch paperSizeKey {
    case "usLetter":
      return CGSize(width: 612.0, height: 792.0)
    case "fitImage":
      let safeW = max(1.0, imageWidthPx)
      let safeH = max(1.0, imageHeightPx)
      let normalizedWidth: CGFloat = 595.28
      let normalizedHeight = max(72.0, normalizedWidth * (safeH / safeW))
      return CGSize(width: normalizedWidth, height: normalizedHeight)
    default:
      return CGSize(width: 595.28, height: 841.89)
    }
  }

  private static func aspectFitRect(imageSize: CGSize, inside box: CGRect) -> CGRect {
    guard imageSize.width > 0, imageSize.height > 0, box.width > 0, box.height > 0 else {
      return box
    }
    let scale = min(box.width / imageSize.width, box.height / imageSize.height)
    let fittedW = imageSize.width * scale
    let fittedH = imageSize.height * scale
    let originX = box.minX + (box.width - fittedW) / 2.0
    let originY = box.minY + (box.height - fittedH) / 2.0
    return CGRect(x: originX, y: originY, width: fittedW, height: fittedH)
  }

  private static func isNonDefaultCropQuad(_ quad: [[String: Any]]) -> Bool {
    let expected: [(Double, Double)] = [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]
    for (idx, exp) in expected.enumerated() {
      let px = (quad[idx]["x"] as? NSNumber)?.doubleValue ?? exp.0
      let py = (quad[idx]["y"] as? NSNumber)?.doubleValue ?? exp.1
      if abs(px - exp.0) > 0.001 || abs(py - exp.1) > 0.001 {
        return true
      }
    }
    return false
  }
}
