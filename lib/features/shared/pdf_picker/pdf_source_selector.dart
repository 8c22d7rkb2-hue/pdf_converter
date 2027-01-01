import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../widgets/pdf_page_thumbnail_tile.dart';

/// Reusable PDF intake card + modal library/device selector sheet shared across
/// Compressor, Merger/Splitter, and PDF-to-Images studios.
class PdfSourceSelectorCard extends ConsumerWidget {
  const PdfSourceSelectorCard({
    super.key,
    required this.onDocumentSelected,
    this.requireUnlocked = true,
  });

  final ValueChanged<PdfDocumentRecord> onDocumentSelected;
  final bool requireUnlocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: const ValueKey<String>('pdf_source_selector_card'),
      padding: const EdgeInsets.all(22),
      decoration: palette.cardDecoration(
        radius: 20,
        isHero: true,
        heroAccent: palette.crimson,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.crimsonSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: palette.crimson.withValues(alpha: 0.26),
              ),
            ),
            child: Icon(
              Icons.picture_as_pdf_outlined,
              size: 30,
              color: palette.crimson,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.pickerSelectPdfTitle,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.pickerSelectPdfSubtitle,
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey<String>('picker_open_library_button'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaPrimary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final chosen = await PdfSourceSelectorSheet.pickSingle(
                context: context,
                ref: ref,
                requireUnlocked: requireUnlocked,
              );
              if (chosen != null) {
                onDocumentSelected(chosen);
              }
            },
            icon: const Icon(Icons.folder_copy_outlined, size: 18),
            label: Text(l10n.pickerChooseFromLibrary),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey<String>('picker_browse_device_button'),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.textPrimary,
              side: BorderSide(color: palette.border),
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final imported = await PdfSourceSelectorSheet.browseAndImportPdfs(
                context: context,
                ref: ref,
                allowMultiple: false,
                requireUnlocked: requireUnlocked,
              );
              if (imported.isNotEmpty) {
                onDocumentSelected(imported.first);
              }
            },
            icon: const Icon(Icons.file_open_outlined, size: 18),
            label: Text(l10n.pickerBrowseDeviceFiles),
          ),
        ],
      ),
    );
  }
}

/// Modal bottom sheet for selecting single or multiple PDFs from SQLite Library
/// or OS Files, with inline encrypted-PDF password unlock guard.
class PdfSourceSelectorSheet extends ConsumerStatefulWidget {
  const PdfSourceSelectorSheet({
    super.key,
    this.allowMultiple = false,
  });

  final bool allowMultiple;

