// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'PDF-converter & Handtekening';

  @override
  String get studioSubtitle => 'Nauwkeurige offline documentstudio';

  @override
  String get offlinePrivacyBadge => '100% offline • Geen clouduploads';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Bibliotheek';

  @override
  String get navVault => 'Kluis';

  @override
  String get navSettings => 'Instellingen';

  @override
  String get sectionCoreTools => 'PDF-gereedschappen';

  @override
  String get sectionSecurityAndVault => 'Beveiliging & Stempels';

  @override
  String get toolPhotoToPdfTitle => 'Foto naar PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'HEIC, JPG & PNG in batch omzetten';

  @override
  String get toolCameraScanTitle => 'Camerascan';

  @override
  String get toolCameraScanSubtitle => 'Automatisch bijsnijden & Z/W-filters';

  @override
  String get toolCompressPdfTitle => 'PDF comprimeren';

  @override
  String get toolCompressPdfSubtitle => 'Verklein tot onder 2 MB voor portalen';

  @override
  String get toolMergeSplitTitle => 'Samenvoegen & Ordenen';

  @override
  String get toolMergeSplitSubtitle =>
      'Combineren, splitsen, sorteren & draaien';

  @override
  String get toolPdfToImageTitle => 'PDF naar afbeelding';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI JPG of PNG (ZIP)';

  @override
  String get toolHankoSignTitle => 'Handtekening & Stempel';

  @override
  String get toolHankoSignSubtitle => 'Vectorinkt & vermiljoenrode stempels';

  @override
  String get toolPasswordLockTitle => 'Wachtwoordslot';

  @override
  String get toolPasswordLockSubtitle => 'Lokale offline AES-versleuteling';

  @override
  String get toolPrivateVaultTitle => 'Privékluis';

  @override
  String get toolPrivateVaultSubtitle => 'Biometrisch beveiligde lokale map';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'Passend op afbeelding';

  @override
  String defaultPaperBadge(String paper) {
    return 'Standaardformaat: $paper';
  }

  @override
  String get compressionLightTitle => 'Licht (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Scherpe afdrukkwaliteit met nette besparing';

  @override
  String get compressionBalancedTitle => 'Gebalanceerd (< 2 MB portaal)';

  @override
  String get compressionBalancedSubtitle =>
      'Ideaal voor overheid, sollicitaties & visa';

  @override
  String get compressionMaxTitle => 'Maximaal (~96 DPI)';

  @override
  String get compressionMaxSubtitle =>
      'Kleinste bestandsgrootte voor e-mail & chat';

  @override
  String get compressionBeforeLabel => 'Voor';

  @override
  String get compressionAfterLabel => 'Na';

  @override
  String compressionSavedPercent(String percent) {
    return '$percent% bespaard';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after ($percent% bespaard)';
  }

  @override
  String get hankoStyleMaruin => 'Ronde stempel (Maruin)';

  @override
  String get hankoStyleHizukein => 'Datumstempel (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Vierkante stempel (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Visuele elektronische stempels zijn bedoeld voor dagelijkse documentworkflows en vormen geen gekwalificeerd cryptografisch certificaat van een certificeringsinstantie.';

  @override
  String get proTitle => 'Ontgrendel onbeperkt Offline Pro';

  @override
  String get proZeroWatermarkBadge =>
      'Geen watermerken — ook niet in de gratis versie';

  @override
  String get proPlanMonthlyTitle => 'Maandelijks';

  @override
  String get proPlanYearlyTitle => 'Jaarlijks';

  @override
  String get proPlanLifetimeTitle => 'Levenslang';

  @override
  String get proPlanLifetimeLabel => 'Eenmalige aankoop';

  @override
  String get restorePurchases => 'Aankopen herstellen';

  @override
  String get settingsLegalSectionTitle => 'Over & Juridisch';

  @override
  String get settingsPublisherLabel => 'Uitgever';

  @override
  String get settingsSupportEmailLabel => 'Ondersteuning';

  @override
  String get settingsOfflineGuarantee =>
      'Alle PDF-conversies, compressies en handtekeningen worden 100% lokaal op uw apparaat uitgevoerd.';

  @override
  String get themeLightLabel => 'Licht';

  @override
  String get themeDarkLabel => 'Donker';

  @override
  String get themeSystemLabel => 'Systeem';

  @override
  String get languageSelectorLabel => 'Taal';

  @override
  String get foundationReadyBanner => 'Offline lokale PDF-engine gereed';

  @override
  String get importPdfButton => 'PDF importeren';

  @override
  String get recentDocumentsTitle => 'Recente documenten';

  @override
  String get viewAllLibraryButton => 'Alles tonen';

  @override
  String get emptyRecentTitle => 'Nog geen PDF’s in uw studio';

  @override
  String get emptyRecentSubtitle =>
      'Importeer een bestaande PDF of start hierboven Camerascan of Foto naar PDF — 100% offline.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina’s',
      one: '1 pagina',
      zero: '0 pagina’s',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Beveiligd';

  @override
  String get librarySearchHint => 'Zoek PDF’s op titel…';

  @override
  String get filterAllLabel => 'Alle';

  @override
  String get filterFavoritesLabel => 'Favorieten';

  @override
  String get newFolderButton => '+ Nieuwe map';

  @override
  String get newFolderDialogTitle => 'Nieuwe map';

  @override
  String get renameFolderDialogTitle => 'Mapnaam wijzigen';

  @override
  String get deleteFolderDialogTitle => 'Map verwijderen?';

  @override
  String get deleteFolderDialogBody =>
      'Documenten in deze map blijven veilig bewaard in uw Bibliotheek.';

  @override
  String get folderNameHint => 'Mapnaam';

  @override
  String get noFolderUnassigned => 'Geen map (Alle documenten)';

  @override
  String get sortRecentLabel => 'Recent';

  @override
  String get sortNameAscLabel => 'Naam A–Z';

  @override
  String get sortSizeDescLabel => 'Grootste eerst';

  @override
  String get emptyLibraryFilteredTitle => 'Geen overeenkomende documenten';

  @override
  String get sourceImported => 'Geïmporteerd';

  @override
  String get sourceCameraScan => 'Scan';

  @override
  String get sourcePhotoToPdf => 'Foto-PDF';

  @override
  String get sourceCompressed => 'Gecomprimeerd';

  @override
  String get sourceMerged => 'Samengevoegd';

  @override
  String get sourceOrganized => 'Geordend';

  @override
  String get sourceSignedHanko => 'Ondertekend';

  @override
  String get sourcePasswordLocked => 'AES-slot';

  @override
  String get sourcePasswordUnlocked => 'Ontgrendeld';

  @override
  String get actionOpen => 'Openen';

  @override
  String get actionShare => 'Delen';

  @override
  String get actionRename => 'Naam wijzigen';

  @override
  String get actionMoveToFolder => 'Verplaats naar map';

  @override
  String get actionMoveToVault => 'Verplaats naar Privékluis';

  @override
  String get actionRemoveFromVault => 'Terugzetten naar Bibliotheek';

  @override
  String get actionDelete => 'Verwijderen';

  @override
  String get actionCancel => 'Annuleren';

  @override
  String get actionSave => 'Opslaan';

  @override
  String get actionCreate => 'Aanmaken';

  @override
  String get renameDocumentDialogTitle => 'PDF hernoemen';

  @override
  String get deleteDocumentDialogTitle => 'PDF definitief verwijderen?';

  @override
  String get deleteDocumentDialogBody =>
      'Hiermee verwijdert u het lokale PDF-bestand uit de app-opslag.';

  @override
  String get movedToVaultNotice => 'Verplaatst naar Privékluis';

  @override
  String get viewerEncryptedTitle => 'Met wachtwoord beveiligde PDF';

  @override
  String get viewerEncryptedSubtitle =>
      'Voer het wachtwoord in om pagina’s lokaal in het werkgeheugen te tonen. Uw wachtwoord wordt nooit opgeslagen.';

  @override
  String get viewerPasswordHint => 'Documentwachtwoord';

  @override
  String get viewerUnlockButton => 'Ontgrendelen & tonen';

  @override
  String get viewerInvalidPasswordError =>
      'Onjuist wachtwoord. Probeer het opnieuw.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'Externe PDF geopend — Snelle acties:';

  @override
  String get viewerDismissBanner => 'Sluiten';

  @override
  String get vaultGateTitle => 'Biometrische Privékluis';

  @override
  String get vaultGateSubtitle =>
      'Vertrouwelijke PDF’s in uw Kluis blijven verborgen in Recent en Bibliotheek tot u ontgrendelt met vingerafdruk, gezicht of biometrie.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beveiligde PDF’s in Kluis',
      one: '1 beveiligde PDF in Kluis',
      zero: '0 beveiligde PDF’s in Kluis',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Privékluis ontgrendelen';

  @override
  String get vaultPhaseReadyNote => 'Lokale biometrische beveiliging actief.';

  @override
  String get settingsAppearanceSection => 'Weergave & Taal';

  @override
  String get settingsPaperSection => 'Standaard papierformaat';

  @override
  String get settingsPaperAutoNote =>
      'Automatisch afgestemd op uw regio (A4 internationaal, US Letter voor Engels) of kies hieronder.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Automatisch ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Offline werkruimte';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'Geselecteerde PDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Klaar om bestanden lokaal te verwerken.';

  @override
  String get scanIntakeCameraTitle => 'Slimme camerascan';

  @override
  String get scanIntakeCameraSubtitle =>
      'Automatische randdetectie & helder contrast';

  @override
  String get scanIntakeGalleryTitle => 'Foto- & HEIC-galerij';

  @override
  String get scanIntakeGallerySubtitle =>
      'Selecteer meerdere JPG-, PNG- & HEIC-foto’s';

  @override
  String get scanIntakeFilesTitle => 'Afbeeldingsbestanden kiezen';

  @override
  String get scanIntakeFilesSubtitle =>
      'Importeer HEIC, PNG of JPG uit Bestanden';

  @override
  String get filterOriginal => 'Origineel';

  @override
  String get filterCrispBw => 'Scherp Z/W';

  @override
  String get filterMagicContrast => 'Slim contrast';

  @override
  String get filterGrayscale => 'Grijswaarden';

  @override
  String get filterApplyToAll => 'Filter op alle pagina’s toepassen';

  @override
  String get cropEditorTitle => 'Perspectief & Filter';

  @override
  String get cropResetFullPage => 'Hele pagina';

  @override
  String get cropRotate90 => '90° draaien';

  @override
  String get cropApplyButton => 'Toepassen';

  @override
  String get cropBadgeAdjusted => 'Bijgesneden';

  @override
  String get pageMoveLeftTooltip => 'Eerder plaatsen';

  @override
  String get pageMoveRightTooltip => 'Later plaatsen';

  @override
  String get pageCropFilterAction => 'Bijsnijden';

  @override
  String get addMorePagesButton => 'Pagina’s toevoegen';

  @override
  String get clearAllPagesButton => 'Alles wissen';

  @override
  String get marginPresetLabel => 'Marges';

  @override
  String get marginNone => 'Geen marge';

  @override
  String get marginCompact => 'Smal';

  @override
  String get marginStandard => 'Standaard';

  @override
  String get outputFileNameLabel => 'PDF-bestandsnaam';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDF maken ($count pagina’s)',
      one: 'PDF maken (1 pagina)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Offline PDF wordt gemaakt…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Gratis versie: tot $limit pagina’s per PDF (zonder watermerk). Ontgrendel Pro voor onbeperkt aantal pagina’s.';
  }

  @override
  String get upgradeToProShort => 'Ontgrendel Pro';

  @override
  String get celebrationHeadline => 'PDF gereed • Zonder watermerk';

  @override
  String get celebrationStoredLocallyPill =>
      'Geen watermerk • Lokaal opgeslagen';

  @override
  String get celebrationSharePdfCta => 'PDF delen';

  @override
  String get celebrationOpenViewerCta => 'Document openen';

  @override
  String get celebrationDoneCta => 'Gereed';

  @override
  String get pickerSelectPdfTitle => 'Selecteer een PDF-document';

  @override
  String get pickerSelectPdfSubtitle =>
      'Kies uit uw lokale Bibliotheek of blader door apparaatbestanden.';

  @override
  String get pickerChooseFromLibrary => 'Kiezen uit Bibliotheek';

  @override
  String get pickerBrowseDeviceFiles => 'Bestanden kiezen';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Ontgrendeld)';
  }

  @override
  String get changePdfButton => 'Wijzigen';

  @override
  String get compressorScreenTitle => 'PDF comprimeren';

  @override
  String get compressorCtaButton => 'PDF comprimeren';

  @override
  String get compressingProgressLabel => 'Lokaal aan het comprimeren…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Voor: $before → Na: $after ($percent% bespaard!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Portaal-geschikt';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Overzicht';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Gratis exports vandaag: $remaining van $total over (zonder watermerk)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Uw 2 gratis dagelijkse exports zijn gebruikt. Ontgrendel Pro voor onbeperkt comprimeren, samenvoegen en ondertekenen.';

  @override
  String get quotaProPortalTierBanner =>
      'Het < 2 MB portaalniveau is een Pro-functie. Kies Licht/Maximaal gratis of ontgrendel Pro.';

  @override
  String get mergeSplitScreenTitle => 'Samenvoegen, splitsen & ordenen';

  @override
  String get tabMergePdfs => 'Samenvoegen';

  @override
  String get tabSplitOrganize => 'Splitsen & Ordenen';

  @override
  String get mergeAddPdfsButton => 'PDF’s toevoegen';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount PDF’s',
      one: '1 PDF',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pageCount,
      locale: localeName,
      other: '$pageCount pagina’s totaal',
      one: '1 pagina totaal',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'PDF’s samenvoegen';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Voeg minimaal 2 PDF-bestanden toe om te sorteren en samen te voegen.';

  @override
  String get rangeInputHint => 'Paginabereik (bijv. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Bereik selecteren';

  @override
  String get rangeExtractKeepAction => 'Bereik extraheren';

  @override
  String get rangeErrorInvalid =>
      'Voer geldige paginanummers binnen het document in.';

  @override
  String get organizeSelectAll => 'Alles selecteren';

  @override
  String get organizeRotateSelected => '90° draaien';

  @override
  String get organizeDeleteSelected => 'Selectie verwijderen';

  @override
  String get organizeResetOriginal => 'Herstellen';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDF exporteren ($count pagina’s)',
      one: 'PDF exporteren (1 pagina)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF naar afbeeldingen';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Snel)';

  @override
  String get dpi300Label => '300 DPI (Drukwerk)';

  @override
  String get exportAllPagesToggle => 'Alle pagina’s exporteren';

  @override
  String get convertToImagesCta => 'Omzetten naar afbeeldingen';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afbeeldingen',
      one: '1 afbeelding',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Bewaar in Foto’s';

  @override
  String get exportZipCta => 'Exporteer .ZIP';

  @override
  String get shareImagesCta => 'Afbeeldingen delen';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afbeeldingen bewaard in Foto’s',
      one: '1 afbeelding bewaard in Foto’s',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Japanse Hanko-stempels (Maruin, datumstempel & Kakuin) horen bij Offline Pro. Handgeschreven handtekeningen zijn inbegrepen in de gratis versie.';

  @override
  String get quotaPasswordProBanner =>
      'Offline AES PDF-wachtwoordbeveiliging & ontgrendelen hoort bij Offline Pro.';

  @override
  String get quotaVaultProBanner =>
      'De biometrische Privékluis hoort bij Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Handtekening & Stempel';

  @override
  String get addSignatureButton => '+ Handtekening';

  @override
  String get addHankoButton => '+ Hanko-stempel';

  @override
  String get savedStampsButton => 'Opgeslagen';

  @override
  String get noSavedStampsEmpty =>
      'Nog geen opgeslagen handtekeningen of stempels.';

  @override
  String get saveToStampsToggle => 'Bewaren voor hergebruik';

  @override
  String get defaultSignatureStampLabel => 'Handtekening';

  @override
  String get signaturePadTitle => 'Handtekening zetten';

  @override
  String get inkColorBlack => 'Zwart';

  @override
  String get inkColorNavy => 'Marineblauw';

  @override
  String get inkColorVermilion => 'Vermiljoenrood';

  @override
  String get nibWeightFine => 'Fijn';

  @override
  String get nibWeightMedium => 'Normaal';

  @override
  String get nibWeightBold => 'Dik';

  @override
  String get actionUndo => 'Ongedaan maken';

  @override
  String get actionClear => 'Wissen';

  @override
  String get placeOnDocumentButton => 'Op pagina plaatsen';

  @override
  String pageChipLabel(int page) {
    return 'P. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'P. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Japanse Hanko-stempel maken';

  @override
  String get hankoTextFieldLabel => 'Stempeltekst (1–4 tekens)';

  @override
  String get hankoTopBandLabel => 'Bovenste band (Afdeling / Rol)';

  @override
  String get hankoBottomBandLabel => 'Onderste band (Naam / Akkoord)';

  @override
  String get hankoSquareTextLabel => 'Tekst vierkante stempel';

  @override
  String get hankoCalendarGregorian => 'JJJJ.MM.DD';

  @override
  String get hankoCalendarReiwa => 'Reiwa-tijdperk';

  @override
  String get hankoPickDateButton => 'Datum wijzigen';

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
  String get stampScaleSmaller => 'Kleiner −';

  @override
  String get stampScaleLarger => 'Groter +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Dupliceren';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toepassen & PDF opslaan ($count items)',
      one: 'Toepassen & PDF opslaan (1 item)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'PDF-wachtwoordslot';

  @override
  String get tabLockPdf => 'Vergrendelen (AES)';

  @override
  String get tabUnlockPdf => 'Ontgrendelen';

  @override
  String get openPasswordLabel => 'Wachtwoord om te openen (vereist)';

  @override
  String get confirmOpenPasswordLabel => 'Wachtwoord bevestigen';

  @override
  String get ownerPasswordOptionalLabel => 'Rechtenwachtwoord (optioneel)';

  @override
  String get currentPdfPasswordLabel => 'Huidig PDF-wachtwoord';

  @override
  String get offlineAesReminder =>
      '100% offline AES-versleuteling • Wachtwoorden worden nooit geüpload of opgeslagen; bewaar uw wachtwoord veilig.';

  @override
  String get passwordMismatchError => 'Wachtwoorden komen niet overeen.';

  @override
  String get passwordEmptyError => 'Voer een wachtwoord in.';

  @override
  String get lockPdfCta => 'Versleutelen & opslaan';

  @override
  String get unlockPdfCta => 'Ontgrendelen & wachtwoord wissen';

  @override
  String get vaultUnlockedTitle => 'Privékluis (Ontgrendeld)';

  @override
  String get vaultAutoLockNotice =>
      'Vergrendelt direct automatisch op de achtergrond';

  @override
  String get vaultLockNowTooltip => 'Nu vergrendelen';

  @override
  String get vaultAddFromLibraryButton => '+ PDF aan Kluis toevoegen';

  @override
  String get vaultEmptyUnlocked =>
      'Uw Privékluis is leeg. Verplaats vertrouwelijke PDF’s hierheen om ze uit de Bibliotheek te verbergen.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Geen biometrie of schermvergrendeling ingesteld op dit apparaat. Schakel eerst schermvergrendeling in via Instellingen.';

  @override
  String get vaultAuthFailedError => 'Verificatie geannuleerd of mislukt.';

  @override
  String get vaultAuthReason => 'Verifieer om uw offline Privékluis te openen';

  @override
  String get onboardingSkipButton => 'Overslaan';

  @override
  String get onboardingNextButton => 'Volgende';

  @override
  String get onboardingStartButton => 'Studio starten';

  @override
  String get onboardingSlide1Title => '100% offline scannen & omzetten';

  @override
  String get onboardingSlide1Body =>
      'Zet camerascans, foto’s en HEIC-bestanden direct op uw apparaat om in scherpe pdf’s zonder watermerk of cloud.';

  @override
  String get onboardingSlide2Title => 'Slimme < 2 MB portaalcompressie';

  @override
  String get onboardingSlide2Body =>
      'Verklein grote pdf’s voor sollicitatie- en overheidsportalen, of voeg pagina’s samen en roteer ze in seconden.';

  @override
  String get onboardingSlide3Title => 'Handtekening, stempels & Privékluis';

  @override
  String get onboardingSlide3Body =>
      'Onderteken documenten, versleutel met een AES-wachtwoord en beveilig vertrouwelijke pdf’s met biometrie.';

  @override
  String get onboardingPaperPrompt => 'Standaard papierformaat';

  @override
  String get celebrationSaveToDeviceCta => 'Opslaan op apparaat';

  @override
  String get celebrationSavedToDeviceToast =>
      'Pdf-kopie opgeslagen op uw apparaat.';

  @override
  String get celebrationRenameTooltip => 'Pdf hernoemen';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geselecteerd',
      one: '1 geselecteerd',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Alles selecteren';

  @override
  String get libraryClearSelectionTooltip => 'Selectie wissen';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pdf’s verwijderen?',
      one: '1 pdf verwijderen?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'De geselecteerde pdf’s worden definitief uit uw offline bibliotheek verwijderd.';

  @override
  String get settingsReplayOnboardingButton =>
      'Welkomstrondleiding opnieuw tonen';

  @override
  String get proSubtitle =>
      '100% offline • Geen clouduploads • Geen watermerk in Gratis & Pro';

  @override
  String get proActiveBadge => 'Pro Actief';

  @override
  String get proActiveSubtitle =>
      'Alle offline pdf-tools, stempels, AES-versleuteling, Privékluis en reclamevrije studio zijn actief.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Onbeperkte pagina’s, < 2 MB portaalcompressie, stempels, AES-slot, Privékluis & 0 reclame.';

  @override
  String get proBenefitUnlimitedPages =>
      'Onbeperkt aantal pagina’s & dagelijkse pdf-exports';

  @override
  String get proBenefitPortalCompression =>
      '< 2 MB slimme compressie voor portalen';

  @override
  String get proBenefitHankoSuite =>
      '3-stijlen Hanko-stempelsuite (Rond, Datum, Vierkant)';

  @override
  String get proBenefitAesPassword =>
      'Offline AES-wachtwoordbeveiliging & ontgrendelen';

  @override
  String get proBenefitPrivateVault => 'Biometrisch beveiligde Privékluis';

  @override
  String get proBenefitAdFree => '100% reclamevrije precisiestudio';

  @override
  String get proBestValueBadge => 'Beste keus';

  @override
  String get proYearlySubtitle => 'Jaarlijks gefactureerd • Bespaar 58%';

  @override
  String get proLifetimeSubtitle =>
      'Eenmalige aankoop • Voor altijd toegang zonder abonnement';

  @override
  String get proMonthlySubtitle => 'Flexibel per maand • Altijd opzegbaar';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mnd';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / jr';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Doorgaan — $price';
  }

  @override
  String get proProcessingLabel => 'Verwerken…';

  @override
  String get proPurchaseRestoredToast => 'Pro-aankopen hersteld.';

  @override
  String get proNoPurchasesFoundToast =>
      'Geen eerdere Pro-aankopen gevonden op dit account.';

  @override
  String get proPurchaseErrorToast =>
      'Aankoop kon niet worden voltooid. Probeer het opnieuw.';

  @override
  String get proApple312ComplianceNotice =>
      'Abonnementen worden automatisch verlengd tenzij ze minimaal 24 uur voor het einde van de huidige periode worden opgezegd. Binnen 24 uur voor afloop wordt uw account belast. Beheren of opzeggen kan altijd in uw store-accountinstellingen. Levenslang is een eenmalige aankoop zonder verlenging.';

  @override
  String get privacyPolicyTitle => 'Privacybeleid';

  @override
  String get termsOfUseTitle => 'Gebruiksvoorwaarden';
}
