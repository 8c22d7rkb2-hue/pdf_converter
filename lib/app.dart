import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/ad_coordinator.dart';
import 'core/settings/app_preferences_controller.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/smart_splash_gate.dart';
import 'core/widgets_bridge/home_widget_sync_service.dart';
import 'features/compressor/presentation/pdf_compressor_screen.dart';
import 'features/home/presentation/bento_home_hub_screen.dart';
import 'features/library/data/document_library_repository.dart';
import 'features/library/presentation/document_library_screen.dart';
import 'features/monetization/application/pro_entitlement_controller.dart';
import 'features/onboarding/presentation/studio_onboarding_screen.dart';
import 'features/scan_to_pdf/application/scan_to_pdf_controller.dart';
import 'features/scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/vault/presentation/vault_shell_screen.dart';
import 'features/viewer/presentation/pdf_viewer_screen.dart';
import 'features/viewer/services/incoming_pdf_coordinator.dart';
import 'l10n/app_localizations.dart';

/// Active user-selected locale override (`null` uses resolved device locale),
/// persisted across restarts in `SharedPreferences`.
final appLocaleProvider =
    StateNotifierProvider<PersistentLocaleNotifier, Locale?>(
  (ref) => PersistentLocaleNotifier(),
);

/// Active studio theme mode (`system`, `light`, or `dark`), persisted across restarts.
final appThemeModeProvider =
    StateNotifierProvider<PersistentThemeModeNotifier, ThemeMode>(
  (ref) => PersistentThemeModeNotifier(),
);

/// Active bottom navigation tab index (`0`: Studio, `1`: Library, `2`: Vault, `3`: Settings).
final workspaceTabIndexProvider = StateProvider<int>((ref) => 0);

/// Root Riverpod application widget for `com.scanbinder.pdfconverter`.
class PdfConverterApp extends ConsumerStatefulWidget {
  const PdfConverterApp({
    super.key,
    this.localeOverride,
  });

  /// Optional explicit locale for deterministic widget testing.
  final Locale? localeOverride;

  static const List<Locale> coreLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('de'),
    Locale('ar'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
    Locale('ko'),
    Locale('it'),
    Locale('zh'),
    Locale('tr'),
    Locale('nl'),
    Locale('id'),
    Locale('pl'),
  ];

  static Locale resolveSupportedLocale(Locale? candidate) {
    if (candidate != null) {
      final code = candidate.languageCode.toLowerCase();
      for (final supported in AppLocalizations.supportedLocales) {
        if (supported.languageCode.toLowerCase() == code) {
          return supported;
        }
      }
    }
    return const Locale('en');
  }

  @override
  ConsumerState<PdfConverterApp> createState() => _PdfConverterAppState();
}

class _PdfConverterAppState extends ConsumerState<PdfConverterApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _hasValidViewMetrics = false;

  static bool _checkAnyViewHasNonZeroMetrics() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return false;
    for (final view in views) {
      final size = view.physicalSize;
      final dpr = view.devicePixelRatio;
      if (dpr.isFinite &&
          dpr > 0 &&
          size.width.isFinite &&
          size.height.isFinite &&
          size.width > 0 &&
          size.height > 0) {
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hasValidViewMetrics = _checkAnyViewHasNonZeroMetrics();

    final coordinator = ref.read(incomingPdfCoordinatorProvider);
    coordinator.onIncomingPdfImported = _openImportedPdfInViewer;

    final widgetSync = ref.read(homeWidgetSyncServiceProvider);
    widgetSync.onWidgetAction = _handleHomeWidgetAction;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Hydrate Pro IAP entitlement; start non-blocking AdMob warm-up on frame 1
        // strictly for returning users (Session 1 waits until Onboarding Step 1 engagement).
        ref.read(proEntitlementControllerProvider);
        if (ref.read(onboardingCompletedProvider)) {
          unawaited(
            ref.read(adCoordinatorProvider).startReturningColdStartWarmUp(),
          );
        }
        unawaited(hydrateUserPaperSizeOverrideIfUnset(ref));
        coordinator.consumeInitialIfNeeded();
        unawaited(widgetSync.consumeInitialActionIfNeeded());
        unawaited(widgetSync.syncLastPublicPdf());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!_hasValidViewMetrics && _checkAnyViewHasNonZeroMetrics() && mounted) {
      setState(() {
        _hasValidViewMetrics = true;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(adCoordinatorProvider).onLifecycleStateChanged(state);
  }

  void _openImportedPdfInViewer(PdfDocumentRecord record) {
    if (!ref.read(onboardingCompletedProvider)) {
      unawaited(
        ref.read(onboardingCompletedProvider.notifier).completeOnboarding(),
      );
    }
    final nav = _navigatorKey.currentState;
    if (nav == null) return;
    nav.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerScreen(
          documentId: record.id,
          initialDocument: record,
          openedFromExternalIntent: true,
        ),
      ),
    );
  }

  Future<void> _handleHomeWidgetAction(String action) async {
    if (!ref.read(onboardingCompletedProvider)) {
      await ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
    }
    final nav = _navigatorKey.currentState;
    if (nav == null || !mounted) return;

    switch (action) {
      case HomeWidgetActions.scan:
        unawaited(
          nav.push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const ScanToPdfStudioScreen(
                initialMode: ScanLaunchMode.cameraScan,
                autoTriggerScannerOnOpen: false,
              ),
            ),
          ),
        );
      case HomeWidgetActions.photoToPdf:
        unawaited(
          nav.push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const ScanToPdfStudioScreen(
                initialMode: ScanLaunchMode.photoGallery,
                autoTriggerScannerOnOpen: false,
              ),
            ),
          ),
        );
      case HomeWidgetActions.compress:
        unawaited(
          nav.push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const PdfCompressorScreen(),
            ),
          ),
        );
      case HomeWidgetActions.lastPdf:
        final repo = ref.read(documentLibraryRepositoryProvider);
        final latest = await repo.getLastOpenedPublicDocument();
        if (!mounted) return;
        if (latest != null) {
          unawaited(
            nav.push<void>(
              MaterialPageRoute<void>(
                builder: (_) => PdfViewerScreen(
                  documentId: latest.id,
                  initialDocument: latest,
                ),
              ),
            ),
          );
        } else {
          ref.read(workspaceTabIndexProvider.notifier).state = 1;
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep coordinator and Android home-widget sync service alive across app lifetime.
    final coordinator = ref.watch(incomingPdfCoordinatorProvider);
    coordinator.onIncomingPdfImported = _openImportedPdfInViewer;

    final widgetSync = ref.watch(homeWidgetSyncServiceProvider);
    widgetSync.onWidgetAction = _handleHomeWidgetAction;

    final selectedLocale = ref.watch(appLocaleProvider);
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final effectiveLocale = PdfConverterApp.resolveSupportedLocale(
      widget.localeOverride ?? selectedLocale ?? deviceLocale,
    );
    final themeMode = ref.watch(appThemeModeProvider);
    final onboardingDone = ref.watch(onboardingCompletedProvider);

    if (!_hasValidViewMetrics) {
      if (_checkAnyViewHasNonZeroMetrics()) {
        _hasValidViewMetrics = true;
      } else {
        return const ColoredBox(color: AppColors.lightCanvas);
      }
    }

    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      locale: effectiveLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
      theme: AppTheme.light(effectiveLocale),
      darkTheme: AppTheme.dark(effectiveLocale),
      themeMode: themeMode,
      home: SmartSplashGate(
        child: onboardingDone
            ? const FoundationStudioPreviewScreen()
            : const StudioOnboardingScreen(),
      ),
    );
  }
}

