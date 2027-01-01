import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF Converter & Signer'**
  String get appTitle;

  /// No description provided for @studioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Precision Offline Document Studio'**
  String get studioSubtitle;

  /// No description provided for @offlinePrivacyBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Offline • Zero Cloud Uploads'**
  String get offlinePrivacyBadge;

  /// No description provided for @navStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get navStudio;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navVault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get navVault;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @sectionCoreTools.
  ///
  /// In en, this message translates to:
  /// **'PDF Tools'**
  String get sectionCoreTools;

  /// No description provided for @sectionSecurityAndVault.
  ///
  /// In en, this message translates to:
  /// **'Security & Seals'**
  String get sectionSecurityAndVault;

  /// No description provided for @toolPhotoToPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo to PDF'**
  String get toolPhotoToPdfTitle;

  /// No description provided for @toolPhotoToPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Convert HEIC, JPG & PNG in batches'**
  String get toolPhotoToPdfSubtitle;

  /// No description provided for @toolCameraScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Scan'**
  String get toolCameraScanTitle;

  /// No description provided for @toolCameraScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-crop & crisp B/W filters'**
  String get toolCameraScanSubtitle;

  /// No description provided for @toolCompressPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get toolCompressPdfTitle;

  /// No description provided for @toolCompressPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shrink under 2 MB for portals'**
  String get toolCompressPdfSubtitle;

  /// No description provided for @toolMergeSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge & Organize'**
  String get toolMergeSplitTitle;

  /// No description provided for @toolMergeSplitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Combine, split, reorder & rotate'**
  String get toolMergeSplitSubtitle;

  /// No description provided for @toolPdfToImageTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF to Images'**
  String get toolPdfToImageTitle;

  /// No description provided for @toolPdfToImageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'150 / 300 DPI JPG or PNG ZIP'**
  String get toolPdfToImageSubtitle;

  /// No description provided for @toolHankoSignTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign & Hanko Seal'**
  String get toolHankoSignTitle;

  /// No description provided for @toolHankoSignSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vector ink & vermilion stamps'**
  String get toolHankoSignSubtitle;

  /// No description provided for @toolPasswordLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Lock'**
  String get toolPasswordLockTitle;

  /// No description provided for @toolPasswordLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline AES PDF encryption'**
  String get toolPasswordLockSubtitle;

  /// No description provided for @toolPrivateVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Private Vault'**
  String get toolPrivateVaultTitle;

  /// No description provided for @toolPrivateVaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric-locked local folder'**
  String get toolPrivateVaultSubtitle;

  /// No description provided for @paperA4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get paperA4;

  /// No description provided for @paperUsLetter.
  ///
  /// In en, this message translates to:
  /// **'US Letter'**
  String get paperUsLetter;

  /// No description provided for @paperFitImage.
  ///
  /// In en, this message translates to:
  /// **'Fit Image'**
  String get paperFitImage;

  /// No description provided for @defaultPaperBadge.
  ///
  /// In en, this message translates to:
  /// **'Default Paper: {paper}'**
  String defaultPaperBadge(String paper);

  /// No description provided for @compressionLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Light (~200 DPI)'**
  String get compressionLightTitle;

  /// No description provided for @compressionLightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sharp print quality with modest savings'**
  String get compressionLightSubtitle;

  /// No description provided for @compressionBalancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Balanced (< 2 MB Portal)'**
  String get compressionBalancedTitle;

  /// No description provided for @compressionBalancedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tuned for job, visa & government uploads'**
  String get compressionBalancedSubtitle;

  /// No description provided for @compressionMaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Max (~96 DPI)'**
  String get compressionMaxTitle;

  /// No description provided for @compressionMaxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smallest file size for quick messaging'**
  String get compressionMaxSubtitle;

  /// No description provided for @compressionBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get compressionBeforeLabel;

  /// No description provided for @compressionAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get compressionAfterLabel;

  /// No description provided for @compressionSavedPercent.
  ///
  /// In en, this message translates to:
  /// **'Saved {percent}%'**
  String compressionSavedPercent(String percent);

  /// No description provided for @compressionSummaryTemplate.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after} (Saved {percent}%)'**
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  );

  /// No description provided for @hankoStyleMaruin.
  ///
  /// In en, this message translates to:
  /// **'Round Seal (Maruin)'**
  String get hankoStyleMaruin;

  /// No description provided for @hankoStyleHizukein.
  ///
  /// In en, this message translates to:
  /// **'Date Seal (Hizukein)'**
  String get hankoStyleHizukein;

  /// No description provided for @hankoStyleKakuin.
  ///
  /// In en, this message translates to:
  /// **'Square Seal (Kakuin)'**
  String get hankoStyleKakuin;

  /// No description provided for @hankoLegalNotice.
  ///
  /// In en, this message translates to:
  /// **'Visual electronic seals created here are designed for everyday document workflows and do not constitute government-certified cryptographic certificates.'**
  String get hankoLegalNotice;

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Unlimited Offline Pro'**
  String get proTitle;

  /// No description provided for @proZeroWatermarkBadge.
  ///
  /// In en, this message translates to:
  /// **'Zero Watermarks — Even on Free Plan'**
  String get proZeroWatermarkBadge;

  /// No description provided for @proPlanMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get proPlanMonthlyTitle;

  /// No description provided for @proPlanYearlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get proPlanYearlyTitle;

  /// No description provided for @proPlanLifetimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get proPlanLifetimeTitle;

  /// No description provided for @proPlanLifetimeLabel.
  ///
  /// In en, this message translates to:
  /// **'One-Time Purchase'**
  String get proPlanLifetimeLabel;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchases;

  /// No description provided for @settingsLegalSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'About & Legal'**
  String get settingsLegalSectionTitle;

  /// No description provided for @settingsPublisherLabel.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get settingsPublisherLabel;

  /// No description provided for @settingsSupportEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupportEmailLabel;

  /// No description provided for @settingsOfflineGuarantee.
  ///
  /// In en, this message translates to:
  /// **'All PDF conversion, compression, and signing run 100% locally on your device.'**
  String get settingsOfflineGuarantee;

  /// No description provided for @themeLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLightLabel;

  /// No description provided for @themeDarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDarkLabel;

  /// No description provided for @themeSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystemLabel;

  /// No description provided for @languageSelectorLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSelectorLabel;

  /// No description provided for @foundationReadyBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline Native PDF Architecture Ready'**
  String get foundationReadyBanner;

  /// No description provided for @importPdfButton.
  ///
  /// In en, this message translates to:
  /// **'Import PDF'**
  String get importPdfButton;

  /// No description provided for @recentDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Documents'**
  String get recentDocumentsTitle;

  /// No description provided for @viewAllLibraryButton.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAllLibraryButton;

  /// No description provided for @emptyRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'No PDFs in Your Studio Yet'**
  String get emptyRecentTitle;

  /// No description provided for @emptyRecentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import an existing PDF or launch Camera Scan or Photo to PDF above — 100% offline.'**
  String get emptyRecentSubtitle;

  /// No description provided for @pageCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 pages} =1{1 page} other{{count} pages}}'**
  String pageCountLabel(int count);

  /// No description provided for @encryptedBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get encryptedBadgeLabel;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search PDFs by title…'**
  String get librarySearchHint;

  /// No description provided for @filterAllLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAllLabel;

  /// No description provided for @filterFavoritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get filterFavoritesLabel;

  /// No description provided for @newFolderButton.
  ///
  /// In en, this message translates to:
  /// **'+ New Folder'**
  String get newFolderButton;

  /// No description provided for @newFolderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New Folder'**
  String get newFolderDialogTitle;

  /// No description provided for @renameFolderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Folder'**
  String get renameFolderDialogTitle;

  /// No description provided for @deleteFolderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Folder?'**
  String get deleteFolderDialogTitle;

  /// No description provided for @deleteFolderDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Documents inside this folder will remain safely in your Library.'**
  String get deleteFolderDialogBody;

  /// No description provided for @folderNameHint.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderNameHint;

  /// No description provided for @noFolderUnassigned.
  ///
  /// In en, this message translates to:
  /// **'No Folder (All Library)'**
  String get noFolderUnassigned;

  /// No description provided for @sortRecentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sortRecentLabel;

  /// No description provided for @sortNameAscLabel.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAscLabel;

  /// No description provided for @sortSizeDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Largest Size'**
  String get sortSizeDescLabel;

  /// No description provided for @emptyLibraryFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No Matching Documents'**
  String get emptyLibraryFilteredTitle;

  /// No description provided for @sourceImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get sourceImported;

  /// No description provided for @sourceCameraScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get sourceCameraScan;

  /// No description provided for @sourcePhotoToPdf.
  ///
  /// In en, this message translates to:
  /// **'Photo PDF'**
  String get sourcePhotoToPdf;

  /// No description provided for @sourceCompressed.
  ///
  /// In en, this message translates to:
  /// **'Compressed'**
  String get sourceCompressed;

  /// No description provided for @sourceMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get sourceMerged;

  /// No description provided for @sourceOrganized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get sourceOrganized;

  /// No description provided for @sourceSignedHanko.
  ///
  /// In en, this message translates to:
  /// **'Signed / Seal'**
  String get sourceSignedHanko;

  /// No description provided for @sourcePasswordLocked.
  ///
  /// In en, this message translates to:
  /// **'AES Locked'**
  String get sourcePasswordLocked;

  /// No description provided for @sourcePasswordUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get sourcePasswordUnlocked;

  /// No description provided for @actionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get actionOpen;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @actionMoveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Move to Folder'**
  String get actionMoveToFolder;

  /// No description provided for @actionMoveToVault.
  ///
  /// In en, this message translates to:
  /// **'Move to Private Vault'**
  String get actionMoveToVault;

  /// No description provided for @actionRemoveFromVault.
  ///
  /// In en, this message translates to:
  /// **'Restore to Library'**
  String get actionRemoveFromVault;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// No description provided for @renameDocumentDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename PDF'**
  String get renameDocumentDialogTitle;

  /// No description provided for @deleteDocumentDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete PDF Permanently?'**
  String get deleteDocumentDialogTitle;

  /// No description provided for @deleteDocumentDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the local PDF copy from app storage.'**
  String get deleteDocumentDialogBody;

  /// No description provided for @movedToVaultNotice.
  ///
  /// In en, this message translates to:
  /// **'Moved to Private Vault'**
  String get movedToVaultNotice;

  /// No description provided for @viewerEncryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password-Protected PDF'**
  String get viewerEncryptedTitle;

  /// No description provided for @viewerEncryptedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the document password to render pages locally in memory. Your password is never saved.'**
  String get viewerEncryptedSubtitle;

  /// No description provided for @viewerPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Document password'**
  String get viewerPasswordHint;

  /// No description provided for @viewerUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock & View'**
  String get viewerUnlockButton;

  /// No description provided for @viewerInvalidPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get viewerInvalidPasswordError;

  /// No description provided for @viewerPageCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String viewerPageCounter(int current, int total);

  /// No description provided for @viewerQuickActionsBanner.
  ///
  /// In en, this message translates to:
  /// **'Opened External PDF — Quick Tools:'**
  String get viewerQuickActionsBanner;

  /// No description provided for @viewerDismissBanner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get viewerDismissBanner;

  /// No description provided for @vaultGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric Private Vault'**
  String get vaultGateTitle;

  /// No description provided for @vaultGateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confidential PDFs moved to your Vault stay hidden from Recent & Library views until unlocked with fingerprint, face unlock, or device biometrics.'**
  String get vaultGateSubtitle;

  /// No description provided for @vaultLockedCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 Vaulted PDFs Protected} =1{1 Vaulted PDF Protected} other{{count} Vaulted PDFs Protected}}'**
  String vaultLockedCountBadge(int count);

  /// No description provided for @vaultUnlockCta.
  ///
  /// In en, this message translates to:
  /// **'Unlock Private Vault'**
  String get vaultUnlockCta;

  /// No description provided for @vaultPhaseReadyNote.
  ///
  /// In en, this message translates to:
  /// **'Local biometric encryption shield active.'**
  String get vaultPhaseReadyNote;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsPaperSection.
  ///
  /// In en, this message translates to:
  /// **'Default PDF Paper Format'**
  String get settingsPaperSection;

  /// No description provided for @settingsPaperAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Automatically matched to your region (US Letter for English, A4 international) or customize below.'**
  String get settingsPaperAutoNote;

  /// No description provided for @settingsUseLocaleDefault.
  ///
  /// In en, this message translates to:
  /// **'Auto ({paper})'**
  String settingsUseLocaleDefault(String paper);

  /// No description provided for @toolWorkspaceReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Studio Workspace'**
  String get toolWorkspaceReadyTitle;

  /// No description provided for @toolWorkspaceTargetDocument.
  ///
  /// In en, this message translates to:
  /// **'Selected PDF: {title}'**
  String toolWorkspaceTargetDocument(String title);

  /// No description provided for @toolWorkspaceNoDocument.
  ///
  /// In en, this message translates to:
  /// **'Ready to select or capture offline files.'**
  String get toolWorkspaceNoDocument;

  /// No description provided for @scanIntakeCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Camera Scan'**
  String get scanIntakeCameraTitle;

  /// No description provided for @scanIntakeCameraSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto edge detection & crisp document lighting'**
  String get scanIntakeCameraSubtitle;

  /// No description provided for @scanIntakeGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo & HEIC Gallery'**
  String get scanIntakeGalleryTitle;

  /// No description provided for @scanIntakeGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Batch select JPG, PNG & HEIC photos'**
  String get scanIntakeGallerySubtitle;

  /// No description provided for @scanIntakeFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse Image Files'**
  String get scanIntakeFilesTitle;

  /// No description provided for @scanIntakeFilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import raw HEIC, PNG, or JPG from Files'**
  String get scanIntakeFilesSubtitle;

  /// No description provided for @filterOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get filterOriginal;

  /// No description provided for @filterCrispBw.
  ///
  /// In en, this message translates to:
  /// **'Crisp B&W'**
  String get filterCrispBw;

  /// No description provided for @filterMagicContrast.
  ///
  /// In en, this message translates to:
  /// **'Magic Contrast'**
  String get filterMagicContrast;

  /// No description provided for @filterGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get filterGrayscale;

  /// No description provided for @filterApplyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply filter to all pages'**
  String get filterApplyToAll;

  /// No description provided for @cropEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Perspective Crop & Filter'**
  String get cropEditorTitle;

  /// No description provided for @cropResetFullPage.
  ///
  /// In en, this message translates to:
  /// **'Reset Full Page'**
  String get cropResetFullPage;

  /// No description provided for @cropRotate90.
  ///
  /// In en, this message translates to:
  /// **'Rotate 90°'**
  String get cropRotate90;

  /// No description provided for @cropApplyButton.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get cropApplyButton;

  /// No description provided for @cropBadgeAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Cropped'**
  String get cropBadgeAdjusted;

  /// No description provided for @pageMoveLeftTooltip.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get pageMoveLeftTooltip;

  /// No description provided for @pageMoveRightTooltip.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get pageMoveRightTooltip;

  /// No description provided for @pageCropFilterAction.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get pageCropFilterAction;

  /// No description provided for @addMorePagesButton.
  ///
  /// In en, this message translates to:
  /// **'Add Pages'**
  String get addMorePagesButton;

  /// No description provided for @clearAllPagesButton.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAllPagesButton;

  /// No description provided for @marginPresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get marginPresetLabel;

  /// No description provided for @marginNone.
  ///
  /// In en, this message translates to:
  /// **'No Margin'**
  String get marginNone;

  /// No description provided for @marginCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get marginCompact;

  /// No description provided for @marginStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get marginStandard;

  /// No description provided for @outputFileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'PDF Filename'**
  String get outputFileNameLabel;

  /// No description provided for @createPdfCtaPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create PDF (1 Page)} other{Create PDF ({count} Pages)}}'**
  String createPdfCtaPages(int count);

  /// No description provided for @exportingPdfProgress.
  ///
  /// In en, this message translates to:
  /// **'Generating Offline PDF…'**
  String get exportingPdfProgress;

  /// No description provided for @freePageLimitBanner.
  ///
  /// In en, this message translates to:
  /// **'Free Plan: Up to {limit} pages per PDF (Zero Watermarks). Unlock Pro for unlimited pages.'**
  String freePageLimitBanner(int limit);

  /// No description provided for @upgradeToProShort.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro'**
  String get upgradeToProShort;

  /// No description provided for @celebrationHeadline.
  ///
  /// In en, this message translates to:
  /// **'PDF Ready • Zero Watermarks'**
  String get celebrationHeadline;

  /// No description provided for @celebrationStoredLocallyPill.
  ///
  /// In en, this message translates to:
  /// **'Zero Watermarks • Stored Locally'**
  String get celebrationStoredLocallyPill;

  /// No description provided for @celebrationSharePdfCta.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get celebrationSharePdfCta;

  /// No description provided for @celebrationOpenViewerCta.
  ///
  /// In en, this message translates to:
  /// **'Open in Viewer'**
  String get celebrationOpenViewerCta;

  /// No description provided for @celebrationDoneCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get celebrationDoneCta;

  /// No description provided for @pickerSelectPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a PDF Document'**
  String get pickerSelectPdfTitle;

  /// No description provided for @pickerSelectPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose from your offline Studio Library or browse device files.'**
  String get pickerSelectPdfSubtitle;

  /// No description provided for @pickerChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from Library'**
  String get pickerChooseFromLibrary;

  /// No description provided for @pickerBrowseDeviceFiles.
  ///
  /// In en, this message translates to:
  /// **'Browse Files'**
  String get pickerBrowseDeviceFiles;

  /// No description provided for @unlockedCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (Unlocked)'**
  String unlockedCopyTitle(String title);

  /// No description provided for @changePdfButton.
  ///
  /// In en, this message translates to:
  /// **'Change PDF'**
  String get changePdfButton;

  /// No description provided for @compressorScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get compressorScreenTitle;

  /// No description provided for @compressorCtaButton.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get compressorCtaButton;

  /// No description provided for @compressingProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Compressing Offline…'**
  String get compressingProgressLabel;

  /// No description provided for @compressionComparisonHeadline.
  ///
  /// In en, this message translates to:
  /// **'Before: {before} → After: {after} (Saved {percent}%!)'**
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  );

  /// No description provided for @portalReadyUnder2MbBadge.
  ///
  /// In en, this message translates to:
  /// **'< 2.0 MB Portal Ready'**
  String get portalReadyUnder2MbBadge;

  /// No description provided for @proBadgeShort.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proBadgeShort;

  /// No description provided for @openCelebrationCardButton.
  ///
  /// In en, this message translates to:
  /// **'Result Summary'**
  String get openCelebrationCardButton;

  /// No description provided for @quotaRemainingAdvancedBanner.
  ///
  /// In en, this message translates to:
  /// **'Free Daily Tool Exports: {remaining} of {total} left (Zero Watermarks)'**
  String quotaRemainingAdvancedBanner(int remaining, int total);

  /// No description provided for @quotaDailyLimitReachedBanner.
  ///
  /// In en, this message translates to:
  /// **'You’ve used your 2 free daily tool exports. Unlock Pro for unlimited offline compression, merging & signing.'**
  String get quotaDailyLimitReachedBanner;

  /// No description provided for @quotaProPortalTierBanner.
  ///
  /// In en, this message translates to:
  /// **'The < 2 MB Job & Gov Portal tier is a Pro feature. Choose Light or Max for free, or unlock Pro.'**
  String get quotaProPortalTierBanner;

  /// No description provided for @mergeSplitScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge, Split & Organize'**
  String get mergeSplitScreenTitle;

  /// No description provided for @tabMergePdfs.
  ///
  /// In en, this message translates to:
  /// **'Merge PDFs'**
  String get tabMergePdfs;

  /// No description provided for @tabSplitOrganize.
  ///
  /// In en, this message translates to:
  /// **'Split & Organize'**
  String get tabSplitOrganize;

  /// No description provided for @mergeAddPdfsButton.
  ///
  /// In en, this message translates to:
  /// **'Add PDFs'**
  String get mergeAddPdfsButton;

  /// No description provided for @mergeSummaryPill.
  ///
  /// In en, this message translates to:
  /// **'{fileCount, plural, =1{1 PDF} other{{fileCount} PDFs}} • {pageCount, plural, =1{1 Total Page} other{{pageCount} Total Pages}}'**
  String mergeSummaryPill(int fileCount, int pageCount);

  /// No description provided for @mergeCtaButton.
  ///
  /// In en, this message translates to:
  /// **'Merge PDFs'**
  String get mergeCtaButton;

  /// No description provided for @mergeNeedAtLeastTwoHint.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 PDF files to reorder and merge.'**
  String get mergeNeedAtLeastTwoHint;

  /// No description provided for @rangeInputHint.
  ///
  /// In en, this message translates to:
  /// **'Page range (e.g. 1-3, 5)'**
  String get rangeInputHint;

  /// No description provided for @rangeSelectAction.
  ///
  /// In en, this message translates to:
  /// **'Select Range'**
  String get rangeSelectAction;

  /// No description provided for @rangeExtractKeepAction.
  ///
  /// In en, this message translates to:
  /// **'Keep Only Range'**
  String get rangeExtractKeepAction;

  /// No description provided for @rangeErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter valid pages within document bounds (e.g. 1-3, 5).'**
  String get rangeErrorInvalid;

  /// No description provided for @organizeSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get organizeSelectAll;

  /// No description provided for @organizeRotateSelected.
  ///
  /// In en, this message translates to:
  /// **'Rotate Selected 90°'**
  String get organizeRotateSelected;

  /// No description provided for @organizeDeleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete Selected'**
  String get organizeDeleteSelected;

  /// No description provided for @organizeResetOriginal.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get organizeResetOriginal;

  /// No description provided for @organizeExportCta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Export PDF (1 Page)} other{Export PDF ({count} Pages)}}'**
  String organizeExportCta(int count);

  /// No description provided for @pdfToImagesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF to Images'**
  String get pdfToImagesScreenTitle;

  /// No description provided for @formatJpgLabel.
  ///
  /// In en, this message translates to:
  /// **'JPG'**
  String get formatJpgLabel;

  /// No description provided for @formatPngLabel.
  ///
  /// In en, this message translates to:
  /// **'PNG'**
  String get formatPngLabel;

  /// No description provided for @dpi150Label.
  ///
  /// In en, this message translates to:
  /// **'150 DPI (Fast)'**
  String get dpi150Label;

  /// No description provided for @dpi300Label.
  ///
  /// In en, this message translates to:
  /// **'300 DPI (High Print)'**
  String get dpi300Label;

  /// No description provided for @exportAllPagesToggle.
  ///
  /// In en, this message translates to:
  /// **'Export All Pages'**
  String get exportAllPagesToggle;

  /// No description provided for @convertToImagesCta.
  ///
  /// In en, this message translates to:
  /// **'Convert to Images'**
  String get convertToImagesCta;

  /// No description provided for @exportedImagesSummaryPill.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Image} other{{count} Images}} • {dpi} DPI {format}'**
  String exportedImagesSummaryPill(int count, int dpi, String format);

  /// No description provided for @saveToPhotosCta.
  ///
  /// In en, this message translates to:
  /// **'Save to Photos'**
  String get saveToPhotosCta;

  /// No description provided for @exportZipCta.
  ///
  /// In en, this message translates to:
  /// **'Export .ZIP'**
  String get exportZipCta;

  /// No description provided for @shareImagesCta.
  ///
  /// In en, this message translates to:
  /// **'Share Images'**
  String get shareImagesCta;

  /// No description provided for @savedToPhotosSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 image to Photos} other{Saved {count} images to Photos}}'**
  String savedToPhotosSuccess(int count);

  /// No description provided for @quotaHankoProBanner.
  ///
  /// In en, this message translates to:
  /// **'Japanese Hanko electronic seals (Maruin, Date Stamp & Kakuin) are part of Offline Pro. Handwritten ink signatures are included in the Free plan.'**
  String get quotaHankoProBanner;

  /// No description provided for @quotaPasswordProBanner.
  ///
  /// In en, this message translates to:
  /// **'AES PDF Password Lock & Unlock is a Pro Studio feature.'**
  String get quotaPasswordProBanner;

  /// No description provided for @quotaVaultProBanner.
  ///
  /// In en, this message translates to:
  /// **'The Biometric Private Vault is part of Offline Pro.'**
  String get quotaVaultProBanner;

  /// No description provided for @signHankoScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign & Hanko Seal'**
  String get signHankoScreenTitle;

  /// No description provided for @addSignatureButton.
  ///
  /// In en, this message translates to:
  /// **'+ Draw Signature'**
  String get addSignatureButton;

  /// No description provided for @addHankoButton.
  ///
  /// In en, this message translates to:
  /// **'+ Hanko Seal'**
  String get addHankoButton;

  /// No description provided for @savedStampsButton.
  ///
  /// In en, this message translates to:
  /// **'Saved Stamps'**
  String get savedStampsButton;

  /// No description provided for @noSavedStampsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved signatures or Hanko seals yet.'**
  String get noSavedStampsEmpty;

  /// No description provided for @saveToStampsToggle.
  ///
  /// In en, this message translates to:
  /// **'Save for future reuse'**
  String get saveToStampsToggle;

  /// No description provided for @defaultSignatureStampLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get defaultSignatureStampLabel;

  /// No description provided for @signaturePadTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw Ink Signature'**
  String get signaturePadTitle;

  /// No description provided for @inkColorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get inkColorBlack;

  /// No description provided for @inkColorNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get inkColorNavy;

  /// No description provided for @inkColorVermilion.
  ///
  /// In en, this message translates to:
  /// **'Vermilion'**
  String get inkColorVermilion;

  /// No description provided for @nibWeightFine.
  ///
  /// In en, this message translates to:
  /// **'Fine'**
  String get nibWeightFine;

  /// No description provided for @nibWeightMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get nibWeightMedium;

  /// No description provided for @nibWeightBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get nibWeightBold;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @placeOnDocumentButton.
  ///
  /// In en, this message translates to:
  /// **'Place on Page'**
  String get placeOnDocumentButton;

  /// No description provided for @pageChipLabel.
  ///
  /// In en, this message translates to:
  /// **'P{page}'**
  String pageChipLabel(int page);

  /// No description provided for @pageChipWithStampsLabel.
  ///
  /// In en, this message translates to:
  /// **'P{page} ({count})'**
  String pageChipWithStampsLabel(int page, int count);

  /// No description provided for @hankoGeneratorTitle.
  ///
  /// In en, this message translates to:
  /// **'Japanese Hanko Seal'**
  String get hankoGeneratorTitle;

  /// No description provided for @hankoTextFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Seal Text (1–4 chars)'**
  String get hankoTextFieldLabel;

  /// No description provided for @hankoTopBandLabel.
  ///
  /// In en, this message translates to:
  /// **'Top Band (Dept / Title)'**
  String get hankoTopBandLabel;

  /// No description provided for @hankoBottomBandLabel.
  ///
  /// In en, this message translates to:
  /// **'Bottom Band (Name / Stamp)'**
  String get hankoBottomBandLabel;

  /// No description provided for @hankoSquareTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Square Seal Text'**
  String get hankoSquareTextLabel;

  /// No description provided for @hankoCalendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'YYYY.MM.DD'**
  String get hankoCalendarGregorian;

  /// No description provided for @hankoCalendarReiwa.
  ///
  /// In en, this message translates to:
  /// **'Reiwa Era'**
  String get hankoCalendarReiwa;

  /// No description provided for @hankoPickDateButton.
  ///
  /// In en, this message translates to:
  /// **'Change Date'**
  String get hankoPickDateButton;

  /// No description provided for @hankoPresetCompleted.
  ///
  /// In en, this message translates to:
  /// **'済'**
  String get hankoPresetCompleted;

  /// No description provided for @hankoPresetApproved.
  ///
  /// In en, this message translates to:
  /// **'承認'**
  String get hankoPresetApproved;

  /// No description provided for @hankoPresetInspected.
  ///
  /// In en, this message translates to:
  /// **'検収'**
  String get hankoPresetInspected;

  /// No description provided for @hankoPresetConfidential.
  ///
  /// In en, this message translates to:
  /// **'秘'**
  String get hankoPresetConfidential;

  /// No description provided for @hankoPresetUrgent.
  ///
  /// In en, this message translates to:
  /// **'至急'**
  String get hankoPresetUrgent;

  /// No description provided for @stampScaleSmaller.
  ///
  /// In en, this message translates to:
  /// **'Size −'**
  String get stampScaleSmaller;

  /// No description provided for @stampScaleLarger.
  ///
  /// In en, this message translates to:
  /// **'Size +'**
  String get stampScaleLarger;

  /// No description provided for @stampRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate −15°'**
  String get stampRotateLeft;

  /// No description provided for @stampRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate +15°'**
  String get stampRotateRight;

  /// No description provided for @stampDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get stampDuplicate;

  /// No description provided for @applyAndSavePdfCta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply & Save PDF (1 Item)} other{Apply & Save PDF ({count} Items)}}'**
  String applyAndSavePdfCta(int count);

  /// No description provided for @passwordStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF Password Lock'**
  String get passwordStudioTitle;

  /// No description provided for @tabLockPdf.
  ///
  /// In en, this message translates to:
  /// **'Lock PDF (AES)'**
  String get tabLockPdf;

  /// No description provided for @tabUnlockPdf.
  ///
  /// In en, this message translates to:
  /// **'Unlock PDF'**
  String get tabUnlockPdf;

  /// No description provided for @openPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Open Password (Required)'**
  String get openPasswordLabel;

  /// No description provided for @confirmOpenPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Open Password'**
  String get confirmOpenPasswordLabel;

  /// No description provided for @ownerPasswordOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Permissions / Owner Password (Optional)'**
  String get ownerPasswordOptionalLabel;

  /// No description provided for @currentPdfPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current PDF Password'**
  String get currentPdfPasswordLabel;

  /// No description provided for @offlineAesReminder.
  ///
  /// In en, this message translates to:
  /// **'100% Offline AES Encryption • Passwords are never uploaded or stored — keep your password safe.'**
  String get offlineAesReminder;

  /// No description provided for @passwordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatchError;

  /// No description provided for @passwordEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password.'**
  String get passwordEmptyError;

  /// No description provided for @lockPdfCta.
  ///
  /// In en, this message translates to:
  /// **'Encrypt & Lock PDF'**
  String get lockPdfCta;

  /// No description provided for @unlockPdfCta.
  ///
  /// In en, this message translates to:
  /// **'Unlock & Remove Password'**
  String get unlockPdfCta;

  /// No description provided for @vaultUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Private Vault (Unlocked)'**
  String get vaultUnlockedTitle;

  /// No description provided for @vaultAutoLockNotice.
  ///
  /// In en, this message translates to:
  /// **'Auto-locks immediately when app goes to background'**
  String get vaultAutoLockNotice;

  /// No description provided for @vaultLockNowTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lock Vault Now'**
  String get vaultLockNowTooltip;

  /// No description provided for @vaultAddFromLibraryButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add PDF to Vault'**
  String get vaultAddFromLibraryButton;

  /// No description provided for @vaultEmptyUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Your Private Vault is empty. Move confidential PDFs here to hide them from Recent & Library.'**
  String get vaultEmptyUnlocked;

  /// No description provided for @vaultDeviceNotConfiguredError.
  ///
  /// In en, this message translates to:
  /// **'Biometrics or device screen lock is not configured on this device. Enable screen lock in OS Settings first.'**
  String get vaultDeviceNotConfiguredError;

  /// No description provided for @vaultAuthFailedError.
  ///
  /// In en, this message translates to:
  /// **'Authentication cancelled or failed.'**
  String get vaultAuthFailedError;

  /// No description provided for @vaultAuthReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock your offline Private Vault'**
  String get vaultAuthReason;

  /// No description provided for @onboardingSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkipButton;

  /// No description provided for @onboardingNextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNextButton;

  /// No description provided for @onboardingStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Studio'**
  String get onboardingStartButton;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Scan & Convert 100% Offline'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Turn camera scans, photos, and HEIC files into crisp, watermark-free PDFs on your device — zero cloud uploads.'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Smart < 2 MB Portal Compression'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'Shrink large PDFs for job, visa, and government portals, or merge, split, and rotate pages in seconds.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Sign, Japanese Hanko & Private Vault'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Add smooth ink signatures, vermilion seals, AES password encryption, and biometric Private Vault protection.'**
  String get onboardingSlide3Body;

  /// No description provided for @onboardingPaperPrompt.
  ///
  /// In en, this message translates to:
  /// **'Preferred Default Paper Size'**
  String get onboardingPaperPrompt;

  /// No description provided for @celebrationSaveToDeviceCta.
  ///
  /// In en, this message translates to:
  /// **'Save Copy to Device'**
  String get celebrationSaveToDeviceCta;

  /// No description provided for @celebrationSavedToDeviceToast.
  ///
  /// In en, this message translates to:
  /// **'PDF copy saved to your device.'**
  String get celebrationSavedToDeviceToast;

  /// No description provided for @celebrationRenameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rename PDF'**
  String get celebrationRenameTooltip;

  /// No description provided for @librarySelectedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Selected} other{{count} Selected}}'**
  String librarySelectedCountLabel(int count);

  /// No description provided for @librarySelectAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get librarySelectAllTooltip;

  /// No description provided for @libraryClearSelectionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear Selection'**
  String get libraryClearSelectionTooltip;

  /// No description provided for @batchDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 PDF?} other{Delete {count} PDFs?}}'**
  String batchDeleteConfirmTitle(int count);

  /// No description provided for @batchDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Selected PDFs will be permanently removed from your offline Studio Library.'**
  String get batchDeleteConfirmBody;

  /// No description provided for @settingsReplayOnboardingButton.
  ///
  /// In en, this message translates to:
  /// **'Replay Welcome Tour'**
  String get settingsReplayOnboardingButton;

  /// No description provided for @proSubtitle.
  ///
  /// In en, this message translates to:
  /// **'100% Offline • Zero Cloud Uploads • Zero Watermarks on Free & Pro'**
  String get proSubtitle;

  /// No description provided for @proActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Pro Unlocked'**
  String get proActiveBadge;

  /// No description provided for @proActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All offline PDF tools, Hanko seals, AES encryption, Private Vault & ad-free studio are unlocked.'**
  String get proActiveSubtitle;

  /// No description provided for @proSettingsUpgradeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited pages, < 2 MB portal compression, Hanko seals, AES lock, Private Vault & 0 ads.'**
  String get proSettingsUpgradeSubtitle;

  /// No description provided for @proBenefitUnlimitedPages.
  ///
  /// In en, this message translates to:
  /// **'Unlimited pages & daily batch PDF exports'**
  String get proBenefitUnlimitedPages;

  /// No description provided for @proBenefitPortalCompression.
  ///
  /// In en, this message translates to:
  /// **'< 2 MB Smart Job & Gov Portal Compression'**
  String get proBenefitPortalCompression;

  /// No description provided for @proBenefitHankoSuite.
  ///
  /// In en, this message translates to:
  /// **'3-Style Japanese Hanko Seal Suite (Maruin, Date, Kakuin)'**
  String get proBenefitHankoSuite;

  /// No description provided for @proBenefitAesPassword.
  ///
  /// In en, this message translates to:
  /// **'Offline AES PDF Password Lock & Unlock'**
  String get proBenefitAesPassword;

  /// No description provided for @proBenefitPrivateVault.
  ///
  /// In en, this message translates to:
  /// **'Biometric-Protected Private PDF Vault'**
  String get proBenefitPrivateVault;

  /// No description provided for @proBenefitAdFree.
  ///
  /// In en, this message translates to:
  /// **'100% Ad-Free Precision Studio'**
  String get proBenefitAdFree;

  /// No description provided for @proBestValueBadge.
  ///
  /// In en, this message translates to:
  /// **'Best Value'**
  String get proBestValueBadge;

  /// No description provided for @proYearlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Billed annually • Save 58%'**
  String get proYearlySubtitle;

  /// No description provided for @proLifetimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay once, own forever • No recurring fees'**
  String get proLifetimeSubtitle;

  /// No description provided for @proMonthlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Flexible monthly billing • Cancel anytime'**
  String get proMonthlySubtitle;

  /// No description provided for @proPeriodPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / mo'**
  String proPeriodPerMonth(String price);

  /// No description provided for @proPeriodPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price} / yr'**
  String proPeriodPerYear(String price);

  /// No description provided for @proContinueWithPlanCta.
  ///
  /// In en, this message translates to:
  /// **'Continue — {price}'**
  String proContinueWithPlanCta(String price);

  /// No description provided for @proProcessingLabel.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get proProcessingLabel;

  /// No description provided for @proPurchaseRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Pro purchases restored.'**
  String get proPurchaseRestoredToast;

  /// No description provided for @proNoPurchasesFoundToast.
  ///
  /// In en, this message translates to:
  /// **'No previous Pro purchases found on this account.'**
  String get proNoPurchasesFoundToast;

  /// No description provided for @proPurchaseErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase could not be completed. Please try again.'**
  String get proPurchaseErrorToast;

  /// No description provided for @proApple312ComplianceNotice.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Your account is charged for renewal within 24 hours prior to the end of the current period. Manage or cancel anytime in your store account settings. Lifetime is a non-recurring one-time purchase.'**
  String get proApple312ComplianceNotice;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsOfUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUseTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
