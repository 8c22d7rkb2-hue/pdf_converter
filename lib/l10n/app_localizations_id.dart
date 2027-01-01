// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Konverter PDF & Tanda Tangan';

  @override
  String get studioSubtitle => 'Studio Dokumen Presisi 100% Offline';

  @override
  String get offlinePrivacyBadge => '100% Offline • Tanpa Unggah ke Cloud';

  @override
  String get navStudio => 'Studio';

  @override
  String get navLibrary => 'Pustaka';

  @override
  String get navVault => 'Brankas';

  @override
  String get navSettings => 'Setelan';

  @override
  String get sectionCoreTools => 'Alat PDF';

  @override
  String get sectionSecurityAndVault => 'Keamanan & Stempel';

  @override
  String get toolPhotoToPdfTitle => 'Foto ke PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Ubah HEIC, JPG & PNG sekaligus';

  @override
  String get toolCameraScanTitle => 'Pindai Kamera';

  @override
  String get toolCameraScanSubtitle => 'Potong otomatis & filter hitam putih';

  @override
  String get toolCompressPdfTitle => 'Kompres PDF';

  @override
  String get toolCompressPdfSubtitle => 'Kecilkan di bawah 2 MB untuk portal';

  @override
  String get toolMergeSplitTitle => 'Gabung & Atur';

  @override
  String get toolMergeSplitSubtitle => 'Gabung, pisah, urutkan & putar halaman';

  @override
  String get toolPdfToImageTitle => 'PDF ke Gambar';

  @override
  String get toolPdfToImageSubtitle => 'JPG atau PNG 150 / 300 DPI (ZIP)';

  @override
  String get toolHankoSignTitle => 'Tanda Tangan & Stempel';

  @override
  String get toolHankoSignSubtitle => 'Tinta vektor & stempel merah';

  @override
  String get toolPasswordLockTitle => 'Kunci Sandi';

  @override
  String get toolPasswordLockSubtitle => 'Enkripsi PDF AES lokal offline';

  @override
  String get toolPrivateVaultTitle => 'Brankas Pribadi';

  @override
  String get toolPrivateVaultSubtitle => 'Folder lokal terkunci biometrik';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => 'Sesuai Gambar';

  @override
  String defaultPaperBadge(String paper) {
    return 'Kertas Bawaan: $paper';
  }

  @override
  String get compressionLightTitle => 'Ringan (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Kualitas cetak tajam dengan ukuran lebih hemat';

  @override
  String get compressionBalancedTitle => 'Seimbang (< 2 MB Portal)';

  @override
  String get compressionBalancedSubtitle =>
      'Ideal untuk portal kerja, CPNS, visa & instansi';

  @override
  String get compressionMaxTitle => 'Maksimal (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'Ukuran paling kecil untuk email & chat';

  @override
  String get compressionBeforeLabel => 'Sebelum';

  @override
  String get compressionAfterLabel => 'Sesudah';

  @override
  String compressionSavedPercent(String percent) {
    return 'Hemat $percent%';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after (Hemat $percent%)';
  }

  @override
  String get hankoStyleMaruin => 'Stempel Bulat (Maruin)';

  @override
  String get hankoStyleHizukein => 'Stempel Tanggal (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Stempel Persegi (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Stempel elektronik visual yang dibuat di sini ditujukan untuk alur dokumen harian dan bukan sertifikat elektronik tersertifikasi pemerintah.';

  @override
  String get proTitle => 'Buka Offline Pro Tanpa Batas';

  @override
  String get proZeroWatermarkBadge =>
      'Tanpa Tanda Air — Bahkan di Paket Gratis';

  @override
  String get proPlanMonthlyTitle => 'Bulanan';

  @override
  String get proPlanYearlyTitle => 'Tahunan';

  @override
  String get proPlanLifetimeTitle => 'Selamanya';

  @override
  String get proPlanLifetimeLabel => 'Sekali Beli';

  @override
  String get restorePurchases => 'Pulihkan Pembelian';

  @override
  String get settingsLegalSectionTitle => 'Tentang & Informasi Hukum';

  @override
  String get settingsPublisherLabel => 'Penerbit';

  @override
  String get settingsSupportEmailLabel => 'Dukungan';

  @override
  String get settingsOfflineGuarantee =>
      'Semua konversi, kompresi, dan tanda tangan PDF diproses 100% secara lokal di perangkat Anda.';

  @override
  String get themeLightLabel => 'Terang';

  @override
  String get themeDarkLabel => 'Gelap';

  @override
  String get themeSystemLabel => 'Sistem';

  @override
  String get languageSelectorLabel => 'Bahasa';

  @override
  String get foundationReadyBanner => 'Mesin PDF Lokal Offline Siap';

  @override
  String get importPdfButton => 'Impor PDF';

  @override
  String get recentDocumentsTitle => 'Dokumen Terbaru';

  @override
  String get viewAllLibraryButton => 'Lihat Semua';

  @override
  String get emptyRecentTitle => 'Belum Ada PDF di Studio Anda';

  @override
  String get emptyRecentSubtitle =>
      'Impor file PDF yang ada atau mulai Pindai Kamera atau Foto ke PDF di atas — 100% offline.';

  @override
  String pageCountLabel(int count) {
    return '$count halaman';
  }

  @override
  String get encryptedBadgeLabel => 'Terkunci';

  @override
  String get librarySearchHint => 'Cari PDF berdasarkan judul…';

  @override
  String get filterAllLabel => 'Semua';

  @override
  String get filterFavoritesLabel => 'Favorit';

  @override
  String get newFolderButton => '+ Folder Baru';

  @override
  String get newFolderDialogTitle => 'Folder Baru';

  @override
  String get renameFolderDialogTitle => 'Ubah Nama Folder';

  @override
  String get deleteFolderDialogTitle => 'Hapus Folder?';

  @override
  String get deleteFolderDialogBody =>
      'Dokumen di dalam folder ini tetap tersimpan aman di Pustaka Anda.';

  @override
  String get folderNameHint => 'Nama folder';

  @override
  String get noFolderUnassigned => 'Tanpa Folder (Semua Pustaka)';

  @override
  String get sortRecentLabel => 'Terbaru';

  @override
  String get sortNameAscLabel => 'Nama A–Z';

  @override
  String get sortSizeDescLabel => 'Ukuran Terbesar';

  @override
  String get emptyLibraryFilteredTitle => 'Tidak Ada Dokumen yang Cocok';

  @override
  String get sourceImported => 'Diimpor';

  @override
  String get sourceCameraScan => 'Pindaian';

  @override
  String get sourcePhotoToPdf => 'Foto PDF';

  @override
  String get sourceCompressed => 'Dikompres';

  @override
  String get sourceMerged => 'Digabung';

  @override
  String get sourceOrganized => 'Diatur';

  @override
  String get sourceSignedHanko => 'Ditandatangani';

  @override
  String get sourcePasswordLocked => 'Terkunci AES';

  @override
  String get sourcePasswordUnlocked => 'Terbuka';

  @override
  String get actionOpen => 'Buka';

  @override
  String get actionShare => 'Bagikan';

  @override
  String get actionRename => 'Ubah Nama';

  @override
  String get actionMoveToFolder => 'Pindahkan ke Folder';

  @override
  String get actionMoveToVault => 'Pindahkan ke Brankas';

  @override
  String get actionRemoveFromVault => 'Kembalikan ke Pustaka';

  @override
  String get actionDelete => 'Hapus';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionSave => 'Simpan';

  @override
  String get actionCreate => 'Buat';

  @override
  String get renameDocumentDialogTitle => 'Ubah Nama PDF';

  @override
  String get deleteDocumentDialogTitle => 'Hapus PDF Secara Permanen?';

  @override
  String get deleteDocumentDialogBody =>
      'Tindakan ini menghapus salinan PDF lokal dari penyimpanan aplikasi.';

  @override
  String get movedToVaultNotice => 'Dipindahkan ke Brankas Pribadi';

  @override
  String get viewerEncryptedTitle => 'PDF Dilindungi Kata Sandi';

  @override
  String get viewerEncryptedSubtitle =>
      'Masukkan kata sandi dokumen untuk menampilkan halaman secara lokal di memori. Sandi tidak pernah disimpan.';

  @override
  String get viewerPasswordHint => 'Kata sandi dokumen';

  @override
  String get viewerUnlockButton => 'Buka Kunci & Lihat';

  @override
  String get viewerInvalidPasswordError =>
      'Kata sandi salah. Silakan coba lagi.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'PDF Eksternal Dibuka — Alat Cepat:';

  @override
  String get viewerDismissBanner => 'Tutup';

  @override
  String get vaultGateTitle => 'Brankas Pribadi Biometrik';

  @override
  String get vaultGateSubtitle =>
      'PDF rahasia di Brankas disembunyikan sepenuhnya dari Terbaru & Pustaka hingga dibuka dengan sidik jari atau biometrik perangkat.';

  @override
  String vaultLockedCountBadge(int count) {
    return '$count PDF Terlindungi di Brankas';
  }

  @override
  String get vaultUnlockCta => 'Buka Brankas Pribadi';

  @override
  String get vaultPhaseReadyNote => 'Perisai enkripsi biometrik lokal aktif.';

  @override
  String get settingsAppearanceSection => 'Tampilan & Bahasa';

  @override
  String get settingsPaperSection => 'Format Kertas PDF Bawaan';

  @override
  String get settingsPaperAutoNote =>
      'Disesuaikan otomatis menurut wilayah (A4 internasional, US Letter untuk Inggris) atau atur di bawah.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Otomatis ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Ruang Kerja Studio Offline';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'PDF Terpilih: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Siap memilih atau memindai file secara offline.';

  @override
  String get scanIntakeCameraTitle => 'Pindai Kamera Cerdas';

  @override
  String get scanIntakeCameraSubtitle =>
      'Deteksi tepi otomatis & pencahayaan dokumen tajam';

  @override
  String get scanIntakeGalleryTitle => 'Galeri Foto & HEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'Pilih banyak foto JPG, PNG & HEIC sekaligus';

  @override
  String get scanIntakeFilesTitle => 'Telusuri File Gambar';

  @override
  String get scanIntakeFilesSubtitle =>
      'Impor file HEIC, PNG, atau JPG dari penyimpanan';

  @override
  String get filterOriginal => 'Asli';

  @override
  String get filterCrispBw => 'Hitam Putih';

  @override
  String get filterMagicContrast => 'Kontras Cerdas';

  @override
  String get filterGrayscale => 'Abu-abu';

  @override
  String get filterApplyToAll => 'Terapkan filter ke semua halaman';

  @override
  String get cropEditorTitle => 'Potong Perspektif & Filter';

  @override
  String get cropResetFullPage => 'Satu Halaman Penuh';

  @override
  String get cropRotate90 => 'Putar 90°';

  @override
  String get cropApplyButton => 'Terapkan';

  @override
  String get cropBadgeAdjusted => 'Dipotong';

  @override
  String get pageMoveLeftTooltip => 'Pindah ke awal';

  @override
  String get pageMoveRightTooltip => 'Pindah ke akhir';

  @override
  String get pageCropFilterAction => 'Potong';

  @override
  String get addMorePagesButton => 'Tambah Halaman';

  @override
  String get clearAllPagesButton => 'Hapus Semua';

  @override
  String get marginPresetLabel => 'Margin';

  @override
  String get marginNone => 'Tanpa Margin';

  @override
  String get marginCompact => 'Rapat';

  @override
  String get marginStandard => 'Standar';

  @override
  String get outputFileNameLabel => 'Nama File PDF';

  @override
  String createPdfCtaPages(int count) {
    return 'Buat PDF ($count Halaman)';
  }

  @override
  String get exportingPdfProgress => 'Membuat PDF Offline…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Paket Gratis: Hingga $limit halaman per PDF (Tanpa Tanda Air). Buka Pro untuk halaman tanpa batas.';
  }

  @override
  String get upgradeToProShort => 'Buka Pro';

  @override
  String get celebrationHeadline => 'PDF Siap • Tanpa Tanda Air';

  @override
  String get celebrationStoredLocallyPill =>
      'Tanpa Tanda Air • Tersimpan Lokal';

  @override
  String get celebrationSharePdfCta => 'Bagikan PDF';

  @override
  String get celebrationOpenViewerCta => 'Buka Dokumen';

  @override
  String get celebrationDoneCta => 'Selesai';

  @override
  String get pickerSelectPdfTitle => 'Pilih Dokumen PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'Pilih dari Pustaka lokal Anda atau telusuri file perangkat.';

  @override
  String get pickerChooseFromLibrary => 'Pilih dari Pustaka';

  @override
  String get pickerBrowseDeviceFiles => 'Telusuri File';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Terbuka)';
  }

  @override
  String get changePdfButton => 'Ganti';

  @override
  String get compressorScreenTitle => 'Kompres PDF';

  @override
  String get compressorCtaButton => 'Kompres PDF';

  @override
  String get compressingProgressLabel => 'Mengompres Secara Offline…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Sebelum: $before → Sesudah: $after (Hemat $percent%!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Siap Unggah Portal';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Ringkasan';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Kuota Ekspor Harian Gratis: sisa $remaining dari $total (Tanpa Tanda Air)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Anda telah menggunakan 2 ekspor gratis hari ini. Buka Pro untuk kompresi, gabung & tanda tangan tanpa batas.';

  @override
  String get quotaProPortalTierBanner =>
      'Mode < 2 MB untuk portal resmi adalah fitur Pro. Pilih Ringan/Maksimal gratis atau buka Pro.';

  @override
  String get mergeSplitScreenTitle => 'Gabung, Pisah & Atur';

  @override
  String get tabMergePdfs => 'Gabung PDF';

  @override
  String get tabSplitOrganize => 'Pisah & Atur';

  @override
  String get mergeAddPdfsButton => 'Tambah PDF';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    return '$fileCount PDF • Total $pageCount Halaman';
  }

  @override
  String get mergeCtaButton => 'Gabungkan File PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Tambahkan minimal 2 file PDF untuk diurutkan dan digabungkan.';

  @override
  String get rangeInputHint => 'Rentang halaman (mis. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Pilih Rentang';

  @override
  String get rangeExtractKeepAction => 'Ambil Rentang Saja';

  @override
  String get rangeErrorInvalid =>
      'Masukkan nomor halaman yang valid sesuai jumlah halaman dokumen.';

  @override
  String get organizeSelectAll => 'Pilih Semua';

  @override
  String get organizeRotateSelected => 'Putar 90°';

  @override
  String get organizeDeleteSelected => 'Hapus Pilihan';

  @override
  String get organizeResetOriginal => 'Atur Ulang';

  @override
  String organizeExportCta(int count) {
    return 'Ekspor PDF ($count Halaman)';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF ke Gambar';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Cepat)';

  @override
  String get dpi300Label => '300 DPI (Cetak Tajam)';

  @override
  String get exportAllPagesToggle => 'Ekspor Semua Halaman';

  @override
  String get convertToImagesCta => 'Ubah ke Gambar';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    return '$count Gambar • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Simpan ke Galeri';

  @override
  String get exportZipCta => 'Ekspor .ZIP';

  @override
  String get shareImagesCta => 'Bagikan Gambar';

  @override
  String savedToPhotosSuccess(int count) {
    return '$count gambar disimpan ke Galeri';
  }

  @override
  String get quotaHankoProBanner =>
      'Stempel elektronik Hanko Jepang (Maruin, Tanggal & Kakuin) termasuk dalam Offline Pro. Tanda tangan tulis tangan tersedia di paket Gratis.';

  @override
  String get quotaPasswordProBanner =>
      'Kunci & buka sandi PDF AES termasuk fitur Pro.';

  @override
  String get quotaVaultProBanner =>
      'Brankas Pribadi Biometrik termasuk dalam Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Tanda Tangan & Stempel';

  @override
  String get addSignatureButton => '+ Tanda Tangan';

  @override
  String get addHankoButton => '+ Stempel Hanko';

  @override
  String get savedStampsButton => 'Tersimpan';

  @override
  String get noSavedStampsEmpty =>
      'Belum ada tanda tangan atau stempel tersimpan.';

  @override
  String get saveToStampsToggle => 'Simpan untuk dipakai lagi';

  @override
  String get defaultSignatureStampLabel => 'Tanda Tangan';

  @override
  String get signaturePadTitle => 'Gambar Tanda Tangan';

  @override
  String get inkColorBlack => 'Hitam';

  @override
  String get inkColorNavy => 'Biru Tua';

  @override
  String get inkColorVermilion => 'Merah Stempel';

  @override
  String get nibWeightFine => 'Tipis';

  @override
  String get nibWeightMedium => 'Sedang';

  @override
  String get nibWeightBold => 'Tebal';

  @override
  String get actionUndo => 'Urungkan';

  @override
  String get actionClear => 'Bersihkan';

  @override
  String get placeOnDocumentButton => 'Tempel di Halaman';

  @override
  String pageChipLabel(int page) {
    return 'Hal. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'Hal. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Buat Stempel Hanko Jepang';

  @override
  String get hankoTextFieldLabel => 'Teks Stempel (1–4 karakter)';

  @override
  String get hankoTopBandLabel => 'Baris Atas (Divisi / Jabatan)';

  @override
  String get hankoBottomBandLabel => 'Baris Bawah (Nama / Paraf)';

  @override
  String get hankoSquareTextLabel => 'Teks Stempel Persegi';

  @override
  String get hankoCalendarGregorian => 'TTTT.BB.HH';

  @override
  String get hankoCalendarReiwa => 'Era Reiwa';

  @override
  String get hankoPickDateButton => 'Ubah Tanggal';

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
  String get stampScaleSmaller => 'Kecilkan −';

  @override
  String get stampScaleLarger => 'Besarkan +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Duplikat';

  @override
  String applyAndSavePdfCta(int count) {
    return 'Terapkan & Simpan PDF ($count Item)';
  }

  @override
  String get passwordStudioTitle => 'Kunci Sandi PDF';

  @override
  String get tabLockPdf => 'Kunci PDF (AES)';

  @override
  String get tabUnlockPdf => 'Buka Kunci PDF';

  @override
  String get openPasswordLabel => 'Sandi Pembuka (Wajib)';

  @override
  String get confirmOpenPasswordLabel => 'Konfirmasi Sandi Pembuka';

  @override
  String get ownerPasswordOptionalLabel => 'Sandi Izin / Pemilik (Opsional)';

  @override
  String get currentPdfPasswordLabel => 'Sandi PDF Saat Ini';

  @override
  String get offlineAesReminder =>
      'Enkripsi AES 100% Offline • Kata sandi tidak pernah diunggah atau disimpan — simpan sandi Anda dengan aman.';

  @override
  String get passwordMismatchError => 'Kata sandi tidak cocok.';

  @override
  String get passwordEmptyError => 'Masukkan kata sandi.';

  @override
  String get lockPdfCta => 'Enkripsi & Kunci PDF';

  @override
  String get unlockPdfCta => 'Buka Kunci & Hapus Sandi';

  @override
  String get vaultUnlockedTitle => 'Brankas Pribadi (Terbuka)';

  @override
  String get vaultAutoLockNotice =>
      'Mengunci otomatis seketika saat aplikasi di latar belakang';

  @override
  String get vaultLockNowTooltip => 'Kunci Sekarang';

  @override
  String get vaultAddFromLibraryButton => '+ Tambah PDF ke Brankas';

  @override
  String get vaultEmptyUnlocked =>
      'Brankas Pribadi Anda kosong. Pindahkan PDF rahasia ke sini agar tersembunyi dari Pustaka.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Biometrik atau kunci layar belum diatur di perangkat ini. Aktifkan kunci layar di Setelan sistem terlebih dahulu.';

  @override
  String get vaultAuthFailedError => 'Autentikasi dibatalkan atau gagal.';

  @override
  String get vaultAuthReason =>
      'Verifikasi untuk membuka Brankas Pribadi offline Anda';

  @override
  String get onboardingSkipButton => 'Lewati';

  @override
  String get onboardingNextButton => 'Berikutnya';

  @override
  String get onboardingStartButton => 'Mulai Studio';

  @override
  String get onboardingSlide1Title => 'Pindai & Konversi 100% Offline';

  @override
  String get onboardingSlide1Body =>
      'Ubah hasil pindai kamera, foto, dan file HEIC menjadi PDF tajam tanpa watermark di perangkat Anda — tanpa cloud.';

  @override
  String get onboardingSlide2Title => 'Kompresi Cerdas < 2 MB untuk Portal';

  @override
  String get onboardingSlide2Body =>
      'Kecilkan PDF besar untuk portal lamaran kerja & instansi, atau gabung, pisah, dan putar halaman dalam hitungan detik.';

  @override
  String get onboardingSlide3Title => 'Tanda Tangan, Stempel & Brankas Pribadi';

  @override
  String get onboardingSlide3Body =>
      'Tambahkan tanda tangan tinta halus, enkripsi kata sandi AES, dan perlindungan Brankas Pribadi biometrik.';

  @override
  String get onboardingPaperPrompt => 'Ukuran Kertas Bawaan';

  @override
  String get celebrationSaveToDeviceCta => 'Simpan Salinan ke Perangkat';

  @override
  String get celebrationSavedToDeviceToast =>
      'Salinan PDF berhasil disimpan ke perangkat.';

  @override
  String get celebrationRenameTooltip => 'Ubah Nama PDF';

  @override
  String librarySelectedCountLabel(int count) {
    return '$count Dipilih';
  }

  @override
  String get librarySelectAllTooltip => 'Pilih Semua';

  @override
  String get libraryClearSelectionTooltip => 'Batal Pilih';

  @override
  String batchDeleteConfirmTitle(int count) {
    return 'Hapus $count PDF terpilih?';
  }

  @override
  String get batchDeleteConfirmBody =>
      'File PDF yang dipilih akan dihapus permanen dari pustaka offline Anda.';

  @override
  String get settingsReplayOnboardingButton => 'Lihat Ulang Panduan Awal';

  @override
  String get proSubtitle =>
      '100% Offline • Tanpa Cloud • Tanpa Watermark di Gratis & Pro';

  @override
  String get proActiveBadge => 'Pro Aktif';

  @override
  String get proActiveSubtitle =>
      'Semua alat PDF offline, stempel, enkripsi AES, Brankas Pribadi & bebas iklan telah aktif.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Halaman tak terbatas, kompresi portal < 2 MB, stempel Hanko, kunci AES, Brankas & 0 iklan.';

  @override
  String get proBenefitUnlimitedPages =>
      'Halaman & ekspor PDF harian tanpa batas';

  @override
  String get proBenefitPortalCompression =>
      'Kompresi Cerdas < 2 MB untuk Portal Kerja & CPNS';

  @override
  String get proBenefitHankoSuite =>
      '3 Gaya Stempel Hanko (Bulat, Tanggal & Persegi)';

  @override
  String get proBenefitAesPassword => 'Kunci & Buka Sandi PDF AES Offline';

  @override
  String get proBenefitPrivateVault =>
      'Brankas PDF Pribadi dengan Kunci Biometrik';

  @override
  String get proBenefitAdFree => 'Studio Presisi 100% Bebas Iklan';

  @override
  String get proBestValueBadge => 'Paling Hemat';

  @override
  String get proYearlySubtitle => 'Ditagih tahunan • Hemat 58%';

  @override
  String get proLifetimeSubtitle =>
      'Sekali bayar selamanya • Tanpa biaya berulang';

  @override
  String get proMonthlySubtitle => 'Bulanan fleksibel • Batalkan kapan saja';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / bln';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / thn';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Lanjutkan — $price';
  }

  @override
  String get proProcessingLabel => 'Memproses…';

  @override
  String get proPurchaseRestoredToast => 'Pembelian Pro berhasil dipulihkan.';

  @override
  String get proNoPurchasesFoundToast =>
      'Tidak ditemukan pembelian Pro sebelumnya di akun ini.';

  @override
  String get proPurchaseErrorToast =>
      'Pembelian belum dapat diselesaikan. Silakan coba lagi.';

  @override
  String get proApple312ComplianceNotice =>
      'Langganan diperpanjang otomatis kecuali dibatalkan minimal 24 jam sebelum akhir periode berjalan. Akun Anda akan ditagih dalam 24 jam sebelum periode berakhir. Kelola atau batalkan kapan saja di pengaturan akun toko Anda. Paket Selamanya adalah pembelian sekali bayar tanpa perpanjangan.';

  @override
  String get privacyPolicyTitle => 'Kebijakan Privasi';

  @override
  String get termsOfUseTitle => 'Ketentuan Penggunaan';
}
