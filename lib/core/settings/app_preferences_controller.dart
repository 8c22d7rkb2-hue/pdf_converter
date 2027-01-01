import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user-selected [ThemeMode] across app restarts in `SharedPreferences`
/// (defaulting to [ThemeMode.system] so OS Dark Mode is respected out-of-the-box).
class PersistentThemeModeNotifier extends StateNotifier<ThemeMode> {
  PersistentThemeModeNotifier({
    ThemeMode initialMode = ThemeMode.system,
    bool autoHydrate = true,
  }) : super(initialMode) {
    if (autoHydrate) {
      unawaited(_hydrate());
    }
  }

  static const String prefsKey = 'pref_studio_theme_mode';

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(prefsKey);
      if (!mounted || saved == null || saved.isEmpty) return;
      state = switch (saved) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      // Headless widget tests without SharedPreferences retain initialMode.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      final wire = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await prefs.setString(prefsKey, wire);
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
  }
}

/// Persists user-selected in-app [Locale] across app restarts (`en`, `ja`, `de`, `ar`).
class PersistentLocaleNotifier extends StateNotifier<Locale?> {
  PersistentLocaleNotifier({
    Locale? initialLocale,
    bool autoHydrate = true,
  }) : super(initialLocale) {
    if (autoHydrate) {
      unawaited(_hydrate());
    }
  }

  static const String prefsKey = 'pref_studio_locale_code';
  static const Set<String> _validCodes = <String>{
    'en',
    'ja',
    'de',
    'ar',
    'es',
    'fr',
    'pt',
    'ko',
    'it',
    'zh',
    'tr',
    'nl',
    'id',
    'pl',
  };

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(prefsKey)?.trim().toLowerCase();
      if (!mounted || saved == null || !_validCodes.contains(saved)) return;
      state = Locale(saved);
    } catch (_) {
      // Headless widget tests retain initialLocale.
    }
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (locale == null) {
        await prefs.remove(prefsKey);
      } else {
        await prefs.setString(prefsKey, locale.languageCode.toLowerCase());
      }
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
  }
}

/// Initial onboarding completion flag injected at startup (`main.dart` hydrates
/// from `SharedPreferences`; defaults to `true` in standalone widget tests unless
/// explicitly overridden so existing workspace widget tests land directly on Home).
final initialOnboardingCompletedProvider = Provider<bool>((ref) => true);

/// Optional Phase 7 hook invoked when the user finishes Session-1 Onboarding.
final onOnboardingTransitionCompletedProvider =
    Provider<VoidCallback?>((ref) => null);

/// Persists first-launch Welcome Tour completion in `SharedPreferences`.
class PersistentOnboardingNotifier extends StateNotifier<bool> {
  PersistentOnboardingNotifier({required bool initialCompleted})
      : super(initialCompleted);

  static const String prefsKey = 'pref_studio_onboarding_v1_completed';

  Future<void> completeOnboarding() async {
    if (state) return;
    state = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKey, true);
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
  }

  Future<void> resetOnboarding() async {
    state = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKey, false);
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
  }
}

final onboardingCompletedProvider =
    StateNotifierProvider<PersistentOnboardingNotifier, bool>((ref) {
  final initialCompleted = ref.watch(initialOnboardingCompletedProvider);
  return PersistentOnboardingNotifier(initialCompleted: initialCompleted);
});