/// Host shell screen widget (retaining `FoundationStudioPreviewScreen` class
/// symbol for seamless backward compatibility with Phase 1 localization tests)
/// rendering the production 4-Tab Workspace Shell.
class FoundationStudioPreviewScreen extends ConsumerWidget {
  const FoundationStudioPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const WorkspaceShellScreen();
  }
}

/// Production 4-Tab Workspace Shell (`Studio`, `Library`, `Vault`, `Settings`).
class WorkspaceShellScreen extends ConsumerWidget {
  const WorkspaceShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final selectedTab = ref.watch(workspaceTabIndexProvider);

    final Widget activeBody = switch (selectedTab) {
      1 => const DocumentLibraryScreen(),
      2 => const VaultShellScreen(),
      3 => const SettingsScreen(),
      _ => BentoHomeHubScreen(
          onNavigateToLibraryTab: () {
            ref.read(workspaceTabIndexProvider.notifier).state = 1;
          },
        ),
    };

    final rawScale = MediaQuery.textScalerOf(context).scale(1.0);
    final navScale = rawScale.clamp(1.0, 1.22);
    final adaptiveNavHeight = math.max(68.0, 52.0 + navScale * 15.0);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(child: activeBody),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(top: BorderSide(color: palette.border)),
          boxShadow: palette.stickyDockShadow,
        ),
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.22,
          child: NavigationBar(
            key: const ValueKey<String>('workspace_navigation_bar'),
            height: adaptiveNavHeight,
            selectedIndex: selectedTab,
            onDestinationSelected: (index) {
              final previousIndex = ref.read(workspaceTabIndexProvider);
              ref.read(workspaceTabIndexProvider.notifier).state = index;
              // Count natural content tab transitions (0: Studio, 1: Library, 2: Vault),
              // keeping entering Settings (3) 100% frictionless & ad-free.
              if (index != previousIndex && index != 3) {
                unawaited(
                  ref
                      .read(adCoordinatorProvider)
                      .recordNaturalTransitionAndMaybeShowInterstitial(),
                );
              }
            },
            destinations: <NavigationDestination>[
              NavigationDestination(
                key: const ValueKey<String>('nav_tab_studio'),
                icon: const Icon(Icons.grid_view_outlined),
                selectedIcon: const Icon(Icons.grid_view_rounded),
                label: l10n.navStudio,
              ),
              NavigationDestination(
                key: const ValueKey<String>('nav_tab_library'),
                icon: const Icon(Icons.folder_copy_outlined),
                selectedIcon: const Icon(Icons.folder_copy),
                label: l10n.navLibrary,
              ),
              NavigationDestination(
                key: const ValueKey<String>('nav_tab_vault'),
                icon: const Icon(Icons.shield_outlined),
                selectedIcon: const Icon(Icons.shield),
                label: l10n.navVault,
              ),
              NavigationDestination(
                key: const ValueKey<String>('nav_tab_settings'),
                icon: const Icon(Icons.tune_outlined),
                selectedIcon: const Icon(Icons.tune),
                label: l10n.navSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
