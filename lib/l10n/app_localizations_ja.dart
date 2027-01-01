// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'PDF変換・圧縮・電子印鑑';

  @override
  String get studioSubtitle => '完全オフラインの高精度PDFスタジオ';

  @override
  String get offlinePrivacyBadge => '完全オフライン • クラウド送信ゼロ';

  @override
  String get navStudio => 'スタジオ';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get navVault => '金庫';

  @override
  String get navSettings => '設定';

  @override
  String get sectionCoreTools => 'PDFツール';

  @override
  String get sectionSecurityAndVault => 'セキュリティ・印鑑';

  @override
  String get toolPhotoToPdfTitle => '写真PDF変換';

  @override
  String get toolPhotoToPdfSubtitle => 'HEIC・JPG・PNGを一括PDF化';

  @override
  String get toolCameraScanTitle => '書類スキャン';

  @override
  String get toolCameraScanSubtitle => '自動台形補正・くっきり白黒';

  @override
  String get toolCompressPdfTitle => 'PDF圧縮';

  @override
  String get toolCompressPdfSubtitle => 'Web提出向けに2MB以下へ軽量化';

  @override
  String get toolMergeSplitTitle => 'PDF結合・分割';

  @override
  String get toolMergeSplitSubtitle => '複数結合・ページ抽出・回転整理';

  @override
  String get toolPdfToImageTitle => 'PDFを画像へ';

  @override
  String get toolPdfToImageSubtitle => '150/300 DPIの高画質JPG・PNG出力';

  @override
  String get toolHankoSignTitle => '電子印鑑・署名';

  @override
  String get toolHankoSignSubtitle => '丸印・日付印・角印と手書き署名';

  @override
  String get toolPasswordLockTitle => 'パスワード保護';

  @override
  String get toolPasswordLockSubtitle => 'AES暗号化ロック・解除';

  @override
  String get toolPrivateVaultTitle => 'プライベート金庫';

  @override
  String get toolPrivateVaultSubtitle => '生体認証で守るローカル保管庫';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'USレター';

  @override
  String get paperFitImage => '画像サイズに合わせる';

  @override
  String defaultPaperBadge(String paper) {
    return '標準用紙: $paper';
  }

  @override
  String get compressionLightTitle => '高画質 (~200 DPI)';

  @override
  String get compressionLightSubtitle => '印刷に適した鮮明さを維持して軽量化';

  @override
  String get compressionBalancedTitle => '標準・Web提出用 (2MB以下)';

  @override
  String get compressionBalancedSubtitle => '就職・行政・各種申請ポータルへの提出に最適';

  @override
  String get compressionMaxTitle => '最大圧縮 (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'チャット・メール送信用に最小サイズ化';

  @override
  String get compressionBeforeLabel => '圧縮前';

  @override
  String get compressionAfterLabel => '圧縮後';

  @override
  String compressionSavedPercent(String percent) {
    return '$percent% 削減';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after（$percent% 削減）';
  }

  @override
  String get hankoStyleMaruin => '丸印';

  @override
  String get hankoStyleHizukein => '日付印';

  @override
  String get hankoStyleKakuin => '角印';

  @override
  String get hankoLegalNotice =>
      '※本機能で作成される印影は日常業務向けの視覚的な電子印鑑であり、電子署名法に基づく認証局発行の電子証明書ではありません。';

  @override
  String get proTitle => 'オフラインProにアップグレード';

  @override
  String get proZeroWatermarkBadge => '無料プランでも透かし（ウォーターマーク）一切なし';

  @override
  String get proPlanMonthlyTitle => '月額プラン';

  @override
  String get proPlanYearlyTitle => '年額プラン';

  @override
  String get proPlanLifetimeTitle => '永久ライセンス';

  @override
  String get proPlanLifetimeLabel => '買い切り';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get settingsLegalSectionTitle => 'アプリ情報・法的表記';

  @override
  String get settingsPublisherLabel => '提供元';

  @override
  String get settingsSupportEmailLabel => 'サポート';

  @override
  String get settingsOfflineGuarantee =>
      'PDF変換・圧縮・電子印鑑のすべての処理は端末内のみで完結し、外部サーバーへ送信されません。';

  @override
  String get themeLightLabel => 'ライト';

  @override
  String get themeDarkLabel => 'ダーク';

  @override
  String get themeSystemLabel => '自動';

  @override
  String get languageSelectorLabel => '言語';

  @override
  String get foundationReadyBanner => 'オフラインPDFネイティブ基盤 準備完了';

  @override
  String get importPdfButton => 'PDFを追加';

  @override
  String get recentDocumentsTitle => '最近の書類';

  @override
  String get viewAllLibraryButton => 'すべて表示';

  @override
  String get emptyRecentTitle => 'まだPDF書類がありません';

  @override
  String get emptyRecentSubtitle =>
      '上のツールから書類スキャン・写真PDF変換を始めるか、端末内のPDFを読み込んでください。';

  @override
  String pageCountLabel(int count) {
    return '$countページ';
  }

  @override
  String get encryptedBadgeLabel => '保護済';

  @override
  String get librarySearchHint => 'タイトルでPDFを検索…';

  @override
  String get filterAllLabel => 'すべて';

  @override
  String get filterFavoritesLabel => 'お気に入り';

  @override
  String get newFolderButton => '+ 新規フォルダ';

  @override
  String get newFolderDialogTitle => '新規フォルダを作成';

  @override
  String get renameFolderDialogTitle => 'フォルダ名を変更';

  @override
  String get deleteFolderDialogTitle => 'フォルダを削除しますか？';

  @override
  String get deleteFolderDialogBody => 'フォルダ内のPDFは削除されず、ライブラリにそのまま残ります。';

  @override
  String get folderNameHint => 'フォルダ名';

  @override
  String get noFolderUnassigned => 'フォルダなし（未分類）';

  @override
  String get sortRecentLabel => '最近使った順';

  @override
  String get sortNameAscLabel => '名前順';

  @override
  String get sortSizeDescLabel => 'サイズ順';

  @override
  String get emptyLibraryFilteredTitle => '一致するPDFが見つかりません';

  @override
  String get sourceImported => '取込済';

  @override
  String get sourceCameraScan => 'スキャン';

  @override
  String get sourcePhotoToPdf => '写真PDF';

  @override
  String get sourceCompressed => '圧縮済';

  @override
  String get sourceMerged => '結合済';

  @override
  String get sourceOrganized => '整理済';

  @override
  String get sourceSignedHanko => '署名・印鑑';

  @override
  String get sourcePasswordLocked => 'AES保護';

  @override
  String get sourcePasswordUnlocked => '解除済';

  @override
  String get actionOpen => '開く';

  @override
  String get actionShare => '共有';

  @override
  String get actionRename => '名前を変更';

  @override
  String get actionMoveToFolder => 'フォルダへ移動';

  @override
  String get actionMoveToVault => '金庫へ移動';

  @override
  String get actionRemoveFromVault => 'ライブラリへ戻す';

  @override
  String get actionDelete => '削除';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionSave => '保存';

  @override
  String get actionCreate => '作成';

  @override
  String get renameDocumentDialogTitle => 'PDFの名前を変更';

  @override
  String get deleteDocumentDialogTitle => 'このPDFを完全に削除しますか？';

  @override
  String get deleteDocumentDialogBody => 'アプリ内ストレージからこのPDFファイルを削除します。';

  @override
  String get movedToVaultNotice => 'プライベート金庫へ移動しました';

  @override
  String get viewerEncryptedTitle => 'パスワード保護されたPDF';

  @override
  String get viewerEncryptedSubtitle =>
      '閲覧パスワードを入力してください。パスワードは保存されず、端末メモリ内でのみ照合されます。';

  @override
  String get viewerPasswordHint => 'パスワードを入力';

  @override
  String get viewerUnlockButton => 'ロック解除して表示';

  @override
  String get viewerInvalidPasswordError => 'パスワードが正しくありません。もう一度お試しください。';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => '外部PDFを開きました — クイック操作:';

  @override
  String get viewerDismissBanner => '閉じる';

  @override
  String get vaultGateTitle => '生体認証プライベート金庫';

  @override
  String get vaultGateSubtitle =>
      '金庫に移動した機密PDFは「最近の書類」や「ライブラリ」から完全に非表示となり、生体認証でのみアクセスできます。';

  @override
  String vaultLockedCountBadge(int count) {
    return '保護中の機密PDF: $count件';
  }

  @override
  String get vaultUnlockCta => '生体認証で金庫を開く';

  @override
  String get vaultPhaseReadyNote => '端末内の生体認証保護シールドが有効です。';

  @override
  String get settingsAppearanceSection => '外観と言語';

  @override
  String get settingsPaperSection => '標準の用紙サイズ';

  @override
  String get settingsPaperAutoNote =>
      '地域に応じた標準サイズ（A4 / USレター）を自動選択するか、以下から固定できます。';

  @override
  String settingsUseLocaleDefault(String paper) {
    return '自動 ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'オフライン作業スタジオ';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return '選択中のPDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument => '端末内のファイルをオフラインで安全に処理します。';

  @override
  String get scanIntakeCameraTitle => '書類カメラスキャン';

  @override
  String get scanIntakeCameraSubtitle => '自動フチ検出・台形補正で書類を鮮明に撮影';

  @override
  String get scanIntakeGalleryTitle => '写真・HEICアルバム';

  @override
  String get scanIntakeGallerySubtitle => '複数の写真・HEIC画像を一括で選択';

  @override
  String get scanIntakeFilesTitle => '画像ファイルを選択';

  @override
  String get scanIntakeFilesSubtitle => 'ファイルアプリからHEIC・PNG・JPGを追加';

  @override
  String get filterOriginal => 'オリジナル';

  @override
  String get filterCrispBw => 'くっきり白黒';

  @override
  String get filterMagicContrast => 'マジック補正';

  @override
  String get filterGrayscale => 'グレースケール';

  @override
  String get filterApplyToAll => 'すべてのページに適用';

  @override
  String get cropEditorTitle => '4点台形補正・フィルター';

  @override
  String get cropResetFullPage => '全体に戻す';

  @override
  String get cropRotate90 => '90°回転';

  @override
  String get cropApplyButton => '適用';

  @override
  String get cropBadgeAdjusted => '補正済';

  @override
  String get pageMoveLeftTooltip => '前へ移動';

  @override
  String get pageMoveRightTooltip => '後ろへ移動';

  @override
  String get pageCropFilterAction => '補正';

  @override
  String get addMorePagesButton => 'ページ追加';

  @override
  String get clearAllPagesButton => 'すべて消去';

  @override
  String get marginPresetLabel => '余白';

  @override
  String get marginNone => '余白なし';

  @override
  String get marginCompact => 'コンパクト';

  @override
  String get marginStandard => '標準';

  @override
  String get outputFileNameLabel => '出力ファイル名';

  @override
  String createPdfCtaPages(int count) {
    return 'PDFを作成 ($countページ)';
  }

  @override
  String get exportingPdfProgress => 'オフラインでPDFを生成中…';

  @override
  String freePageLimitBanner(int limit) {
    return '無料プランは1ファイル最大$limitページまで（透かし一切なし）。Proプランで無制限に作成できます。';
  }

  @override
  String get upgradeToProShort => 'Proを見る';

  @override
  String get celebrationHeadline => 'PDF作成完了 • 透かしなし';

  @override
  String get celebrationStoredLocallyPill => '透かしゼロ • 端末内に安全保存';

  @override
  String get celebrationSharePdfCta => 'PDFを共有';

  @override
  String get celebrationOpenViewerCta => 'ビューアで開く';

  @override
  String get celebrationDoneCta => '完了';

  @override
  String get pickerSelectPdfTitle => '対象のPDFを選択';

  @override
  String get pickerSelectPdfSubtitle => 'アプリ内ライブラリまたは端末のファイルから選択してください。';

  @override
  String get pickerChooseFromLibrary => 'ライブラリから選択';

  @override
  String get pickerBrowseDeviceFiles => 'ファイルを参照';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (ロック解除済)';
  }

  @override
  String get changePdfButton => '変更';

  @override
  String get compressorScreenTitle => 'PDF圧縮スタジオ';

  @override
  String get compressorCtaButton => 'PDFを圧縮する';

  @override
  String get compressingProgressLabel => 'オフライン圧縮中…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return '圧縮前: $before → 圧縮後: $after（$percent% 削減！）';
  }

  @override
  String get portalReadyUnder2MbBadge => '2.0MB以下・Web提出対応';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => '結果サマリー';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return '本日の無料ツール出力残り: $remaining/$total回（透かしゼロ）';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      '本日の無料ツール出力（2回）を使い切りました。Proプランへのアップグレードで無制限に利用できます。';

  @override
  String get quotaProPortalTierBanner =>
      '「標準・Web提出用 (2MB以下)」はPro限定機能です。高画質/最大圧縮を選ぶか、Proプランへアップグレードしてください。';

  @override
  String get mergeSplitScreenTitle => 'PDF結合・分割・回転';

  @override
  String get tabMergePdfs => '複数PDFを結合';

  @override
  String get tabSplitOrganize => '分割・ページ整理';

  @override
  String get mergeAddPdfsButton => 'PDFを追加';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    return '$fileCount件のPDF • 合計$pageCountページ';
  }

  @override
  String get mergeCtaButton => 'PDFを結合して出力';

  @override
  String get mergeNeedAtLeastTwoHint => '2つ以上のPDFを追加して順番を並べ替え・結合します。';

  @override
  String get rangeInputHint => 'ページ範囲 (例: 1-3、5)';

  @override
  String get rangeSelectAction => '範囲を選択';

  @override
  String get rangeExtractKeepAction => '範囲のみ抽出';

  @override
  String get rangeErrorInvalid => '有効なページ番号または範囲を入力してください。';

  @override
  String get organizeSelectAll => '全選択';

  @override
  String get organizeRotateSelected => '選択を90°回転';

  @override
  String get organizeDeleteSelected => '選択を削除';

  @override
  String get organizeResetOriginal => 'リセット';

  @override
  String organizeExportCta(int count) {
    return 'PDFを出力 ($countページ)';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDFを画像へ変換';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (標準)';

  @override
  String get dpi300Label => '300 DPI (高精細)';

  @override
  String get exportAllPagesToggle => 'すべてのページを出力';

  @override
  String get convertToImagesCta => '画像に変換する';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    return '$count枚の画像 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => '写真に保存';

  @override
  String get exportZipCta => 'ZIPで出力';

  @override
  String get shareImagesCta => '画像を共有';

  @override
  String savedToPhotosSuccess(int count) {
    return '写真アプリに$count枚の画像を保存しました';
  }

  @override
  String get quotaHankoProBanner =>
      '電子印鑑（丸印・日付印・角印）の押印出力はオフラインPro機能です。手書き署名は無料プランでもご利用いただけます。';

  @override
  String get quotaPasswordProBanner => 'オフラインAES PDFパスワード保護・解除はProプラン限定機能です。';

  @override
  String get quotaVaultProBanner => '生体認証プライベート金庫はProプラン限定機能です。';

  @override
  String get signHankoScreenTitle => '電子印鑑・手書き署名';

  @override
  String get addSignatureButton => '+ 手書き署名';

  @override
  String get addHankoButton => '+ 電子印鑑を作成';

  @override
  String get savedStampsButton => '保存済み印鑑・署名';

  @override
  String get noSavedStampsEmpty => '保存された署名や電子印鑑はまだありません。';

  @override
  String get saveToStampsToggle => '次回使えるように保存する';

  @override
  String get defaultSignatureStampLabel => '手書き署名';

  @override
  String get signaturePadTitle => '手書き署名を作成';

  @override
  String get inkColorBlack => '墨黒';

  @override
  String get inkColorNavy => '濃紺';

  @override
  String get inkColorVermilion => '朱色';

  @override
  String get nibWeightFine => '細字';

  @override
  String get nibWeightMedium => '中字';

  @override
  String get nibWeightBold => '太字';

  @override
  String get actionUndo => '元に戻す';

  @override
  String get actionClear => 'クリア';

  @override
  String get placeOnDocumentButton => 'ページに配置する';

  @override
  String pageChipLabel(int page) {
    return 'P$page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'P$page ($count)';
  }

  @override
  String get hankoGeneratorTitle => '電子印鑑を作成';

  @override
  String get hankoTextFieldLabel => '印面テキスト (1〜4文字)';

  @override
  String get hankoTopBandLabel => '上段 (部署・役職など)';

  @override
  String get hankoBottomBandLabel => '下段 (氏名・承認など)';

  @override
  String get hankoSquareTextLabel => '角印テキスト';

  @override
  String get hankoCalendarGregorian => '西暦 (YYYY.MM.DD)';

  @override
  String get hankoCalendarReiwa => '和暦 (令和)';

  @override
  String get hankoPickDateButton => '日付変更';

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
  String get stampScaleLarger => '拡大 +';

  @override
  String get stampRotateLeft => '左15°';

  @override
  String get stampRotateRight => '右15°';

  @override
  String get stampDuplicate => '複製';

  @override
  String applyAndSavePdfCta(int count) {
    return 'PDFに反映して保存 ($count件)';
  }

  @override
  String get passwordStudioTitle => 'PDFパスワード保護';

  @override
  String get tabLockPdf => '暗号化ロック';

  @override
  String get tabUnlockPdf => 'パスワード解除';

  @override
  String get openPasswordLabel => '閲覧パスワード (必須)';

  @override
  String get confirmOpenPasswordLabel => '閲覧パスワード (確認)';

  @override
  String get ownerPasswordOptionalLabel => '権限パスワード (任意)';

  @override
  String get currentPdfPasswordLabel => '現在のPDFパスワード';

  @override
  String get offlineAesReminder =>
      '完全オフラインAES暗号化 • パスワードは外部送信も端末保存もされません。忘れないよう大切に保管してください。';

  @override
  String get passwordMismatchError => '確認用パスワードが一致しません。';

  @override
  String get passwordEmptyError => 'パスワードを入力してください。';

  @override
  String get lockPdfCta => '暗号化して保存';

  @override
  String get unlockPdfCta => 'ロック解除して保存';

  @override
  String get vaultUnlockedTitle => 'プライベート金庫 (ロック解除中)';

  @override
  String get vaultAutoLockNotice => 'バックグラウンド移行時に自動ロックされます';

  @override
  String get vaultLockNowTooltip => '今すぐロック';

  @override
  String get vaultAddFromLibraryButton => '+ 金庫にPDFを追加';

  @override
  String get vaultEmptyUnlocked =>
      'プライベート金庫は空です。機密PDFをここへ移動するとライブラリから非表示になります。';

  @override
  String get vaultDeviceNotConfiguredError =>
      '端末に生体認証または画面ロックが設定されていません。OSの設定から有効にしてください。';

  @override
  String get vaultAuthFailedError => '生体認証がキャンセルまたは失敗しました。';

  @override
  String get vaultAuthReason => 'プライベート金庫を開くため認証してください';

  @override
  String get onboardingSkipButton => 'スキップ';

  @override
  String get onboardingNextButton => '次へ';

  @override
  String get onboardingStartButton => 'スタジオを始める';

  @override
  String get onboardingSlide1Title => '完全オフラインでスキャン＆PDF変換';

  @override
  String get onboardingSlide1Body =>
      '書類スキャン・写真・HEIC画像を端末内だけで鮮明なPDFへ変換。透かしなし・クラウド送信ゼロ。';

  @override
  String get onboardingSlide2Title => '2MB以下の提出用スマートPDF圧縮';

  @override
  String get onboardingSlide2Body =>
      '就活・行政ポータル向けに高画質のまま軽量化。複数PDFの結合・分割・ページ回転も数秒で完了します。';

  @override
  String get onboardingSlide3Title => '手書き署名・電子印鑑・秘密金庫';

  @override
  String get onboardingSlide3Body =>
      '滑らかな署名や朱色の電子印鑑（丸印・日付印・角印）、AES暗号化、生体認証金庫で重要書類を保護します。';

  @override
  String get onboardingPaperPrompt => '既定の用紙サイズ';

  @override
  String get celebrationSaveToDeviceCta => '端末（ファイル）に保存';

  @override
  String get celebrationSavedToDeviceToast => 'PDFのコピーを端末に保存しました。';

  @override
  String get celebrationRenameTooltip => 'ファイル名を変更';

  @override
  String librarySelectedCountLabel(int count) {
    return '$count件を選択中';
  }

  @override
  String get librarySelectAllTooltip => 'すべて選択';

  @override
  String get libraryClearSelectionTooltip => '選択を解除';

  @override
  String batchDeleteConfirmTitle(int count) {
    return '選択した$count件のPDFを削除しますか？';
  }

  @override
  String get batchDeleteConfirmBody => '選択したPDFファイルはオフラインライブラリから完全に削除されます。';

  @override
  String get settingsReplayOnboardingButton => 'ウェルカムガイドを再表示';

  @override
  String get proSubtitle => '完全オフライン • クラウド送信ゼロ • 無料版もProも透かし一切なし';

  @override
  String get proActiveBadge => 'Pro 有効';

  @override
  String get proActiveSubtitle =>
      '無制限ページ変換、2MB以下圧縮、電子印鑑、AES暗号化、秘密金庫、広告非表示がすべて有効です。';

  @override
  String get proSettingsUpgradeSubtitle =>
      'ページ無制限・2MB以下圧縮・電子印鑑3種・AES暗号化・生体認証金庫・広告ゼロを解放。';

  @override
  String get proBenefitUnlimitedPages => 'ページ数＆1日の高度PDFツール書き出しが無制限';

  @override
  String get proBenefitPortalCompression => '就活・行政ポータル向け 2MB以下スマート圧縮';

  @override
  String get proBenefitHankoSuite => '本格3種の電子印鑑（丸印・令和対応日付印・角印）';

  @override
  String get proBenefitAesPassword => '完全オフライン AES PDFパスワード保護・解除';

  @override
  String get proBenefitPrivateVault => '顔・指紋などの生体認証で守るプライベート金庫';

  @override
  String get proBenefitAdFree => '広告ゼロの快適なドキュメントスタジオ';

  @override
  String get proBestValueBadge => '一番人気';

  @override
  String get proYearlySubtitle => '年額プラン • 月額比58%お得';

  @override
  String get proLifetimeSubtitle => '買い切り • 一度のお支払いで永続利用（追加課金なし）';

  @override
  String get proMonthlySubtitle => 'いつでも解約できる柔軟な月額プラン';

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
    return '続ける — $price';
  }

  @override
  String get proProcessingLabel => '処理中…';

  @override
  String get proPurchaseRestoredToast => 'Proの購入情報を復元しました。';

  @override
  String get proNoPurchasesFoundToast => 'このアカウントに復元可能な購入履歴が見つかりませんでした。';

  @override
  String get proPurchaseErrorToast => '購入処理を完了できませんでした。もう一度お試しください。';

  @override
  String get proApple312ComplianceNotice =>
      '定期購読（月額・年額）は現在の期間終了の24時間前までに解約しない限り自動更新され、期間終了前24時間以内に課金されます。購入後の管理・解約はストアのアカウント設定からいつでも行えます。「買い切り（ライフタイム）」は自動更新のない1回限りのお支払いです。';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get termsOfUseTitle => '利用規約';
}
