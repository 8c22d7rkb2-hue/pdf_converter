import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../shared/pdf_picker/pdf_source_selector.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../application/pdf_to_images_controller.dart';
import '../services/zip_export_service.dart';

/// High-DPI (`150 / 300 DPI` JPG/PNG) PDF-to-Images + `.ZIP` & Photos Studio.
class PdfToImagesScreen extends ConsumerStatefulWidget {
  const PdfToImagesScreen({
    super.key,
    this.initialDocument,
  });

  final PdfDocumentRecord? initialDocument;

  @override
  ConsumerState<PdfToImagesScreen> createState() => _PdfToImagesScreenState();
}

class _PdfToImagesScreenState extends ConsumerState<PdfToImagesScreen> {
  final TextEditingController _rangeController = TextEditingController();
  PdfToImagesController? _controller;
  VoidCallback? _removeListener;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final ctrl = PdfToImagesController(
      nativePdf: ref.read(nativePdfPlatformProvider),
      zipExportService: ref.read(zipExportServiceProvider),
      quotaPolicyReader: () => ref.read(studioQuotaPolicyProvider),
      initialDocument: widget.initialDocument,
    );
    _controller = ctrl;
    _removeListener = ctrl.addListener((_) {
      if (mounted) setState(() {});
    }, fireImmediately: false);
  }

  @override
  void dispose() {
    _rangeController.dispose();
    _removeListener?.call();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final ctrl = _controller;
    if (ctrl == null) return const SizedBox.shrink();
    final state = ctrl.currentState;
    final doc = state.sourceDocument;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(l10n.pdfToImagesScreenTitle),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: <Widget>[
                  if (state.quotaBlock != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        localizedQuotaBlockMessage(l10n, state.quotaBlock!),
                        style:
                            textTheme.bodySmall?.copyWith(color: palette.crimson),
                      ),
                    ),

                  if (doc == null)
                    PdfSourceSelectorCard(
                      onDocumentSelected: ctrl.setSourceDocument,
                    )
                  else ...<Widget>[
                    // Source PDF Summary Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: palette.cardDecoration(radius: 18),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 62,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: palette.paperThumbShadow,
                            ),
                            child: PdfPageThumbnailTile(
                              filePath: doc.filePath,
                              fileSizeBytes: doc.fileSizeBytes,
                              widthPx: 180,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  doc.title,
                                  style: textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${FileFormatUtils.formatBytes(doc.fileSizeBytes)} • '
                                  '${l10n.pageCountLabel(doc.pageCount)}',
                                  style: (textTheme.bodySmall ??
                                          const TextStyle())
                                      .tabular,
                                ),
                              ],
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 118),
                            child: TextButton(
                              onPressed: () async {
                                final picked =
                                    await PdfSourceSelectorSheet.pickSingle(
                                  context: context,
                                  ref: ref,
                                );
                                if (picked != null) {
                                  ctrl.setSourceDocument(picked);
                                }
                              },
                              child: Text(
                                l10n.changePdfButton,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Format (JPG vs PNG) & Resolution (150 DPI vs 300 DPI) Card
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: palette.cardDecoration(radius: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              ChoiceChip(
                                key: const ValueKey<String>(
                                  'pdf_images_format_jpg',
                                ),
                                label: Text(l10n.formatJpgLabel),
                                selected: state.format == ExportImageFormat.jpg,
                                onSelected: (_) =>
                                    ctrl.setFormat(ExportImageFormat.jpg),
                              ),
                              ChoiceChip(
                                key: const ValueKey<String>(
                                  'pdf_images_format_png',
                                ),
                                label: Text(l10n.formatPngLabel),
                                selected: state.format == ExportImageFormat.png,
                                onSelected: (_) =>
                                    ctrl.setFormat(ExportImageFormat.png),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              ChoiceChip(
                                key: const ValueKey<String>(
                                  'pdf_images_dpi_150',
                                ),
                                label: Text(l10n.dpi150Label),
                                selected: state.dpi == ExportImageDpi.dpi150,
                                onSelected: (_) =>
                                    ctrl.setDpi(ExportImageDpi.dpi150),
                              ),
                              ChoiceChip(
                                key: const ValueKey<String>(
                                  'pdf_images_dpi_300',
                                ),
                                label: Text(l10n.dpi300Label),
                                selected: state.dpi == ExportImageDpi.dpi300,
                                onSelected: (_) =>
                                    ctrl.setDpi(ExportImageDpi.dpi300),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FilterChip(
                            key: const ValueKey<String>(
                              'pdf_images_all_pages_toggle',
                            ),
                            label: Text(l10n.exportAllPagesToggle),
                            selected: state.exportAllPages,
                            onSelected: ctrl.setExportAllPages,
                          ),
                          if (!state.exportAllPages && doc.pageCount > 0) ...<Widget>[
                            const SizedBox(height: 12),
                            TextField(
                              key: const ValueKey<String>(
                                'pdf_images_range_input',
                              ),
                              controller: _rangeController,
                              onSubmitted: ctrl.applyPageRange,
                              decoration: InputDecoration(
                                hintText: l10n.rangeInputHint,
                                errorText: state.rangeErrorCode != null
                                    ? l10n.rangeErrorInvalid
                                    : null,
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: ActionChip(
                                key: const ValueKey<String>(
                                  'pdf_images_apply_range_chip',
                                ),
                                label: Text(l10n.rangeSelectAction),
                                onPressed: () =>
                                    ctrl.applyPageRange(_rangeController.text),
                              ),
                            ),
                            if (doc.pageCount <= 24) ...<Widget>[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: <Widget>[
                                  for (var p = 0; p < doc.pageCount; p++)
                                    FilterChip(
                                      key: ValueKey<String>(
                                        'pdf_images_page_chip_$p',
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      label: Text(
                                        '${p + 1}',
                                        style: (textTheme.labelSmall ??
                                                const TextStyle())
                                            .tabular,
                                      ),
                                      selected:
                                          state.selectedPageIndices.contains(p),
                                      onSelected: (_) => ctrl.togglePageIndex(p),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),

                    // Post-Conversion Preview & Dual Export Bar (Photos + .ZIP + Share)
                    if (state.hasExportedImages) ...<Widget>[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: palette.success.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${l10n.exportedImagesSummaryPill(state.exportedImagePaths.length, state.dpi.dpiValue, state.format.wireKey.toUpperCase())} • '
                              '${FileFormatUtils.formatBytes(state.totalExportedBytes)}',
                              style:
                                  (textTheme.titleSmall ?? const TextStyle())
                                      .tabular,
                            ),
                            if (state.savedGalleryCount != null) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                l10n.savedToPhotosSuccess(
                                  state.savedGalleryCount!,
                                ),
                                key: const ValueKey<String>(
                                  'pdf_images_saved_photos_banner',
                                ),
                                style: textTheme.labelMedium?.copyWith(
                                  color: palette.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 76,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: state.exportedImagePaths.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, idx) {
                                  final imgPath =
                                      state.exportedImagePaths[idx];
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 58,
                                      color: palette.subtleSurface,
                                      child: Image.file(
                                        File(imgPath),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.image_outlined,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                FilledButton.icon(
                                  key: const ValueKey<String>(
                                    'pdf_images_save_photos_button',
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: palette.ctaPrimary,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: ctrl.saveExportedToGallery,
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 17,
                                  ),
                                  label: Text(l10n.saveToPhotosCta),
                                ),
                                OutlinedButton.icon(
                                  key: const ValueKey<String>(
                                    'pdf_images_export_zip_button',
                                  ),
                                  onPressed: () async {
                                    final zipPath =
                                        await ctrl.buildZipArchive();
                                    if (zipPath == null) return;
                                    final share =
                                        ref.read(externalFileShareProvider);
                                    await share(
                                      <String>[zipPath],
                                      subject: '${doc.title}.zip',
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.folder_zip_outlined,
                                    size: 17,
                                  ),
                                  label: Text(l10n.exportZipCta),
                                ),
                                OutlinedButton.icon(
                                  key: const ValueKey<String>(
                                    'pdf_images_share_button',
                                  ),
                                  onPressed: () async {
                                    final share =
                                        ref.read(externalFileShareProvider);
                                    await share(
                                      state.exportedImagePaths,
                                      subject: doc.title,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.ios_share_outlined,
                                    size: 17,
                                  ),
                                  label: Text(l10n.shareImagesCta),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (doc != null)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border(top: BorderSide(color: palette.border)),
                  boxShadow: palette.stickyDockShadow,
                ),
                child: FilledButton.icon(
                  key: const ValueKey<String>('pdf_images_convert_cta_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.ctaPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed:
                      state.isConverting ? null : () => ctrl.convertToImages(),
                  icon: const Icon(Icons.collections_outlined, size: 19),
                  label: Text(l10n.convertToImagesCta),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
