import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/library/data/document_library_repository.dart';
import '../native/native_pdf_platform.dart';

/// Canonical action strings emitted by Android `2x2` & `4x2` Home Screen Widgets.
abstract final class HomeWidgetActions {
  static const String scan = 'scan';
  static const String photoToPdf = 'photo_to_pdf';
  static const String compress = 'compress';
  static const String lastPdf = 'last_pdf';
}

/// Bridges SQLite public library changes and incoming Android `AppWidgetProvider`
/// shortcut taps over `'com.scanbinder.pdfconverter/home_widget'`.
///
/// Safely no-ops on iOS (`defaultTargetPlatform != TargetPlatform.android`)
/// unless explicitly enabled for cross-platform channel unit tests.
class HomeWidgetSyncService {
  HomeWidgetSyncService({
    required this.repository,
    MethodChannel? channel,
    TargetPlatform Function()? platformResolver,
    this.forceEnableChannel = false,
  })  : _channel =
            channel ?? const MethodChannel(NativePdfChannels.homeWidget),
        _platformResolver = platformResolver ?? (() => defaultTargetPlatform) {
    _channel.setMethodCallHandler(_handleNativeMethodCall);
    _repoChangesSub = repository.changes.listen((_) {
      unawaited(syncLastPublicPdf());
    });
  }

  final DocumentLibraryRepository repository;
  final MethodChannel _channel;
  final TargetPlatform Function() _platformResolver;
  final bool forceEnableChannel;

  StreamSubscription<int>? _repoChangesSub;
  bool _consumedInitialAction = false;

  /// Invoked when the user taps `Scan`, `Photo to PDF`, `Compress`, or `Last PDF`
  /// on an Android Home Screen Widget (`2x2` or `4x2`).
  void Function(String action)? onWidgetAction;

  bool get _isChannelActive =>
      forceEnableChannel || _platformResolver() == TargetPlatform.android;

  /// Pushes the latest non-vaulted (`is_vaulted = 0`) PDF metadata to Android
  /// `SharedPreferences` (`scanbinder_widget_prefs`) and refreshes all active
  /// home screen widgets so vaulted or deleted titles never persist.
  Future<void> syncLastPublicPdf() async {
    if (!_isChannelActive) return;
    try {
      final latestPublic = await repository.getLastOpenedPublicDocument();
      await _channel.invokeMethod<void>(
        'updateLastPublicPdf',
        <String, Object?>{
          'id': latestPublic?.id,
          'title': latestPublic?.title,
        },
      );
    } on MissingPluginException {
      // Headless widget tests without a registered mock channel handler safely ignore.
    } on PlatformException {
      // Best-effort widget refresh.
    }
  }

  /// Checks once on cold start whether Android launched `MainActivity` from an
  /// `AppWidgetProvider` `PendingIntent`.
  Future<void> consumeInitialActionIfNeeded() async {
    if (_consumedInitialAction || !_isChannelActive) return;
    _consumedInitialAction = true;

    try {
      final action = await _channel.invokeMethod<String>(
        'consumeInitialWidgetAction',
      );
      if (action != null && action.trim().isNotEmpty) {
        onWidgetAction?.call(action.trim());
      }
    } on MissingPluginException {
      // Safe no-op when native bridge is absent in desktop widget tests.
    } on PlatformException {
      // Safe no-op.
    }
  }

  Future<Object?> _handleNativeMethodCall(MethodCall call) async {
    if (call.method == 'onWidgetAction') {
      final args = call.arguments;
      String? action;
      if (args is String) {
        action = args;
      } else if (args is Map<Object?, Object?>) {
        action = args['action'] as String?;
      }
      if (action != null && action.trim().isNotEmpty) {
        onWidgetAction?.call(action.trim());
      }
    }
    return null;
  }

  Future<void> dispose() async {
    await _repoChangesSub?.cancel();
    _repoChangesSub = null;
  }
}

/// Optional override allowing channel tests on Windows/macOS to exercise the
/// home-widget MethodChannel without mutating `debugDefaultTargetPlatformOverride`.
final homeWidgetForceChannelProvider = Provider<bool>((ref) => false);

final homeWidgetSyncServiceProvider = Provider<HomeWidgetSyncService>((ref) {
  final repo = ref.watch(documentLibraryRepositoryProvider);
  final forceChannel = ref.watch(homeWidgetForceChannelProvider);
  final service = HomeWidgetSyncService(
    repository: repo,
    forceEnableChannel: forceChannel,
  );
  ref.onDispose(service.dispose);
  return service;
});
