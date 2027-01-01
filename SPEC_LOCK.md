# SPEC_LOCK.md — Offline PDF Converter, Smart Compressor, Merger & Hanko Signer

## 1. Identity & Package Isolation
- **Workspace**: `C:\SoraApps\pdf_converter`
- **Package / Bundle ID**: `com.scanbinder.pdfconverter`
- **MethodChannel**: `com.scanbinder.pdfconverter/native_pdf`
- **Progress EventChannel**: `com.scanbinder.pdfconverter/native_pdf_progress`
- **Open-With Channel**: `com.scanbinder.pdfconverter/open_with`
- **Forbidden Branding Substrings**: `soralabs`, `Sora Labs` (0 occurrences permitted anywhere in repo).

## 2. Strict Platform Legal & Support Isolation (`AppLegalConfig`)
- **Android (`TargetPlatform.android`)**:
  - Publisher: `"ArcaGames"`
  - Support Email: `"mohamedwooous@gmail.com"`
  - Copyright: `"© 2026 ArcaGames"`
- **iOS (`TargetPlatform.iOS`)**:
  - Copyright Footer & `Info.plist` (`NSHumanReadableCopyright`): `"© 2026 Hassan Attia"`
  - Support Email rendered in UI: `null` (hidden)
  - Forbidden strings on iOS UI & `ios/` directory: `"ArcaGames"`, `"mohamedwooous@gmail.com"`, `"Sora Labs"`, `"soralabs"`.

## 3. Native Engines & Permissive Licensing Only
- **Forbidden SDKs**: `syncfusion_flutter_pdf*`, `PSPDFKit`, `Nutrient`, `PDFTron`, `MuPDF`, `iText`, or any paid/GPL/AGPL dependency.
- **iOS Native (`ios/Runner/NativePdfPlugin.swift`)**:
  - Apple `PDFKit`, `CoreGraphics`, `ImageIO`, `VisionKit` (`VNDocumentCameraViewController`), `CoreImage` document filters, `PDFDocumentWriteOption.userPasswordOption` / `.ownerPasswordOption`.
  - All heavy PDF/image tasks run on `DispatchQueue.global(qos: .userInitiated)`.
- **Android Native (`android/app/src/main/kotlin/com/scanbinder/pdfconverter/NativePdfPlugin.kt`)**:
  - `android.graphics.pdf.PdfRenderer` + `android.graphics.pdf.PdfDocument`
  - `com.tom-roush:pdfbox-android:2.0.27.0` (Apache 2.0) initialized with `PDFBoxResourceLoader.init(applicationContext)`
  - `com.google.android.gms:play-services-mlkit-document-scanner:16.0.0-beta1` (with graceful Dart fallback to `image_picker` + 4-corner crop when Google Play Services scanner is unavailable)
  - All PDF/bitmap IO runs on Kotlin `Dispatchers.IO`.

## 4. Core Locales & Smart Paper Defaults (14 Core Locales)
- `en` (English) -> Default paper: `US Letter` (612.0 × 792.0 pt)
- `ja` (Japanese) -> Default paper: `A4` (595.28 × 841.89 pt)
- `de` (German) -> Default paper: `A4` (595.28 × 841.89 pt)
- `ar` (Arabic, Full RTL) -> Default paper: `A4` (595.28 × 841.89 pt), `IBMPlexSansArabic` with `letterSpacing: 0.0` and `FontStyle.normal` (never italic).
- `es` (Spanish) -> Default paper: `A4` (595.28 × 841.89 pt)
- `fr` (French) -> Default paper: `A4` (595.28 × 841.89 pt)
- `pt` (Portuguese) -> Default paper: `A4` (595.28 × 841.89 pt)
- `ko` (Korean) -> Default paper: `A4` (595.28 × 841.89 pt), native OS Korean CJK fallbacks (`Apple SD Gothic Neo`, `Noto Sans CJK KR`, `Noto Sans KR`, `Malgun Gothic`).
- `it` (Italian) -> Default paper: `A4` (595.28 × 841.89 pt)
- `zh` (Traditional Chinese) -> Default paper: `A4` (595.28 × 841.89 pt), native OS Traditional Chinese CJK fallbacks (`PingFang TC`, `Heiti TC`, `Noto Sans CJK TC`, `Noto Sans TC`, `Microsoft JhengHei`).
- `tr` (Turkish) -> Default paper: `A4` (595.28 × 841.89 pt)
- `nl` (Dutch) -> Default paper: `A4` (595.28 × 841.89 pt)
- `id` (Indonesian) -> Default paper: `A4` (595.28 × 841.89 pt)
- `pl` (Polish) -> Default paper: `A4` (595.28 × 841.89 pt)

## 5. Swiss/Japanese Precision Studio Visual System
- **Light Theme**: Canvas `#F8F9FB`, Surface `#FFFFFF`, Border `#E2E8F0`, Crimson `#DC2626`, Primary Slate `#1E293B`, Muted Slate `#64748B`, Success `#059669`.
- **Dark Theme**: Canvas `#0F1115`, Surface `#181B22`, Border `#262B36`, Crimson `#F87171`, Primary Text `#F1F5F9`, Muted Text `#94A3B8`, Success `#34D399`.
- **Authentic Japanese Hanko Vermilion (`朱色`)**: `#D73327`.
- **Fonts**:
  - `PlusJakartaSans` (Latin UI)
  - `IBMPlexSansArabic` (Arabic UI, `letterSpacing: 0.0`, no italics)
  - Native OS Japanese fallbacks (`Hiragino Sans`, `Noto Sans JP`, `Yu Gothic UI`)
  - `KanjiSealSerif` (`NotoSerifJP-Bold.ttf` bundled offline strictly for `電子印鑑` Canvas seal rendering)
  - `FontFeature.tabularFigures()` on all file sizes, counters, percentages, dates, and prices.

