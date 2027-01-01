// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PDF Converter & Signer';

  @override
  String get studioSubtitle => 'Precision Offline Document Studio';

  @override
  String get offlinePrivacyBadge => '100% Offline • Zero Cloud Uploads';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Library';

  @override
  String get navVault => 'Vault';

  @override
  String get navSettings => 'Settings';

  @override
  String get sectionCoreTools => 'PDF Tools';

  @override
  String get sectionSecurityAndVault => 'Security & Seals';

  @override
  String get toolPhotoToPdfTitle => 'Photo to PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Convert HEIC, JPG & PNG in batches';

  @override
  String get toolCameraScanTitle => 'Camera Scan';

  @override
  String get toolCameraScanSubtitle => 'Auto-crop & crisp B/W filters';

  @override
  String get toolCompressPdfTitle => 'Compress PDF';

  @override
  String get toolCompressPdfSubtitle => 'Shrink under 2 MB for portals';

  @override
  String get toolMergeSplitTitle => 'Merge & Organize';

  @override
  String get toolMergeSplitSubtitle => 'Combine, split, reorder & rotate';

  @override
  String get toolPdfToImageTitle => 'PDF to Images';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI JPG or PNG ZIP';

  @override
  String get toolHankoSignTitle => 'Sign & Hanko Seal';

  @override
  String get toolHankoSignSubtitle => 'Vector ink & vermilion stamps';

  @override
  String get toolPasswordLockTitle => 'Password Lock';

  @override
  String get toolPasswordLockSubtitle => 'Offline AES PDF encryption';

  @override
  String get toolPrivateVaultTitle => 'Private Vault';

  @override
  String get toolPrivateVaultSubtitle => 'Biometric-locked local folder';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'Fit Image';

  @override
  String defaultPaperBadge(String paper) {
    return 'Default Paper: $paper';
  }

  @override
  String get compressionLightTitle => 'Light (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Sharp print quality with modest savings';

  @override
  String get compressionBalancedTitle => 'Balanced (< 2 MB Portal)';

  @override
  String get compressionBalancedSubtitle =>
      'Tuned for job, visa & government uploads';

  @override
  String get compressionMaxTitle => 'Max (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'Smallest file size for quick messaging';

  @override
  String get compressionBeforeLabel => 'Before';

  @override
  String get compressionAfterLabel => 'After';

  @override
  String compressionSavedPercent(String percent) {
    return 'Saved $percent%';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after (Saved $percent%)';
  }

  @override
  String get hankoStyleMaruin => 'Round Seal (Maruin)';

  @override
  String get hankoStyleHizukein => 'Date Seal (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Square Seal (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Visual electronic seals created here are designed for everyday document workflows and do not constitute government-certified cryptographic certificates.';

  @override
  String get proTitle => 'Unlock Unlimited Offline Pro';

  @override
  String get proZeroWatermarkBadge => 'Zero Watermarks — Even on Free Plan';

  @override
  String get proPlanMonthlyTitle => 'Monthly';

  @override
  String get proPlanYearlyTitle => 'Annual';

  @override
  String get proPlanLifetimeTitle => 'Lifetime';

  @override
  String get proPlanLifetimeLabel => 'One-Time Purchase';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get settingsLegalSectionTitle => 'About & Legal';

  @override
  String get settingsPublisherLabel => 'Publisher';

  @override
  String get settingsSupportEmailLabel => 'Support';

  @override
  String get settingsOfflineGuarantee =>
      'All PDF conversion, compression, and signing run 100% locally on your device.';

  @override
  String get themeLightLabel => 'Light';

  @override
  String get themeDarkLabel => 'Dark';

  @override
  String get themeSystemLabel => 'System';

  @override
  String get languageSelectorLabel => 'Language';

  @override
  String get foundationReadyBanner => 'Offline Native PDF Architecture Ready';

  @override
  String get importPdfButton => 'Import PDF';

  @override
  String get recentDocumentsTitle => 'Recent Documents';

  @override
  String get viewAllLibraryButton => 'View All';

  @override
  String get emptyRecentTitle => 'No PDFs in Your Studio Yet';

  @override
  String get emptyRecentSubtitle =>
      'Import an existing PDF or launch Camera Scan or Photo to PDF above — 100% offline.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: '0 pages',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Locked';

  @override
  String get librarySearchHint => 'Search PDFs by title…';

  @override
  String get filterAllLabel => 'All';

  @override
  String get filterFavoritesLabel => 'Favorites';

  @override
  String get newFolderButton => '+ New Folder';

  @override
  String get newFolderDialogTitle => 'New Folder';

  @override
  String get renameFolderDialogTitle => 'Rename Folder';

  @override
  String get deleteFolderDialogTitle => 'Delete Folder?';

  @override
  String get deleteFolderDialogBody =>
      'Documents inside this folder will remain safely in your Library.';

  @override
  String get folderNameHint => 'Folder name';

  @override
  String get noFolderUnassigned => 'No Folder (All Library)';

  @override
  String get sortRecentLabel => 'Recent';

  @override
  String get sortNameAscLabel => 'Name A–Z';

  @override
  String get sortSizeDescLabel => 'Largest Size';

  @override
  String get emptyLibraryFilteredTitle => 'No Matching Documents';

  @override
  String get sourceImported => 'Imported';

  @override
  String get sourceCameraScan => 'Scan';

  @override
  String get sourcePhotoToPdf => 'Photo PDF';

  @override
  String get sourceCompressed => 'Compressed';

  @override
  String get sourceMerged => 'Merged';

  @override
  String get sourceOrganized => 'Organized';

  @override
  String get sourceSignedHanko => 'Signed / Seal';

  @override
  String get sourcePasswordLocked => 'AES Locked';

  @override
  String get sourcePasswordUnlocked => 'Unlocked';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionShare => 'Share';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionMoveToFolder => 'Move to Folder';

  @override
  String get actionMoveToVault => 'Move to Private Vault';

  @override
  String get actionRemoveFromVault => 'Restore to Library';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCreate => 'Create';

  @override
  String get renameDocumentDialogTitle => 'Rename PDF';

  @override
  String get deleteDocumentDialogTitle => 'Delete PDF Permanently?';

  @override
  String get deleteDocumentDialogBody =>
      'This removes the local PDF copy from app storage.';

  @override
  String get movedToVaultNotice => 'Moved to Private Vault';

  @override
  String get viewerEncryptedTitle => 'Password-Protected PDF';

  @override
  String get viewerEncryptedSubtitle =>
      'Enter the document password to render pages locally in memory. Your password is never saved.';

  @override
  String get viewerPasswordHint => 'Document password';

  @override
  String get viewerUnlockButton => 'Unlock & View';

  @override
  String get viewerInvalidPasswordError =>
      'Incorrect password. Please try again.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'Opened External PDF — Quick Tools:';

  @override
  String get viewerDismissBanner => 'Dismiss';

  @override
  String get vaultGateTitle => 'Biometric Private Vault';

  @override
  String get vaultGateSubtitle =>
      'Confidential PDFs moved to your Vault stay hidden from Recent & Library views until unlocked with fingerprint, face unlock, or device biometrics.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vaulted PDFs Protected',
      one: '1 Vaulted PDF Protected',
      zero: '0 Vaulted PDFs Protected',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Unlock Private Vault';

  @override
  String get vaultPhaseReadyNote => 'Local biometric encryption shield active.';

  @override
  String get settingsAppearanceSection => 'Appearance & Language';

  @override
  String get settingsPaperSection => 'Default PDF Paper Format';

  @override
  String get settingsPaperAutoNote =>
      'Automatically matched to your region (US Letter for English, A4 international) or customize below.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Auto ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Offline Studio Workspace';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'Selected PDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Ready to select or capture offline files.';

  @override
  String get scanIntakeCameraTitle => 'Smart Camera Scan';

  @override
  String get scanIntakeCameraSubtitle =>
      'Auto edge detection & crisp document lighting';

  @override
  String get scanIntakeGalleryTitle => 'Photo & HEIC Gallery';

  @override
  String get scanIntakeGallerySubtitle => 'Batch select JPG, PNG & HEIC photos';

  @override
  String get scanIntakeFilesTitle => 'Browse Image Files';

  @override
  String get scanIntakeFilesSubtitle =>
      'Import raw HEIC, PNG, or JPG from Files';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterCrispBw => 'Crisp B&W';

  @override
  String get filterMagicContrast => 'Magic Contrast';

  @override
  String get filterGrayscale => 'Grayscale';

  @override
  String get filterApplyToAll => 'Apply filter to all pages';

  @override
  String get cropEditorTitle => 'Perspective Crop & Filter';

  @override
  String get cropResetFullPage => 'Reset Full Page';

  @override
  String get cropRotate90 => 'Rotate 90°';

  @override
  String get cropApplyButton => 'Apply';

  @override
  String get cropBadgeAdjusted => 'Cropped';

  @override
  String get pageMoveLeftTooltip => 'Move earlier';

  @override
  String get pageMoveRightTooltip => 'Move later';

  @override
  String get pageCropFilterAction => 'Crop';

  @override
  String get addMorePagesButton => 'Add Pages';

  @override
  String get clearAllPagesButton => 'Clear All';

  @override
  String get marginPresetLabel => 'Margins';

  @override
  String get marginNone => 'No Margin';

  @override
  String get marginCompact => 'Compact';

  @override
  String get marginStandard => 'Standard';

  @override
  String get outputFileNameLabel => 'PDF Filename';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create PDF ($count Pages)',
      one: 'Create PDF (1 Page)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Generating Offline PDF…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Free Plan: Up to $limit pages per PDF (Zero Watermarks). Unlock Pro for unlimited pages.';
  }

  @override
  String get upgradeToProShort => 'Unlock Pro';

  @override
  String get celebrationHeadline => 'PDF Ready • Zero Watermarks';

  @override
  String get celebrationStoredLocallyPill => 'Zero Watermarks • Stored Locally';

  @override
  String get celebrationSharePdfCta => 'Share PDF';

  @override
  String get celebrationOpenViewerCta => 'Open in Viewer';

  @override
  String get celebrationDoneCta => 'Done';

  @override
  String get pickerSelectPdfTitle => 'Select a PDF Document';

  @override
  String get pickerSelectPdfSubtitle =>
      'Choose from your offline Studio Library or browse device files.';

  @override
  String get pickerChooseFromLibrary => 'Choose from Library';

  @override
  String get pickerBrowseDeviceFiles => 'Browse Files';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Unlocked)';
  }

  @override
  String get changePdfButton => 'Change PDF';

  @override
  String get compressorScreenTitle => 'Compress PDF';

  @override
  String get compressorCtaButton => 'Compress PDF';

  @override
  String get compressingProgressLabel => 'Compressing Offline…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Before: $before → After: $after (Saved $percent%!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2.0 MB Portal Ready';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Result Summary';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Free Daily Tool Exports: $remaining of $total left (Zero Watermarks)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'You’ve used your 2 free daily tool exports. Unlock Pro for unlimited offline compression, merging & signing.';

  @override
  String get quotaProPortalTierBanner =>
      'The < 2 MB Job & Gov Portal tier is a Pro feature. Choose Light or Max for free, or unlock Pro.';

  @override
  String get mergeSplitScreenTitle => 'Merge, Split & Organize';

  @override
  String get tabMergePdfs => 'Merge PDFs';

  @override
  String get tabSplitOrganize => 'Split & Organize';

  @override
  String get mergeAddPdfsButton => 'Add PDFs';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount PDFs',
      one: '1 PDF',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pageCount,
      locale: localeName,
      other: '$pageCount Total Pages',
      one: '1 Total Page',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'Merge PDFs';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Add at least 2 PDF files to reorder and merge.';

  @override
  String get rangeInputHint => 'Page range (e.g. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Select Range';

  @override
  String get rangeExtractKeepAction => 'Keep Only Range';

  @override
  String get rangeErrorInvalid =>
      'Enter valid pages within document bounds (e.g. 1-3, 5).';

  @override
  String get organizeSelectAll => 'Select All';

  @override
  String get organizeRotateSelected => 'Rotate Selected 90°';

  @override
  String get organizeDeleteSelected => 'Delete Selected';

  @override
  String get organizeResetOriginal => 'Reset';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export PDF ($count Pages)',
      one: 'Export PDF (1 Page)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF to Images';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Fast)';

  @override
  String get dpi300Label => '300 DPI (High Print)';

  @override
  String get exportAllPagesToggle => 'Export All Pages';

  @override
  String get convertToImagesCta => 'Convert to Images';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Images',
      one: '1 Image',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Save to Photos';

  @override
  String get exportZipCta => 'Export .ZIP';

  @override
  String get shareImagesCta => 'Share Images';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count images to Photos',
      one: 'Saved 1 image to Photos',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Japanese Hanko electronic seals (Maruin, Date Stamp & Kakuin) are part of Offline Pro. Handwritten ink signatures are included in the Free plan.';

  @override
  String get quotaPasswordProBanner =>
      'AES PDF Password Lock & Unlock is a Pro Studio feature.';

  @override
  String get quotaVaultProBanner =>
      'The Biometric Private Vault is part of Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Sign & Hanko Seal';

  @override
  String get addSignatureButton => '+ Draw Signature';

  @override
  String get addHankoButton => '+ Hanko Seal';

  @override
  String get savedStampsButton => 'Saved Stamps';

  @override
  String get noSavedStampsEmpty => 'No saved signatures or Hanko seals yet.';

  @override
  String get saveToStampsToggle => 'Save for future reuse';

  @override
  String get defaultSignatureStampLabel => 'Signature';

  @override
  String get signaturePadTitle => 'Draw Ink Signature';

  @override
  String get inkColorBlack => 'Black';

  @override
  String get inkColorNavy => 'Navy';

  @override
  String get inkColorVermilion => 'Vermilion';

  @override
  String get nibWeightFine => 'Fine';

  @override
  String get nibWeightMedium => 'Medium';

  @override
  String get nibWeightBold => 'Bold';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionClear => 'Clear';

  @override
  String get placeOnDocumentButton => 'Place on Page';

  @override
  String pageChipLabel(int page) {
    return 'P$page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'P$page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Japanese Hanko Seal';

  @override
  String get hankoTextFieldLabel => 'Seal Text (1–4 chars)';

  @override
  String get hankoTopBandLabel => 'Top Band (Dept / Title)';

  @override
  String get hankoBottomBandLabel => 'Bottom Band (Name / Stamp)';

  @override
  String get hankoSquareTextLabel => 'Square Seal Text';

  @override
  String get hankoCalendarGregorian => 'YYYY.MM.DD';

  @override
  String get hankoCalendarReiwa => 'Reiwa Era';

  @override
  String get hankoPickDateButton => 'Change Date';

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
  String get stampScaleSmaller => 'Size −';

  @override
  String get stampScaleLarger => 'Size +';

  @override
  String get stampRotateLeft => 'Rotate −15°';

  @override
  String get stampRotateRight => 'Rotate +15°';

  @override
  String get stampDuplicate => 'Duplicate';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply & Save PDF ($count Items)',
      one: 'Apply & Save PDF (1 Item)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'PDF Password Lock';

  @override
  String get tabLockPdf => 'Lock PDF (AES)';

  @override
  String get tabUnlockPdf => 'Unlock PDF';

  @override
  String get openPasswordLabel => 'Open Password (Required)';

  @override
  String get confirmOpenPasswordLabel => 'Confirm Open Password';

  @override
  String get ownerPasswordOptionalLabel =>
      'Permissions / Owner Password (Optional)';

  @override
  String get currentPdfPasswordLabel => 'Current PDF Password';

  @override
  String get offlineAesReminder =>
      '100% Offline AES Encryption • Passwords are never uploaded or stored — keep your password safe.';

  @override
  String get passwordMismatchError => 'Passwords do not match.';

  @override
  String get passwordEmptyError => 'Please enter a password.';

  @override
  String get lockPdfCta => 'Encrypt & Lock PDF';

  @override
  String get unlockPdfCta => 'Unlock & Remove Password';

  @override
  String get vaultUnlockedTitle => 'Private Vault (Unlocked)';

  @override
  String get vaultAutoLockNotice =>
      'Auto-locks immediately when app goes to background';

  @override
  String get vaultLockNowTooltip => 'Lock Vault Now';

  @override
  String get vaultAddFromLibraryButton => '+ Add PDF to Vault';

  @override
  String get vaultEmptyUnlocked =>
      'Your Private Vault is empty. Move confidential PDFs here to hide them from Recent & Library.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Biometrics or device screen lock is not configured on this device. Enable screen lock in OS Settings first.';

  @override
  String get vaultAuthFailedError => 'Authentication cancelled or failed.';

  @override
  String get vaultAuthReason =>
      'Authenticate to unlock your offline Private Vault';

  @override
  String get onboardingSkipButton => 'Skip';

  @override
  String get onboardingNextButton => 'Next';

  @override
  String get onboardingStartButton => 'Start Studio';

  @override
  String get onboardingSlide1Title => 'Scan & Convert 100% Offline';

  @override
  String get onboardingSlide1Body =>
      'Turn camera scans, photos, and HEIC files into crisp, watermark-free PDFs on your device — zero cloud uploads.';

  @override
  String get onboardingSlide2Title => 'Smart < 2 MB Portal Compression';

  @override
  String get onboardingSlide2Body =>
      'Shrink large PDFs for job, visa, and government portals, or merge, split, and rotate pages in seconds.';

  @override
  String get onboardingSlide3Title => 'Sign, Japanese Hanko & Private Vault';

  @override
  String get onboardingSlide3Body =>
      'Add smooth ink signatures, vermilion seals, AES password encryption, and biometric Private Vault protection.';

  @override
  String get onboardingPaperPrompt => 'Preferred Default Paper Size';

  @override
  String get celebrationSaveToDeviceCta => 'Save Copy to Device';

  @override
  String get celebrationSavedToDeviceToast => 'PDF copy saved to your device.';

  @override
  String get celebrationRenameTooltip => 'Rename PDF';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Selected',
      one: '1 Selected',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Select All';

  @override
  String get libraryClearSelectionTooltip => 'Clear Selection';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count PDFs?',
      one: 'Delete 1 PDF?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Selected PDFs will be permanently removed from your offline Studio Library.';

  @override
  String get settingsReplayOnboardingButton => 'Replay Welcome Tour';

  @override
  String get proSubtitle =>
      '100% Offline • Zero Cloud Uploads • Zero Watermarks on Free & Pro';

  @override
  String get proActiveBadge => 'Pro Unlocked';

  @override
  String get proActiveSubtitle =>
      'All offline PDF tools, Hanko seals, AES encryption, Private Vault & ad-free studio are unlocked.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Unlimited pages, < 2 MB portal compression, Hanko seals, AES lock, Private Vault & 0 ads.';

  @override
  String get proBenefitUnlimitedPages =>
      'Unlimited pages & daily batch PDF exports';

  @override
  String get proBenefitPortalCompression =>
      '< 2 MB Smart Job & Gov Portal Compression';

  @override
  String get proBenefitHankoSuite =>
      '3-Style Japanese Hanko Seal Suite (Maruin, Date, Kakuin)';

  @override
  String get proBenefitAesPassword => 'Offline AES PDF Password Lock & Unlock';

  @override
  String get proBenefitPrivateVault => 'Biometric-Protected Private PDF Vault';

  @override
  String get proBenefitAdFree => '100% Ad-Free Precision Studio';

  @override
  String get proBestValueBadge => 'Best Value';

  @override
  String get proYearlySubtitle => 'Billed annually • Save 58%';

  @override
  String get proLifetimeSubtitle => 'Pay once, own forever • No recurring fees';

  @override
  String get proMonthlySubtitle => 'Flexible monthly billing • Cancel anytime';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mo';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / yr';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Continue — $price';
  }

  @override
  String get proProcessingLabel => 'Processing…';

  @override
  String get proPurchaseRestoredToast => 'Pro purchases restored.';

  @override
  String get proNoPurchasesFoundToast =>
      'No previous Pro purchases found on this account.';

  @override
  String get proPurchaseErrorToast =>
      'Purchase could not be completed. Please try again.';

  @override
  String get proApple312ComplianceNotice =>
      'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Your account is charged for renewal within 24 hours prior to the end of the current period. Manage or cancel anytime in your store account settings. Lifetime is a non-recurring one-time purchase.';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get termsOfUseTitle => 'Terms of Use';
}
