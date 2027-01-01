// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Convertitore PDF e Firma';

  @override
  String get studioSubtitle => 'Studio documenti di precisione 100% offline';

  @override
  String get offlinePrivacyBadge => '100% offline • Nessun caricamento cloud';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Libreria';

  @override
  String get navVault => 'Cassaforte';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get sectionCoreTools => 'Strumenti PDF';

  @override
  String get sectionSecurityAndVault => 'Sicurezza e timbri';

  @override
  String get toolPhotoToPdfTitle => 'Foto in PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Converti HEIC, JPG e PNG in blocco';

  @override
  String get toolCameraScanTitle => 'Scansione fotocamera';

  @override
  String get toolCameraScanSubtitle =>
      'Ritaglio automatico e filtri B/N nitidi';

  @override
  String get toolCompressPdfTitle => 'Comprimi PDF';

  @override
  String get toolCompressPdfSubtitle => 'Riduci sotto 2 MB per portali e PEC';

  @override
  String get toolMergeSplitTitle => 'Unisci e organizza';

  @override
  String get toolMergeSplitSubtitle => 'Combina, dividi, riordina e ruota';

  @override
  String get toolPdfToImageTitle => 'PDF in immagini';

  @override
  String get toolPdfToImageSubtitle => 'JPG o PNG a 150 / 300 DPI in ZIP';

  @override
  String get toolHankoSignTitle => 'Firma e timbro Hanko';

  @override
  String get toolHankoSignSubtitle => 'Firma vettoriale e timbri vermigli';

  @override
  String get toolPasswordLockTitle => 'Blocco password';

  @override
  String get toolPasswordLockSubtitle => 'Crittografia PDF AES locale offline';

  @override
  String get toolPrivateVaultTitle => 'Cassaforte privata';

  @override
  String get toolPrivateVaultSubtitle =>
      'Cartella locale protetta da biometria';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'Lettera USA';

  @override
  String get paperFitImage => 'Adatta all’immagine';

  @override
  String defaultPaperBadge(String paper) {
    return 'Formato predefinito: $paper';
  }

  @override
  String get compressionLightTitle => 'Leggera (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Qualità di stampa nitida con riduzione moderata';

  @override
  String get compressionBalancedTitle => 'Bilanciata (< 2 MB portali)';

  @override
  String get compressionBalancedSubtitle =>
      'Ideale per concorsi pubblici, PEC, visti e CV';

  @override
  String get compressionMaxTitle => 'Massima (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'Dimensione minima per e-mail e chat';

  @override
  String get compressionBeforeLabel => 'Prima';

  @override
  String get compressionAfterLabel => 'Dopo';

  @override
  String compressionSavedPercent(String percent) {
    return '−$percent%';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after (−$percent%)';
  }

  @override
  String get hankoStyleMaruin => 'Timbro tondo (Maruin)';

  @override
  String get hankoStyleHizukein => 'Timbro datario (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Timbro quadrato (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'I timbri elettronici visivi creati qui sono progettati per i flussi documentali quotidiani e non costituiscono firme digitali qualificate emesse da un ente certificatore.';

  @override
  String get proTitle => 'Sblocca Offline Pro illimitato';

  @override
  String get proZeroWatermarkBadge =>
      'Nessuna filigrana — anche nel piano gratuito';

  @override
  String get proPlanMonthlyTitle => 'Mensile';

  @override
  String get proPlanYearlyTitle => 'Annuale';

  @override
  String get proPlanLifetimeTitle => 'A vita';

  @override
  String get proPlanLifetimeLabel => 'Acquisto singolo';

  @override
  String get restorePurchases => 'Ripristina acquisti';

  @override
  String get settingsLegalSectionTitle => 'Informazioni e note legali';

  @override
  String get settingsPublisherLabel => 'Editore';

  @override
  String get settingsSupportEmailLabel => 'Supporto';

  @override
  String get settingsOfflineGuarantee =>
      'Tutte le conversioni, compressioni e firme PDF avvengono al 100% localmente sul tuo dispositivo.';

  @override
  String get themeLightLabel => 'Chiaro';

  @override
  String get themeDarkLabel => 'Scuro';

  @override
  String get themeSystemLabel => 'Sistema';

  @override
  String get languageSelectorLabel => 'Lingua';

  @override
  String get foundationReadyBanner => 'Motore nativo PDF offline pronto';

  @override
  String get importPdfButton => 'Importa PDF';

  @override
  String get recentDocumentsTitle => 'Documenti recenti';

  @override
  String get viewAllLibraryButton => 'Vedi tutti';

  @override
  String get emptyRecentTitle => 'Nessun PDF ancora nel tuo studio';

  @override
  String get emptyRecentSubtitle =>
      'Importa un PDF esistente o avvia Scansione fotocamera o Foto in PDF qui sopra — 100% offline.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
      zero: '0 pagine',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Protetto';

  @override
  String get librarySearchHint => 'Cerca PDF per titolo…';

  @override
  String get filterAllLabel => 'Tutti';

  @override
  String get filterFavoritesLabel => 'Preferiti';

  @override
  String get newFolderButton => '+ Nuova cartella';

  @override
  String get newFolderDialogTitle => 'Nuova cartella';

  @override
  String get renameFolderDialogTitle => 'Rinomina cartella';

  @override
  String get deleteFolderDialogTitle => 'Eliminare la cartella?';

  @override
  String get deleteFolderDialogBody =>
      'I documenti presenti in questa cartella resteranno al sicuro nella tua Libreria.';

  @override
  String get folderNameHint => 'Nome cartella';

  @override
  String get noFolderUnassigned => 'Nessuna cartella (Libreria)';

  @override
  String get sortRecentLabel => 'Recenti';

  @override
  String get sortNameAscLabel => 'Nome A–Z';

  @override
  String get sortSizeDescLabel => 'Dimensione';

  @override
  String get emptyLibraryFilteredTitle => 'Nessun documento corrispondente';

  @override
  String get sourceImported => 'Importato';

  @override
  String get sourceCameraScan => 'Scansione';

  @override
  String get sourcePhotoToPdf => 'Foto PDF';

  @override
  String get sourceCompressed => 'Compresso';

  @override
  String get sourceMerged => 'Unito';

  @override
  String get sourceOrganized => 'Organizzato';

  @override
  String get sourceSignedHanko => 'Firmato';

  @override
  String get sourcePasswordLocked => 'Protetto AES';

  @override
  String get sourcePasswordUnlocked => 'Sbloccato';

  @override
  String get actionOpen => 'Apri';

  @override
  String get actionShare => 'Condividi';

  @override
  String get actionRename => 'Rinomina';

  @override
  String get actionMoveToFolder => 'Sposta in cartella';

  @override
  String get actionMoveToVault => 'Sposta in Cassaforte';

  @override
  String get actionRemoveFromVault => 'Ripristina in Libreria';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionSave => 'Salva';

  @override
  String get actionCreate => 'Crea';

  @override
  String get renameDocumentDialogTitle => 'Rinomina PDF';

  @override
  String get deleteDocumentDialogTitle => 'Eliminare definitivamente il PDF?';

  @override
  String get deleteDocumentDialogBody =>
      'Questa azione rimuove la copia locale del PDF dalla memoria dell’app.';

  @override
  String get movedToVaultNotice => 'Spostato nella Cassaforte privata';

  @override
  String get viewerEncryptedTitle => 'PDF protetto da password';

  @override
  String get viewerEncryptedSubtitle =>
      'Inserisci la password per visualizzare le pagine localmente in memoria. La password non viene mai salvata.';

  @override
  String get viewerPasswordHint => 'Password del documento';

  @override
  String get viewerUnlockButton => 'Sblocca e apri';

  @override
  String get viewerInvalidPasswordError => 'Password errata. Riprova.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'PDF esterno aperto — Azioni rapide:';

  @override
  String get viewerDismissBanner => 'Chiudi';

  @override
  String get vaultGateTitle => 'Cassaforte privata biometrica';

  @override
  String get vaultGateSubtitle =>
      'I PDF riservati spostati in Cassaforte restano nascosti da Recenti e Libreria finché non sblocchi con impronta, volto o biometria.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF protetti in Cassaforte',
      one: '1 PDF protetto in Cassaforte',
      zero: '0 PDF protetti in Cassaforte',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Sblocca Cassaforte privata';

  @override
  String get vaultPhaseReadyNote => 'Scudo biometrico locale attivo.';

  @override
  String get settingsAppearanceSection => 'Aspetto e lingua';

  @override
  String get settingsPaperSection => 'Formato carta predefinito';

  @override
  String get settingsPaperAutoNote =>
      'Impostato automaticamente per la tua area (A4 internazionale, Lettera USA) o personalizzabile qui sotto.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Auto ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Area di lavoro offline';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'PDF selezionato: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Pronto per selezionare o acquisire file localmente.';

  @override
  String get scanIntakeCameraTitle => 'Scansione intelligente fotocamera';

  @override
  String get scanIntakeCameraSubtitle =>
      'Rilevamento automatico bordi e testo nitido';

  @override
  String get scanIntakeGalleryTitle => 'Galleria foto e HEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'Selezione multipla di foto JPG, PNG e HEIC';

  @override
  String get scanIntakeFilesTitle => 'Sfoglia file immagine';

  @override
  String get scanIntakeFilesSubtitle => 'Importa file HEIC, PNG o JPG da File';

  @override
  String get filterOriginal => 'Originale';

  @override
  String get filterCrispBw => 'B/N nitido';

  @override
  String get filterMagicContrast => 'Contrasto magico';

  @override
  String get filterGrayscale => 'Scala di grigi';

  @override
  String get filterApplyToAll => 'Applica filtro a tutte le pagine';

  @override
  String get cropEditorTitle => 'Ritaglio prospettico e filtro';

  @override
  String get cropResetFullPage => 'Pagina intera';

  @override
  String get cropRotate90 => 'Ruota 90°';

  @override
  String get cropApplyButton => 'Applica';

  @override
  String get cropBadgeAdjusted => 'Ritagliato';

  @override
  String get pageMoveLeftTooltip => 'Sposta prima';

  @override
  String get pageMoveRightTooltip => 'Sposta dopo';

  @override
  String get pageCropFilterAction => 'Ritaglia';

  @override
  String get addMorePagesButton => 'Aggiungi pagine';

  @override
  String get clearAllPagesButton => 'Svuota tutto';

  @override
  String get marginPresetLabel => 'Margini';

  @override
  String get marginNone => 'Nessun margine';

  @override
  String get marginCompact => 'Stretto';

  @override
  String get marginStandard => 'Standard';

  @override
  String get outputFileNameLabel => 'Nome file PDF';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crea PDF ($count pagine)',
      one: 'Crea PDF (1 pagina)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Creazione PDF offline in corso…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Piano gratuito: fino a $limit pagine per PDF (senza filigrana). Sblocca Pro per pagine illimitate.';
  }

  @override
  String get upgradeToProShort => 'Sblocca Pro';

  @override
  String get celebrationHeadline => 'PDF pronto • Senza filigrana';

  @override
  String get celebrationStoredLocallyPill =>
      'Senza filigrana • Salvato sul dispositivo';

  @override
  String get celebrationSharePdfCta => 'Condividi PDF';

  @override
  String get celebrationOpenViewerCta => 'Apri documento';

  @override
  String get celebrationDoneCta => 'Fatto';

  @override
  String get pickerSelectPdfTitle => 'Seleziona un documento PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'Scegli dalla tua Libreria locale o sfoglia i file del dispositivo.';

  @override
  String get pickerChooseFromLibrary => 'Scegli dalla Libreria';

  @override
  String get pickerBrowseDeviceFiles => 'Sfoglia file';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Sbloccato)';
  }

  @override
  String get changePdfButton => 'Cambia';

  @override
  String get compressorScreenTitle => 'Comprimi PDF';

  @override
  String get compressorCtaButton => 'Comprimi PDF';

  @override
  String get compressingProgressLabel => 'Compressione offline in corso…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Prima: $before → Dopo: $after (−$percent%!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Pronto per portali';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Riepilogo';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Esportazioni gratuite oggi: $remaining di $total rimaste (senza filigrana)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Hai usato le 2 esportazioni gratuite di oggi. Passa a Pro per comprimere, unire e firmare senza limiti.';

  @override
  String get quotaProPortalTierBanner =>
      'Il livello < 2 MB per portali e PEC è una funzione Pro. Scegli Leggera/Massima gratis o sblocca Pro.';

  @override
  String get mergeSplitScreenTitle => 'Unisci, dividi e organizza';

  @override
  String get tabMergePdfs => 'Unisci PDF';

  @override
  String get tabSplitOrganize => 'Dividi e organizza';

  @override
  String get mergeAddPdfsButton => 'Aggiungi PDF';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount PDF',
      one: '1 PDF',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pageCount,
      locale: localeName,
      other: '$pageCount pagine totali',
      one: '1 pagina totale',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'Unisci file PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Aggiungi almeno 2 file PDF per riordinarli e unirli.';

  @override
  String get rangeInputHint => 'Intervallo pagine (es. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Seleziona';

  @override
  String get rangeExtractKeepAction => 'Estrai intervallo';

  @override
  String get rangeErrorInvalid =>
      'Inserisci pagine valide entro i limiti del documento.';

  @override
  String get organizeSelectAll => 'Seleziona tutto';

  @override
  String get organizeRotateSelected => 'Ruota di 90°';

  @override
  String get organizeDeleteSelected => 'Elimina selezione';

  @override
  String get organizeResetOriginal => 'Ripristina';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esporta PDF ($count pagine)',
      one: 'Esporta PDF (1 pagina)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF in immagini';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Veloce)';

  @override
  String get dpi300Label => '300 DPI (Stampa)';

  @override
  String get exportAllPagesToggle => 'Esporta tutte le pagine';

  @override
  String get convertToImagesCta => 'Converti in immagini';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count immagini',
      one: '1 immagine',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Salva in Foto';

  @override
  String get exportZipCta => 'Esporta .ZIP';

  @override
  String get shareImagesCta => 'Condividi immagini';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count immagini salvate in Foto',
      one: '1 immagine salvata in Foto',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'I timbri elettronici giapponesi Hanko (Maruin, datario e Kakuin) fanno parte di Offline Pro. Le firme autografe sono incluse nel piano gratuito.';

  @override
  String get quotaPasswordProBanner =>
      'La protezione e rimozione password PDF AES fa parte di Offline Pro.';

  @override
  String get quotaVaultProBanner =>
      'La Cassaforte privata biometrica fa parte di Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Firma e timbro';

  @override
  String get addSignatureButton => '+ Firma a mano';

  @override
  String get addHankoButton => '+ Timbro Hanko';

  @override
  String get savedStampsButton => 'Salvati';

  @override
  String get noSavedStampsEmpty => 'Nessuna firma o timbro salvato finora.';

  @override
  String get saveToStampsToggle => 'Salva per riutilizzare';

  @override
  String get defaultSignatureStampLabel => 'Firma';

  @override
  String get signaturePadTitle => 'Traccia firma autografa';

  @override
  String get inkColorBlack => 'Nero';

  @override
  String get inkColorNavy => 'Blu scuro';

  @override
  String get inkColorVermilion => 'Vermiglio';

  @override
  String get nibWeightFine => 'Fine';

  @override
  String get nibWeightMedium => 'Medio';

  @override
  String get nibWeightBold => 'Spesso';

  @override
  String get actionUndo => 'Annulla';

  @override
  String get actionClear => 'Cancella';

  @override
  String get placeOnDocumentButton => 'Posiziona sulla pagina';

  @override
  String pageChipLabel(int page) {
    return 'Pag. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'Pag. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Crea timbro giapponese Hanko';

  @override
  String get hankoTextFieldLabel => 'Testo timbro (1–4 caratteri)';

  @override
  String get hankoTopBandLabel => 'Fascia superiore (Reparto / Ruolo)';

  @override
  String get hankoBottomBandLabel => 'Fascia inferiore (Nome / Visto)';

  @override
  String get hankoSquareTextLabel => 'Testo timbro quadrato';

  @override
  String get hankoCalendarGregorian => 'AAAA.MM.GG';

  @override
  String get hankoCalendarReiwa => 'Era Reiwa';

  @override
  String get hankoPickDateButton => 'Cambia data';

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
  String get stampScaleSmaller => 'Dimensione −';

  @override
  String get stampScaleLarger => 'Dimensione +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Duplica';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Applica e salva PDF ($count elementi)',
      one: 'Applica e salva PDF (1 elemento)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'Blocco password PDF';

  @override
  String get tabLockPdf => 'Blocca PDF (AES)';

  @override
  String get tabUnlockPdf => 'Sblocca PDF';

  @override
  String get openPasswordLabel => 'Password di apertura (obbligatoria)';

  @override
  String get confirmOpenPasswordLabel => 'Conferma password di apertura';

  @override
  String get ownerPasswordOptionalLabel => 'Password permessi (facoltativa)';

  @override
  String get currentPdfPasswordLabel => 'Password attuale del PDF';

  @override
  String get offlineAesReminder =>
      'Crittografia AES 100% offline • Le password non vengono mai caricate né salvate; conservala al sicuro.';

  @override
  String get passwordMismatchError => 'Le password non coincidono.';

  @override
  String get passwordEmptyError => 'Inserisci una password.';

  @override
  String get lockPdfCta => 'Cripta e blocca PDF';

  @override
  String get unlockPdfCta => 'Sblocca e rimuovi password';

  @override
  String get vaultUnlockedTitle => 'Cassaforte privata (Sbloccata)';

  @override
  String get vaultAutoLockNotice => 'Blocco automatico immediato in background';

  @override
  String get vaultLockNowTooltip => 'Blocca ora';

  @override
  String get vaultAddFromLibraryButton => '+ Aggiungi PDF in Cassaforte';

  @override
  String get vaultEmptyUnlocked =>
      'La tua Cassaforte privata è vuota. Sposta qui i PDF riservati per nasconderli dalla Libreria.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Biometria o blocco schermo non configurati su questo dispositivo. Attivali prima nelle Impostazioni di sistema.';

  @override
  String get vaultAuthFailedError => 'Autenticazione annullata o non riuscita.';

  @override
  String get vaultAuthReason =>
      'Autenticati per sbloccare la tua Cassaforte privata offline';

  @override
  String get onboardingSkipButton => 'Salta';

  @override
  String get onboardingNextButton => 'Avanti';

  @override
  String get onboardingStartButton => 'Inizia';

  @override
  String get onboardingSlide1Title => 'Scansiona e converti 100% offline';

  @override
  String get onboardingSlide1Body =>
      'Trasforma scansioni, foto e file HEIC in PDF nitidi e senza filigrana sul dispositivo, senza caricamenti cloud.';

  @override
  String get onboardingSlide2Title => 'Compressione smart < 2 MB';

  @override
  String get onboardingSlide2Body =>
      'Riduci PDF pesanti per portali pubblici e candidature, oppure unisci, dividi e ruota le pagine in pochi secondi.';

  @override
  String get onboardingSlide3Title => 'Firma, timbri e Cassaforte Privata';

  @override
  String get onboardingSlide3Body =>
      'Aggiungi firme autografe, crittografia con password AES e protezione biometrica nella Cassaforte Privata.';

  @override
  String get onboardingPaperPrompt => 'Formato carta predefinito';

  @override
  String get celebrationSaveToDeviceCta => 'Salva copia sul dispositivo';

  @override
  String get celebrationSavedToDeviceToast =>
      'Copia del PDF salvata sul dispositivo.';

  @override
  String get celebrationRenameTooltip => 'Rinomina PDF';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Seleziona tutto';

  @override
  String get libraryClearSelectionTooltip => 'Annulla selezione';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $count PDF?',
      one: 'Eliminare 1 PDF?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'I PDF selezionati verranno rimossi definitivamente dalla libreria offline.';

  @override
  String get settingsReplayOnboardingButton => 'Rivedi guida iniziale';

  @override
  String get proSubtitle =>
      '100% offline • Zero cloud • Nessuna filigrana su Gratis e Pro';

  @override
  String get proActiveBadge => 'Pro Attivo';

  @override
  String get proActiveSubtitle =>
      'Tutti gli strumenti PDF offline, timbri, crittografia AES, Cassaforte e modalità senza pubblicità sono attivi.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Pagine illimitate, compressione < 2 MB, timbri Hanko, blocco AES, Cassaforte e 0 pubblicità.';

  @override
  String get proBenefitUnlimitedPages =>
      'Pagine ed esportazioni PDF giornaliere illimitate';

  @override
  String get proBenefitPortalCompression =>
      'Compressione smart < 2 MB per portali e PEC';

  @override
  String get proBenefitHankoSuite =>
      'Suite di 3 timbri Hanko (Tondo, Data e Quadrato)';

  @override
  String get proBenefitAesPassword =>
      'Blocco e sblocco PDF con password AES offline';

  @override
  String get proBenefitPrivateVault =>
      'Cassaforte privata protetta da biometria';

  @override
  String get proBenefitAdFree => 'Studio 100% senza pubblicità';

  @override
  String get proBestValueBadge => 'Più conveniente';

  @override
  String get proYearlySubtitle => 'Fatturazione annuale • Risparmi il 58%';

  @override
  String get proLifetimeSubtitle =>
      'Acquisto unico a vita • Nessun rinnovo automatico';

  @override
  String get proMonthlySubtitle =>
      'Piano mensile flessibile • Disdici quando vuoi';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mese';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / anno';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Continua — $price';
  }

  @override
  String get proProcessingLabel => 'Elaborazione…';

  @override
  String get proPurchaseRestoredToast => 'Acquisti Pro ripristinati.';

  @override
  String get proNoPurchasesFoundToast =>
      'Nessun acquisto Pro precedente trovato su questo account.';

  @override
  String get proPurchaseErrorToast =>
      'Impossibile completare l’acquisto. Riprova.';

  @override
  String get proApple312ComplianceNotice =>
      'Gli abbonamenti si rinnovano automaticamente salvo disdetta almeno 24 ore prima della fine del periodo corrente. L’addebito per il rinnovo avviene entro le 24 ore precedenti la scadenza. Gestisci o annulla in qualsiasi momento dalle impostazioni dell’account dello store. Il piano A vita è un acquisto singolo non ricorrente.';

  @override
  String get privacyPolicyTitle => 'Informativa sulla privacy';

  @override
  String get termsOfUseTitle => 'Termini di utilizzo';
}
