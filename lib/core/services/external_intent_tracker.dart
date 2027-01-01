import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Categorizes OS external intents/sheets that temporarily background the app.
enum ExternalIntentSource {
  filePicker,
  imagePicker,
  cameraScanner,
  shareSheet,
  iapSheet,
  systemPermission,
}

/// Tracks active and recently completed external system flows so Phase 7's
/// `ExternalIntentAdSuppression` never shows an `AppOpen` resume ad when the
/// user returns from a file picker, camera scanner, share sheet, or IAP prompt.
class ExternalIntentTracker {
  ExternalIntentTracker({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  int _activeFlowDepth = 0;
  ExternalIntentSource? _lastSource;
  DateTime? _lastCompletedAt;

  bool get isExternalFlowActive => _activeFlowDepth > 0;
  ExternalIntentSource? get lastSource => _lastSource;
  DateTime? get lastCompletedAt => _lastCompletedAt;

  /// Wraps an external OS intent/sheet [action], guaranteeing completion
  /// timestamp recording even when the user cancels or an exception is thrown.
  Future<T> runExternalFlow<T>(
    ExternalIntentSource source,
    Future<T> Function() action,
  ) async {
    _activeFlowDepth += 1;
    _lastSource = source;
    try {
      return await action();
    } finally {
      _activeFlowDepth = _activeFlowDepth > 0 ? _activeFlowDepth - 1 : 0;
      _lastCompletedAt = _clock();
    }
  }

  /// Returns `true` while an external flow is active or within [graceWindow]
  /// (default 3 seconds) after returning to the app.
  bool shouldSuppressResumeAd({
    Duration graceWindow = const Duration(seconds: 3),
    DateTime? now,
  }) {
    if (isExternalFlowActive) {
      return true;
    }
    final completedAt = _lastCompletedAt;
    if (completedAt == null) {
      return false;
    }
    final referenceNow = now ?? _clock();
    final elapsed = referenceNow.difference(completedAt);
    return elapsed < graceWindow;
  }
}

/// Global Riverpod provider for [ExternalIntentTracker].
final externalIntentTrackerProvider = Provider<ExternalIntentTracker>((ref) {
  return ExternalIntentTracker();
});

/// Picked external file metadata returned by [ExternalPdfPickerDelegate].
class PickedPdfFile {
  const PickedPdfFile({
    required this.path,
    this.displayName,
  });

  final String path;
  final String? displayName;
}

typedef ExternalPdfPickerDelegate = Future<PickedPdfFile?> Function();
typedef ExternalFileShareDelegate = Future<void> Function(
  List<String> filePaths, {
  String? subject,
});
typedef ExternalPdfSaveToDeviceDelegate = Future<String?> Function({
  required String sourcePath,
  required String suggestedFileName,
  String? dialogTitle,
});

/// Injectable PDF file picker wrapped automatically in [ExternalIntentTracker].
final externalPdfPickerProvider = Provider<ExternalPdfPickerDelegate>((ref) {
  final tracker = ref.watch(externalIntentTrackerProvider);
  return () => tracker.runExternalFlow<PickedPdfFile?>(
        ExternalIntentSource.filePicker,
        () async {
          final result = await FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: const <String>['pdf'],
          );
          if (result == null || result.files.isEmpty) {
            return null;
          }
          final picked = result.files.first;
          final path = picked.path;
          if (path == null || path.trim().isEmpty) {
            return null;
          }
          return PickedPdfFile(path: path, displayName: picked.name);
        },
      );
});

/// Injectable OS share sheet launcher wrapped automatically in [ExternalIntentTracker].
final externalFileShareProvider = Provider<ExternalFileShareDelegate>((ref) {
  final tracker = ref.watch(externalIntentTrackerProvider);
  return (List<String> filePaths, {String? subject}) {
    return tracker.runExternalFlow<void>(
      ExternalIntentSource.shareSheet,
      () async {
        if (filePaths.isEmpty) return;
        final xFiles = filePaths.map(XFile.new).toList(growable: false);
        await Share.shareXFiles(
          xFiles,
          subject: subject,
          sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100),
        );
      },
    );
  };
});

typedef ExternalUrlLauncherDelegate = Future<bool> Function(String url);

/// Injectable external browser URL launcher wrapped in [ExternalIntentTracker]
/// so returning from Safari / Custom Tabs never triggers an `AppOpen` resume ad.
final externalUrlLauncherProvider = Provider<ExternalUrlLauncherDelegate>((ref) {
  final tracker = ref.watch(externalIntentTrackerProvider);
  return (String url) {
    return tracker.runExternalFlow<bool>(
      ExternalIntentSource.systemPermission,
      () async {
        final uri = Uri.tryParse(url.trim());
        if (uri == null) return false;
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      },
    );
  };
});

/// Injectable native OS "Save Copy to Device" (`SAF` on Android / `Files` on iOS)
/// launcher wrapped automatically in [ExternalIntentTracker].
final externalPdfSaveToDeviceProvider =
    Provider<ExternalPdfSaveToDeviceDelegate>((ref) {
  final tracker = ref.watch(externalIntentTrackerProvider);
  return ({
    required String sourcePath,
    required String suggestedFileName,
    String? dialogTitle,
  }) {
    return tracker.runExternalFlow<String?>(
      ExternalIntentSource.filePicker,
      () async {
        final file = File(sourcePath);
        if (!await file.exists()) return null;
        final bytes = await file.readAsBytes();
        var cleanName = suggestedFileName
            .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
            .trim();
        if (cleanName.isEmpty) {
          cleanName = 'Document.pdf';
        }
        if (!cleanName.toLowerCase().endsWith('.pdf')) {
          cleanName = '$cleanName.pdf';
        }
        return FilePicker.platform.saveFile(
          dialogTitle: dialogTitle,
          fileName: cleanName,
          type: FileType.custom,
          allowedExtensions: const <String>['pdf'],
          bytes: bytes,
        );
      },
    );
  };
});
