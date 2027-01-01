// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Convertisseur PDF & Signature';

  @override
  String get studioSubtitle => 'Studio documentaire de précision hors ligne';

  @override
  String get offlinePrivacyBadge => '100 % hors ligne • Aucun envoi cloud';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get navVault => 'Coffre';

  @override
  String get navSettings => 'Réglages';

  @override
  String get sectionCoreTools => 'Outils PDF';

  @override
  String get sectionSecurityAndVault => 'Sécurité et sceaux';

  @override
  String get toolPhotoToPdfTitle => 'Photo en PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Convertir HEIC, JPG et PNG par lot';

  @override
  String get toolCameraScanTitle => 'Scanner caméra';

  @override
  String get toolCameraScanSubtitle => 'Recadrage auto et filtres N&B nets';

  @override
  String get toolCompressPdfTitle => 'Compresser PDF';

  @override
  String get toolCompressPdfSubtitle => 'Réduire sous 2 Mo pour les portails';

  @override
  String get toolMergeSplitTitle => 'Fusionner et trier';

  @override
  String get toolMergeSplitSubtitle => 'Combiner, diviser, trier et pivoter';

  @override
  String get toolPdfToImageTitle => 'PDF en images';

  @override
  String get toolPdfToImageSubtitle => 'JPG ou PNG à 150 / 300 DPI en ZIP';

  @override
  String get toolHankoSignTitle => 'Signature et sceau';

  @override
  String get toolHankoSignSubtitle =>
      'Signature vectorielle et tampons vermillon';

  @override
  String get toolPasswordLockTitle => 'Mot de passe';

  @override
  String get toolPasswordLockSubtitle => 'Chiffrement PDF AES local hors ligne';

  @override
  String get toolPrivateVaultTitle => 'Coffre-fort privé';

  @override
  String get toolPrivateVaultSubtitle =>
      'Dossier local verrouillé par biométrie';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'Lettre US';

  @override
  String get paperFitImage => 'Adapter à l’image';

  @override
  String defaultPaperBadge(String paper) {
    return 'Format par défaut : $paper';
  }

  @override
  String get compressionLightTitle => 'Légère (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Qualité d’impression nette et gain modéré';

  @override
  String get compressionBalancedTitle => 'Équilibrée (< 2 Mo portails)';

  @override
  String get compressionBalancedSubtitle =>
      'Idéale pour dossiers administratifs, visas et CV';

  @override
  String get compressionMaxTitle => 'Maximale (~96 DPI)';

  @override
  String get compressionMaxSubtitle =>
      'Taille minimale pour e-mails et messageries';

  @override
  String get compressionBeforeLabel => 'Avant';

  @override
  String get compressionAfterLabel => 'Après';

  @override
  String compressionSavedPercent(String percent) {
    return '−$percent %';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after ($percent % gagnés)';
  }

  @override
  String get hankoStyleMaruin => 'Sceau rond (Maruin)';

  @override
  String get hankoStyleHizukein => 'Tampon dateur (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Sceau carré (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Les sceaux électroniques visuels créés ici sont destinés à la gestion documentaire courante et ne constituent pas des certificats qualifiés délivrés par une autorité de certification.';

  @override
  String get proTitle => 'Passer à Offline Pro illimité';

  @override
  String get proZeroWatermarkBadge =>
      'Aucun filigrane — même avec l’offre gratuite';

  @override
  String get proPlanMonthlyTitle => 'Mensuel';

  @override
  String get proPlanYearlyTitle => 'Annuel';

  @override
  String get proPlanLifetimeTitle => 'À vie';

  @override
  String get proPlanLifetimeLabel => 'Achat unique';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get settingsLegalSectionTitle => 'À propos et mentions légales';

  @override
  String get settingsPublisherLabel => 'Éditeur';

  @override
  String get settingsSupportEmailLabel => 'Assistance';

  @override
  String get settingsOfflineGuarantee =>
      'Toutes les conversions, compressions et signatures PDF s’exécutent à 100 % localement sur votre appareil.';

  @override
  String get themeLightLabel => 'Clair';

  @override
  String get themeDarkLabel => 'Sombre';

  @override
  String get themeSystemLabel => 'Système';

  @override
  String get languageSelectorLabel => 'Langue';

  @override
  String get foundationReadyBanner => 'Moteur PDF natif hors ligne prêt';

  @override
  String get importPdfButton => 'Importer un PDF';

  @override
  String get recentDocumentsTitle => 'Documents récents';

  @override
  String get viewAllLibraryButton => 'Tout voir';

  @override
  String get emptyRecentTitle => 'Aucun PDF dans votre studio';

  @override
  String get emptyRecentSubtitle =>
      'Importez un PDF ou lancez Scanner caméra ou Photo en PDF ci-dessus — 100 % hors ligne.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: '0 page',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Verrouillé';

  @override
  String get librarySearchHint => 'Rechercher un PDF par titre…';

  @override
  String get filterAllLabel => 'Tous';

  @override
  String get filterFavoritesLabel => 'Favoris';

  @override
  String get newFolderButton => '+ Nouveau dossier';

  @override
  String get newFolderDialogTitle => 'Nouveau dossier';

  @override
  String get renameFolderDialogTitle => 'Renommer le dossier';

  @override
  String get deleteFolderDialogTitle => 'Supprimer le dossier ?';

  @override
  String get deleteFolderDialogBody =>
      'Les documents de ce dossier seront conservés en toute sécurité dans votre Bibliothèque.';

  @override
  String get folderNameHint => 'Nom du dossier';

  @override
  String get noFolderUnassigned => 'Aucun dossier (Bibliothèque)';

  @override
  String get sortRecentLabel => 'Récents';

  @override
  String get sortNameAscLabel => 'Nom A–Z';

  @override
  String get sortSizeDescLabel => 'Plus volumineux';

  @override
  String get emptyLibraryFilteredTitle => 'Aucun document correspondant';

  @override
  String get sourceImported => 'Importé';

  @override
  String get sourceCameraScan => 'Scan';

  @override
  String get sourcePhotoToPdf => 'Photo PDF';

  @override
  String get sourceCompressed => 'Compressé';

  @override
  String get sourceMerged => 'Fusionné';

  @override
  String get sourceOrganized => 'Organisé';

  @override
  String get sourceSignedHanko => 'Signé';

  @override
  String get sourcePasswordLocked => 'Chiffré AES';

  @override
  String get sourcePasswordUnlocked => 'Déverrouillé';

  @override
  String get actionOpen => 'Ouvrir';

  @override
  String get actionShare => 'Partager';

  @override
  String get actionRename => 'Renommer';

  @override
  String get actionMoveToFolder => 'Déplacer dans un dossier';

  @override
  String get actionMoveToVault => 'Déplacer dans le Coffre-fort';

  @override
  String get actionRemoveFromVault => 'Rétablir dans la Bibliothèque';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionCreate => 'Créer';

  @override
  String get renameDocumentDialogTitle => 'Renommer le PDF';

  @override
  String get deleteDocumentDialogTitle => 'Supprimer définitivement ce PDF ?';

  @override
  String get deleteDocumentDialogBody =>
      'Cette action supprime la copie locale du PDF du stockage de l’application.';

  @override
  String get movedToVaultNotice => 'Déplacé dans le Coffre-fort privé';

  @override
  String get viewerEncryptedTitle => 'PDF protégé par mot de passe';

  @override
  String get viewerEncryptedSubtitle =>
      'Saisissez le mot de passe pour afficher les pages localement en mémoire. Il n’est jamais enregistré.';

  @override
  String get viewerPasswordHint => 'Mot de passe du document';

  @override
  String get viewerUnlockButton => 'Déverrouiller et lire';

  @override
  String get viewerInvalidPasswordError =>
      'Mot de passe incorrect. Veuillez réessayer.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner =>
      'PDF externe ouvert — Outils rapides :';

  @override
  String get viewerDismissBanner => 'Fermer';

  @override
  String get vaultGateTitle => 'Coffre-fort biométrique';

  @override
  String get vaultGateSubtitle =>
      'Les PDF confidentiels placés dans le Coffre-fort restent masqués des Récents et de la Bibliothèque jusqu’au déverrouillage biométrique.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF protégés dans le Coffre',
      one: '1 PDF protégé dans le Coffre',
      zero: '0 PDF protégé dans le Coffre',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Déverrouiller le Coffre-fort';

  @override
  String get vaultPhaseReadyNote => 'Bouclier biométrique local actif.';

  @override
  String get settingsAppearanceSection => 'Apparence et langue';

  @override
  String get settingsPaperSection => 'Format de papier par défaut';

  @override
  String get settingsPaperAutoNote =>
      'Adapté automatiquement à votre région (A4 international, Lettre US) ou personnalisable ci-dessous.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Auto ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Espace studio hors ligne';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'PDF sélectionné : $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Prêt à traiter vos fichiers localement hors ligne.';

  @override
  String get scanIntakeCameraTitle => 'Numérisation caméra intelligente';

  @override
  String get scanIntakeCameraSubtitle =>
      'Détection automatique des bords et netteté';

  @override
  String get scanIntakeGalleryTitle => 'Photothèque et HEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'Sélection par lot de photos JPG, PNG et HEIC';

  @override
  String get scanIntakeFilesTitle => 'Parcourir les fichiers image';

  @override
  String get scanIntakeFilesSubtitle =>
      'Importer des fichiers HEIC, PNG ou JPG';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterCrispBw => 'N&B net';

  @override
  String get filterMagicContrast => 'Contraste auto';

  @override
  String get filterGrayscale => 'Niveaux de gris';

  @override
  String get filterApplyToAll => 'Appliquer le filtre à toutes les pages';

  @override
  String get cropEditorTitle => 'Perspective et filtre';

  @override
  String get cropResetFullPage => 'Page entière';

  @override
  String get cropRotate90 => 'Pivoter 90°';

  @override
  String get cropApplyButton => 'Appliquer';

  @override
  String get cropBadgeAdjusted => 'Recadré';

  @override
  String get pageMoveLeftTooltip => 'Déplacer avant';

  @override
  String get pageMoveRightTooltip => 'Déplacer après';

  @override
  String get pageCropFilterAction => 'Recadrer';

  @override
  String get addMorePagesButton => 'Ajouter des pages';

  @override
  String get clearAllPagesButton => 'Tout effacer';

  @override
  String get marginPresetLabel => 'Marges';

  @override
  String get marginNone => 'Sans marge';

  @override
  String get marginCompact => 'Étroite';

  @override
  String get marginStandard => 'Standard';

  @override
  String get outputFileNameLabel => 'Nom du fichier PDF';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Créer le PDF ($count pages)',
      one: 'Créer le PDF (1 page)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Création du PDF hors ligne…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Offre gratuite : jusqu’à $limit pages par PDF (sans filigrane). Passez à Pro pour un nombre illimité.';
  }

  @override
  String get upgradeToProShort => 'Passer à Pro';

  @override
  String get celebrationHeadline => 'PDF prêt • Sans filigrane';

  @override
  String get celebrationStoredLocallyPill =>
      'Sans filigrane • Enregistré localement';

  @override
  String get celebrationSharePdfCta => 'Partager le PDF';

  @override
  String get celebrationOpenViewerCta => 'Ouvrir le document';

  @override
  String get celebrationDoneCta => 'Terminé';

  @override
  String get pickerSelectPdfTitle => 'Sélectionner un document PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'Choisissez depuis votre Bibliothèque locale ou parcourez vos fichiers.';

  @override
  String get pickerChooseFromLibrary => 'Depuis la Bibliothèque';

  @override
  String get pickerBrowseDeviceFiles => 'Parcourir les fichiers';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Déverrouillé)';
  }

  @override
  String get changePdfButton => 'Modifier';

  @override
  String get compressorScreenTitle => 'Compresser un PDF';

  @override
  String get compressorCtaButton => 'Compresser le PDF';

  @override
  String get compressingProgressLabel => 'Compression hors ligne…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Avant : $before → Après : $after ($percent % gagnés !)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 Mo • Prêt pour portails';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Résumé';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Exports gratuits du jour : $remaining sur $total restants (sans filigrane)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Vous avez utilisé vos 2 exports gratuits du jour. Passez à Pro pour compresser, fusionner et signer en illimité.';

  @override
  String get quotaProPortalTierBanner =>
      'Le mode < 2 Mo pour portails administratifs est réservé à Pro. Choisissez Légère/Maximale ou passez à Pro.';

  @override
  String get mergeSplitScreenTitle => 'Fusionner, diviser et trier';

  @override
  String get tabMergePdfs => 'Fusionner';

  @override
  String get tabSplitOrganize => 'Diviser et trier';

  @override
  String get mergeAddPdfsButton => 'Ajouter des PDF';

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
      other: '$pageCount pages au total',
      one: '1 page au total',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'Fusionner les PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Ajoutez au moins 2 fichiers PDF pour les réorganiser et les fusionner.';

  @override
  String get rangeInputHint => 'Plage de pages (ex. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Sélectionner';

  @override
  String get rangeExtractKeepAction => 'Extraire la plage';

  @override
  String get rangeErrorInvalid =>
      'Saisissez des numéros de page valides dans les limites du document.';

  @override
  String get organizeSelectAll => 'Tout sélectionner';

  @override
  String get organizeRotateSelected => 'Pivoter de 90°';

  @override
  String get organizeDeleteSelected => 'Supprimer la sélection';

  @override
  String get organizeResetOriginal => 'Réinitialiser';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exporter le PDF ($count pages)',
      one: 'Exporter le PDF (1 page)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF en images';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Rapide)';

  @override
  String get dpi300Label => '300 DPI (Impression)';

  @override
  String get exportAllPagesToggle => 'Exporter toutes les pages';

  @override
  String get convertToImagesCta => 'Convertir en images';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Enregistrer dans Photos';

  @override
  String get exportZipCta => 'Exporter en .ZIP';

  @override
  String get shareImagesCta => 'Partager les images';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images enregistrées dans Photos',
      one: '1 image enregistrée dans Photos',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Les sceaux électroniques japonais Hanko (Maruin, dateur et Kakuin) font partie d’Offline Pro. Les signatures manuscrites sont incluses dans l’offre gratuite.';

  @override
  String get quotaPasswordProBanner =>
      'Le verrouillage et déverrouillage PDF par mot de passe AES fait partie d’Offline Pro.';

  @override
  String get quotaVaultProBanner =>
      'Le Coffre-fort privé biométrique fait partie d’Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Signature et sceau';

  @override
  String get addSignatureButton => '+ Signer';

  @override
  String get addHankoButton => '+ Sceau Hanko';

  @override
  String get savedStampsButton => 'Enregistrés';

  @override
  String get noSavedStampsEmpty =>
      'Aucune signature ni sceau enregistré pour le moment.';

  @override
  String get saveToStampsToggle => 'Enregistrer pour réutiliser';

  @override
  String get defaultSignatureStampLabel => 'Signature';

  @override
  String get signaturePadTitle => 'Tracer une signature';

  @override
  String get inkColorBlack => 'Noir';

  @override
  String get inkColorNavy => 'Bleu marine';

  @override
  String get inkColorVermilion => 'Vermillon';

  @override
  String get nibWeightFine => 'Fin';

  @override
  String get nibWeightMedium => 'Moyen';

  @override
  String get nibWeightBold => 'Épais';

  @override
  String get actionUndo => 'Annuler';

  @override
  String get actionClear => 'Effacer';

  @override
  String get placeOnDocumentButton => 'Placer sur la page';

  @override
  String pageChipLabel(int page) {
    return 'P. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'P. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Créer un sceau japonais Hanko';

  @override
  String get hankoTextFieldLabel => 'Texte du sceau (1–4 caractères)';

  @override
  String get hankoTopBandLabel => 'Bande supérieure (Service / Titre)';

  @override
  String get hankoBottomBandLabel => 'Bande inférieure (Nom / Visa)';

  @override
  String get hankoSquareTextLabel => 'Texte du sceau carré';

  @override
  String get hankoCalendarGregorian => 'AAAA.MM.JJ';

  @override
  String get hankoCalendarReiwa => 'Ère Reiwa';

  @override
  String get hankoPickDateButton => 'Changer la date';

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
  String get stampScaleSmaller => 'Taille −';

  @override
  String get stampScaleLarger => 'Taille +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Dupliquer';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Appliquer et enregistrer ($count éléments)',
      one: 'Appliquer et enregistrer (1 élément)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'Protection PDF par mot de passe';

  @override
  String get tabLockPdf => 'Verrouiller (AES)';

  @override
  String get tabUnlockPdf => 'Déverrouiller';

  @override
  String get openPasswordLabel => 'Mot de passe d’ouverture (requis)';

  @override
  String get confirmOpenPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get ownerPasswordOptionalLabel =>
      'Mot de passe de permissions (facultatif)';

  @override
  String get currentPdfPasswordLabel => 'Mot de passe actuel du PDF';

  @override
  String get offlineAesReminder =>
      'Chiffrement AES 100 % hors ligne • Aucun mot de passe n’est envoyé ni stocké ; conservez-le précieusement.';

  @override
  String get passwordMismatchError => 'Les mots de passe ne correspondent pas.';

  @override
  String get passwordEmptyError => 'Veuillez saisir un mot de passe.';

  @override
  String get lockPdfCta => 'Chiffrer et verrouiller';

  @override
  String get unlockPdfCta => 'Supprimer le mot de passe';

  @override
  String get vaultUnlockedTitle => 'Coffre-fort privé (Ouvert)';

  @override
  String get vaultAutoLockNotice =>
      'Verrouillage immédiat dès le passage en arrière-plan';

  @override
  String get vaultLockNowTooltip => 'Verrouiller maintenant';

  @override
  String get vaultAddFromLibraryButton => '+ Ajouter un PDF au Coffre';

  @override
  String get vaultEmptyUnlocked =>
      'Votre Coffre-fort privé est vide. Déplacez-y vos PDF confidentiels pour les masquer de la Bibliothèque.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Aucune biométrie ni verrouillage d’écran n’est configuré sur cet appareil. Activez-le dans Réglages.';

  @override
  String get vaultAuthFailedError => 'Authentification annulée ou échouée.';

  @override
  String get vaultAuthReason =>
      'Authentifiez-vous pour déverrouiller votre Coffre-fort privé';

  @override
  String get onboardingSkipButton => 'Passer';

  @override
  String get onboardingNextButton => 'Suivant';

  @override
  String get onboardingStartButton => 'Démarrer';

  @override
  String get onboardingSlide1Title =>
      'Numérisez et convertissez 100 % hors ligne';

  @override
  String get onboardingSlide1Body =>
      'Transformez vos scans, photos et fichiers HEIC en PDF nets et sans filigrane sur votre appareil — zéro envoi cloud.';

  @override
  String get onboardingSlide2Title => 'Compression intelligente < 2 Mo';

  @override
  String get onboardingSlide2Body =>
      'Allégez vos PDF pour les portails administratifs et RH, ou fusionnez, divisez et pivotez vos pages en quelques secondes.';

  @override
  String get onboardingSlide3Title => 'Signature, sceaux et Coffre privé';

  @override
  String get onboardingSlide3Body =>
      'Signez vos documents, chiffrez-les par mot de passe AES et protégez vos PDF confidentiels par biométrie.';

  @override
  String get onboardingPaperPrompt => 'Format de papier par défaut';

  @override
  String get celebrationSaveToDeviceCta => 'Enregistrer sur l’appareil';

  @override
  String get celebrationSavedToDeviceToast =>
      'Copie du PDF enregistrée sur votre appareil.';

  @override
  String get celebrationRenameTooltip => 'Renommer le PDF';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Tout sélectionner';

  @override
  String get libraryClearSelectionTooltip => 'Désélectionner';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count PDF ?',
      one: 'Supprimer 1 PDF ?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Les fichiers PDF sélectionnés seront définitivement supprimés de votre bibliothèque hors ligne.';

  @override
  String get settingsReplayOnboardingButton => 'Revoir la présentation';

  @override
  String get proSubtitle =>
      '100 % hors ligne • Zéro cloud • Zéro filigrane en Gratuit et Pro';

  @override
  String get proActiveBadge => 'Pro Activé';

  @override
  String get proActiveSubtitle =>
      'Tous les outils PDF hors ligne, sceaux, chiffrement AES, Coffre privé et mode sans publicité sont actifs.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Pages illimitées, compression < 2 Mo, sceaux Hanko, verrou AES, Coffre privé et 0 pub.';

  @override
  String get proBenefitUnlimitedPages =>
      'Pages et exports PDF quotidiens illimités';

  @override
  String get proBenefitPortalCompression =>
      'Compression intelligente < 2 Mo pour portails';

  @override
  String get proBenefitHankoSuite =>
      'Suite de 3 sceaux Hanko (Rond, Date et Carré)';

  @override
  String get proBenefitAesPassword =>
      'Verrouillage et déverrouillage PDF AES hors ligne';

  @override
  String get proBenefitPrivateVault => 'Coffre privé protégé par biométrie';

  @override
  String get proBenefitAdFree => 'Studio 100 % sans publicité';

  @override
  String get proBestValueBadge => 'Meilleure offre';

  @override
  String get proYearlySubtitle => 'Facturé annuellement • Économisez 58 %';

  @override
  String get proLifetimeSubtitle =>
      'Achat unique à vie • Aucun prélèvement récurrent';

  @override
  String get proMonthlySubtitle => 'Mensuel flexible • Annulable à tout moment';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mois';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / an';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Continuer — $price';
  }

  @override
  String get proProcessingLabel => 'Traitement…';

  @override
  String get proPurchaseRestoredToast => 'Achats Pro restaurés.';

  @override
  String get proNoPurchasesFoundToast =>
      'Aucun achat Pro précédent trouvé sur ce compte.';

  @override
  String get proPurchaseErrorToast =>
      'L’achat n’a pas pu être finalisé. Veuillez réessayer.';

  @override
  String get proApple312ComplianceNotice =>
      'Les abonnements sont renouvelés automatiquement sauf résiliation au moins 24 heures avant la fin de la période en cours. Votre compte est débité dans les 24 heures précédant la fin de la période. Gérez ou résiliez à tout moment dans les réglages de votre compte store. L’offre À vie est un achat unique sans renouvellement.';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get termsOfUseTitle => 'Conditions d’utilisation';
}
