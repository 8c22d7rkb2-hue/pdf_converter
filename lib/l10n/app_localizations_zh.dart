// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'PDF轉換・壓縮・電子印章';

  @override
  String get studioSubtitle => '100% 離線高精準度文件工作室';

  @override
  String get offlinePrivacyBadge => '100% 離線處理 • 零雲端上傳';

  @override
  String get navStudio => '工作室';

  @override
  String get navLibrary => '文件庫';

  @override
  String get navVault => '保險箱';

  @override
  String get navSettings => '設定';

  @override
  String get sectionCoreTools => 'PDF 工具';

  @override
  String get sectionSecurityAndVault => '安全防護與印章';

  @override
  String get toolPhotoToPdfTitle => '照片轉 PDF';

  @override
  String get toolPhotoToPdfSubtitle => '批次將 HEIC、JPG、PNG 轉為 PDF';

  @override
  String get toolCameraScanTitle => '相機掃描';

  @override
  String get toolCameraScanSubtitle => '自動邊緣校正與清晰黑白濾鏡';

  @override
  String get toolCompressPdfTitle => 'PDF 壓縮';

  @override
  String get toolCompressPdfSubtitle => '縮減至 2 MB 以下方便網站上傳';

  @override
  String get toolMergeSplitTitle => '合併與整理';

  @override
  String get toolMergeSplitSubtitle => '多檔合併、擷取頁面、排序與旋轉';

  @override
  String get toolPdfToImageTitle => 'PDF 轉圖片';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI 高畫質 JPG 或 PNG';

  @override
  String get toolHankoSignTitle => '簽名與電子印章';

  @override
  String get toolHankoSignSubtitle => '手寫簽名與朱紅印鑑蓋印';

  @override
  String get toolPasswordLockTitle => '密碼保護';

  @override
  String get toolPasswordLockSubtitle => '離線 AES PDF 加密與解鎖';

  @override
  String get toolPrivateVaultTitle => '私密保險箱';

  @override
  String get toolPrivateVaultSubtitle => '生物辨識保護的本機加密資料夾';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US Letter';

  @override
  String get paperFitImage => '依圖片原始尺寸';

  @override
  String defaultPaperBadge(String paper) {
    return '預設紙張：$paper';
  }

  @override
  String get compressionLightTitle => '高畫質 (~200 DPI)';

  @override
  String get compressionLightSubtitle => '保留清晰列印畫質並適度縮減檔案';

  @override
  String get compressionBalancedTitle => '標準・網站上傳 (2 MB 以下)';

  @override
  String get compressionBalancedSubtitle => '專為求職、簽證與政府網站上傳最佳化';

  @override
  String get compressionMaxTitle => '極限壓縮 (~96 DPI)';

  @override
  String get compressionMaxSubtitle => '最小檔案容量，適合通訊軟體與郵件傳送';

  @override
  String get compressionBeforeLabel => '壓縮前';

  @override
  String get compressionAfterLabel => '壓縮後';

  @override
  String compressionSavedPercent(String percent) {
    return '減少 $percent%';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after（減少 $percent%）';
  }

  @override
  String get hankoStyleMaruin => '圓章（私章）';

  @override
  String get hankoStyleHizukein => '日期章（收發章）';

  @override
  String get hankoStyleKakuin => '方章（公司章／核准章）';

  @override
  String get hankoLegalNotice => '※本功能產生之印影為日常辦公視覺電子印章，並非政府憑證機構核發之數位憑證。';

  @override
  String get proTitle => '升級至無限離線 Pro';

  @override
  String get proZeroWatermarkBadge => '免費方案亦完全無浮水印';

  @override
  String get proPlanMonthlyTitle => '月費方案';

  @override
  String get proPlanYearlyTitle => '年費方案';

  @override
  String get proPlanLifetimeTitle => '終身版';

  @override
  String get proPlanLifetimeLabel => '一次買斷';

  @override
  String get restorePurchases => '恢復購買項目';

  @override
  String get settingsLegalSectionTitle => '關於與法律資訊';

  @override
  String get settingsPublisherLabel => '發行者';

  @override
  String get settingsSupportEmailLabel => '支援服務';

  @override
  String get settingsOfflineGuarantee =>
      '所有 PDF 轉換、壓縮與簽名皆 100% 於您的裝置本機完成，絕不上傳外部伺服器。';

  @override
  String get themeLightLabel => '淺色';

  @override
  String get themeDarkLabel => '深色';

  @override
  String get themeSystemLabel => '系統預設';

  @override
  String get languageSelectorLabel => '語言';

  @override
  String get foundationReadyBanner => '離線原生 PDF 引擎已就緒';

  @override
  String get importPdfButton => '匯入 PDF';

  @override
  String get recentDocumentsTitle => '最近的文件';

  @override
  String get viewAllLibraryButton => '查看全部';

  @override
  String get emptyRecentTitle => '工作室尚無 PDF 文件';

  @override
  String get emptyRecentSubtitle =>
      '匯入現有 PDF，或點擊上方「相機掃描」、「照片轉 PDF」開始使用 — 100% 離線。';

  @override
  String pageCountLabel(int count) {
    return '$count 頁';
  }

  @override
  String get encryptedBadgeLabel => '已加密';

  @override
  String get librarySearchHint => '依標題搜尋 PDF…';

  @override
  String get filterAllLabel => '全部';

  @override
  String get filterFavoritesLabel => '常用項目';

  @override
  String get newFolderButton => '+ 新增資料夾';

  @override
  String get newFolderDialogTitle => '新增資料夾';

  @override
  String get renameFolderDialogTitle => '重新命名資料夾';

  @override
  String get deleteFolderDialogTitle => '刪除此資料夾？';

  @override
  String get deleteFolderDialogBody => '資料夾內的 PDF 文件不會被刪除，仍會安全保留於文件庫中。';

  @override
  String get folderNameHint => '資料夾名稱';

  @override
  String get noFolderUnassigned => '未分類（全部文件庫）';

  @override
  String get sortRecentLabel => '最近開啟';

  @override
  String get sortNameAscLabel => '名稱 A–Z';

  @override
  String get sortSizeDescLabel => '檔案最大';

  @override
  String get emptyLibraryFilteredTitle => '找不到符合的文件';

  @override
  String get sourceImported => '已匯入';

  @override
  String get sourceCameraScan => '掃描';

  @override
  String get sourcePhotoToPdf => '照片 PDF';

  @override
  String get sourceCompressed => '已壓縮';

  @override
  String get sourceMerged => '已合併';

  @override
  String get sourceOrganized => '已整理';

  @override
  String get sourceSignedHanko => '已簽署';

  @override
  String get sourcePasswordLocked => 'AES 加密';

  @override
  String get sourcePasswordUnlocked => '已解鎖';

  @override
  String get actionOpen => '開啟';

  @override
  String get actionShare => '分享';

  @override
  String get actionRename => '重新命名';

  @override
  String get actionMoveToFolder => '移至資料夾';

  @override
  String get actionMoveToVault => '移至私密保險箱';

  @override
  String get actionRemoveFromVault => '還原至文件庫';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionCancel => '取消';

  @override
  String get actionSave => '儲存';

  @override
  String get actionCreate => '建立';

  @override
  String get renameDocumentDialogTitle => '重新命名 PDF';

  @override
  String get deleteDocumentDialogTitle => '永久刪除此 PDF？';

  @override
  String get deleteDocumentDialogBody => '此操作將從應用程式儲存空間移除此 PDF 本機檔案。';

  @override
  String get movedToVaultNotice => '已移至私密保險箱';

  @override
  String get viewerEncryptedTitle => '受密碼保護的 PDF';

  @override
  String get viewerEncryptedSubtitle => '請輸入密碼以於本機記憶體內開啟頁面，系統絕不會儲存您的密碼。';

  @override
  String get viewerPasswordHint => '輸入文件密碼';

  @override
  String get viewerUnlockButton => '解鎖並檢視';

  @override
  String get viewerInvalidPasswordError => '密碼不正確，請再試一次。';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => '已開啟外部 PDF — 快速工具：';

  @override
  String get viewerDismissBanner => '關閉';

  @override
  String get vaultGateTitle => '生物辨識私密保險箱';

  @override
  String get vaultGateSubtitle =>
      '移入保險箱的機密 PDF 將完全隱藏於「最近的文件」與「文件庫」之外，僅能透過指紋、臉部或裝置生物辨識解鎖。';

  @override
  String vaultLockedCountBadge(int count) {
    return '保險箱內受保護 PDF：$count 份';
  }

  @override
  String get vaultUnlockCta => '解鎖私密保險箱';

  @override
  String get vaultPhaseReadyNote => '本機生物辨識防護已啟用。';

  @override
  String get settingsAppearanceSection => '外觀與語言';

  @override
  String get settingsPaperSection => '預設 PDF 紙張格式';

  @override
  String get settingsPaperAutoNote => '依地區自動套用標準尺寸（國際 A4／美規 US Letter），或於下方自訂。';

  @override
  String settingsUseLocaleDefault(String paper) {
    return '自動 ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => '離線工作區';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return '已選取 PDF：$title';
  }

  @override
  String get toolWorkspaceNoDocument => '準備好於本機離線處理您的檔案。';

  @override
  String get scanIntakeCameraTitle => '智慧相機文件掃描';

  @override
  String get scanIntakeCameraSubtitle => '自動偵測邊緣、梯形校正與文字增晰';

  @override
  String get scanIntakeGalleryTitle => '相簿與 HEIC 照片';

  @override
  String get scanIntakeGallerySubtitle => '批次選取多張 JPG、PNG 與 HEIC 照片';

  @override
  String get scanIntakeFilesTitle => '瀏覽圖片檔案';

  @override
  String get scanIntakeFilesSubtitle => '從「檔案」匯入 HEIC、PNG 或 JPG';

  @override
  String get filterOriginal => '原圖';

  @override
  String get filterCrispBw => '清晰黑白';

  @override
  String get filterMagicContrast => '智慧增晰';

  @override
  String get filterGrayscale => '灰階';

  @override
  String get filterApplyToAll => '套用濾鏡至所有頁面';

  @override
  String get cropEditorTitle => '四點透視裁切與濾鏡';

  @override
  String get cropResetFullPage => '重設全頁';

  @override
  String get cropRotate90 => '旋轉 90°';

  @override
  String get cropApplyButton => '套用';

  @override
  String get cropBadgeAdjusted => '已裁切';

  @override
  String get pageMoveLeftTooltip => '往前移';

  @override
  String get pageMoveRightTooltip => '往後移';

  @override
  String get pageCropFilterAction => '裁切';

  @override
  String get addMorePagesButton => '新增頁面';

  @override
  String get clearAllPagesButton => '全部清除';

  @override
  String get marginPresetLabel => '邊界';

  @override
  String get marginNone => '無邊界';

  @override
  String get marginCompact => '窄邊界';

  @override
  String get marginStandard => '標準';

  @override
  String get outputFileNameLabel => '輸出檔案名稱';

  @override
  String createPdfCtaPages(int count) {
    return '建立 PDF ($count 頁)';
  }

  @override
  String get exportingPdfProgress => '正在本機離線產生 PDF…';

  @override
  String freePageLimitBanner(int limit) {
    return '免費方案每份 PDF 最多 $limit 頁（完全無浮水印）。升級 Pro 可享無限頁數。';
  }

  @override
  String get upgradeToProShort => '升級 Pro';

  @override
  String get celebrationHeadline => 'PDF 已就緒 • 無浮水印';

  @override
  String get celebrationStoredLocallyPill => '零浮水印 • 安全儲存於本機';

  @override
  String get celebrationSharePdfCta => '分享 PDF';

  @override
  String get celebrationOpenViewerCta => '開啟文件';

  @override
  String get celebrationDoneCta => '完成';

  @override
  String get pickerSelectPdfTitle => '選擇 PDF 文件';

  @override
  String get pickerSelectPdfSubtitle => '從本機文件庫選取，或瀏覽裝置上的檔案。';

  @override
  String get pickerChooseFromLibrary => '從文件庫選取';

  @override
  String get pickerBrowseDeviceFiles => '瀏覽檔案';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (已解鎖)';
  }

  @override
  String get changePdfButton => '更換';

  @override
  String get compressorScreenTitle => '壓縮 PDF';

  @override
  String get compressorCtaButton => '壓縮 PDF';

  @override
  String get compressingProgressLabel => '正在離線壓縮…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return '壓縮前：$before → 壓縮後：$after（減少 $percent%！）';
  }

  @override
  String get portalReadyUnder2MbBadge => '2.0 MB 以下 • 符合網站上傳';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => '結果摘要';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return '今日免費進階匯出剩餘：$remaining/$total 次（無浮水印）';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      '今日 2 次免費進階匯出已用完。升級至 Pro 即可無限次離線壓縮、合併與簽署。';

  @override
  String get quotaProPortalTierBanner =>
      '「標準・網站上傳 (2 MB 以下)」為 Pro 專屬功能。您可免費使用高畫質／極限壓縮，或升級至 Pro。';

  @override
  String get mergeSplitScreenTitle => '合併、分割與整理';

  @override
  String get tabMergePdfs => '合併 PDF';

  @override
  String get tabSplitOrganize => '分割與整理';

  @override
  String get mergeAddPdfsButton => '新增 PDF';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    return '$fileCount 份 PDF • 共 $pageCount 頁';
  }

  @override
  String get mergeCtaButton => '合併並輸出 PDF';

  @override
  String get mergeNeedAtLeastTwoHint => '請至少加入 2 份 PDF 檔案以調整順序並合併。';

  @override
  String get rangeInputHint => '頁碼範圍（例如 1-3, 5）';

  @override
  String get rangeSelectAction => '選取範圍';

  @override
  String get rangeExtractKeepAction => '僅擷取範圍';

  @override
  String get rangeErrorInvalid => '請輸入文件頁數範圍內的有效頁碼。';

  @override
  String get organizeSelectAll => '全選';

  @override
  String get organizeRotateSelected => '旋轉 90°';

  @override
  String get organizeDeleteSelected => '刪除已選';

  @override
  String get organizeResetOriginal => '重設';

  @override
  String organizeExportCta(int count) {
    return '匯出 PDF ($count 頁)';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF 轉圖片';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (快速)';

  @override
  String get dpi300Label => '300 DPI (高解析列印)';

  @override
  String get exportAllPagesToggle => '匯出所有頁面';

  @override
  String get convertToImagesCta => '轉換為圖片';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    return '$count 張圖片 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => '儲存至相簿';

  @override
  String get exportZipCta => '匯出 .ZIP';

  @override
  String get shareImagesCta => '分享圖片';

  @override
  String savedToPhotosSuccess(int count) {
    return '已將 $count 張圖片儲存至相簿';
  }

  @override
  String get quotaHankoProBanner => '電子印章（圓章、日期章與方章）屬於離線 Pro 功能；手寫簽名可於免費方案中使用。';

  @override
  String get quotaPasswordProBanner => 'AES PDF 密碼加密與解鎖為 Pro 專屬功能。';

  @override
  String get quotaVaultProBanner => '生物辨識私密保險箱屬於離線 Pro 功能。';

  @override
  String get signHankoScreenTitle => '手寫簽名與電子印章';

  @override
  String get addSignatureButton => '+ 手寫簽名';

  @override
  String get addHankoButton => '+ 電子印章';

  @override
  String get savedStampsButton => '已存印章';

  @override
  String get noSavedStampsEmpty => '尚無已儲存的簽名或電子印章。';

  @override
  String get saveToStampsToggle => '儲存供日後重複使用';

  @override
  String get defaultSignatureStampLabel => '手寫簽名';

  @override
  String get signaturePadTitle => '繪製手寫簽名';

  @override
  String get inkColorBlack => '墨黑';

  @override
  String get inkColorNavy => '深藍';

  @override
  String get inkColorVermilion => '朱紅';

  @override
  String get nibWeightFine => '細字';

  @override
  String get nibWeightMedium => '適中';

  @override
  String get nibWeightBold => '粗體';

  @override
  String get actionUndo => '復原';

  @override
  String get actionClear => '清除';

  @override
  String get placeOnDocumentButton => '放置於頁面';

  @override
  String pageChipLabel(int page) {
    return '第 $page 頁';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return '第 $page 頁 ($count)';
  }

  @override
  String get hankoGeneratorTitle => '製作電子印章';

  @override
  String get hankoTextFieldLabel => '印面文字（1–4 字）';

  @override
  String get hankoTopBandLabel => '上欄（部門／職稱）';

  @override
  String get hankoBottomBandLabel => '下欄（姓名／核准）';

  @override
  String get hankoSquareTextLabel => '方章文字';

  @override
  String get hankoCalendarGregorian => '西元 (YYYY.MM.DD)';

  @override
  String get hankoCalendarReiwa => '日本令和年號';

  @override
  String get hankoPickDateButton => '變更日期';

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
  String get stampScaleSmaller => '縮小 −';

  @override
  String get stampScaleLarger => '放大 +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => '複製';

  @override
  String applyAndSavePdfCta(int count) {
    return '套用並儲存 PDF ($count 項)';
  }

  @override
  String get passwordStudioTitle => 'PDF 密碼保護';

  @override
  String get tabLockPdf => '加密鎖定 (AES)';

  @override
  String get tabUnlockPdf => '移除密碼';

  @override
  String get openPasswordLabel => '開啟密碼（必填）';

  @override
  String get confirmOpenPasswordLabel => '確認開啟密碼';

  @override
  String get ownerPasswordOptionalLabel => '權限密碼（選填）';

  @override
  String get currentPdfPasswordLabel => '目前的 PDF 密碼';

  @override
  String get offlineAesReminder => '100% 離線 AES 加密 • 密碼絕不會上傳或儲存，請妥善保管您的密碼。';

  @override
  String get passwordMismatchError => '兩次輸入的密碼不一致。';

  @override
  String get passwordEmptyError => '請輸入密碼。';

  @override
  String get lockPdfCta => '加密並儲存 PDF';

  @override
  String get unlockPdfCta => '解鎖並移除密碼';

  @override
  String get vaultUnlockedTitle => '私密保險箱（已解鎖）';

  @override
  String get vaultAutoLockNotice => '切換至背景時將立即自動上鎖';

  @override
  String get vaultLockNowTooltip => '立即上鎖';

  @override
  String get vaultAddFromLibraryButton => '+ 將 PDF 加入保險箱';

  @override
  String get vaultEmptyUnlocked => '私密保險箱目前為空。將機密 PDF 移至此處即可從文件庫中隱藏。';

  @override
  String get vaultDeviceNotConfiguredError =>
      '此裝置尚未設定生物辨識或螢幕鎖定，請先至系統「設定」啟用螢幕鎖定。';

  @override
  String get vaultAuthFailedError => '驗證已取消或失敗。';

  @override
  String get vaultAuthReason => '請驗證身分以解鎖離線私密保險箱';

  @override
  String get onboardingSkipButton => '略過';

  @override
  String get onboardingNextButton => '下一步';

  @override
  String get onboardingStartButton => '開始使用';

  @override
  String get onboardingSlide1Title => '100% 離線掃描與 PDF 轉換';

  @override
  String get onboardingSlide1Body => '在本機將相機掃描、照片與 HEIC 圖檔轉為清晰無浮水印的 PDF，零雲端上傳。';

  @override
  String get onboardingSlide2Title => '低於 2 MB 的智慧上傳壓縮';

  @override
  String get onboardingSlide2Body =>
      '為求職、簽證與政府網站快速縮減 PDF 檔案大小，數秒內完成合併、分割與頁面旋轉。';

  @override
  String get onboardingSlide3Title => '手寫簽名、電子印鑑與私密保險箱';

  @override
  String get onboardingSlide3Body => '支援流暢手寫簽名、朱紅印章、AES 密碼加密與生物辨識私密保險箱。';

  @override
  String get onboardingPaperPrompt => '預設紙張尺寸';

  @override
  String get celebrationSaveToDeviceCta => '另存副本至裝置';

  @override
  String get celebrationSavedToDeviceToast => '已將 PDF 副本儲存至您的裝置。';

  @override
  String get celebrationRenameTooltip => '重新命名 PDF';

  @override
  String librarySelectedCountLabel(int count) {
    return '已選取 $count 項';
  }

  @override
  String get librarySelectAllTooltip => '全選';

  @override
  String get libraryClearSelectionTooltip => '取消選取';

  @override
  String batchDeleteConfirmTitle(int count) {
    return '確定要刪除所選的 $count 份 PDF 嗎？';
  }

  @override
  String get batchDeleteConfirmBody => '所選的 PDF 檔案將從您的離線文件庫中永久移除。';

  @override
  String get settingsReplayOnboardingButton => '重新觀看歡迎導覽';

  @override
  String get proSubtitle => '100% 離線處理 • 零雲端上傳 • 免費版與 Pro 均無浮水印';

  @override
  String get proActiveBadge => 'Pro 已啟用';

  @override
  String get proActiveSubtitle => '所有離線 PDF 工具、電子印章、AES 加密、私密保險箱與無廣告體驗皆已解鎖。';

  @override
  String get proSettingsUpgradeSubtitle =>
      '無限頁數、低於 2 MB 網站上傳壓縮、3 款電子印章、AES 密碼鎖、保險箱與零廣告。';

  @override
  String get proBenefitUnlimitedPages => '頁數與每日進階 PDF 匯出次數無上限';

  @override
  String get proBenefitPortalCompression => '低於 2 MB 求職與政府網站專用智慧壓縮';

  @override
  String get proBenefitHankoSuite => '3 款專業朱紅電子印章（圓印・日期印・方印）';

  @override
  String get proBenefitAesPassword => '完全離線 AES PDF 密碼加密與解鎖';

  @override
  String get proBenefitPrivateVault => '指紋與臉部生物辨識保護的私密保險箱';

  @override
  String get proBenefitAdFree => '100% 無廣告的專業文件工作坊';

  @override
  String get proBestValueBadge => '最超值';

  @override
  String get proYearlySubtitle => '按年計費 • 節省 58%';

  @override
  String get proLifetimeSubtitle => '買斷制 • 一次付費永久擁有，無後續扣款';

  @override
  String get proMonthlySubtitle => '彈性月訂方案 • 可隨時取消';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / 月';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / 年';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return '繼續 — $price';
  }

  @override
  String get proProcessingLabel => '處理中…';

  @override
  String get proPurchaseRestoredToast => '已恢復 Pro 購買項目。';

  @override
  String get proNoPurchasesFoundToast => '此帳號查無先前的 Pro 購買紀錄。';

  @override
  String get proPurchaseErrorToast => '無法完成購買，請再試一次。';

  @override
  String get proApple312ComplianceNotice =>
      '除非在當期結束前至少 24 小時取消，否則訂閱將自動續訂，並於當期結束前 24 小時內向您的帳號扣款。您可隨時前往商店帳號設定管理或取消訂閱。「終身買斷」為一次性付款，不會自動續訂。';

  @override
  String get privacyPolicyTitle => '隱私權政策';

  @override
  String get termsOfUseTitle => '使用條款';
}
