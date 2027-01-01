// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'PDF 변환 · 압축 · 전자서명';

  @override
  String get studioSubtitle => '완전 오프라인 고정밀 문서 스튜디오';

  @override
  String get offlinePrivacyBadge => '100% 오프라인 • 클라우드 전송 제로';

  @override
  String get navStudio => '스튜디오';

  @override
  String get navLibrary => '보관함';

  @override
  String get navVault => '보안 금고';

  @override
  String get navSettings => '설정';

  @override
  String get sectionCoreTools => 'PDF 도구';

  @override
  String get sectionSecurityAndVault => '보안 및 전자도장';

  @override
  String get toolPhotoToPdfTitle => '사진 PDF 변환';

  @override
  String get toolPhotoToPdfSubtitle => 'HEIC · JPG · PNG 일괄 PDF 생성';

  @override
  String get toolCameraScanTitle => '문서 카메라 스캔';

  @override
  String get toolCameraScanSubtitle => '자동 외곽선 보정 및 선명한 흑백 필터';

  @override
  String get toolCompressPdfTitle => 'PDF 용량 압축';

  @override
  String get toolCompressPdfSubtitle => '웹 제출용 2MB 이하 스마트 경량화';

  @override
  String get toolMergeSplitTitle => 'PDF 병합 · 분할';

  @override
  String get toolMergeSplitSubtitle => '파일 합치기, 페이지 추출 및 회전';

  @override
  String get toolPdfToImageTitle => 'PDF 이미지 변환';

  @override
  String get toolPdfToImageSubtitle => '150 / 300 DPI 고화질 JPG · PNG 출력';

  @override
  String get toolHankoSignTitle => '전자서명 · 도장';

  @override
  String get toolHankoSignSubtitle => '자필 서명 및 인주색 전자도장 날인';

  @override
  String get toolPasswordLockTitle => '암호 잠금';

  @override
  String get toolPasswordLockSubtitle => '오프라인 AES PDF 암호화 및 해제';

  @override
  String get toolPrivateVaultTitle => '프라이빗 보안 금고';

  @override
  String get toolPrivateVaultSubtitle => '생체인증으로 보호되는 로컬 보관함';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'US 레터';

  @override
  String get paperFitImage => '이미지 원본 비율';

  @override
  String defaultPaperBadge(String paper) {
    return '기본 용지: $paper';
  }

  @override
  String get compressionLightTitle => '고화질 (~200 DPI)';

  @override
  String get compressionLightSubtitle => '인쇄용 선명도를 유지하며 용량 절감';

  @override
  String get compressionBalancedTitle => '표준 · 제출용 (2MB 이하)';

  @override
  String get compressionBalancedSubtitle => '관공서 · 채용 · 비자 포털 업로드 최적화';

  @override
  String get compressionMaxTitle => '최대 압축 (~96 DPI)';

  @override
  String get compressionMaxSubtitle => '이메일 · 메신저 전송용 최소 용량';

  @override
  String get compressionBeforeLabel => '압축 전';

  @override
  String get compressionAfterLabel => '압축 후';

  @override
  String compressionSavedPercent(String percent) {
    return '$percent% 절감';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after ($percent% 절감)';
  }

  @override
  String get hankoStyleMaruin => '원형 도장 (마루인)';

  @override
  String get hankoStyleHizukein => '날짜 도장 (히즈케인)';

  @override
  String get hankoStyleKakuin => '사각 직인 (카쿠인)';

  @override
  String get hankoLegalNotice =>
      '※ 본 기능으로 생성된 인영은 일상 업무용 시각적 전자도장이며, 공인인증기관이 발급하는 전자서명 인증서가 아닙니다.';

  @override
  String get proTitle => '오프라인 Pro로 업그레이드';

  @override
  String get proZeroWatermarkBadge => '무료 플랜에서도 워터마크 전혀 없음';

  @override
  String get proPlanMonthlyTitle => '월간 플랜';

  @override
  String get proPlanYearlyTitle => '연간 플랜';

  @override
  String get proPlanLifetimeTitle => '평생 소장';

  @override
  String get proPlanLifetimeLabel => '일회성 구매';

  @override
  String get restorePurchases => '구매 내역 복원';

  @override
  String get settingsLegalSectionTitle => '앱 정보 및 법적 고지';

  @override
  String get settingsPublisherLabel => '제공자';

  @override
  String get settingsSupportEmailLabel => '고객 지원';

  @override
  String get settingsOfflineGuarantee =>
      '모든 PDF 변환, 압축 및 서명 작업은 외부 서버 전송 없이 기기 내에서 100% 오프라인으로 처리됩니다.';

  @override
  String get themeLightLabel => '라이트';

  @override
  String get themeDarkLabel => '다크';

  @override
  String get themeSystemLabel => '시스템';

  @override
  String get languageSelectorLabel => '언어';

  @override
  String get foundationReadyBanner => '오프라인 네이티브 PDF 엔진 준비 완료';

  @override
  String get importPdfButton => 'PDF 불러오기';

  @override
  String get recentDocumentsTitle => '최근 문서';

  @override
  String get viewAllLibraryButton => '전체 보기';

  @override
  String get emptyRecentTitle => '아직 스튜디오에 PDF 문서가 없습니다';

  @override
  String get emptyRecentSubtitle =>
      '기기에서 PDF를 불러오거나 위에서 문서 스캔 · 사진 PDF 변환을 시작하세요 — 100% 오프라인.';

  @override
  String pageCountLabel(int count) {
    return '$count페이지';
  }

  @override
  String get encryptedBadgeLabel => '암호 보호';

  @override
  String get librarySearchHint => '제목으로 PDF 검색…';

  @override
  String get filterAllLabel => '전체';

  @override
  String get filterFavoritesLabel => '즐겨찾기';

  @override
  String get newFolderButton => '+ 새 폴더';

  @override
  String get newFolderDialogTitle => '새 폴더 만들기';

  @override
  String get renameFolderDialogTitle => '폴더 이름 변경';

  @override
  String get deleteFolderDialogTitle => '폴더를 삭제하시겠습니까?';

  @override
  String get deleteFolderDialogBody => '폴더 안의 PDF 문서는 삭제되지 않고 보관함에 안전하게 유지됩니다.';

  @override
  String get folderNameHint => '폴더 이름';

  @override
  String get noFolderUnassigned => '폴더 없음 (전체 보관함)';

  @override
  String get sortRecentLabel => '최근 순';

  @override
  String get sortNameAscLabel => '이름 순';

  @override
  String get sortSizeDescLabel => '큰 용량 순';

  @override
  String get emptyLibraryFilteredTitle => '일치하는 문서가 없습니다';

  @override
  String get sourceImported => '불러옴';

  @override
  String get sourceCameraScan => '스캔';

  @override
  String get sourcePhotoToPdf => '사진 PDF';

  @override
  String get sourceCompressed => '압축됨';

  @override
  String get sourceMerged => '병합됨';

  @override
  String get sourceOrganized => '정리됨';

  @override
  String get sourceSignedHanko => '서명 · 도장';

  @override
  String get sourcePasswordLocked => 'AES 잠금';

  @override
  String get sourcePasswordUnlocked => '잠금 해제';

  @override
  String get actionOpen => '열기';

  @override
  String get actionShare => '공유';

  @override
  String get actionRename => '이름 변경';

  @override
  String get actionMoveToFolder => '폴더로 이동';

  @override
  String get actionMoveToVault => '보안 금고로 이동';

  @override
  String get actionRemoveFromVault => '보관함으로 복원';

  @override
  String get actionDelete => '삭제';

  @override
  String get actionCancel => '취소';

  @override
  String get actionSave => '저장';

  @override
  String get actionCreate => '만들기';

  @override
  String get renameDocumentDialogTitle => 'PDF 이름 변경';

  @override
  String get deleteDocumentDialogTitle => '이 PDF를 영구 삭제하시겠습니까?';

  @override
  String get deleteDocumentDialogBody => '앱 저장소에서 로컬 PDF 사본이 삭제됩니다.';

  @override
  String get movedToVaultNotice => '보안 금고로 이동되었습니다';

  @override
  String get viewerEncryptedTitle => '암호로 보호된 PDF';

  @override
  String get viewerEncryptedSubtitle =>
      '열람 암호를 입력하세요. 암호는 저장되지 않으며 메모리 내에서만 검증됩니다.';

  @override
  String get viewerPasswordHint => '문서 암호 입력';

  @override
  String get viewerUnlockButton => '잠금 해제 후 보기';

  @override
  String get viewerInvalidPasswordError => '암호가 올바르지 않습니다. 다시 시도해 주세요.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => '외부 PDF 열림 — 빠른 도구:';

  @override
  String get viewerDismissBanner => '닫기';

  @override
  String get vaultGateTitle => '생체인증 보안 금고';

  @override
  String get vaultGateSubtitle =>
      '보안 금고로 이동한 기밀 PDF는 최근 문서와 보관함에서 완전히 숨겨지며 지문·얼굴 등 기기 생체인증으로만 열 수 있습니다.';

  @override
  String vaultLockedCountBadge(int count) {
    return '보안 금고 보호 문서: $count건';
  }

  @override
  String get vaultUnlockCta => '생체인증으로 금고 열기';

  @override
  String get vaultPhaseReadyNote => '로컬 생체인증 보안 실드가 활성화되어 있습니다.';

  @override
  String get settingsAppearanceSection => '화면 테마 및 언어';

  @override
  String get settingsPaperSection => '기본 PDF 용지 규격';

  @override
  String get settingsPaperAutoNote =>
      '지역에 맞는 표준 규격(A4 / US 레터)을 자동 적용하거나 아래에서 직접 선택할 수 있습니다.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return '자동 ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => '오프라인 작업 스튜디오';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return '선택된 PDF: $title';
  }

  @override
  String get toolWorkspaceNoDocument => '기기 내 파일을 오프라인으로 안전하게 처리합니다.';

  @override
  String get scanIntakeCameraTitle => '스마트 카메라 문서 스캔';

  @override
  String get scanIntakeCameraSubtitle => '자동 테두리 감지 및 문서 명암 보정';

  @override
  String get scanIntakeGalleryTitle => '사진 · HEIC 앨범';

  @override
  String get scanIntakeGallerySubtitle => 'JPG, PNG, HEIC 사진 여러 장 일괄 선택';

  @override
  String get scanIntakeFilesTitle => '이미지 파일 찾아보기';

  @override
  String get scanIntakeFilesSubtitle => '파일 앱에서 HEIC, PNG, JPG 불러오기';

  @override
  String get filterOriginal => '원본';

  @override
  String get filterCrispBw => '선명한 흑백';

  @override
  String get filterMagicContrast => '자동 선명 보정';

  @override
  String get filterGrayscale => '회색조';

  @override
  String get filterApplyToAll => '모든 페이지에 필터 적용';

  @override
  String get cropEditorTitle => '사각형 외곽선 보정 및 필터';

  @override
  String get cropResetFullPage => '전체 영역';

  @override
  String get cropRotate90 => '90° 회전';

  @override
  String get cropApplyButton => '적용';

  @override
  String get cropBadgeAdjusted => '보정됨';

  @override
  String get pageMoveLeftTooltip => '앞으로 이동';

  @override
  String get pageMoveRightTooltip => '뒤로 이동';

  @override
  String get pageCropFilterAction => '자르기';

  @override
  String get addMorePagesButton => '페이지 추가';

  @override
  String get clearAllPagesButton => '전체 지우기';

  @override
  String get marginPresetLabel => '여백';

  @override
  String get marginNone => '여백 없음';

  @override
  String get marginCompact => '좁게';

  @override
  String get marginStandard => '표준';

  @override
  String get outputFileNameLabel => '출력 파일 이름';

  @override
  String createPdfCtaPages(int count) {
    return 'PDF 만들기 ($count페이지)';
  }

  @override
  String get exportingPdfProgress => '오프라인에서 PDF 생성 중…';

  @override
  String freePageLimitBanner(int limit) {
    return '무료 플랜은 파일당 최대 $limit페이지까지 지원합니다(워터마크 없음). Pro 업그레이드 시 무제한 생성 가능합니다.';
  }

  @override
  String get upgradeToProShort => 'Pro 보기';

  @override
  String get celebrationHeadline => 'PDF 생성 완료 • 워터마크 없음';

  @override
  String get celebrationStoredLocallyPill => '워터마크 제로 • 기기 내 안전 저장';

  @override
  String get celebrationSharePdfCta => 'PDF 공유';

  @override
  String get celebrationOpenViewerCta => '뷰어에서 열기';

  @override
  String get celebrationDoneCta => '완료';

  @override
  String get pickerSelectPdfTitle => 'PDF 문서 선택';

  @override
  String get pickerSelectPdfSubtitle => '앱 내 보관함 또는 기기 파일에서 문서를 선택하세요.';

  @override
  String get pickerChooseFromLibrary => '보관함에서 선택';

  @override
  String get pickerBrowseDeviceFiles => '파일 찾아보기';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (잠금 해제됨)';
  }

  @override
  String get changePdfButton => '변경';

  @override
  String get compressorScreenTitle => 'PDF 용량 압축';

  @override
  String get compressorCtaButton => 'PDF 압축하기';

  @override
  String get compressingProgressLabel => '오프라인 압축 중…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return '압축 전: $before → 압축 후: $after ($percent% 절감!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '2.0MB 이하 · 포털 제출 가능';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => '결과 요약';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return '오늘의 무료 도구 내보내기 잔여: $remaining/$total회 (워터마크 없음)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      '오늘의 무료 고급 도구 내보내기(2회)를 모두 사용했습니다. Pro로 업그레이드하면 무제한 이용할 수 있습니다.';

  @override
  String get quotaProPortalTierBanner =>
      '‘표준 · 제출용 (2MB 이하)’ 모드는 Pro 전용 기능입니다. 고화질/최대 압축을 무료로 쓰거나 Pro로 업그레이드하세요.';

  @override
  String get mergeSplitScreenTitle => 'PDF 병합 · 분할 · 정리';

  @override
  String get tabMergePdfs => 'PDF 병합';

  @override
  String get tabSplitOrganize => '분할 · 페이지 정리';

  @override
  String get mergeAddPdfsButton => 'PDF 추가';

  @override
  String mergeSummaryPill(int fileCount, int pageCount) {
    return 'PDF $fileCount개 • 총 $pageCount페이지';
  }

  @override
  String get mergeCtaButton => 'PDF 병합 및 저장';

  @override
  String get mergeNeedAtLeastTwoHint => '순서를 정렬하고 병합하려면 2개 이상의 PDF 파일을 추가하세요.';

  @override
  String get rangeInputHint => '페이지 범위 (예: 1-3, 5)';

  @override
  String get rangeSelectAction => '범위 선택';

  @override
  String get rangeExtractKeepAction => '범위만 추출';

  @override
  String get rangeErrorInvalid => '문서 범위 내의 올바른 페이지 번호를 입력하세요.';

  @override
  String get organizeSelectAll => '전체 선택';

  @override
  String get organizeRotateSelected => '선택 90° 회전';

  @override
  String get organizeDeleteSelected => '선택 삭제';

  @override
  String get organizeResetOriginal => '초기화';

  @override
  String organizeExportCta(int count) {
    return 'PDF 내보내기 ($count페이지)';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF 이미지 변환';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (빠름)';

  @override
  String get dpi300Label => '300 DPI (고해상도 인쇄)';

  @override
  String get exportAllPagesToggle => '모든 페이지 내보내기';

  @override
  String get convertToImagesCta => '이미지로 변환';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    return '이미지 $count장 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => '사진 앱에 저장';

  @override
  String get exportZipCta => '.ZIP 내보내기';

  @override
  String get shareImagesCta => '이미지 공유';

  @override
  String savedToPhotosSuccess(int count) {
    return '사진 앱에 이미지 $count장을 저장했습니다';
  }

  @override
  String get quotaHankoProBanner =>
      '전자도장(원형 · 날짜 · 사각 직인) 날인은 오프라인 Pro 기능입니다. 자필 서명은 무료 플랜에서도 이용 가능합니다.';

  @override
  String get quotaPasswordProBanner => '오프라인 AES PDF 암호 설정 및 해제는 Pro 전용 기능입니다.';

  @override
  String get quotaVaultProBanner => '생체인증 보안 금고는 Pro 전용 기능입니다.';

  @override
  String get signHankoScreenTitle => '전자서명 · 도장 날인';

  @override
  String get addSignatureButton => '+ 자필 서명';

  @override
  String get addHankoButton => '+ 전자도장';

  @override
  String get savedStampsButton => '저장된 서명 · 도장';

  @override
  String get noSavedStampsEmpty => '저장된 서명이나 전자도장이 아직 없습니다.';

  @override
  String get saveToStampsToggle => '다음에도 재사용하도록 저장';

  @override
  String get defaultSignatureStampLabel => '자필 서명';

  @override
  String get signaturePadTitle => '자필 서명 그리기';

  @override
  String get inkColorBlack => '검정';

  @override
  String get inkColorNavy => '남색';

  @override
  String get inkColorVermilion => '인주색(주홍)';

  @override
  String get nibWeightFine => '가늘게';

  @override
  String get nibWeightMedium => '보통';

  @override
  String get nibWeightBold => '굵게';

  @override
  String get actionUndo => '실행 취소';

  @override
  String get actionClear => '지우기';

  @override
  String get placeOnDocumentButton => '페이지에 배치';

  @override
  String pageChipLabel(int page) {
    return '$page쪽';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return '$page쪽 ($count)';
  }

  @override
  String get hankoGeneratorTitle => '전자도장 만들기';

  @override
  String get hankoTextFieldLabel => '도장 문구 (1~4자)';

  @override
  String get hankoTopBandLabel => '상단 문구 (부서 · 직책)';

  @override
  String get hankoBottomBandLabel => '하단 문구 (성명 · 결재)';

  @override
  String get hankoSquareTextLabel => '사각 직인 문구';

  @override
  String get hankoCalendarGregorian => '서력 (YYYY.MM.DD)';

  @override
  String get hankoCalendarReiwa => '일본 연호 (레이와)';

  @override
  String get hankoPickDateButton => '날짜 변경';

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
  String get stampScaleSmaller => '축소 −';

  @override
  String get stampScaleLarger => '확대 +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => '복제';

  @override
  String applyAndSavePdfCta(int count) {
    return 'PDF에 반영하여 저장 ($count개)';
  }

  @override
  String get passwordStudioTitle => 'PDF 암호 보호';

  @override
  String get tabLockPdf => '암호 잠금 (AES)';

  @override
  String get tabUnlockPdf => '암호 해제';

  @override
  String get openPasswordLabel => '열람 암호 (필수)';

  @override
  String get confirmOpenPasswordLabel => '열람 암호 확인';

  @override
  String get ownerPasswordOptionalLabel => '권한 암호 (선택)';

  @override
  String get currentPdfPasswordLabel => '현재 PDF 암호';

  @override
  String get offlineAesReminder =>
      '100% 오프라인 AES 암호화 • 암호는 외부로 전송되거나 저장되지 않으므로 분실하지 않도록 안전하게 보관하세요.';

  @override
  String get passwordMismatchError => '입력한 암호가 일치하지 않습니다.';

  @override
  String get passwordEmptyError => '암호를 입력해 주세요.';

  @override
  String get lockPdfCta => '암호화하여 저장';

  @override
  String get unlockPdfCta => '잠금 해제하여 저장';

  @override
  String get vaultUnlockedTitle => '보안 금고 (잠금 해제됨)';

  @override
  String get vaultAutoLockNotice => '앱이 백그라운드로 전환되면 즉시 자동 잠금됩니다';

  @override
  String get vaultLockNowTooltip => '지금 잠그기';

  @override
  String get vaultAddFromLibraryButton => '+ 금고에 PDF 추가';

  @override
  String get vaultEmptyUnlocked =>
      '보안 금고가 비어 있습니다. 기밀 PDF를 이곳으로 옮기면 보관함에서 숨겨집니다.';

  @override
  String get vaultDeviceNotConfiguredError =>
      '기기에 생체인증 또는 화면 잠금이 설정되어 있지 않습니다. 기기 설정에서 화면 잠금을 먼저 활성화해 주세요.';

  @override
  String get vaultAuthFailedError => '생체인증이 취소되었거나 실패했습니다.';

  @override
  String get vaultAuthReason => '오프라인 보안 금고를 열기 위해 인증해 주세요';

  @override
  String get onboardingSkipButton => '건너뛰기';

  @override
  String get onboardingNextButton => '다음';

  @override
  String get onboardingStartButton => '스튜디오 시작';

  @override
  String get onboardingSlide1Title => '100% 오프라인 스캔 및 PDF 변환';

  @override
  String get onboardingSlide1Body =>
      '카메라 스캔, 사진, HEIC 이미지를 클라우드 업로드나 워터마크 없이 기기에서 선명한 PDF로 변환하세요.';

  @override
  String get onboardingSlide2Title => '2MB 미만 제출용 스마트 압축';

  @override
  String get onboardingSlide2Body =>
      '취업·관공서 포털 제출용으로 용량을 줄이고, PDF 병합·분할·페이지 회전을 몇 초 만에 처리하세요.';

  @override
  String get onboardingSlide3Title => '전자서명 · 도장 · 생체인증 보안 금고';

  @override
  String get onboardingSlide3Body =>
      '부드러운 자필 서명과 인감 도장, AES 비밀번호 잠금, 생체인증 개인 금고로 중요 문서를 안전하게 보호하세요.';

  @override
  String get onboardingPaperPrompt => '기본 용지 크기 선택';

  @override
  String get celebrationSaveToDeviceCta => '기기에 사본 저장';

  @override
  String get celebrationSavedToDeviceToast => 'PDF 사본이 기기에 저장되었습니다.';

  @override
  String get celebrationRenameTooltip => '파일 이름 변경';

  @override
  String librarySelectedCountLabel(int count) {
    return '$count개 선택됨';
  }

  @override
  String get librarySelectAllTooltip => '전체 선택';

  @override
  String get libraryClearSelectionTooltip => '선택 해제';

  @override
  String batchDeleteConfirmTitle(int count) {
    return '선택한 PDF $count개를 삭제하시겠습니까?';
  }

  @override
  String get batchDeleteConfirmBody => '선택한 PDF 파일이 오프라인 보관함에서 영구적으로 삭제됩니다.';

  @override
  String get settingsReplayOnboardingButton => '시작 가이드 다시 보기';

  @override
  String get proSubtitle => '100% 오프라인 • 클라우드 전송 제로 • 무료·Pro 모두 워터마크 없음';

  @override
  String get proActiveBadge => 'Pro 활성화됨';

  @override
  String get proActiveSubtitle =>
      '모든 오프라인 PDF 도구, 전자도장, AES 암호화, 보안 금고 및 광고 제거가 활성화되었습니다.';

  @override
  String get proSettingsUpgradeSubtitle =>
      '무제한 페이지, 2MB 미만 포털 압축, 전자도장 3종, AES 암호 잠금, 생체인증 금고 및 광고 제거.';

  @override
  String get proBenefitUnlimitedPages => '페이지 수 및 일일 고급 PDF 내보내기 무제한';

  @override
  String get proBenefitPortalCompression => '채용·관공서 포털용 2MB 미만 스마트 압축';

  @override
  String get proBenefitHankoSuite => '3종 전자도장 스위트 (원형인·날짜인·각인)';

  @override
  String get proBenefitAesPassword => '오프라인 AES PDF 암호 잠금 및 해제';

  @override
  String get proBenefitPrivateVault => '생체인증으로 보호되는 개인 보안 금고';

  @override
  String get proBenefitAdFree => '광고 없는 100% 쾌적한 작업 환경';

  @override
  String get proBestValueBadge => '최고 가성비';

  @override
  String get proYearlySubtitle => '연간 결제 • 월간 대비 58% 절약';

  @override
  String get proLifetimeSubtitle => '평생 소장 • 추가 요금 없는 1회 결제';

  @override
  String get proMonthlySubtitle => '언제든 해지 가능한 월간 플랜';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / 월';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / 년';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return '계속하기 — $price';
  }

  @override
  String get proProcessingLabel => '처리 중…';

  @override
  String get proPurchaseRestoredToast => 'Pro 구매 내역이 복원되었습니다.';

  @override
  String get proNoPurchasesFoundToast => '이 계정에서 이전 Pro 구매 내역을 찾을 수 없습니다.';

  @override
  String get proPurchaseErrorToast => '구매를 완료할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get proApple312ComplianceNotice =>
      '구독은 현재 기간 종료 최소 24시간 전에 해지하지 않으면 자동 갱신되며, 기간 종료 전 24시간 이내에 갱신 요금이 청구됩니다. 스토어 계정 설정에서 언제든지 구독을 관리하거나 해지할 수 있습니다. 평생 이용권은 자동 갱신되지 않는 1회성 구매입니다.';

  @override
  String get privacyPolicyTitle => '개인정보 처리방침';

  @override
  String get termsOfUseTitle => '이용약관';
}
