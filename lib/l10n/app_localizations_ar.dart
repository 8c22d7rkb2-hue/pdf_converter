// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تحويل وضغط PDF';

  @override
  String get studioSubtitle => 'استوديو مستندات احترافي يعمل دون اتصال';

  @override
  String get offlinePrivacyBadge => '100% دون إنترنت • خصوصية تامة';

  @override
  String get navStudio => 'الاستوديو';

  @override
  String get navLibrary => 'المكتبة';

  @override
  String get navVault => 'الخزنة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get sectionCoreTools => 'أدوات PDF';

  @override
  String get sectionSecurityAndVault => 'التوقيع والحماية';

  @override
  String get toolPhotoToPdfTitle => 'صور إلى PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'تحويل HEIC وJPG وPNG دفعة واحدة';

  @override
  String get toolCameraScanTitle => 'مسح ضوئي ذكي';

  @override
  String get toolCameraScanSubtitle => 'قص تلقائي وفلاتر أبيض وأسود';

  @override
  String get toolCompressPdfTitle => 'ضغط PDF';

  @override
  String get toolCompressPdfSubtitle => 'تقليص الحجم لأقل من 2 ميجابايت';

  @override
  String get toolMergeSplitTitle => 'دمج وتقسيم';

  @override
  String get toolMergeSplitSubtitle => 'دمج وترتيب واستخراج وتدوير الصفحات';

  @override
  String get toolPdfToImageTitle => 'PDF إلى صور';

  @override
  String get toolPdfToImageSubtitle => 'تصدير JPG أو PNG بدقة 150 / 300 DPI';

  @override
  String get toolHankoSignTitle => 'توقيع وختم';

  @override
  String get toolHankoSignSubtitle => 'توقيع انسيابي وأختام رسمية';

  @override
  String get toolPasswordLockTitle => 'قفل بكلمة مرور';

  @override
  String get toolPasswordLockSubtitle => 'تشفير وفك قفل PDF محلياً بمعيار AES';

  @override
  String get toolPrivateVaultTitle => 'الخزنة الخاصة';

  @override
  String get toolPrivateVaultSubtitle => 'مجلد محلي محمي بالبصمة أو الوجه';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'ملاءمة حجم الصورة';

  @override
  String defaultPaperBadge(String paper) {
    return 'الورق الافتراضي: $paper';
  }

  @override
  String get compressionLightTitle => 'خفيف (~200 DPI)';

  @override
  String get compressionLightSubtitle => 'جودة طباعة واضحة مع توفير متوازن';

  @override
  String get compressionBalancedTitle => 'متوازن (أقل من 2 ميجابايت للمنصات)';

  @override
  String get compressionBalancedSubtitle =>
      'مثالي لبوابات التوظيف والمعاملات الحكومية';

  @override
  String get compressionMaxTitle => 'أقصى ضغط (~96 DPI)';

  @override
  String get compressionMaxSubtitle =>
      'أصغر حجم للمشاركة السريعة عبر البريد والدردشة';

  @override
  String get compressionBeforeLabel => 'قبل';

  @override
  String get compressionAfterLabel => 'بعد';

  @override
  String compressionSavedPercent(String percent) {
    return 'توفير $percent%';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before ← $after (توفير $percent%)';
  }

  @override
  String get hankoStyleMaruin => 'ختم دائري (ماروين)';

  @override
  String get hankoStyleHizukein => 'ختم بالتاريخ (هيزوكين)';

  @override
  String get hankoStyleKakuin => 'ختم مربع (كاكوين)';

  @override
  String get hankoLegalNotice =>
      'الأختام الإلكترونية المرئية المنشأة هنا مخصصة لسير العمل اليومي ولا تُعد شهادة توقيع رقمي صادرة عن جهة تصديق حكومية.';

  @override
  String get proTitle => 'الترقية إلى النسخة الاحترافية';

  @override
  String get proZeroWatermarkBadge =>
      'بدون أي علامة مائية — حتى في الخطة المجانية';

  @override
  String get proPlanMonthlyTitle => 'شهري';

  @override
  String get proPlanYearlyTitle => 'سنوي';

  @override
  String get proPlanLifetimeTitle => 'مدى الحياة';

  @override
  String get proPlanLifetimeLabel => 'شراء لمرة واحدة';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get settingsLegalSectionTitle => 'حول التطبيق والمعلومات القانونية';

  @override
  String get settingsPublisherLabel => 'الناشر';

  @override
  String get settingsSupportEmailLabel => 'الدعم الفني';

  @override
  String get settingsOfflineGuarantee =>
      'تتم جميع عمليات تحويل وضغط وتوقيع ملفات PDF محلياً بنسبة 100% على جهازك دون رفع أي ملف.';

  @override
  String get themeLightLabel => 'فاتح';

  @override
  String get themeDarkLabel => 'داكن';

  @override
  String get themeSystemLabel => 'تلقائي';

  @override
  String get languageSelectorLabel => 'اللغة';

  @override
  String get foundationReadyBanner => 'البنية المحلية لمعالجة PDF جاهزة';

  @override
  String get importPdfButton => 'استيراد PDF';

  @override
  String get recentDocumentsTitle => 'المستندات الأخيرة';

  @override
  String get viewAllLibraryButton => 'عرض الكل';

  @override
  String get emptyRecentTitle => 'لا توجد ملفات PDF في الاستوديو بعد';

  @override
  String get emptyRecentSubtitle =>
      'استورد ملف PDF من جهازك أو ابدأ المسح الضوئي وتحويل الصور أعلاه — يعمل 100% دون إنترنت.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: '0 صفحة',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'محمي';

  @override
  String get librarySearchHint => 'ابحث في ملفات PDF بالعنوان…';

  @override
  String get filterAllLabel => 'الكل';

  @override
  String get filterFavoritesLabel => 'المفضلة';

  @override
  String get newFolderButton => '+ مجلد جديد';

  @override
  String get newFolderDialogTitle => 'مجلد جديد';

  @override
  String get renameFolderDialogTitle => 'إعادة تسمية المجلد';

  @override
  String get deleteFolderDialogTitle => 'حذف المجلد؟';

  @override
  String get deleteFolderDialogBody =>
      'ستبقى جميع ملفات PDF الموجودة داخل هذا المجلد محفوظة بأمان في مكتبتك.';

  @override
  String get folderNameHint => 'اسم المجلد';

  @override
  String get noFolderUnassigned => 'بدون مجلد (المكتبة العامة)';

  @override
  String get sortRecentLabel => 'الأحدث';

  @override
  String get sortNameAscLabel => 'الاسم أ–ي';

  @override
  String get sortSizeDescLabel => 'الأكبر حجماً';

  @override
  String get emptyLibraryFilteredTitle => 'لا توجد مستندات مطابقة';

  @override
  String get sourceImported => 'مستورد';

  @override
  String get sourceCameraScan => 'مسح ضوئي';

  @override
  String get sourcePhotoToPdf => 'صور PDF';

  @override
  String get sourceCompressed => 'مضغوط';

  @override
  String get sourceMerged => 'مدمج';

  @override
  String get sourceOrganized => 'مُنظَّم';

  @override
  String get sourceSignedHanko => 'موقّع ومختوم';

  @override
  String get sourcePasswordLocked => 'مشفر AES';

  @override
  String get sourcePasswordUnlocked => 'مفتوح القفل';

  @override
  String get actionOpen => 'فتح';

  @override
  String get actionShare => 'مشاركة';

  @override
  String get actionRename => 'إعادة تسمية';

  @override
  String get actionMoveToFolder => 'نقل إلى مجلد';

  @override
  String get actionMoveToVault => 'نقل إلى الخزنة الخاصة';

  @override
  String get actionRemoveFromVault => 'إرجاع إلى المكتبة';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCreate => 'إنشاء';

  @override
  String get renameDocumentDialogTitle => 'إعادة تسمية ملف PDF';

  @override
  String get deleteDocumentDialogTitle => 'حذف ملف PDF نهائياً؟';

  @override
  String get deleteDocumentDialogBody =>
      'سيتم حذف النسخة المحلية لملف PDF من مساحة تخزين التطبيق.';

  @override
  String get movedToVaultNotice => 'تم النقل إلى الخزنة الخاصة';

  @override
  String get viewerEncryptedTitle => 'ملف PDF محمي بكلمة مرور';

  @override
  String get viewerEncryptedSubtitle =>
      'أدخل كلمة المرور لعرض الصفحات محلياً في الذاكرة المؤقتة دون حفظ كلمة المرور أبداً.';

  @override
  String get viewerPasswordHint => 'كلمة مرور المستند';

  @override
  String get viewerUnlockButton => 'فتح وعرض';

  @override
  String get viewerInvalidPasswordError =>
      'كلمة المرور غير صحيحة، يرجى المحاولة مرة أخرى.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'تم فتح ملف PDF خارجي — أدوات سريعة:';

  @override
  String get viewerDismissBanner => 'إغلاق';

  @override
  String get vaultGateTitle => 'الخزنة الخاصة بالبصمة';

  @override
  String get vaultGateSubtitle =>
      'تظل ملفات PDF السرية المنقولة إلى الخزنة مخفية تماماً عن المكتبة والمستندات الأخيرة حتى يتم فتحها بالتحقق الحيوي.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف PDF محمي في الخزنة',
      few: '$count ملفات PDF محمية في الخزنة',
      two: 'ملفا PDF محميان في الخزنة',
      one: 'ملف PDF واحد محمي في الخزنة',
      zero: 'لا توجد ملفات PDF في الخزنة',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'فتح الخزنة الخاصة';

  @override
  String get vaultPhaseReadyNote => 'درع الحماية الحيوية المحلي نشط.';

  @override
  String get settingsAppearanceSection => 'المظهر واللغة';

  @override
  String get settingsPaperSection => 'مقاس الورق الافتراضي';

  @override
  String get settingsPaperAutoNote =>
      'يُضبط تلقائياً حسب المنطقة (US Letter للإنجليزية وA4 دولياً) أو يمكنك تخصيصه أدناه.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'تلقائي ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'مساحة عمل الاستوديو';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'الملف المحدد: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'جاهز لاختيار ومعالجة الملفات محلياً دون اتصال.';

  @override
  String get scanIntakeCameraTitle => 'مسح ضوئي بالكاميرا';

  @override
  String get scanIntakeCameraSubtitle =>
      'اكتشاف تلقائي للحواف وإضاءة مستندات واضحة';

  @override
  String get scanIntakeGalleryTitle => 'معرض الصور وHEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'اختيار مجموعة صور JPG وPNG وHEIC دفعة واحدة';

  @override
  String get scanIntakeFilesTitle => 'استعراض ملفات الصور';

  @override
  String get scanIntakeFilesSubtitle => 'استيراد HEIC أو PNG أو JPG من الملفات';

  @override
  String get filterOriginal => 'أصلي';

  @override
  String get filterCrispBw => 'أبيض وأسود واضح';

  @override
  String get filterMagicContrast => 'تباين ذكي';

  @override
  String get filterGrayscale => 'تدرج رمادي';

  @override
  String get filterApplyToAll => 'تطبيق الفلتر على كل الصفحات';

  @override
  String get cropEditorTitle => 'ضبط الزوايا والفلاتر';

  @override
  String get cropResetFullPage => 'تحديد كامل الصفحة';

  @override
  String get cropRotate90 => 'تدوير 90°';

  @override
  String get cropApplyButton => 'تطبيق';

  @override
  String get cropBadgeAdjusted => 'مقصوص';

  @override
  String get pageMoveLeftTooltip => 'نقل للسابق';

  @override
  String get pageMoveRightTooltip => 'نقل للتالي';

  @override
  String get pageCropFilterAction => 'قص';

  @override
  String get addMorePagesButton => 'إضافة صفحات';

  @override
  String get clearAllPagesButton => 'مسح الكل';

  @override
  String get marginPresetLabel => 'الهوامش';

  @override
  String get marginNone => 'بدون هوامش';

  @override
  String get marginCompact => 'ضيق';

  @override
  String get marginStandard => 'قياسي';

  @override
  String get outputFileNameLabel => 'اسم ملف PDF';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إنشاء PDF ($count صفحة)',
      few: 'إنشاء PDF ($count صفحات)',
      two: 'إنشاء PDF (صفحتان)',
      one: 'إنشاء PDF (صفحة واحدة)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'جارٍ إنشاء ملف PDF محلياً…';

  @override
  String freePageLimitBanner(int limit) {
    return 'الخطة المجانية: حتى $limit صفحات لكل ملف PDF (بدون علامة مائية). قم بالترقية لعدد غير محدود.';
  }

  @override
  String get upgradeToProShort => 'الترقية إلى Pro';

  @override
  String get celebrationHeadline => 'ملف PDF جاهز • بدون علامة مائية';

  @override
  String get celebrationStoredLocallyPill => 'بدون علامة مائية • محفوظ محلياً';

  @override
  String get celebrationSharePdfCta => 'مشاركة PDF';

  @override
  String get celebrationOpenViewerCta => 'عرض المستند';

  @override
  String get celebrationDoneCta => 'تم';

  @override
  String get pickerSelectPdfTitle => 'اختر ملف PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'اختر من مكتبة التطبيق المحلية أو استعرض ملفات الجهاز.';

  @override
  String get pickerChooseFromLibrary => 'من المكتبة';

  @override
  String get pickerBrowseDeviceFiles => 'استعراض الملفات';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (مفتوح القفل)';
  }

  @override
  String get changePdfButton => 'تغيير';

  @override
  String get compressorScreenTitle => 'ضغط ملف PDF';

  @override
  String get compressorCtaButton => 'ضغط PDF';

  @override
  String get compressingProgressLabel => 'جارٍ الضغط محلياً…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'قبل: $before ← بعد: $after (توفير $percent%!)';
  }

  @override
  String get portalReadyUnder2MbBadge => 'أقل من 2 ميجابايت • جاهز للمنصات';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'ملخص العملية';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'عمليات التصدير المجانية اليوم: متبقي $remaining من $total (بدون علامة مائية)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'استنفدت عمليتَي التصدير المجانيتين لليوم. قم بالترقية إلى Pro لاستخدام غير محدود.';

  @override
  String get quotaProPortalTierBanner =>
      'ضغط أقل من 2 ميجابايت للمنصات ميزة احترافية (Pro). اختر الخفيف أو الأقصى مجاناً أو قم بالترقية.';

  @override
  String get mergeSplitScreenTitle => 'دمج وتقسيم وترتيب';

  @override
  String get tabMergePdfs => 'دمج ملفات';

  @override
  String get tabSplitOrganize => 'تقسيم وتدوير';

  @override
  String get mergeAddPdfsButton => 'إضافة PDF';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount ملف',
      few: '$fileCount ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pageCount,
      locale: localeName,
      other: 'إجمالي $pageCount صفحة',
      few: 'إجمالي $pageCount صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'دمج ملفات PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'أضف ملفَي PDF على الأقل لإعادة الترتيب والدمج.';

  @override
  String get rangeInputHint => 'نطاق الصفحات (مثال: 1-3، 5)';

  @override
  String get rangeSelectAction => 'تحديد النطاق';

  @override
  String get rangeExtractKeepAction => 'استخراج النطاق فقط';

  @override
  String get rangeErrorInvalid => 'أدخل أرقام صفحات صحيحة ضمن حدود المستند.';

  @override
  String get organizeSelectAll => 'تحديد الكل';

  @override
  String get organizeRotateSelected => 'تدوير المحدد 90°';

  @override
  String get organizeDeleteSelected => 'حذف المحدد';

  @override
  String get organizeResetOriginal => 'إعادة ضبط';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصدير PDF ($count صفحة)',
      few: 'تصدير PDF ($count صفحات)',
      two: 'تصدير PDF (صفحتان)',
      one: 'تصدير PDF (صفحة واحدة)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'تحويل PDF إلى صور';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (سريع)';

  @override
  String get dpi300Label => '300 DPI (دقة طباعة)';

  @override
  String get exportAllPagesToggle => 'تصدير كل الصفحات';

  @override
  String get convertToImagesCta => 'تحويل إلى صور';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة',
      few: '$count صور',
      two: 'صورتان',
      one: 'صورة واحدة',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'حفظ في الصور';

  @override
  String get exportZipCta => 'تصدير .ZIP';

  @override
  String get shareImagesCta => 'مشاركة الصور';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ $count صورة في المعرض',
      few: 'تم حفظ $count صور في المعرض',
      two: 'تم حفظ صورتين في المعرض',
      one: 'تم حفظ صورة واحدة في المعرض',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'أختام هانكو اليابانية (الدائري والتاريخ والمربع) ضمن باقة Pro. التوقيع اليدوي متاح مجاناً ضمن الحصة اليومية.';

  @override
  String get quotaPasswordProBanner =>
      'تشفير وفك قفل ملفات PDF بمعيار AES ميزة ضمن باقة Pro.';

  @override
  String get quotaVaultProBanner =>
      'الخزنة الخاصة المحمية بالبصمة ميزة ضمن باقة Pro.';

  @override
  String get signHankoScreenTitle => 'التوقيع والختم الإلكتروني';

  @override
  String get addSignatureButton => '+ رسم توقيع';

  @override
  String get addHankoButton => '+ ختم إلكتروني';

  @override
  String get savedStampsButton => 'الأختام المحفوظة';

  @override
  String get noSavedStampsEmpty => 'لا توجد توقيعات أو أختام محفوظة بعد.';

  @override
  String get saveToStampsToggle => 'حفظ لإعادة الاستخدام لاحقاً';

  @override
  String get defaultSignatureStampLabel => 'توقيع يدوي';

  @override
  String get signaturePadTitle => 'لوحة التوقيع بالحبر';

  @override
  String get inkColorBlack => 'أسود';

  @override
  String get inkColorNavy => 'كحلي';

  @override
  String get inkColorVermilion => 'أحمر ختامي';

  @override
  String get nibWeightFine => 'رفيع';

  @override
  String get nibWeightMedium => 'متوسط';

  @override
  String get nibWeightBold => 'عريض';

  @override
  String get actionUndo => 'تراجع';

  @override
  String get actionClear => 'مسح';

  @override
  String get placeOnDocumentButton => 'وضع على الصفحة';

  @override
  String pageChipLabel(int page) {
    return 'ص $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'ص $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'تصميم ختم إلكتروني (هانكو)';

  @override
  String get hankoTextFieldLabel => 'نص الختم (1–4 أحرف)';

  @override
  String get hankoTopBandLabel => 'الخانة العلوية (القسم / الصفة)';

  @override
  String get hankoBottomBandLabel => 'الخانة السفلية (الاسم / الاعتماد)';

  @override
  String get hankoSquareTextLabel => 'نص الختم المربع';

  @override
  String get hankoCalendarGregorian => 'ميلادي YYYY.MM.DD';

  @override
  String get hankoCalendarReiwa => 'عصر ريوا';

  @override
  String get hankoPickDateButton => 'تغيير التاريخ';

  @override
  String get hankoPresetCompleted => '済';

  @override
  String get hankoPresetApproved => '承認';

  @override
  String get hankoPresetInspected => '検収';

  @override
  String get hankoPresetConfidential => '秘';

  @override
  String get hankoPresetUrgent => '至急';

  @override
  String get stampScaleSmaller => 'تصغير −';

  @override
  String get stampScaleLarger => 'تكبير +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'تكرار';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تطبيق وحفظ PDF ($count عنصراً)',
      few: 'تطبيق وحفظ PDF ($count عناصر)',
      two: 'تطبيق وحفظ PDF (عنصران)',
      one: 'تطبيق وحفظ PDF (عنصر واحد)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'حماية PDF بكلمة مرور';

  @override
  String get tabLockPdf => 'تشفير وقفل (AES)';

  @override
  String get tabUnlockPdf => 'إزالة كلمة المرور';

  @override
  String get openPasswordLabel => 'كلمة مرور الفتح (مطلوبة)';

  @override
  String get confirmOpenPasswordLabel => 'تأكيد كلمة مرور الفتح';

  @override
  String get ownerPasswordOptionalLabel => 'كلمة مرور الصلاحيات (اختيارية)';

  @override
  String get currentPdfPasswordLabel => 'كلمة مرور PDF الحالية';

  @override
  String get offlineAesReminder =>
      'تشفير AES محلي 100% دون إنترنت • لا يتم رفع أو تخزين كلمات المرور أبداً، احتفظ بها في مكان آمن.';

  @override
  String get passwordMismatchError => 'كلمتا المرور غير متطابقتين.';

  @override
  String get passwordEmptyError => 'يرجى إدخال كلمة مرور.';

  @override
  String get lockPdfCta => 'تشفير وحفظ PDF';

  @override
  String get unlockPdfCta => 'فك القفل وحفظ نسخة مفتوحة';

  @override
  String get vaultUnlockedTitle => 'الخزنة الخاصة (مفتوحة)';

  @override
  String get vaultAutoLockNotice => 'تُقفل تلقائياً فور خروج التطبيق للخلفية';

  @override
  String get vaultLockNowTooltip => 'قفل الخزنة الآن';

  @override
  String get vaultAddFromLibraryButton => '+ إضافة PDF للخزنة';

  @override
  String get vaultEmptyUnlocked =>
      'الخزنة الخاصة فارغة. انقل ملفاتك السرية هنا لإخفائها من المكتبة.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'لم يتم إعداد البصمة أو قفل الشاشة على هذا الجهاز. فعّل قفل الشاشة من إعدادات النظام أولاً.';

  @override
  String get vaultAuthFailedError => 'تم إلغاء التحقق الحيوي أو تعذر إتمامه.';

  @override
  String get vaultAuthReason => 'تحقق من هويتك لفتح الخزنة الخاصة';

  @override
  String get onboardingSkipButton => 'تخطي';

  @override
  String get onboardingNextButton => 'التالي';

  @override
  String get onboardingStartButton => 'ابدأ الآن';

  @override
  String get onboardingSlide1Title => 'مسح وتحويل PDF بدون إنترنت 100%';

  @override
  String get onboardingSlide1Body =>
      'حوّل المستندات والصور وملفات HEIC إلى ملفات PDF فائقة الوضوح بدون علامة مائية ومباشرة على جهازك دون أي رفع سحابي.';

  @override
  String get onboardingSlide2Title => 'ضغط ذكي أقل من 2 MB للبوابات الرسمية';

  @override
  String get onboardingSlide2Body =>
      'قلّل حجم ملفات PDF الكبيرة لمواقع التوظيف والجهات الحكومية، أو ادمج وقسّم ودوّر الصفحات في ثوانٍ.';

  @override
  String get onboardingSlide3Title => 'توقيع إلكتروني، أختام وخزنة خاصة';

  @override
  String get onboardingSlide3Body =>
      'أضف توقيعك اليدوي والأختام، واحمِ مستنداتك بتشفير AES وخزنة خاصة ببصمة الوجه أو الإصبع.';

  @override
  String get onboardingPaperPrompt => 'مقاس الورق الافتراضي المفضل';

  @override
  String get celebrationSaveToDeviceCta => 'حفظ نسخة على الجهاز';

  @override
  String get celebrationSavedToDeviceToast =>
      'تم حفظ نسخة من ملف PDF على جهازك.';

  @override
  String get celebrationRenameTooltip => 'إعادة تسمية الملف';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف محدد',
      many: '$count ملفاً محدداً',
      few: '$count ملفات محددة',
      two: 'ملفان محددان',
      one: 'ملف واحد محدد',
      zero: '0 محددة',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'تحديد الكل';

  @override
  String get libraryClearSelectionTooltip => 'إلغاء التحديد';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف $count ملف PDF؟',
      many: 'حذف $count ملف PDF؟',
      few: 'حذف $count ملفات PDF؟',
      two: 'حذف ملفي PDF؟',
      one: 'حذف ملف PDF واحد؟',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'سيتم حذف ملفات PDF المحددة نهائياً من مكتبة التطبيق على جهازك.';

  @override
  String get settingsReplayOnboardingButton => 'إعادة عرض جولة الترحيب';

  @override
  String get proSubtitle =>
      'بدون إنترنت 100% • صفر رفع سحابي • بدون علامة مائية في المجاني وPro';

  @override
  String get proActiveBadge => 'نسخة Pro مفعّلة';

  @override
  String get proActiveSubtitle =>
      'جميع أدوات PDF والأختام وتشفير AES والخزنة الخاصة والوضع الخالي من الإعلانات مفعّلة بالكامل.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'صفحات غير محدودة، ضغط أقل من 2 MB للمنصات، أختام، تشفير AES، خزنة بالبصمة وبدون إعلانات.';

  @override
  String get proBenefitUnlimitedPages =>
      'عدد صفحات وتصدير يومي غير محدود لكافة الأدوات';

  @override
  String get proBenefitPortalCompression =>
      'ضغط ذكي أقل من 2 MB لبوابات التوظيف والمنصات الحكومية';

  @override
  String get proBenefitHankoSuite =>
      'مجموعة الأختام الرسمية الـ 3 (دائري، ختم التاريخ، مربع)';

  @override
  String get proBenefitAesPassword =>
      'قفل وفك تشفير ملفات PDF بكلمة مرور AES محلياً';

  @override
  String get proBenefitPrivateVault => 'خزنة خاصة محمية ببصمة الوجه أو الإصبع';

  @override
  String get proBenefitAdFree => 'تجربة احترافية خالية من الإعلانات 100%';

  @override
  String get proBestValueBadge => 'الأفضل قيمة';

  @override
  String get proYearlySubtitle => 'يُفوتر سنوياً • وفّر 58%';

  @override
  String get proLifetimeSubtitle =>
      'شراء لمرة واحدة مدى الحياة • بدون أي رسوم متكررة';

  @override
  String get proMonthlySubtitle => 'اشتراك شهري مرن • إلغاء في أي وقت';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / شهر';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / سنة';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'متابعة — $price';
  }

  @override
  String get proProcessingLabel => 'جارٍ المعالجة…';

  @override
  String get proPurchaseRestoredToast => 'تمت استعادة مشتريات Pro بنجاح.';

  @override
  String get proNoPurchasesFoundToast =>
      'لم يتم العثور على مشتريات Pro سابقة على هذا الحساب.';

  @override
  String get proPurchaseErrorToast =>
      'تعذر إتمام عملية الشراء. يرجى المحاولة مرة أخرى.';

  @override
  String get proApple312ComplianceNotice =>
      'تتجدد الاشتراكات تلقائياً ما لم يتم إلغاؤها قبل 24 ساعة على الأقل من نهاية الفترة الحالية، ويتم خصم رسوم التجديد خلال 24 ساعة قبل انتهاء الفترة الحالية. يمكنك إدارة الاشتراك أو إلغاؤه في أي وقت من إعدادات حساب المتجر. خطة مدى الحياة هي دفعة واحدة غير متكررة.';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get termsOfUseTitle => 'شروط الاستخدام';
}