## 6. The 6 Core 100%-Offline Features
1. **Photo/HEIC/JPG/PNG & Smart Camera Scan to PDF**: Batch import, native scanner, 4 filters (`original`, `crispBw`, `magicContrast`, `grayscale`), 4-corner perspective crop/rotate, drag-reorder grid, `A4` / `US Letter` / `Fit Image`, margins (`none`, `compact`, `standard`).
2. **3-Tier Offline PDF Compressor**: `light` (~200 DPI), `balanced` (< 2 MB Job/Gov Portal target, ~140 DPI + adaptive JPEG quality), `max` (~96 DPI), animated `Before -> After (Saved X%)` comparison bar.
3. **Visual PDF Merger, Splitter & Page Organizer**: Multi-PDF reorder & merge, native thumbnail grid, page range extractor/splitter, page delete, per-page 90° rotation.
4. **High-DPI PDF to Images**: `150 DPI` / `300 DPI` in `JPG` or `PNG`, save to gallery or batch `.zip` share.
5. **Vector Ink Signature, 3-Style Japanese Hanko (`電子印鑑`) & AES Password Lock**:
   - Velocity/pressure-simulated smooth Bezier signature pad (reusable saved strokes).
   - 3 Vermilion (`#D73327`) Hanko styles: `maruin` (`丸印` 1–4 vertical Kanji), `hizukein` (`日付印` 3-band date seal supporting `YYYY.MM.DD` & Reiwa `令和N.MM.DD`), `kakuin` (`角印` square company/workflow seal + presets `済`, `承認`, `検収`, `秘`, `至急`).
   - Normalized `[0.0..1.0]` coordinate pinch/drag placement burned natively into target PDF page + `電子署名法` non-cryptographic visual seal notice.
   - Offline AES PDF Password Lock & Unlock.
6. **SQLite Library, Biometric Private Vault, Open-With PDF Intent & Android Widgets**:
   - SQLite `documents` & `folders` + `is_vaulted` flag protected by `local_auth`.
   - OS `"Open PDF With..."` handler routing straight into Viewer / Quick Action sheet.
   - Native Kotlin `AppWidgetProvider` (`2x2` & `4x2`) shortcuts (`Scan`, `Photo to PDF`, `Compress`, `Last PDF`).

## 7. Zero-Watermark Monetization & Ad Suppression Rules
- **ZERO Watermarks**: Never stamp watermarks onto free user PDFs.
- **Free Quota**: Unlimited Photo/Scan-to-PDF up to 5 pages/doc + 2 free Advanced Tool exports per local calendar day.
- **Pro IAP IDs**: `scanbinder_pro_monthly` ($2.99), `scanbinder_pro_yearly` ($14.99), `scanbinder_pro_lifetime` ($29.99 / `買い切り`), plus mandatory `Restore Purchases`.
- **AdMob (`AppOpen` + `Interstitial` ONLY — ZERO Banners)**:
  - Strict `!kReleaseMode` test-ID isolation; production IDs served only when `kReleaseMode == true`.
  - Session-1 Post-Onboarding Transition `InterstitialAd` (preloaded once user starts Onboarding Step 1, shown only if ready on final CTA).
  - Session-2+ Smart Splash Cold-Start `AppOpenAd` (`950ms–3200ms`, `1350ms` early exit on `No Fill`, permanent late-popup lockout on Splash fade).
  - Warm-Resume `AppOpenAd` (`Background >= 15s`) with non-sticky `2s` trimmed dialog suppression + `ExternalIntentAdSuppression` (`3s` post-return grace window across `file_picker`, `image_picker`, native Camera Scanner, `share_plus`, permission prompts, and IAP sheets).
  - `60-second` global anti-stacking gap + persisted `threshold = 3` natural transition counter in `SharedPreferences` (excluding Settings & Paywall) + `3-minute` `InAppReview` suppression + capped exponential backoff (`15s -> 30s -> 60s -> 120s`) + immediate Pro shutoff (`0` ads for Pro).
- **Hosted Privacy Policy URL**: `https://sorastudioad.blogspot.com/2026/12/pdf-converter-signer-privacy-policy.html`
- **Peak-Joy Review**: Trigger `in_app_review` only after 2nd successful export or >= 60% compression savings (once per 60 days).

## 8. 7-Phase Architecture Sequence
- Phase 1: Workspace, `SPEC_LOCK.md`, `AppLegalConfig`, Android R8/keystore hygiene, offline fonts, 4-locale `.arb`, Bento theme & `MockNativePdfPlatform`.
- Phase 2: Complete Swift & Kotlin `MethodChannel` PDF/Scanner engines on background threads + unit tests.
- Phase 3: Bento Home Hub, SQLite Library, smooth native-thumbnail PDF Viewer & `"Open With"` handler + widget tests.
- Phase 4: Photo/HEIC & Smart Camera Scan-to-PDF Studio + Export Celebration screen + tests.
- Phase 5: 3-Tier Smart Compressor, Visual Merger/Splitter/Rotator & 150/300 DPI PDF-to-Images `.zip` exporter + tests.
- Phase 6: Vector Signature Pad, 3-Style Japanese Hanko Generator & PDF burn-in, AES Password Lock, `local_auth` Vault & Android `2x2`/`4x2` Widgets + tests.
- Phase 7: AdMob (`ExternalIntentAdSuppression` + 12m cooldown), Zero-Watermark Quota & Pro Paywall, Peak-Joy review, Privacy Policy, `codemagic.yaml` & 4-locale overflow/attribution stress tests.
