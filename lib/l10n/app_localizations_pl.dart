// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Konwerter PDF i Podpis';

  @override
  String get studioSubtitle => 'Precyzyjne studio dokumentów 100% offline';

  @override
  String get offlinePrivacyBadge => '100% offline • Zero wysyłania do chmury';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Biblioteka';

  @override
  String get navVault => 'Sejf';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get sectionCoreTools => 'Narzędzia PDF';

  @override
  String get sectionSecurityAndVault => 'Ochrona i pieczęcie';

  @override
  String get toolPhotoToPdfTitle => 'Zdjęcia do PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Seryjna konwersja HEIC, JPG i PNG';

  @override
  String get toolCameraScanTitle => 'Skaner aparatu';

  @override
  String get toolCameraScanSubtitle => 'Auto-kadrowanie i wyraźne filtry cz-b';

  @override
  String get toolCompressPdfTitle => 'Kompresuj PDF';

  @override
  String get toolCompressPdfSubtitle => 'Zmniejsz poniżej 2 MB do portali';

  @override
  String get toolMergeSplitTitle => 'Połącz i uporządkuj';

  @override
  String get toolMergeSplitSubtitle => 'Scalanie, dzielenie, kolejność i obrót';

  @override
  String get toolPdfToImageTitle => 'PDF na obrazy';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI JPG lub PNG (ZIP)';

  @override
  String get toolHankoSignTitle => 'Podpis i pieczęć';

  @override
  String get toolHankoSignSubtitle => 'Wektorowy podpis i czerwone stemple';

  @override
  String get toolPasswordLockTitle => 'Blokada hasłem';

  @override
  String get toolPasswordLockSubtitle => 'Lokalne szyfrowanie PDF AES offline';

  @override
  String get toolPrivateVaultTitle => 'Prywatny Sejf';

  @override
  String get toolPrivateVaultSubtitle => 'Folder lokalny chroniony biometrią';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'Dopasuj do obrazu';

  @override
  String defaultPaperBadge(String paper) {
    return 'Domyślny papier: $paper';
  }

  @override
  String get compressionLightTitle => 'Lekka (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Wysoka ostrość druku przy umiarkowanej oszczędności';

  @override
  String get compressionBalancedTitle => 'Zrównoważona (< 2 MB portale)';

  @override
  String get compressionBalancedSubtitle =>
      'Idealna do urzędów (ePUAP), rekrutacji i wiz';

  @override
  String get compressionMaxTitle => 'Maksymalna (~96 DPI)';

  @override
  String get compressionMaxSubtitle =>
      'Najmniejszy rozmiar do e-maili i komunikatorów';

  @override
  String get compressionBeforeLabel => 'Przed';

  @override
  String get compressionAfterLabel => 'Po';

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
  String get hankoStyleMaruin => 'Pieczęć okrągła (Maruin)';

  @override
  String get hankoStyleHizukein => 'Datownik (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Pieczęć kwadratowa (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Tworzone tutaj wizualne pieczęcie elektroniczne służą do codziennego obiegu dokumentów i nie stanowią kwalifikowanych certyfikatów podpisu elektronicznego.';

  @override
  String get proTitle => 'Odblokuj nielimitowane Offline Pro';

  @override
  String get proZeroWatermarkBadge =>
      'Zero znaków wodnych — nawet w planie darmowym';

  @override
  String get proPlanMonthlyTitle => 'Miesięczny';

  @override
  String get proPlanYearlyTitle => 'Roczny';

  @override
  String get proPlanLifetimeTitle => 'Dożywotni';

  @override
  String get proPlanLifetimeLabel => 'Zakup jednorazowy';

  @override
  String get restorePurchases => 'Przywróć zakupy';

  @override
  String get settingsLegalSectionTitle => 'O aplikacji i informacje prawne';

  @override
  String get settingsPublisherLabel => 'Wydawca';

  @override
  String get settingsSupportEmailLabel => 'Wsparcie';

  @override
  String get settingsOfflineGuarantee =>
      'Cała konwersja, kompresja i podpisywanie plików PDF odbywa się w 100% lokalnie na Twoim urządzeniu.';

  @override
  String get themeLightLabel => 'Jasny';

  @override
  String get themeDarkLabel => 'Ciemny';

  @override
  String get themeSystemLabel => 'Systemowy';

  @override
  String get languageSelectorLabel => 'Język';

  @override
  String get foundationReadyBanner => 'Lokalny silnik PDF offline gotowy';

  @override
  String get importPdfButton => 'Importuj PDF';

  @override
  String get recentDocumentsTitle => 'Ostatnie dokumenty';

  @override
  String get viewAllLibraryButton => 'Pokaż wszystkie';

  @override
  String get emptyRecentTitle => 'Brak plików PDF w Twoim studiu';

  @override
  String get emptyRecentSubtitle =>
      'Zaimportuj plik PDF lub uruchom Skaner aparatu albo Zdjęcia do PDF powyżej — 100% offline.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strony',
      many: '$count stron',
      few: '$count strony',
      one: '1 strona',
      zero: '0 stron',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Chroniony';

  @override
  String get librarySearchHint => 'Szukaj PDF po tytule…';

  @override
  String get filterAllLabel => 'Wszystkie';

  @override
  String get filterFavoritesLabel => 'Ulubione';

  @override
  String get newFolderButton => '+ Nowy folder';

  @override
  String get newFolderDialogTitle => 'Nowy folder';

  @override
  String get renameFolderDialogTitle => 'Zmień nazwę folderu';

  @override
  String get deleteFolderDialogTitle => 'Usunąć folder?';

  @override
  String get deleteFolderDialogBody =>
      'Dokumenty znajdujące się w tym folderze pozostaną bezpiecznie w Bibliotece.';

  @override
  String get folderNameHint => 'Nazwa folderu';

  @override
  String get noFolderUnassigned => 'Bez folderu (Cała Biblioteka)';

  @override
  String get sortRecentLabel => 'Najnowsze';

  @override
  String get sortNameAscLabel => 'Nazwa A–Z';

  @override
  String get sortSizeDescLabel => 'Największe';

  @override
  String get emptyLibraryFilteredTitle => 'Brak pasujących dokumentów';

  @override
  String get sourceImported => 'Zaimportowano';

  @override
  String get sourceCameraScan => 'Skan';

  @override
  String get sourcePhotoToPdf => 'Foto PDF';

  @override
  String get sourceCompressed => 'Skompresowano';

  @override
  String get sourceMerged => 'Połączono';

  @override
  String get sourceOrganized => 'Uporządkowano';

  @override
  String get sourceSignedHanko => 'Podpisano';

  @override
  String get sourcePasswordLocked => 'Zaszyfrowano AES';

  @override
  String get sourcePasswordUnlocked => 'Odblokowano';

  @override
  String get actionOpen => 'Otwórz';

  @override
  String get actionShare => 'Udostępnij';

  @override
  String get actionRename => 'Zmień nazwę';

  @override
  String get actionMoveToFolder => 'Przenieś do folderu';

  @override
  String get actionMoveToVault => 'Przenieś do Sejfu';

  @override
  String get actionRemoveFromVault => 'Przywróć do Biblioteki';

  @override
  String get actionDelete => 'Usuń';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionSave => 'Zapisz';

  @override
  String get actionCreate => 'Utwórz';

  @override
  String get renameDocumentDialogTitle => 'Zmień nazwę pliku PDF';

  @override
  String get deleteDocumentDialogTitle => 'Usunąć plik PDF na stałe?';

  @override
  String get deleteDocumentDialogBody =>
      'Spowoduje to usunięcie lokalnej kopii pliku PDF z pamięci aplikacji.';

  @override
  String get movedToVaultNotice => 'Przeniesiono do Prywatnego Sejfu';

  @override
  String get viewerEncryptedTitle => 'Plik PDF chroniony hasłem';

  @override
  String get viewerEncryptedSubtitle =>
      'Wprowadź hasło, aby wyświetlić strony lokalnie w pamięci RAM. Hasło nigdy nie jest zapisywane.';

  @override
  String get viewerPasswordHint => 'Hasło dokumentu';

  @override
  String get viewerUnlockButton => 'Odblokuj i otwórz';

  @override
  String get viewerInvalidPasswordError =>
      'Nieprawidłowe hasło. Spróbuj ponownie.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner =>
      'Otwarto zewnętrzny PDF — Szybkie narzędzia:';

  @override
  String get viewerDismissBanner => 'Zamknij';

  @override
  String get vaultGateTitle => 'Biometryczny Prywatny Sejf';

  @override
  String get vaultGateSubtitle =>
      'Poufne pliki PDF przeniesione do Sejfu są ukryte z Ostatnich i Biblioteki do czasu odblokowania odciskiem palca lub biometrią.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chronionego pliku PDF w Sejfie',
      many: '$count chronionych plików PDF w Sejfie',
      few: '$count chronione pliki PDF w Sejfie',
      one: '1 chroniony plik PDF w Sejfie',
      zero: '0 chronionych plików PDF w Sejfie',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Odblokuj Prywatny Sejf';

  @override
  String get vaultPhaseReadyNote => 'Lokalna ochrona biometryczna aktywna.';

  @override
  String get settingsAppearanceSection => 'Wygląd i język';

  @override
  String get settingsPaperSection => 'Domyślny format papieru PDF';

  @override
  String get settingsPaperAutoNote =>
      'Dobierany automatycznie według regionu (A4 międzynarodowy, US Letter dla angielskiego) lub wybierz poniżej.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Automatycznie ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Przestrzeń robocza offline';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'Wybrany PDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Gotowe do lokalnego przetwarzania plików offline.';

  @override
  String get scanIntakeCameraTitle => 'Inteligentny skan aparatem';

  @override
  String get scanIntakeCameraSubtitle =>
      'Automatyczne wykrywanie krawędzi i korekcja światła';

  @override
  String get scanIntakeGalleryTitle => 'Galeria zdjęć i HEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'Wybierz wiele zdjęć JPG, PNG i HEIC naraz';

  @override
  String get scanIntakeFilesTitle => 'Przeglądaj pliki obrazów';

  @override
  String get scanIntakeFilesSubtitle =>
      'Importuj pliki HEIC, PNG lub JPG z Plików';

  @override
  String get filterOriginal => 'Oryginał';

  @override
  String get filterCrispBw => 'Wyraźny cz-b';

  @override
  String get filterMagicContrast => 'Magiczny kontrast';

  @override
  String get filterGrayscale => 'Odcienie szarości';

  @override
  String get filterApplyToAll => 'Zastosuj filtr do wszystkich stron';

  @override
  String get cropEditorTitle => 'Perspektywa i filtr';

  @override
  String get cropResetFullPage => 'Cała strona';

  @override
  String get cropRotate90 => 'Obróć o 90°';

  @override
  String get cropApplyButton => 'Zastosuj';

  @override
  String get cropBadgeAdjusted => 'Przycięto';

  @override
  String get pageMoveLeftTooltip => 'Przesuń wcześniej';

  @override
  String get pageMoveRightTooltip => 'Przesuń później';

  @override
  String get pageCropFilterAction => 'Przytnij';

  @override
  String get addMorePagesButton => 'Dodaj strony';

  @override
  String get clearAllPagesButton => 'Wyczyść wszystko';

  @override
  String get marginPresetLabel => 'Marginesy';

  @override
  String get marginNone => 'Brak marginesu';

  @override
  String get marginCompact => 'Wąski';

  @override
  String get marginStandard => 'Standardowy';

  @override
  String get outputFileNameLabel => 'Nazwa pliku PDF';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utwórz PDF ($count strony)',
      many: 'Utwórz PDF ($count stron)',
      few: 'Utwórz PDF ($count strony)',
      one: 'Utwórz PDF (1 strona)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Tworzenie pliku PDF offline…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Plan darmowy: do $limit stron w pliku PDF (bez znaku wodnego). Odblokuj Pro, aby zyskać brak limitu stron.';
  }

  @override
  String get upgradeToProShort => 'Odblokuj Pro';

  @override
  String get celebrationHeadline => 'PDF gotowy • Bez znaku wodnego';

  @override
  String get celebrationStoredLocallyPill =>
      'Zero znaków wodnych • Zapisano lokalnie';

  @override
  String get celebrationSharePdfCta => 'Udostępnij PDF';

  @override
  String get celebrationOpenViewerCta => 'Otwórz dokument';

  @override
  String get celebrationDoneCta => 'Gotowe';

  @override
  String get pickerSelectPdfTitle => 'Wybierz dokument PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'Wybierz z lokalnej Biblioteki lub przeglądaj pliki urządzenia.';

  @override
  String get pickerChooseFromLibrary => 'Wybierz z Biblioteki';

  @override
  String get pickerBrowseDeviceFiles => 'Przeglądaj pliki';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Odblokowany)';
  }

  @override
  String get changePdfButton => 'Zmień';

  @override
  String get compressorScreenTitle => 'Kompresuj PDF';

  @override
  String get compressorCtaButton => 'Kompresuj PDF';

  @override
  String get compressingProgressLabel => 'Kompresowanie offline…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Przed: $before → Po: $after (−$percent%!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Gotowy do portali';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Podsumowanie';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Darmowe eksporty dzisiaj: pozostało $remaining z $total (bez znaku wodnego)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Wykorzystano 2 darmowe eksporty na dziś. Odblokuj Pro, aby kompresować, łączyć i podpisywać bez limitów.';

  @override
  String get quotaProPortalTierBanner =>
      'Poziom < 2 MB do portali urzędowych to funkcja Pro. Wybierz Lekką/Maksymalną za darmo lub odblokuj Pro.';

  @override
  String get mergeSplitScreenTitle => 'Połącz, podziel i uporządkuj';

  @override
  String get tabMergePdfs => 'Połącz PDF';

  @override
  String get tabSplitOrganize => 'Podziel i uporządkuj';

  @override
  String get mergeAddPdfsButton => 'Dodaj PDF';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount pliku PDF',
      many: '$fileCount plików PDF',
      few: '$fileCount pliki PDF',
      one: '1 plik PDF',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pageCount,
      locale: localeName,
      other: 'łącznie $pageCount strony',
      many: 'łącznie $pageCount stron',
      few: 'łącznie $pageCount strony',
      one: 'łącznie 1 strona',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'Połącz pliki PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Dodaj co najmniej 2 pliki PDF, aby zmienić kolejność i je połączyć.';

  @override
  String get rangeInputHint => 'Zakres stron (np. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Zaznacz zakres';

  @override
  String get rangeExtractKeepAction => 'Wyodrębnij zakres';

  @override
  String get rangeErrorInvalid =>
      'Wprowadź poprawne numery stron w granicach dokumentu.';

  @override
  String get organizeSelectAll => 'Zaznacz wszystko';

  @override
  String get organizeRotateSelected => 'Obróć o 90°';

  @override
  String get organizeDeleteSelected => 'Usuń zaznaczone';

  @override
  String get organizeResetOriginal => 'Resetuj';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eksportuj PDF ($count strony)',
      many: 'Eksportuj PDF ($count stron)',
      few: 'Eksportuj PDF ($count strony)',
      one: 'Eksportuj PDF (1 strona)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF na obrazy';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Szybko)';

  @override
  String get dpi300Label => '300 DPI (Druk)';

  @override
  String get exportAllPagesToggle => 'Eksportuj wszystkie strony';

  @override
  String get convertToImagesCta => 'Konwertuj na obrazy';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obrazu',
      many: '$count obrazów',
      few: '$count obrazy',
      one: '1 obraz',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Zapisz w Zdjęciach';

  @override
  String get exportZipCta => 'Eksportuj .ZIP';

  @override
  String get shareImagesCta => 'Udostępnij obrazy';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisano $count obrazu w Zdjęciach',
      many: 'Zapisano $count obrazów w Zdjęciach',
      few: 'Zapisano $count obrazy w Zdjęciach',
      one: 'Zapisano 1 obraz w Zdjęciach',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Japońskie pieczęcie elektroniczne Hanko (Maruin, datownik i Kakuin) są częścią Offline Pro. Podpisy odręczne są dostępne w planie darmowym.';

  @override
  String get quotaPasswordProBanner =>
      'Lokalne szyfrowanie i odblokowywanie haseł PDF AES jest częścią Offline Pro.';

  @override
  String get quotaVaultProBanner =>
      'Biometryczny Prywatny Sejf jest częścią Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Podpis i pieczęć';

  @override
  String get addSignatureButton => '+ Podpis odręczny';

  @override
  String get addHankoButton => '+ Pieczęć Hanko';

  @override
  String get savedStampsButton => 'Zapisane';

  @override
  String get noSavedStampsEmpty => 'Brak zapisanych podpisów lub pieczęci.';

  @override
  String get saveToStampsToggle => 'Zapisz do ponownego użycia';

  @override
  String get defaultSignatureStampLabel => 'Podpis';

  @override
  String get signaturePadTitle => 'Złóż podpis odręczny';

  @override
  String get inkColorBlack => 'Czarny';

  @override
  String get inkColorNavy => 'Granatowy';

  @override
  String get inkColorVermilion => 'Cynober';

  @override
  String get nibWeightFine => 'Cienki';

  @override
  String get nibWeightMedium => 'Średni';

  @override
  String get nibWeightBold => 'Gruby';

  @override
  String get actionUndo => 'Cofnij';

  @override
  String get actionClear => 'Wyczyść';

  @override
  String get placeOnDocumentButton => 'Umieść na stronie';

  @override
  String pageChipLabel(int page) {
    return 'Str. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'Str. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Utwórz pieczęć japońską Hanko';

  @override
  String get hankoTextFieldLabel => 'Tekst pieczęci (1–4 znaki)';

  @override
  String get hankoTopBandLabel => 'Górny wiersz (Dział / Stanowisko)';

  @override
  String get hankoBottomBandLabel => 'Dolny wiersz (Imię / Akceptacja)';

  @override
  String get hankoSquareTextLabel => 'Tekst pieczęci kwadratowej';

  @override
  String get hankoCalendarGregorian => 'RRRR.MM.DD';

  @override
  String get hankoCalendarReiwa => 'Era Reiwa';

  @override
  String get hankoPickDateButton => 'Zmień datę';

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
  String get stampScaleSmaller => 'Pomniejsz −';

  @override
  String get stampScaleLarger => 'Powiększ +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Duplikuj';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zastosuj i zapisz PDF ($count elementu)',
      many: 'Zastosuj i zapisz PDF ($count elementów)',
      few: 'Zastosuj i zapisz PDF ($count elementy)',
      one: 'Zastosuj i zapisz PDF (1 element)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'Ochrona PDF hasłem';

  @override
  String get tabLockPdf => 'Zablokuj PDF (AES)';

  @override
  String get tabUnlockPdf => 'Odblokuj PDF';

  @override
  String get openPasswordLabel => 'Hasło otwarcia (wymagane)';

  @override
  String get confirmOpenPasswordLabel => 'Potwierdź hasło otwarcia';

  @override
  String get ownerPasswordOptionalLabel => 'Hasło uprawnień (opcjonalne)';

  @override
  String get currentPdfPasswordLabel => 'Aktualne hasło PDF';

  @override
  String get offlineAesReminder =>
      'Szyfrowanie AES 100% offline • Hasła nigdy nie są wysyłane ani zapisywane; zachowaj swoje hasło w bezpiecznym miejscu.';

  @override
  String get passwordMismatchError => 'Hasła nie są identyczne.';

  @override
  String get passwordEmptyError => 'Wprowadź hasło.';

  @override
  String get lockPdfCta => 'Zaszyfruj i zapisz PDF';

  @override
  String get unlockPdfCta => 'Odblokuj i usuń hasło';

  @override
  String get vaultUnlockedTitle => 'Prywatny Sejf (Otwarty)';

  @override
  String get vaultAutoLockNotice =>
      'Blokuje się natychmiast po przejściu w tło';

  @override
  String get vaultLockNowTooltip => 'Zablokuj teraz';

  @override
  String get vaultAddFromLibraryButton => '+ Dodaj PDF do Sejfu';

  @override
  String get vaultEmptyUnlocked =>
      'Twój Prywatny Sejf jest pusty. Przenieś tutaj poufne pliki PDF, aby ukryć je z Biblioteki.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Na tym urządzeniu nie skonfigurowano biometrii ani blokady ekranu. Włącz blokadę ekranu w Ustawieniach systemu.';

  @override
  String get vaultAuthFailedError => 'Uwierzytelnianie anulowane lub nieudane.';

  @override
  String get vaultAuthReason =>
      'Uwierzytelnij się, aby otworzyć Prywatny Sejf offline';

  @override
  String get onboardingSkipButton => 'Pomiń';

  @override
  String get onboardingNextButton => 'Dalej';

  @override
  String get onboardingStartButton => 'Uruchom Studio';

  @override
  String get onboardingSlide1Title => 'Skanowanie i konwersja 100% offline';

  @override
  String get onboardingSlide1Body =>
      'Zamieniaj skany z aparatu, zdjęcia i pliki HEIC w wyraźne pliki PDF bez znaku wodnego — wyłącznie na urządzeniu.';

  @override
  String get onboardingSlide2Title => 'Inteligentna kompresja < 2 MB';

  @override
  String get onboardingSlide2Body =>
      'Zmniejszaj duże pliki PDF do portali urzędowych i rekrutacyjnych albo łącz, dziel i obracaj strony w kilka sekund.';

  @override
  String get onboardingSlide3Title => 'Podpis, pieczęcie i Prywatny Sejf';

  @override
  String get onboardingSlide3Body =>
      'Dodawaj odręczne podpisy, szyfrowanie hasłem AES oraz biometryczną ochronę w Prywatnym Sejfie.';

  @override
  String get onboardingPaperPrompt => 'Domyślny format papieru';

  @override
  String get celebrationSaveToDeviceCta => 'Zapisz kopię na urządzeniu';

  @override
  String get celebrationSavedToDeviceToast =>
      'Kopia pliku PDF została zapisana na urządzeniu.';

  @override
  String get celebrationRenameTooltip => 'Zmień nazwę PDF';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wybrano $count',
      many: 'Wybrano $count',
      few: 'Wybrano $count',
      one: 'Wybrano 1',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Zaznacz wszystko';

  @override
  String get libraryClearSelectionTooltip => 'Wyczyść zaznaczenie';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count pliku PDF?',
      many: 'Usunąć $count plików PDF?',
      few: 'Usunąć $count pliki PDF?',
      one: 'Usunąć 1 plik PDF?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Wybrane pliki PDF zostaną trwale usunięte z Twojej biblioteki offline.';

  @override
  String get settingsReplayOnboardingButton => 'Pokaż ponownie wprowadzenie';

  @override
  String get proSubtitle =>
      '100% offline • Zero chmury • Brak znaku wodnego w wersji Darmowej i Pro';

  @override
  String get proActiveBadge => 'Pro Aktywne';

  @override
  String get proActiveSubtitle =>
      'Wszystkie narzędzia PDF offline, pieczęcie, szyfrowanie AES, Sejf i tryb bez reklam są odblokowane.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Bez limitu stron, kompresja < 2 MB do portali, pieczęcie, szyfr AES, Sejf i 0 reklam.';

  @override
  String get proBenefitUnlimitedPages =>
      'Bez limitu stron i dziennych eksportów PDF';

  @override
  String get proBenefitPortalCompression =>
      'Inteligentna kompresja < 2 MB do urzędów i rekrutacji';

  @override
  String get proBenefitHankoSuite =>
      'Pakiet 3 pieczęci Hanko (Okrągła, Datownik, Kwadratowa)';

  @override
  String get proBenefitAesPassword =>
      'Szyfrowanie i zdejmowanie hasła PDF AES offline';

  @override
  String get proBenefitPrivateVault => 'Prywatny Sejf PDF chroniony biometrią';

  @override
  String get proBenefitAdFree => 'Studio w 100% wolne od reklam';

  @override
  String get proBestValueBadge => 'Najkorzystniej';

  @override
  String get proYearlySubtitle => 'Rozliczane rocznie • Oszczędzasz 58%';

  @override
  String get proLifetimeSubtitle =>
      'Zakup jednorazowy na zawsze • Bez opłat cyklicznych';

  @override
  String get proMonthlySubtitle =>
      'Elastyczny plan miesięczny • Anuluj w dowolnej chwili';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mies.';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / rok';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Kontynuuj — $price';
  }

  @override
  String get proProcessingLabel => 'Przetwarzanie…';

  @override
  String get proPurchaseRestoredToast => 'Przywrócono zakupy Pro.';

  @override
  String get proNoPurchasesFoundToast =>
      'Nie znaleziono wcześniejszych zakupów Pro na tym koncie.';

  @override
  String get proPurchaseErrorToast =>
      'Nie udało się ukończyć zakupu. Spróbuj ponownie.';

  @override
  String get proApple312ComplianceNotice =>
      'Subskrypcje odnawiają się automatycznie, o ile nie zostaną anulowane co najmniej 24 godziny przed końcem bieżącego okresu. Opłata za odnowienie jest pobierana w ciągu 24 godzin przed końcem okresu. Subskrypcją można zarządzać i anulować ją w ustawieniach konta sklepu. Plan Dożywotni to zakup jednorazowy bez odnowień.';

  @override
  String get privacyPolicyTitle => 'Polityka prywatności';

  @override
  String get termsOfUseTitle => 'Warunki korzystania';
}
