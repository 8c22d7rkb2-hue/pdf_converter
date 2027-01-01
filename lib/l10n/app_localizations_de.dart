// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Foto zu PDF & Komprimieren';

  @override
  String get studioSubtitle => 'Präzises Offline-PDF-Studio';

  @override
  String get offlinePrivacyBadge => '100 % Offline • Kein Cloud-Upload';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Bibliothek';

  @override
  String get navVault => 'Tresor';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get sectionCoreTools => 'PDF-Werkzeuge';

  @override
  String get sectionSecurityAndVault => 'Schutz & Stempel';

  @override
  String get toolPhotoToPdfTitle => 'Foto zu PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'HEIC, JPG & PNG bündeln';

  @override
  String get toolCameraScanTitle => 'Kamera-Scan';

  @override
  String get toolCameraScanSubtitle => 'Auto-Zuschnitt & S/W-Filter';

  @override
  String get toolCompressPdfTitle => 'Komprimieren';

  @override
  String get toolCompressPdfSubtitle => 'Unter 2 MB für Portale';

  @override
  String get toolMergeSplitTitle => 'Zusammenfügen';

  @override
  String get toolMergeSplitSubtitle => 'Teilen, sortieren & drehen';

  @override
  String get toolPdfToImageTitle => 'PDF in Bild';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI JPG oder PNG';

  @override
  String get toolHankoSignTitle => 'Signatur & Stempel';

  @override
  String get toolHankoSignSubtitle => 'Unterschrift & Prüfstempel';

  @override
  String get toolPasswordLockTitle => 'Passwortschutz';

  @override
  String get toolPasswordLockSubtitle => 'Lokale AES-Verschlüsselung';

  @override
  String get toolPrivateVaultTitle => 'Tresor';

  @override
  String get toolPrivateVaultSubtitle => 'Biometrisch geschützt';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'Bildgröße';

  @override
  String defaultPaperBadge(String paper) {
    return 'Format: $paper';
  }

  @override
  String get compressionLightTitle => 'Leicht (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Hohe Druckschärfe bei kleinerer Datei';

  @override
  String get compressionBalancedTitle => 'Portal (< 2 MB Ziel)';

  @override
  String get compressionBalancedSubtitle => 'Ideal für Bewerbungen & Behörden';

  @override
  String get compressionMaxTitle => 'Maximal (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'Minimale Größe für E-Mail & Chat';

  @override
  String get compressionBeforeLabel => 'Vorher';

  @override
  String get compressionAfterLabel => 'Nachher';

  @override
  String compressionSavedPercent(String percent) {
    return '$percent % gespart';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after ($percent % gespart)';
  }

  @override
  String get hankoStyleMaruin => 'Rundstempel (Maruin)';

  @override
  String get hankoStyleHizukein => 'Datumsstempel (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Rechteckstempel (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Erstellte Stempel sind visuelle Freigabevermerke für den Büroalltag und keine qualifizierten Zertifikate einer Zertifizierungsstelle.';

  @override
  String get proTitle => 'Offline-Pro freischalten';

  @override
  String get proZeroWatermarkBadge => 'Keine Wasserzeichen — auch kostenlos';

  @override
  String get proPlanMonthlyTitle => 'Monatlich';

  @override
  String get proPlanYearlyTitle => 'Jährlich';

  @override
  String get proPlanLifetimeTitle => 'Lebenslang';

  @override
  String get proPlanLifetimeLabel => 'Einmalkauf';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get settingsLegalSectionTitle => 'Rechtliches & Info';

  @override
  String get settingsPublisherLabel => 'Anbieter';

  @override
  String get settingsSupportEmailLabel => 'Support';

  @override
  String get settingsOfflineGuarantee =>
      'Alle PDF-Umwandlungen, Komprimierungen und Signaturen erfolgen zu 100 % lokal auf Ihrem Gerät.';

  @override
  String get themeLightLabel => 'Hell';

  @override
  String get themeDarkLabel => 'Dunkel';

  @override
  String get themeSystemLabel => 'System';

  @override
  String get languageSelectorLabel => 'Sprache';

  @override
  String get foundationReadyBanner => 'Offline-PDF-Architektur bereit';

  @override
  String get importPdfButton => 'PDF öffnen';

  @override
  String get recentDocumentsTitle => 'Zuletzt geöffnet';

  @override
  String get viewAllLibraryButton => 'Alle';

  @override
  String get emptyRecentTitle => 'Noch keine PDFs im Studio';

  @override
  String get emptyRecentSubtitle =>
      'Importieren Sie ein PDF oder starten Sie oben Kamera-Scan bzw. Foto zu PDF — 100 % offline.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten',
      one: '1 Seite',
      zero: '0 Seiten',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Geschützt';

  @override
  String get librarySearchHint => 'PDFs suchen…';

  @override
  String get filterAllLabel => 'Alle';

  @override
  String get filterFavoritesLabel => 'Favoriten';

  @override
  String get newFolderButton => '+ Ordner';

  @override
  String get newFolderDialogTitle => 'Neuer Ordner';

  @override
  String get renameFolderDialogTitle => 'Ordner umbenennen';

  @override
  String get deleteFolderDialogTitle => 'Ordner löschen?';

  @override
  String get deleteFolderDialogBody =>
      'Alle PDFs in diesem Ordner bleiben sicher in Ihrer Bibliothek erhalten.';

  @override
  String get folderNameHint => 'Ordnername';

  @override
  String get noFolderUnassigned => 'Kein Ordner';

  @override
  String get sortRecentLabel => 'Neueste';

  @override
  String get sortNameAscLabel => 'Name A–Z';

  @override
  String get sortSizeDescLabel => 'Größe';

  @override
  String get emptyLibraryFilteredTitle => 'Keine passenden Dokumente';

  @override
  String get sourceImported => 'Importiert';

  @override
  String get sourceCameraScan => 'Scan';

  @override
  String get sourcePhotoToPdf => 'Foto-PDF';

  @override
  String get sourceCompressed => 'Komprimiert';

  @override
  String get sourceMerged => 'Zusammengefügt';

  @override
  String get sourceOrganized => 'Neu geordnet';

  @override
  String get sourceSignedHanko => 'Signiert';

  @override
  String get sourcePasswordLocked => 'AES-Schutz';

  @override
  String get sourcePasswordUnlocked => 'Entsperrt';

  @override
  String get actionOpen => 'Öffnen';

  @override
  String get actionShare => 'Teilen';

  @override
  String get actionRename => 'Umbenennen';

  @override
  String get actionMoveToFolder => 'In Ordner verschieben';

  @override
  String get actionMoveToVault => 'In Tresor verschieben';

  @override
  String get actionRemoveFromVault => 'In Bibliothek zurücklegen';

  @override
  String get actionDelete => 'Löschen';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionSave => 'Speichern';

  @override
  String get actionCreate => 'Erstellen';

  @override
  String get renameDocumentDialogTitle => 'PDF umbenennen';

  @override
  String get deleteDocumentDialogTitle => 'PDF endgültig löschen?';

  @override
  String get deleteDocumentDialogBody =>
      'Die lokale PDF-Kopie wird aus dem App-Speicher entfernt.';

  @override
  String get movedToVaultNotice => 'In den Tresor verschoben';

  @override
  String get viewerEncryptedTitle => 'Passwortgeschütztes PDF';

  @override
  String get viewerEncryptedSubtitle =>
      'Geben Sie das Passwort ein. Es wird nur lokal im Arbeitsspeicher geprüft und nie gespeichert.';

  @override
  String get viewerPasswordHint => 'Dokumentpasswort';

  @override
  String get viewerUnlockButton => 'Entsperren';

  @override
  String get viewerInvalidPasswordError =>
      'Falsches Passwort. Bitte erneut versuchen.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner =>
      'Externes PDF geöffnet — Schnellaktionen:';

  @override
  String get viewerDismissBanner => 'Schließen';

  @override
  String get vaultGateTitle => 'Biometrischer Tresor';

  @override
  String get vaultGateSubtitle =>
      'Vertrauliche PDFs im Tresor bleiben in Verlauf und Bibliothek ausgeblendet, bis Sie den Tresor entsperren.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geschützte PDFs im Tresor',
      one: '1 geschütztes PDF im Tresor',
      zero: 'Keine PDFs im Tresor',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Tresor entsperren';

  @override
  String get vaultPhaseReadyNote => 'Lokaler biometrischer Schutzschild aktiv.';

  @override
  String get settingsAppearanceSection => 'Darstellung & Sprache';

  @override
  String get settingsPaperSection => 'Standard-Papierformat';

  @override
  String get settingsPaperAutoNote =>
      'Automatisch nach Region (A4 / US Letter) oder unten fest einstellen.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Auto ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Offline-Werkzeugbereich';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'Gewähltes PDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Bereit für die lokale Offline-Verarbeitung.';

  @override
  String get scanIntakeCameraTitle => 'Kamera-Scan';

  @override
  String get scanIntakeCameraSubtitle =>
      'Automatische Kantenerkennung & Dokumentlicht';

  @override
  String get scanIntakeGalleryTitle => 'Foto- & HEIC-Galerie';

  @override
  String get scanIntakeGallerySubtitle => 'JPG, PNG & HEIC stapelweise wählen';

  @override
  String get scanIntakeFilesTitle => 'Bilddateien wählen';

  @override
  String get scanIntakeFilesSubtitle => 'HEIC, PNG oder JPG aus Dateien öffnen';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterCrispBw => 'S/W Kontrast';

  @override
  String get filterMagicContrast => 'Auto-Kontrast';

  @override
  String get filterGrayscale => 'Graustufen';

  @override
  String get filterApplyToAll => 'Auf alle Seiten anwenden';

  @override
  String get cropEditorTitle => 'Zuschnitt & Filter';

  @override
  String get cropResetFullPage => 'Ganze Seite';

  @override
  String get cropRotate90 => '90° drehen';

  @override
  String get cropApplyButton => 'Anwenden';

  @override
  String get cropBadgeAdjusted => 'Zuschnitt';

  @override
  String get pageMoveLeftTooltip => 'Nach vorn';

  @override
  String get pageMoveRightTooltip => 'Nach hinten';

  @override
  String get pageCropFilterAction => 'Zuschnitt';

  @override
  String get addMorePagesButton => '+ Seiten';

  @override
  String get clearAllPagesButton => 'Alle entfernen';

  @override
  String get marginPresetLabel => 'Rand';

  @override
  String get marginNone => 'Kein Rand';

  @override
  String get marginCompact => 'Kompakt';

  @override
  String get marginStandard => 'Standard';

  @override
  String get outputFileNameLabel => 'Dateiname';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDF erstellen ($count Seiten)',
      one: 'PDF erstellen (1 Seite)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Offline-PDF wird erstellt…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Gratis: Bis zu $limit Seiten pro PDF (ohne Wasserzeichen). Pro für unbegrenzte Seiten.';
  }

  @override
  String get upgradeToProShort => 'Pro freischalten';

  @override
  String get celebrationHeadline => 'PDF bereit • Ohne Wasserzeichen';

  @override
  String get celebrationStoredLocallyPill =>
      'Ohne Wasserzeichen • Lokal gespeichert';

  @override
  String get celebrationSharePdfCta => 'PDF teilen';

  @override
  String get celebrationOpenViewerCta => 'Im Viewer öffnen';

  @override
  String get celebrationDoneCta => 'Fertig';

  @override
  String get pickerSelectPdfTitle => 'PDF-Dokument wählen';

  @override
  String get pickerSelectPdfSubtitle =>
      'Aus lokaler Bibliothek oder Gerätedateien wählen.';

  @override
  String get pickerChooseFromLibrary => 'Aus Bibliothek';

  @override
  String get pickerBrowseDeviceFiles => 'Dateien durchsuchen';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Entsperrt)';
  }

  @override
  String get changePdfButton => 'Ändern';

  @override
  String get compressorScreenTitle => 'PDF komprimieren';

  @override
  String get compressorCtaButton => 'Komprimieren';

  @override
  String get compressingProgressLabel => 'Wird lokal komprimiert…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Vorher: $before → Nachher: $after ($percent % gespart!)';
  }

  @override
  String get portalReadyUnder2MbBadge => 'Unter 2,0 MB • Portalbereit';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Zusammenfassung';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Gratis-Exporte heute: $remaining/$total übrig (ohne Wasserzeichen)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Die 2 täglichen Gratis-Exporte sind verbraucht. Pro schaltet unbegrenzte Offline-Werkzeuge frei.';

  @override
  String get quotaProPortalTierBanner =>
      'Die < 2 MB Portal-Stufe ist eine Pro-Funktion. Wählen Sie Leicht/Maximal oder schalten Sie Pro frei.';

  @override
  String get mergeSplitScreenTitle => 'Zusammenfügen & Teilen';

  @override
  String get tabMergePdfs => 'Zusammenfügen';

  @override
  String get tabSplitOrganize => 'Teilen & Drehen';

  @override
  String get mergeAddPdfsButton => '+ PDFs';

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
      other: '$pageCount Seiten gesamt',
      one: '1 Seite gesamt',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'PDFs zusammenfügen';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Mindestens 2 PDFs zum Zusammenfügen hinzufügen.';

  @override
  String get rangeInputHint => 'Bereich (z. B. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Auswählen';

  @override
  String get rangeExtractKeepAction => 'Extrahieren';

  @override
  String get rangeErrorInvalid => 'Gültige Seiten im Dokumentbereich eingeben.';

  @override
  String get organizeSelectAll => 'Alle wählen';

  @override
  String get organizeRotateSelected => '90° drehen';

  @override
  String get organizeDeleteSelected => 'Löschen';

  @override
  String get organizeResetOriginal => 'Zurücksetzen';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDF exportieren ($count Seiten)',
      one: 'PDF exportieren (1 Seite)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF in Bilder';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Schnell)';

  @override
  String get dpi300Label => '300 DPI (Druck)';

  @override
  String get exportAllPagesToggle => 'Alle Seiten';

  @override
  String get convertToImagesCta => 'In Bilder umwandeln';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder',
      one: '1 Bild',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'In Fotos sichern';

  @override
  String get exportZipCta => 'Als .ZIP exportieren';

  @override
  String get shareImagesCta => 'Bilder teilen';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder in Fotos gesichert',
      one: '1 Bild in Fotos gesichert',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Japanische Hanko-Stempel (Rund-, Datums- & Rechteckstempel) sind Teil von Offline-Pro. Unterschriften sind im Gratis-Kontingent enthalten.';

  @override
  String get quotaPasswordProBanner =>
      'Lokaler AES-Passwortschutz & Entsperren ist Teil von Offline-Pro.';

  @override
  String get quotaVaultProBanner =>
      'Der biometrische Tresor ist Teil von Offline-Pro.';

  @override
  String get signHankoScreenTitle => 'Signatur & Stempel';

  @override
  String get addSignatureButton => '+ Unterschrift';

  @override
  String get addHankoButton => '+ Stempel';

  @override
  String get savedStampsButton => 'Gespeicherte';

  @override
  String get noSavedStampsEmpty =>
      'Noch keine gespeicherten Signaturen oder Stempel.';

  @override
  String get saveToStampsToggle => 'Für später speichern';

  @override
  String get defaultSignatureStampLabel => 'Unterschrift';

  @override
  String get signaturePadTitle => 'Unterschrift zeichnen';

  @override
  String get inkColorBlack => 'Schwarz';

  @override
  String get inkColorNavy => 'Dunkelblau';

  @override
  String get inkColorVermilion => 'Zinnoberrot';

  @override
  String get nibWeightFine => 'Fein';

  @override
  String get nibWeightMedium => 'Mittel';

  @override
  String get nibWeightBold => 'Kräftig';

  @override
  String get actionUndo => 'Zurück';

  @override
  String get actionClear => 'Leeren';

  @override
  String get placeOnDocumentButton => 'Auf Seite platzieren';

  @override
  String pageChipLabel(int page) {
    return 'S. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'S. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Hanko-Stempel erstellen';

  @override
  String get hankoTextFieldLabel => 'Stempeltext (1–4 Zeichen)';

  @override
  String get hankoTopBandLabel => 'Oberes Band (Abteilung)';

  @override
  String get hankoBottomBandLabel => 'Unteres Band (Name)';

  @override
  String get hankoSquareTextLabel => 'Rechteck-Stempeltext';

  @override
  String get hankoCalendarGregorian => 'JJJJ.MM.TT';

  @override
  String get hankoCalendarReiwa => 'Reiwa-Ära';

  @override
  String get hankoPickDateButton => 'Datum ändern';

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
  String get stampScaleLarger => 'Größer +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Duplizieren';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Übernehmen & speichern ($count Elemente)',
      one: 'Übernehmen & speichern (1 Element)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'PDF-Passwortschutz';

  @override
  String get tabLockPdf => 'Sperren (AES)';

  @override
  String get tabUnlockPdf => 'Entsperren';

  @override
  String get openPasswordLabel => 'Passwort zum Öffnen (erforderlich)';

  @override
  String get confirmOpenPasswordLabel => 'Passwort bestätigen';

  @override
  String get ownerPasswordOptionalLabel => 'Berechtigungspasswort (optional)';

  @override
  String get currentPdfPasswordLabel => 'Aktuelles PDF-Passwort';

  @override
  String get offlineAesReminder =>
      '100 % lokale AES-Verschlüsselung • Passwörter werden nie hochgeladen oder gespeichert.';

  @override
  String get passwordMismatchError => 'Passwörter stimmen nicht überein.';

  @override
  String get passwordEmptyError => 'Bitte geben Sie ein Passwort ein.';

  @override
  String get lockPdfCta => 'Verschlüsseln & sichern';

  @override
  String get unlockPdfCta => 'Passwort entfernen';

  @override
  String get vaultUnlockedTitle => 'Tresor (Entsperrt)';

  @override
  String get vaultAutoLockNotice => 'Sperrt sofort automatisch im Hintergrund';

  @override
  String get vaultLockNowTooltip => 'Jetzt sperren';

  @override
  String get vaultAddFromLibraryButton => '+ PDF in Tresor';

  @override
  String get vaultEmptyUnlocked =>
      'Ihr Tresor ist leer. Verschieben Sie vertrauliche PDFs hierher.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Keine Biometrie oder Displaysperre auf diesem Gerät eingerichtet.';

  @override
  String get vaultAuthFailedError =>
      'Authentifizierung abgebrochen oder fehlgeschlagen.';

  @override
  String get vaultAuthReason => 'Tresor biometrisch entsperren';

  @override
  String get onboardingSkipButton => 'Überspringen';

  @override
  String get onboardingNextButton => 'Weiter';

  @override
  String get onboardingStartButton => 'Studio starten';

  @override
  String get onboardingSlide1Title => '100 % offline scannen & umwandeln';

  @override
  String get onboardingSlide1Body =>
      'Verwandeln Sie Kamerascans, Fotos und HEIC-Bilder direkt auf Ihrem Gerät in gestochen scharfe PDFs – ohne Wasserzeichen und ohne Cloud.';

  @override
  String get onboardingSlide2Title => 'Smarte < 2 MB Portal-Komprimierung';

  @override
  String get onboardingSlide2Body =>
      'Verkleinern Sie große PDFs für Bewerbungs- und Behördenportale oder fügen Sie Seiten in Sekunden zusammen.';

  @override
  String get onboardingSlide3Title => 'Unterschrift, Stempel & Privater Tresor';

  @override
  String get onboardingSlide3Body =>
      'Unterschreiben Sie Dokumente, nutzen Sie AES-Passwortschutz und sichern Sie vertrauliche PDFs per Biometrie.';

  @override
  String get onboardingPaperPrompt => 'Bevorzugtes Papierformat';

  @override
  String get celebrationSaveToDeviceCta => 'Auf Gerät speichern';

  @override
  String get celebrationSavedToDeviceToast =>
      'PDF-Kopie wurde auf Ihrem Gerät gespeichert.';

  @override
  String get celebrationRenameTooltip => 'PDF umbenennen';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '1 ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Alle auswählen';

  @override
  String get libraryClearSelectionTooltip => 'Auswahl aufheben';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDFs löschen?',
      one: '1 PDF löschen?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Die ausgewählten PDFs werden dauerhaft aus Ihrer Offline-Bibliothek entfernt.';

  @override
  String get settingsReplayOnboardingButton => 'Einführung erneut anzeigen';

  @override
  String get proSubtitle =>
      '100 % Offline • Kein Cloud-Upload • Keine Wasserzeichen (Gratis & Pro)';

  @override
  String get proActiveBadge => 'Pro Aktiv';

  @override
  String get proActiveSubtitle =>
      'Alle Offline-PDF-Werkzeuge, Stempel, AES-Schutz, Tresor & Werbefreiheit sind freigeschaltet.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Unbegrenzte Seiten, < 2 MB Portal-Komprimierung, Stempel, AES-Schutz, Tresor & 0 Werbung.';

  @override
  String get proBenefitUnlimitedPages =>
      'Unbegrenzte Seiten & tägliche PDF-Exporte';

  @override
  String get proBenefitPortalCompression =>
      '< 2 MB Smart-Komprimierung für Portale';

  @override
  String get proBenefitHankoSuite =>
      '3-Stil Stempel- & Hanko-Suite (Rund, Datum, Eckig)';

  @override
  String get proBenefitAesPassword => 'Offline AES-Passwortschutz & Entsperren';

  @override
  String get proBenefitPrivateVault =>
      'Biometrisch geschützter Privater Tresor';

  @override
  String get proBenefitAdFree => '100 % werbefreies Präzisions-Studio';

  @override
  String get proBestValueBadge => 'Bester Wert';

  @override
  String get proYearlySubtitle => 'Jährliche Abrechnung • 58 % sparen';

  @override
  String get proLifetimeSubtitle =>
      'Einmalkauf • Einmal zahlen, dauerhaft nutzen';

  @override
  String get proMonthlySubtitle => 'Monatlich flexibel • Jederzeit kündbar';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / Mon.';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / Jahr';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Weiter — $price';
  }

  @override
  String get proProcessingLabel => 'Wird verarbeitet…';

  @override
  String get proPurchaseRestoredToast => 'Pro-Käufe wiederhergestellt.';

  @override
  String get proNoPurchasesFoundToast =>
      'Keine früheren Pro-Käufe für dieses Konto gefunden.';

  @override
  String get proPurchaseErrorToast =>
      'Kauf konnte nicht abgeschlossen werden. Bitte erneut versuchen.';

  @override
  String get proApple312ComplianceNotice =>
      'Abonnements verlängern sich automatisch, sofern sie nicht mindestens 24 Stunden vor Ablauf des aktuellen Zeitraums gekündigt werden. Das Konto wird innerhalb von 24 Stunden vor Ende des Zeitraums belastet. Verwaltung und Kündigung erfolgen jederzeit in den Kontoeinstellungen Ihres Stores. Lifetime ist ein einmaliger Kauf ohne Abo.';

  @override
  String get privacyPolicyTitle => 'Datenschutz';

  @override
  String get termsOfUseTitle => 'Nutzungsbedingungen';
}
