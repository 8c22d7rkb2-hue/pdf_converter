import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/native/native_pdf_models.dart';
import 'core/settings/app_preferences_controller.dart';
import 'features/scan_to_pdf/application/scan_to_pdf_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var onboardingCompleted = false;
  PdfPaperSize? savedPaperOverride;
  try {
    final prefs = await SharedPreferences.getInstance();
    onboardingCompleted =
        prefs.getBool(PersistentOnboardingNotifier.prefsKey) ?? false;
    savedPaperOverride = parsePaperSizeOverrideFromPrefs(prefs);
  } catch (_) {
    onboardingCompleted = false;
  }

  runApp(
    ProviderScope(
      overrides: <Override>[
        initialOnboardingCompletedProvider
            .overrideWithValue(onboardingCompleted),
        if (savedPaperOverride != null)
          userPaperSizeOverrideProvider
              .overrideWith((ref) => savedPaperOverride),
      ],
      child: const PdfConverterApp(),
    ),
  );
}
