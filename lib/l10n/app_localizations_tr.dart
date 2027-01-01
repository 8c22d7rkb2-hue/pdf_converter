// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'PDF Dönüştürücü ve İmza';

  @override
  String get studioSubtitle => 'Hassas Çevrimdışı Belge Stüdyosu';

  @override
  String get offlinePrivacyBadge => '%100 Çevrimdışı • Buluta Yükleme Yok';

  @override
  String get navStudio => 'Stüdyo';

  @override
  String get navLibrary => 'Kitaplık';

  @override
  String get navVault => 'Kasa';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get sectionCoreTools => 'PDF Araçları';

  @override
  String get sectionSecurityAndVault => 'Güvenlik ve Mühürler';

  @override
  String get toolPhotoToPdfTitle => 'Fotoğraftan PDF’e';

  @override
  String get toolPhotoToPdfSubtitle => 'HEIC, JPG ve PNG toplu dönüştürme';

  @override
  String get toolCameraScanTitle => 'Kamera Tarayıcı';

  @override
  String get toolCameraScanSubtitle => 'Otomatik kırpma ve net S/B filtreler';

  @override
  String get toolCompressPdfTitle => 'PDF Sıkıştır';

  @override
  String get toolCompressPdfSubtitle => 'Portallar için 2 MB altına küçültün';

  @override
  String get toolMergeSplitTitle => 'Birleştir ve Düzenle';

  @override
  String get toolMergeSplitSubtitle => 'Birleştir, böl, sırala ve döndür';

  @override
  String get toolPdfToImageTitle => 'PDF’ten Görsele';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI JPG veya PNG (ZIP)';

  @override
  String get toolHankoSignTitle => 'İmza ve Hanko Mühür';

  @override
  String get toolHankoSignSubtitle => 'Vektörel mürekkep ve kırmızı kaşeler';

  @override
  String get toolPasswordLockTitle => 'Şifre Koruması';

  @override
  String get toolPasswordLockSubtitle => 'Çevrimdışı AES PDF şifreleme';

  @override
  String get toolPrivateVaultTitle => 'Özel Kasa';

  @override
  String get toolPrivateVaultSubtitle => 'Biyometrik kilitli yerel klasör';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'Görsele Sığdır';

  @override
  String defaultPaperBadge(String paper) {
    return 'Varsayılan Kağıt: $paper';
  }

  @override
  String get compressionLightTitle => 'Hafif (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Keskin baskı kalitesi ve dengeli küçültme';

  @override
  String get compressionBalancedTitle => 'Dengeli (< 2 MB Portal)';

  @override
  String get compressionBalancedSubtitle =>
      'Resmi kurum, vize ve iş başvuruları için ideal';

  @override
  String get compressionMaxTitle => 'Maksimum (~96 DPI)';

  @override
  String get compressionMaxSubtitle =>
      'E-posta ve mesajlaşma için en küçük boyut';

  @override
  String get compressionBeforeLabel => 'Önce';

  @override
  String get compressionAfterLabel => 'Sonra';

  @override
  String compressionSavedPercent(String percent) {
    return '%$percent tasarruf';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after (%$percent tasarruf)';
  }

  @override
  String get hankoStyleMaruin => 'Yuvarlak Mühür (Maruin)';

  @override
  String get hankoStyleHizukein => 'Tarih Kaşesi (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Kare Mühür (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Burada oluşturulan görsel elektronik mühürler günlük belge iş akışları içindir; resmi makamlarca verilen nitelikli elektronik sertifika yerine geçmez.';

  @override
  String get proTitle => 'Sınırsız Çevrimdışı Pro’ya Geçin';

  @override
  String get proZeroWatermarkBadge => 'Filigran Yok — Ücretsiz Planda Bile';

  @override
  String get proPlanMonthlyTitle => 'Aylık';

  @override
  String get proPlanYearlyTitle => 'Yıllık';

  @override
  String get proPlanLifetimeTitle => 'Ömür Boyu';

  @override
  String get proPlanLifetimeLabel => 'Tek Seferlik Satın Alma';

  @override
  String get restorePurchases => 'Satın Alımları Geri Yükle';

  @override
  String get settingsLegalSectionTitle => 'Hakkında ve Yasal Bilgiler';

  @override
  String get settingsPublisherLabel => 'Yayıncı';

  @override
  String get settingsSupportEmailLabel => 'Destek';

  @override
  String get settingsOfflineGuarantee =>
      'Tüm PDF dönüştürme, sıkıştırma ve imzalama işlemleri %100 yerel olarak cihazınızda gerçekleşir.';

  @override
  String get themeLightLabel => 'Açık';

  @override
  String get themeDarkLabel => 'Koyu';

  @override
  String get themeSystemLabel => 'Sistem';

  @override
  String get languageSelectorLabel => 'Dil';

  @override
  String get foundationReadyBanner => 'Çevrimdışı Yerel PDF Mimarisi Hazır';

  @override
  String get importPdfButton => 'PDF İçe Aktar';

  @override
  String get recentDocumentsTitle => 'Son Belgeler';

  @override
  String get viewAllLibraryButton => 'Tümünü Gör';

  @override
  String get emptyRecentTitle => 'Stüdyonuzda Henüz PDF Yok';

  @override
  String get emptyRecentSubtitle =>
      'Mevcut bir PDF’i içe aktarın veya yukarıdan Kamera Tarayıcı ya da Fotoğraftan PDF’e aracını başlatın — %100 çevrimdışı.';

  @override
  String pageCountLabel(int count) {
    return '$count sayfa';
  }

  @override
  String get encryptedBadgeLabel => 'Kilitli';

  @override
  String get librarySearchHint => 'Başlığa göre PDF ara…';

  @override
  String get filterAllLabel => 'Tümü';

  @override
  String get filterFavoritesLabel => 'Favoriler';

  @override
  String get newFolderButton => '+ Yeni Klasör';

  @override
  String get newFolderDialogTitle => 'Yeni Klasör';

  @override
  String get renameFolderDialogTitle => 'Klasörü Yeniden Adlandır';

  @override
  String get deleteFolderDialogTitle => 'Klasör Silinsin mi?';

  @override
  String get deleteFolderDialogBody =>
      'Bu klasördeki belgeler silinmez; Kitaplığınızda güvenle kalır.';

  @override
  String get folderNameHint => 'Klasör adı';

  @override
  String get noFolderUnassigned => 'Klasör Yok (Tüm Kitaplık)';

  @override
  String get sortRecentLabel => 'En Yeni';

  @override
  String get sortNameAscLabel => 'Ad A–Z';

  @override
  String get sortSizeDescLabel => 'En Büyük Boyut';

  @override
  String get emptyLibraryFilteredTitle => 'Eşleşen Belge Bulunamadı';

  @override
  String get sourceImported => 'İçe Aktarıldı';

  @override
  String get sourceCameraScan => 'Tarama';

  @override
  String get sourcePhotoToPdf => 'Foto PDF';

  @override
  String get sourceCompressed => 'Sıkıştırıldı';

  @override
  String get sourceMerged => 'Birleştirildi';

  @override
  String get sourceOrganized => 'Düzenlendi';

  @override
  String get sourceSignedHanko => 'İmzalandı';

  @override
  String get sourcePasswordLocked => 'AES Kilitli';

  @override
  String get sourcePasswordUnlocked => 'Kilidi Açıldı';

  @override
  String get actionOpen => 'Aç';

  @override
  String get actionShare => 'Paylaş';

  @override
  String get actionRename => 'Yeniden Adlandır';

  @override
  String get actionMoveToFolder => 'Klasöre Taşı';

  @override
  String get actionMoveToVault => 'Özel Kasaya Taşı';

  @override
  String get actionRemoveFromVault => 'Kitaplığa Geri Yükle';

  @override
  String get actionDelete => 'Sil';

  @override
  String get actionCancel => 'İptal';

  @override
  String get actionSave => 'Kaydet';

  @override
  String get actionCreate => 'Oluştur';

  @override
  String get renameDocumentDialogTitle => 'PDF’i Yeniden Adlandır';

  @override
  String get deleteDocumentDialogTitle => 'PDF Kalıcı Olarak Silinsin mi?';

  @override
  String get deleteDocumentDialogBody =>
      'Bu işlem yerel PDF kopyasını uygulama depolama alanından kaldırır.';

  @override
  String get movedToVaultNotice => 'Özel Kasaya taşındı';

  @override
  String get viewerEncryptedTitle => 'Şifre Korumalı PDF';

  @override
  String get viewerEncryptedSubtitle =>
      'Sayfaları cihaz belleğinde açmak için belge şifresini girin. Şifreniz asla kaydedilmez.';

  @override
  String get viewerPasswordHint => 'Belge şifresi';

  @override
  String get viewerUnlockButton => 'Kilidi Aç ve Görüntüle';

  @override
  String get viewerInvalidPasswordError =>
      'Hatalı şifre. Lütfen tekrar deneyin.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'Harici PDF Açıldı — Hızlı Araçlar:';

  @override
  String get viewerDismissBanner => 'Kapat';

  @override
  String get vaultGateTitle => 'Biyometrik Özel Kasa';

  @override
  String get vaultGateSubtitle =>
      'Kasaya taşınan gizli PDF’ler, parmak izi veya biyometrik doğrulamayla kilidi açılana kadar Son Belgeler ve Kitaplık’ta tamamen gizlenir.';

  @override
  String vaultLockedCountBadge(int count) {
    return 'Kasada Korunan PDF: $count';
  }

  @override
  String get vaultUnlockCta => 'Özel Kasayı Aç';

  @override
  String get vaultPhaseReadyNote => 'Yerel biyometrik koruma kalkanı etkin.';

  @override
  String get settingsAppearanceSection => 'Görünüm ve Dil';

  @override
  String get settingsPaperSection => 'Varsayılan PDF Kağıt Boyutu';

  @override
  String get settingsPaperAutoNote =>
      'Bölgenize göre otomatik seçilir (uluslararası A4, İngilizce için US Letter) veya aşağıdan özelleştirin.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Otomatik ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Çevrimdışı Stüdyo Alanı';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'Seçili PDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Dosyaları çevrimdışı seçmeye veya taramaya hazır.';

  @override
  String get scanIntakeCameraTitle => 'Akıllı Kamera Taraması';

  @override
  String get scanIntakeCameraSubtitle =>
      'Otomatik kenar algılama ve net belge aydınlatması';

  @override
  String get scanIntakeGalleryTitle => 'Fotoğraf ve HEIC Galerisi';

  @override
  String get scanIntakeGallerySubtitle =>
      'Toplu JPG, PNG ve HEIC fotoğraf seçimi';

  @override
  String get scanIntakeFilesTitle => 'Görsel Dosyalarına Göz At';

  @override
  String get scanIntakeFilesSubtitle =>
      'Dosyalar’dan HEIC, PNG veya JPG içe aktarın';

  @override
  String get filterOriginal => 'Orijinal';

  @override
  String get filterCrispBw => 'Net S/B';

  @override
  String get filterMagicContrast => 'Sihirli Kontrast';

  @override
  String get filterGrayscale => 'Gri Tonlama';

  @override
  String get filterApplyToAll => 'Filtreyi tüm sayfalara uygula';

  @override
  String get cropEditorTitle => 'Perspektif Kırpma ve Filtre';

  @override
  String get cropResetFullPage => 'Tam Sayfa Yap';

  @override
  String get cropRotate90 => '90° Döndür';

  @override
  String get cropApplyButton => 'Uygula';

  @override
  String get cropBadgeAdjusted => 'Kırpıldı';

  @override
  String get pageMoveLeftTooltip => 'Önceye taşı';

  @override
  String get pageMoveRightTooltip => 'Sonraya taşı';

  @override
  String get pageCropFilterAction => 'Kırp';

  @override
  String get addMorePagesButton => 'Sayfa Ekle';

  @override
  String get clearAllPagesButton => 'Tümünü Temizle';

  @override
  String get marginPresetLabel => 'Kenar Boşluğu';

  @override
  String get marginNone => 'Boşluksuz';

  @override
  String get marginCompact => 'Dar';

  @override
  String get marginStandard => 'Standart';

  @override
  String get outputFileNameLabel => 'PDF Dosya Adı';

  @override
  String createPdfCtaPages(int count) {
    return 'PDF Oluştur ($count Sayfa)';
  }

  @override
  String get exportingPdfProgress => 'Çevrimdışı PDF Oluşturuluyor…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Ücretsiz Plan: PDF başına en fazla $limit sayfa (filigransız). Sınırsız sayfa için Pro’ya geçin.';
  }

  @override
  String get upgradeToProShort => 'Pro’ya Geç';

  @override
  String get celebrationHeadline => 'PDF Hazır • Filigransız';

  @override
  String get celebrationStoredLocallyPill => 'Filigran Yok • Cihazda Kayıtlı';

  @override
  String get celebrationSharePdfCta => 'PDF Paylaş';

  @override
  String get celebrationOpenViewerCta => 'Belgeyi Aç';

  @override
  String get celebrationDoneCta => 'Tamam';

  @override
  String get pickerSelectPdfTitle => 'Bir PDF Belgesi Seçin';

  @override
  String get pickerSelectPdfSubtitle =>
      'Yerel Kitaplığınızdan seçin veya cihaz dosyalarına göz atın.';

  @override
  String get pickerChooseFromLibrary => 'Kitaplıktan Seç';

  @override
  String get pickerBrowseDeviceFiles => 'Dosyalara Göz At';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Kilidi Açık)';
  }

  @override
  String get changePdfButton => 'Değiştir';

  @override
  String get compressorScreenTitle => 'PDF Sıkıştır';

  @override
  String get compressorCtaButton => 'PDF Sıkıştır';

  @override
  String get compressingProgressLabel => 'Çevrimdışı Sıkıştırılıyor…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Önce: $before → Sonra: $after (%$percent tasarruf!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Portallara Uygun';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Sonuç Özeti';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Bugünkü Ücretsiz Araç Hakkı: $remaining/$total kaldı (filigransız)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Bugünkü 2 ücretsiz gelişmiş dışa aktarma hakkınızı kullandınız. Sınırsız sıkıştırma, birleştirme ve imza için Pro’ya geçin.';

  @override
  String get quotaProPortalTierBanner =>
      '< 2 MB Resmi Portal seviyesi bir Pro özelliğidir. Hafif/Maksimum modunu ücretsiz seçin veya Pro’ya geçin.';

  @override
  String get mergeSplitScreenTitle => 'Birleştir, Böl ve Düzenle';

  @override
  String get tabMergePdfs => 'PDF Birleştir';

  @override
  String get tabSplitOrganize => 'Böl ve Düzenle';

  @override
  String get mergeAddPdfsButton => 'PDF Ekle';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    return '$fileCount PDF • Toplam $pageCount Sayfa';
  }

  @override
  String get mergeCtaButton => 'PDF’leri Birleştir';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Sıralamak ve birleştirmek için en az 2 PDF dosyası ekleyin.';

  @override
  String get rangeInputHint => 'Sayfa aralığı (örn. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Aralığı Seç';

  @override
  String get rangeExtractKeepAction => 'Yalnızca Aralığı Ayıkla';

  @override
  String get rangeErrorInvalid =>
      'Belge sınırları içinde geçerli sayfa numaraları girin.';

  @override
  String get organizeSelectAll => 'Tümünü Seç';

  @override
  String get organizeRotateSelected => '90° Döndür';

  @override
  String get organizeDeleteSelected => 'Seçilenleri Sil';

  @override
  String get organizeResetOriginal => 'Sıfırla';

  @override
  String organizeExportCta(int count) {
    return 'PDF Dışa Aktar ($count Sayfa)';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF’ten Görsele';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Hızlı)';

  @override
  String get dpi300Label => '300 DPI (Yüksek Baskı)';

  @override
  String get exportAllPagesToggle => 'Tüm Sayfaları Dışa Aktar';

  @override
  String get convertToImagesCta => 'Görsellere Dönüştür';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    return '$count Görsel • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Fotoğraflar’a Kaydet';

  @override
  String get exportZipCta => '.ZIP Dışa Aktar';

  @override
  String get shareImagesCta => 'Görselleri Paylaş';

  @override
  String savedToPhotosSuccess(int count) {
    return '$count görsel Fotoğraflar’a kaydedildi';
  }

  @override
  String get quotaHankoProBanner =>
      'Japon Hanko elektronik mühürleri (Maruin, Tarih Kaşesi ve Kakuin) Çevrimdışı Pro’ya dahildir. El yazısı imzalar ücretsiz planda kullanılabilir.';

  @override
  String get quotaPasswordProBanner =>
      'AES PDF Şifre Koruması ve Kilit Açma Pro özelliğidir.';

  @override
  String get quotaVaultProBanner =>
      'Biyometrik Özel Kasa Çevrimdışı Pro’ya dahildir.';

  @override
  String get signHankoScreenTitle => 'İmza ve Mühür';

  @override
  String get addSignatureButton => '+ İmza Çiz';

  @override
  String get addHankoButton => '+ Hanko Mühür';

  @override
  String get savedStampsButton => 'Kayıtlılar';

  @override
  String get noSavedStampsEmpty => 'Henüz kayıtlı imza veya mühür yok.';

  @override
  String get saveToStampsToggle => 'Sonra tekrar kullanmak için kaydet';

  @override
  String get defaultSignatureStampLabel => 'İmza';

  @override
  String get signaturePadTitle => 'El Yazısı İmza Çiz';

  @override
  String get inkColorBlack => 'Siyah';

  @override
  String get inkColorNavy => 'Lacivert';

  @override
  String get inkColorVermilion => 'Mühür Kırmızısı';

  @override
  String get nibWeightFine => 'İnce';

  @override
  String get nibWeightMedium => 'Orta';

  @override
  String get nibWeightBold => 'Kalın';

  @override
  String get actionUndo => 'Geri Al';

  @override
  String get actionClear => 'Temizle';

  @override
  String get placeOnDocumentButton => 'Sayfaya Yerleştir';

  @override
  String pageChipLabel(int page) {
    return 'S. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'S. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Japon Hanko Mührü Oluştur';

  @override
  String get hankoTextFieldLabel => 'Mühür Metni (1–4 karakter)';

  @override
  String get hankoTopBandLabel => 'Üst Satır (Birim / Ünvan)';

  @override
  String get hankoBottomBandLabel => 'Alt Satır (Ad / Onay)';

  @override
  String get hankoSquareTextLabel => 'Kare Mühür Metni';

  @override
  String get hankoCalendarGregorian => 'YYYY.AA.GG';

  @override
  String get hankoCalendarReiwa => 'Reiwa Dönemi';

  @override
  String get hankoPickDateButton => 'Tarihi Değiştir';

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
  String get stampScaleSmaller => 'Küçült −';

  @override
  String get stampScaleLarger => 'Büyüt +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Çoğalt';

  @override
  String applyAndSavePdfCta(int count) {
    return 'Uygula ve PDF Kaydet ($count Öğe)';
  }

  @override
  String get passwordStudioTitle => 'PDF Şifre Koruması';

  @override
  String get tabLockPdf => 'PDF Kilitle (AES)';

  @override
  String get tabUnlockPdf => 'Kilidi Aç';

  @override
  String get openPasswordLabel => 'Açılış Şifresi (Zorunlu)';

  @override
  String get confirmOpenPasswordLabel => 'Açılış Şifresini Onayla';

  @override
  String get ownerPasswordOptionalLabel =>
      'İzin / Sahip Şifresi (İsteğe Bağlı)';

  @override
  String get currentPdfPasswordLabel => 'Mevcut PDF Şifresi';

  @override
  String get offlineAesReminder =>
      '%100 Çevrimdışı AES Şifreleme • Şifreler asla sunucuya gönderilmez veya kaydedilmez; şifrenizi güvenle saklayın.';

  @override
  String get passwordMismatchError => 'Şifreler eşleşmiyor.';

  @override
  String get passwordEmptyError => 'Lütfen bir şifre girin.';

  @override
  String get lockPdfCta => 'Şifrele ve PDF’i Kilitle';

  @override
  String get unlockPdfCta => 'Kilidi Aç ve Şifreyi Kaldır';

  @override
  String get vaultUnlockedTitle => 'Özel Kasa (Açık)';

  @override
  String get vaultAutoLockNotice =>
      'Uygulama arka plana geçtiğinde anında kilitlenir';

  @override
  String get vaultLockNowTooltip => 'Şimdi Kilitle';

  @override
  String get vaultAddFromLibraryButton => '+ Kasaya PDF Ekle';

  @override
  String get vaultEmptyUnlocked =>
      'Özel Kasanız boş. Gizli PDF’leri Kitaplık’tan gizlemek için buraya taşıyın.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Bu cihazda biyometri veya ekran kilidi ayarlanmamış. Önce sistem Ayarlar’ından ekran kilidini etkinleştirin.';

  @override
  String get vaultAuthFailedError =>
      'Kimlik doğrulama iptal edildi veya başarısız oldu.';

  @override
  String get vaultAuthReason =>
      'Çevrimdışı Özel Kasanızı açmak için doğrulayın';

  @override
  String get onboardingSkipButton => 'Atla';

  @override
  String get onboardingNextButton => 'İleri';

  @override
  String get onboardingStartButton => 'Stüdyoyu Başlat';

  @override
  String get onboardingSlide1Title =>
      '%100 Çevrimdışı Tarama ve PDF Dönüştürme';

  @override
  String get onboardingSlide1Body =>
      'Kamera taramalarını, fotoğrafları ve HEIC dosyalarını buluta yüklemeden, filigransız net PDF\'lere dönüştürün.';

  @override
  String get onboardingSlide2Title => '< 2 MB Akıllı Portal Sıkıştırma';

  @override
  String get onboardingSlide2Body =>
      'Başvuru ve resmi portallar için büyük PDF\'leri küçültün; sayfaları saniyeler içinde birleştirin, bölün veya döndürün.';

  @override
  String get onboardingSlide3Title => 'İmza, Mühür ve Özel Kasa';

  @override
  String get onboardingSlide3Body =>
      'El yazısı imza, AES parola şifreleme ve biyometrik Özel Kasa ile gizli belgelerinizi koruyun.';

  @override
  String get onboardingPaperPrompt => 'Varsayılan Kağıt Boyutu';

  @override
  String get celebrationSaveToDeviceCta => 'Cihaza Kopya Kaydet';

  @override
  String get celebrationSavedToDeviceToast =>
      'PDF kopyası cihazınıza kaydedildi.';

  @override
  String get celebrationRenameTooltip => 'PDF Adını Değiştir';

  @override
  String librarySelectedCountLabel(int count) {
    return '$count seçildi';
  }

  @override
  String get librarySelectAllTooltip => 'Tümünü Seç';

  @override
  String get libraryClearSelectionTooltip => 'Seçimi Temizle';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF silinsin mi?',
      one: '1 PDF silinsin mi?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Seçilen PDF dosyaları çevrimdışı kitaplığınızdan kalıcı olarak kaldırılacaktır.';

  @override
  String get settingsReplayOnboardingButton => 'Karşılama Turunu Tekrar Göster';

  @override
  String get proSubtitle =>
      '%100 Çevrimdışı • Buluta Yükleme Yok • Ücretsiz ve Pro’da Filigran Yok';

  @override
  String get proActiveBadge => 'Pro Aktif';

  @override
  String get proActiveSubtitle =>
      'Tüm çevrimdışı PDF araçları, mühürler, AES şifreleme, Özel Kasa ve reklamsız stüdyo aktif.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Sınırsız sayfa, < 2 MB portal sıkıştırma, Hanko mühürleri, AES kilit, Özel Kasa ve 0 reklam.';

  @override
  String get proBenefitUnlimitedPages =>
      'Sınırsız sayfa ve günlük toplu PDF dışa aktarma';

  @override
  String get proBenefitPortalCompression =>
      '< 2 MB Akıllı Resmi Kurum ve Başvuru Sıkıştırması';

  @override
  String get proBenefitHankoSuite =>
      '3 Stilli Hanko Mühür Paketi (Yuvarlak, Tarih, Kare)';

  @override
  String get proBenefitAesPassword =>
      'Çevrimdışı AES PDF Şifreleme ve Kilit Açma';

  @override
  String get proBenefitPrivateVault => 'Biyometrik Korumalı Özel PDF Kasası';

  @override
  String get proBenefitAdFree => '%100 Reklamsız Profesyonel Stüdyo';

  @override
  String get proBestValueBadge => 'En Avantajlı';

  @override
  String get proYearlySubtitle => 'Yıllık faturalandırılır • %58 tasarruf';

  @override
  String get proLifetimeSubtitle => 'Tek seferlik ödeme • Ömür boyu kullanım';

  @override
  String get proMonthlySubtitle =>
      'Esnek aylık plan • İstediğiniz zaman iptal edin';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / ay';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / yıl';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Devam Et — $price';
  }

  @override
  String get proProcessingLabel => 'İşleniyor…';

  @override
  String get proPurchaseRestoredToast => 'Pro satın alımları geri yüklendi.';

  @override
  String get proNoPurchasesFoundToast =>
      'Bu hesapta önceki Pro satın alımı bulunamadı.';

  @override
  String get proPurchaseErrorToast =>
      'Satın alma tamamlanamadı. Lütfen tekrar deneyin.';

  @override
  String get proApple312ComplianceNotice =>
      'Abonelikler, mevcut dönemin bitiminden en az 24 saat önce iptal edilmediği sürece otomatik olarak yenilenir ve dönem bitiminden önceki 24 saat içinde hesabınızdan tahsil edilir. Mağaza hesap ayarlarınızdan istediğiniz zaman yönetebilir veya iptal edebilirsiniz. Ömür Boyu plan tekrarlanmayan tek seferlik bir satın alımdır.';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get termsOfUseTitle => 'Kullanım Koşulları';
}