  static Future<PdfDocumentRecord?> pickSingle({
    required BuildContext context,
    required WidgetRef ref,
    bool requireUnlocked = true,
  }) async {
    final list = await showModalBottomSheet<List<PdfDocumentRecord>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const PdfSourceSelectorSheet(allowMultiple: false),
    );
    if (list == null || list.isEmpty || !context.mounted) return null;
    if (!requireUnlocked) return list.first;
    return ensureDocumentUnlockedForTool(
      context: context,
      ref: ref,
      document: list.first,
    );
  }

  static Future<List<PdfDocumentRecord>> pickMultiple({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    final list = await showModalBottomSheet<List<PdfDocumentRecord>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const PdfSourceSelectorSheet(allowMultiple: true),
    );
    if (list == null || list.isEmpty || !context.mounted) {
      return const <PdfDocumentRecord>[];
    }
    final unlockedResults = <PdfDocumentRecord>[];
    for (final doc in list) {
      if (!context.mounted) break;
      final unlocked = await ensureDocumentUnlockedForTool(
        context: context,
        ref: ref,
        document: doc,
      );
      if (unlocked != null) {
        unlockedResults.add(unlocked);
      }
    }
    return unlockedResults;
  }

  static Future<List<PdfDocumentRecord>> browseAndImportPdfs({
    required BuildContext context,
    required WidgetRef ref,
    required bool allowMultiple,
    bool requireUnlocked = true,
  }) async {
    final tracker = ref.read(externalIntentTrackerProvider);
    final repo = ref.read(documentLibraryRepositoryProvider);

    final pickedFiles = await tracker.runExternalFlow<List<PlatformFile>>(
      ExternalIntentSource.filePicker,
      () async {
        final result = await FilePicker.platform.pickFiles(
          allowMultiple: allowMultiple,
          type: FileType.custom,
          allowedExtensions: const <String>['pdf'],
        );
        return result?.files ?? const <PlatformFile>[];
      },
    );

    if (pickedFiles.isEmpty) return const <PdfDocumentRecord>[];

    final imported = <PdfDocumentRecord>[];
    for (final file in pickedFiles) {
      final path = file.path;
      if (path == null || path.trim().isEmpty) continue;
      final record = await repo.importExternalPdfFile(
        sourcePath: path,
        preferredTitle: file.name,
      );
      if (!context.mounted) break;
      if (!requireUnlocked) {
        imported.add(record);
        continue;
      }
      final ready = await ensureDocumentUnlockedForTool(
        context: context,
        ref: ref,
        document: record,
      );
      if (ready != null) {
        imported.add(ready);
      }
    }
    return imported;
  }

  /// Inline encrypted PDF guard: prompts for password and decrypts a working
  /// unlocked copy via [NativePdfPlatform.unlockPdfWithPassword] so tools never
  /// fail mid-operation on encrypted files.
  static Future<PdfDocumentRecord?> ensureDocumentUnlockedForTool({
    required BuildContext context,
    required WidgetRef ref,
    required PdfDocumentRecord document,
  }) {
    final container = ProviderScope.containerOf(context, listen: false);
    return ensureDocumentUnlockedForToolWithContainer(
      context: context,
      container: container,
      document: document,
    );
  }

  /// Container-aware variant of [ensureDocumentUnlockedForTool] usable from
  /// non-WidgetRef route dispatchers (`ToolRouteDispatcher.openTool`).
  static Future<PdfDocumentRecord?> ensureDocumentUnlockedForToolWithContainer({
    required BuildContext context,
    required ProviderContainer container,
    required PdfDocumentRecord document,
  }) async {
    if (!document.isEncrypted) {
      return document;
    }

    final l10n = AppLocalizations.of(context);
    final nativePdf = container.read(nativePdfPlatformProvider);
    final repo = container.read(documentLibraryRepositoryProvider);
    final passwordCtrl = TextEditingController();
    String? inlineError;

    return showDialog<PdfDocumentRecord>(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (dlgCtx, setModalState) {
          return AlertDialog(
            title: Text(l10n.viewerEncryptedTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(l10n.viewerEncryptedSubtitle),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey<String>('picker_unlock_password_input'),
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: l10n.viewerPasswordHint,
                    errorText: inlineError,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dlgCtx).pop(),
                child: Text(l10n.actionCancel),
              ),
              FilledButton(
                key: const ValueKey<String>('picker_unlock_confirm_button'),
                onPressed: () async {
                  final pwd = passwordCtrl.text;
                  if (pwd.isEmpty) {
                    setModalState(
                      () => inlineError = l10n.viewerInvalidPasswordError,
                    );
                    return;
                  }
                  try {
                    final unlockedInfo =
                        await nativePdf.unlockPdfWithPassword(
                      UnlockPdfRequest(
                        inputPath: document.filePath,
                        password: pwd,
                        outputFileName: '${document.title}_unlocked.pdf',
                      ),
                    );
                    final unlockedDoc = await repo.registerGeneratedPdf(
                      filePath: unlockedInfo.path,
                      title: l10n.unlockedCopyTitle(document.title),
                      sourceTool: DocumentSourceTool.passwordUnlocked,
                      pageCount: unlockedInfo.pageCount,
                      fileSizeBytes: unlockedInfo.fileSizeBytes,
                      isEncrypted: false,
                    );
                    if (dlgCtx.mounted) {
                      Navigator.of(dlgCtx).pop(unlockedDoc);
                    }
                  } on NativePdfException {
                    setModalState(
                      () => inlineError = l10n.viewerInvalidPasswordError,
                    );
                  }
                },
                child: Text(l10n.viewerUnlockButton),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  ConsumerState<PdfSourceSelectorSheet> createState() =>
      _PdfSourceSelectorSheetState();
}

class _PdfSourceSelectorSheetState
    extends ConsumerState<PdfSourceSelectorSheet> {
  final Set<String> _selectedIds = <String>{};
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final repo = ref.watch(documentLibraryRepositoryProvider);

    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.80,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    l10n.pickerChooseFromLibrary,
                    style: textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () async {
                      final imported =
                          await PdfSourceSelectorSheet.browseAndImportPdfs(
                        context: context,
                        ref: ref,
                        allowMultiple: widget.allowMultiple,
                      );
                      if (imported.isNotEmpty && context.mounted) {
                        Navigator.of(context).pop(imported);
                      }
                    },
                    icon: const Icon(Icons.file_open_outlined, size: 17),
                    label: Text(l10n.pickerBrowseDeviceFiles),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: l10n.librarySearchHint,
                  prefixIcon: const Icon(Icons.search, size: 19),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: FutureBuilder<List<PdfDocumentRecord>>(
                  future: repo.listLibraryDocuments(searchQuery: _searchQuery),
                  builder: (context, snapshot) {
                    final docs = snapshot.data ?? const <PdfDocumentRecord>[];
                    if (docs.isEmpty) {
                      return Center(
                        child: Text(
                          l10n.emptyLibraryFilteredTitle,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.textMuted,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final checked = _selectedIds.contains(doc.id);
                        return InkWell(
                          key: ValueKey<String>('picker_doc_item_${doc.id}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (!widget.allowMultiple) {
                              Navigator.of(context)
                                  .pop(<PdfDocumentRecord>[doc]);
                            } else {
                              setState(() {
                                if (checked) {
                                  _selectedIds.remove(doc.id);
                                } else {
                                  _selectedIds.add(doc.id);
                                }
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: checked
                                  ? palette.crimsonSoft
                                  : palette.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: checked
                                    ? palette.crimson
                                    : palette.border,
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                SizedBox(
                                  width: 40,
                                  height: 52,
                                  child: PdfPageThumbnailTile(
                                    filePath: doc.filePath,
                                    fileSizeBytes: doc.fileSizeBytes,
                                    isEncrypted: doc.isEncrypted,
                                    widthPx: 140,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        doc.title,
                                        style: textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${FileFormatUtils.formatBytes(doc.fileSizeBytes)} • '
                                        '${doc.isEncrypted && doc.pageCount == 0 ? l10n.encryptedBadgeLabel : l10n.pageCountLabel(doc.pageCount)}',
                                        style: (textTheme.bodySmall ??
                                                const TextStyle())
                                            .tabular,
                                      ),
                                    ],
                                  ),
                                ),
                                if (widget.allowMultiple)
                                  Checkbox(
                                    value: checked,
                                    onChanged: (_) {
                                      setState(() {
                                        if (checked) {
                                          _selectedIds.remove(doc.id);
                                        } else {
                                          _selectedIds.add(doc.id);
                                        }
                                      });
                                    },
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              if (widget.allowMultiple) ...<Widget>[
                const SizedBox(height: 10),
                FilledButton(
                  key: const ValueKey<String>('picker_confirm_multiple_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.ctaPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 46),
                  ),
                  onPressed: _selectedIds.isEmpty
                      ? null
                      : () async {
                          final all = await repo.listLibraryDocuments();
                          final picked = all
                              .where((d) => _selectedIds.contains(d.id))
                              .toList(growable: false);
                          if (context.mounted) {
                            Navigator.of(context).pop(picked);
                          }
                        },
                  child: Text(
                    '${l10n.cropApplyButton} (${_selectedIds.length})',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
