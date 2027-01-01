// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Conversor PDF e Assinatura';

  @override
  String get studioSubtitle => 'Estúdio de documentos de precisão offline';

  @override
  String get offlinePrivacyBadge => '100% offline • Zero envio para a nuvem';

  @override
  String get navStudio => 'Estúdio';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navVault => 'Cofre';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get sectionCoreTools => 'Ferramentas PDF';

  @override
  String get sectionSecurityAndVault => 'Segurança e carimbos';

  @override
  String get toolPhotoToPdfTitle => 'Foto para PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Converter HEIC, JPG e PNG em lote';

  @override
  String get toolCameraScanTitle => 'Scanner de câmera';

  @override
  String get toolCameraScanSubtitle =>
      'Recorte automático e filtros P&B nítidos';

  @override
  String get toolCompressPdfTitle => 'Comprimir PDF';

  @override
  String get toolCompressPdfSubtitle => 'Reduzir para menos de 2 MB em portais';

  @override
  String get toolMergeSplitTitle => 'Juntar e organizar';

  @override
  String get toolMergeSplitSubtitle => 'Combinar, dividir, reordenar e girar';

  @override
  String get toolPdfToImageTitle => 'PDF em imagens';

  @override
  String get toolPdfToImageSubtitle => 'JPG ou PNG em 150 / 300 DPI (ZIP)';

  @override
  String get toolHankoSignTitle => 'Assinar e carimbar';

  @override
  String get toolHankoSignSubtitle => 'Assinatura vetorial e selos vermelhos';

  @override
  String get toolPasswordLockTitle => 'Proteger com senha';

  @override
  String get toolPasswordLockSubtitle => 'Criptografia PDF AES 100% local';

  @override
  String get toolPrivateVaultTitle => 'Cofre privado';

  @override
  String get toolPrivateVaultSubtitle => 'Pasta local protegida por biometria';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'Carta EUA';

  @override
  String get paperFitImage => 'Ajustar à imagem';

  @override
  String defaultPaperBadge(String paper) {
    return 'Papel padrão: $paper';
  }

  @override
  String get compressionLightTitle => 'Leve (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Qualidade nítida para impressão com redução moderada';

  @override
  String get compressionBalancedTitle => 'Equilibrada (< 2 MB portais)';

  @override
  String get compressionBalancedSubtitle =>
      'Ideal para portais públicos, vistos e currículos';

  @override
  String get compressionMaxTitle => 'Máxima (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'Menor tamanho para e-mail e mensagens';

  @override
  String get compressionBeforeLabel => 'Antes';

  @override
  String get compressionAfterLabel => 'Depois';

  @override
  String compressionSavedPercent(String percent) {
    return '$percent% menor';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after ($percent% menor)';
  }

  @override
  String get hankoStyleMaruin => 'Selo redondo (Maruin)';

  @override
  String get hankoStyleHizukein => 'Carimbo com data (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Selo quadrado (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Os carimbos eletrônicos visuais criados aqui destinam-se ao fluxo diário de documentos e não substituem certificados digitais ICP emitidos por autoridades certificadoras.';

  @override
  String get proTitle => 'Desbloquear Offline Pro ilimitado';

  @override
  String get proZeroWatermarkBadge =>
      'Sem marca d’água — mesmo no plano gratuito';

  @override
  String get proPlanMonthlyTitle => 'Mensal';

  @override
  String get proPlanYearlyTitle => 'Anual';

  @override
  String get proPlanLifetimeTitle => 'Vitalício';

  @override
  String get proPlanLifetimeLabel => 'Compra única';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get settingsLegalSectionTitle => 'Sobre e informações legais';

  @override
  String get settingsPublisherLabel => 'Publicador';

  @override
  String get settingsSupportEmailLabel => 'Suporte';

  @override
  String get settingsOfflineGuarantee =>
      'Toda conversão, compressão e assinatura de PDF ocorre 100% localmente no seu dispositivo.';

  @override
  String get themeLightLabel => 'Claro';

  @override
  String get themeDarkLabel => 'Escuro';

  @override
  String get themeSystemLabel => 'Sistema';

  @override
  String get languageSelectorLabel => 'Idioma';

  @override
  String get foundationReadyBanner =>
      'Arquitetura nativa de PDF offline pronta';

  @override
  String get importPdfButton => 'Importar PDF';

  @override
  String get recentDocumentsTitle => 'Documentos recentes';

  @override
  String get viewAllLibraryButton => 'Ver tudo';

  @override
  String get emptyRecentTitle => 'Nenhum PDF no seu estúdio ainda';

  @override
  String get emptyRecentSubtitle =>
      'Importe um PDF existente ou inicie Scanner de câmera ou Foto para PDF acima — 100% offline.';

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
      zero: '0 páginas',
    );
    return '$_temp0';
  }

  @override
  String get encryptedBadgeLabel => 'Protegido';

  @override
  String get librarySearchHint => 'Buscar PDFs pelo título…';

  @override
  String get filterAllLabel => 'Todos';

  @override
  String get filterFavoritesLabel => 'Favoritos';

  @override
  String get newFolderButton => '+ Nova pasta';

  @override
  String get newFolderDialogTitle => 'Nova pasta';

  @override
  String get renameFolderDialogTitle => 'Renomear pasta';

  @override
  String get deleteFolderDialogTitle => 'Excluir pasta?';

  @override
  String get deleteFolderDialogBody =>
      'Os documentos desta pasta continuarão salvos com segurança na sua Biblioteca.';

  @override
  String get folderNameHint => 'Nome da pasta';

  @override
  String get noFolderUnassigned => 'Sem pasta (Biblioteca geral)';

  @override
  String get sortRecentLabel => 'Recentes';

  @override
  String get sortNameAscLabel => 'Nome A–Z';

  @override
  String get sortSizeDescLabel => 'Maior tamanho';

  @override
  String get emptyLibraryFilteredTitle => 'Nenhum documento encontrado';

  @override
  String get sourceImported => 'Importado';

  @override
  String get sourceCameraScan => 'Digitalizado';

  @override
  String get sourcePhotoToPdf => 'Foto PDF';

  @override
  String get sourceCompressed => 'Comprimido';

  @override
  String get sourceMerged => 'Unido';

  @override
  String get sourceOrganized => 'Organizado';

  @override
  String get sourceSignedHanko => 'Assinado';

  @override
  String get sourcePasswordLocked => 'Protegido AES';

  @override
  String get sourcePasswordUnlocked => 'Desbloqueado';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionShare => 'Compartilhar';

  @override
  String get actionRename => 'Renomear';

  @override
  String get actionMoveToFolder => 'Mover para pasta';

  @override
  String get actionMoveToVault => 'Mover para o Cofre';

  @override
  String get actionRemoveFromVault => 'Restaurar na Biblioteca';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionCreate => 'Criar';

  @override
  String get renameDocumentDialogTitle => 'Renomear PDF';

  @override
  String get deleteDocumentDialogTitle => 'Excluir PDF permanentemente?';

  @override
  String get deleteDocumentDialogBody =>
      'Isso remove a cópia local do PDF do armazenamento do aplicativo.';

  @override
  String get movedToVaultNotice => 'Movido para o Cofre privado';

  @override
  String get viewerEncryptedTitle => 'PDF protegido por senha';

  @override
  String get viewerEncryptedSubtitle =>
      'Digite a senha para exibir as páginas localmente na memória. Sua senha nunca é salva.';

  @override
  String get viewerPasswordHint => 'Senha do documento';

  @override
  String get viewerUnlockButton => 'Desbloquear e abrir';

  @override
  String get viewerInvalidPasswordError => 'Senha incorreta. Tente novamente.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner => 'PDF externo aberto — Ações rápidas:';

  @override
  String get viewerDismissBanner => 'Fechar';

  @override
  String get vaultGateTitle => 'Cofre privado biométrico';

  @override
  String get vaultGateSubtitle =>
      'PDFs confidenciais movidos para o Cofre ficam ocultos de Recentes e da Biblioteca até o desbloqueio por impressão digital ou biometria.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDFs protegidos no Cofre',
      one: '1 PDF protegido no Cofre',
      zero: '0 PDFs protegidos no Cofre',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Desbloquear Cofre privado';

  @override
  String get vaultPhaseReadyNote => 'Proteção biométrica local ativa.';

  @override
  String get settingsAppearanceSection => 'Aparência e idioma';

  @override
  String get settingsPaperSection => 'Formato de papel padrão';

  @override
  String get settingsPaperAutoNote =>
      'Definido automaticamente pela sua região (A4 internacional, Carta EUA) ou personalize abaixo.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Automático ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Espaço de trabalho offline';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'PDF selecionado: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Pronto para selecionar ou digitalizar arquivos localmente.';

  @override
  String get scanIntakeCameraTitle => 'Digitalização inteligente';

  @override
  String get scanIntakeCameraSubtitle =>
      'Detecção automática de bordas e nitidez de texto';

  @override
  String get scanIntakeGalleryTitle => 'Galeria de fotos e HEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'Selecionar várias fotos JPG, PNG e HEIC';

  @override
  String get scanIntakeFilesTitle => 'Procurar arquivos de imagem';

  @override
  String get scanIntakeFilesSubtitle =>
      'Importar HEIC, PNG ou JPG dos Arquivos';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterCrispBw => 'P&B nítido';

  @override
  String get filterMagicContrast => 'Contraste mágico';

  @override
  String get filterGrayscale => 'Tons de cinza';

  @override
  String get filterApplyToAll => 'Aplicar filtro a todas as páginas';

  @override
  String get cropEditorTitle => 'Recorte de perspectiva e filtro';

  @override
  String get cropResetFullPage => 'Página inteira';

  @override
  String get cropRotate90 => 'Girar 90°';

  @override
  String get cropApplyButton => 'Aplicar';

  @override
  String get cropBadgeAdjusted => 'Recortado';

  @override
  String get pageMoveLeftTooltip => 'Mover para trás';

  @override
  String get pageMoveRightTooltip => 'Mover para frente';

  @override
  String get pageCropFilterAction => 'Recortar';

  @override
  String get addMorePagesButton => 'Adicionar páginas';

  @override
  String get clearAllPagesButton => 'Limpar tudo';

  @override
  String get marginPresetLabel => 'Margens';

  @override
  String get marginNone => 'Sem margem';

  @override
  String get marginCompact => 'Estreita';

  @override
  String get marginStandard => 'Padrão';

  @override
  String get outputFileNameLabel => 'Nome do arquivo PDF';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Criar PDF ($count páginas)',
      one: 'Criar PDF (1 página)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Gerando PDF offline…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Plano gratuito: até $limit páginas por PDF (sem marca d’água). Desbloqueie o Pro para páginas ilimitadas.';
  }

  @override
  String get upgradeToProShort => 'Assinar Pro';

  @override
  String get celebrationHeadline => 'PDF pronto • Sem marca d’água';

  @override
  String get celebrationStoredLocallyPill =>
      'Sem marca d’água • Salvo no dispositivo';

  @override
  String get celebrationSharePdfCta => 'Compartilhar PDF';

  @override
  String get celebrationOpenViewerCta => 'Abrir documento';

  @override
  String get celebrationDoneCta => 'Concluído';

  @override
  String get pickerSelectPdfTitle => 'Selecione um documento PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'Escolha na sua Biblioteca local ou procure nos arquivos do aparelho.';

  @override
  String get pickerChooseFromLibrary => 'Escolher da Biblioteca';

  @override
  String get pickerBrowseDeviceFiles => 'Procurar arquivos';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Desbloqueado)';
  }

  @override
  String get changePdfButton => 'Alterar';

  @override
  String get compressorScreenTitle => 'Comprimir PDF';

  @override
  String get compressorCtaButton => 'Comprimir PDF';

  @override
  String get compressingProgressLabel => 'Comprimindo localmente…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Antes: $before → Depois: $after ($percent% menor!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Pronto para portais';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Resumo';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Exportações gratuitas hoje: $remaining de $total restantes (sem marca d’água)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Você usou suas 2 exportações gratuitas de hoje. Desbloqueie o Pro para comprimir, juntar e assinar sem limites.';

  @override
  String get quotaProPortalTierBanner =>
      'O modo < 2 MB para portais oficiais é um recurso Pro. Escolha Leve/Máxima grátis ou desbloqueie o Pro.';

  @override
  String get mergeSplitScreenTitle => 'Juntar, dividir e organizar';

  @override
  String get tabMergePdfs => 'Juntar PDFs';

  @override
  String get tabSplitOrganize => 'Dividir e organizar';

  @override
  String get mergeAddPdfsButton => 'Adicionar PDFs';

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
      other: '$pageCount páginas no total',
      one: '1 página no total',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'Juntar arquivos PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Adicione pelo menos 2 arquivos PDF para reordenar e juntar.';

  @override
  String get rangeInputHint => 'Intervalo de páginas (ex.: 1-3, 5)';

  @override
  String get rangeSelectAction => 'Selecionar';

  @override
  String get rangeExtractKeepAction => 'Extrair intervalo';

  @override
  String get rangeErrorInvalid =>
      'Informe páginas válidas dentro do limite do documento.';

  @override
  String get organizeSelectAll => 'Selecionar tudo';

  @override
  String get organizeRotateSelected => 'Girar 90°';

  @override
  String get organizeDeleteSelected => 'Excluir seleção';

  @override
  String get organizeResetOriginal => 'Redefinir';

  @override
  String organizeExportCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exportar PDF ($count páginas)',
      one: 'Exportar PDF (1 página)',
    );
    return '$_temp0';
  }

  @override
  String get pdfToImagesScreenTitle => 'PDF em imagens';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Rápido)';

  @override
  String get dpi300Label => '300 DPI (Impressão)';

  @override
  String get exportAllPagesToggle => 'Exportar todas as páginas';

  @override
  String get convertToImagesCta => 'Converter em imagens';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens',
      one: '1 imagem',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Salvar em Fotos';

  @override
  String get exportZipCta => 'Exportar .ZIP';

  @override
  String get shareImagesCta => 'Compartilhar imagens';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens salvas em Fotos',
      one: '1 imagem salva em Fotos',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Os carimbos eletrônicos japoneses Hanko (Maruin, datador e Kakuin) fazem parte do Offline Pro. Assinaturas manuscritas estão incluídas no plano gratuito.';

  @override
  String get quotaPasswordProBanner =>
      'A proteção e remoção de senha PDF AES faz parte do Offline Pro.';

  @override
  String get quotaVaultProBanner =>
      'O Cofre privado biométrico faz parte do Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Assinatura e carimbo';

  @override
  String get addSignatureButton => '+ Assinatura';

  @override
  String get addHankoButton => '+ Carimbo Hanko';

  @override
  String get savedStampsButton => 'Salvos';

  @override
  String get noSavedStampsEmpty => 'Nenhuma assinatura ou carimbo salvo ainda.';

  @override
  String get saveToStampsToggle => 'Salvar para reutilizar';

  @override
  String get defaultSignatureStampLabel => 'Assinatura';

  @override
  String get signaturePadTitle => 'Desenhar assinatura';

  @override
  String get inkColorBlack => 'Preto';

  @override
  String get inkColorNavy => 'Azul-marinho';

  @override
  String get inkColorVermilion => 'Vermelho-lacre';

  @override
  String get nibWeightFine => 'Fina';

  @override
  String get nibWeightMedium => 'Média';

  @override
  String get nibWeightBold => 'Grossa';

  @override
  String get actionUndo => 'Desfazer';

  @override
  String get actionClear => 'Limpar';

  @override
  String get placeOnDocumentButton => 'Inserir na página';

  @override
  String pageChipLabel(int page) {
    return 'Pág. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'Pág. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Criar carimbo japonês Hanko';

  @override
  String get hankoTextFieldLabel => 'Texto do carimbo (1–4 caracteres)';

  @override
  String get hankoTopBandLabel => 'Faixa superior (Depto. / Cargo)';

  @override
  String get hankoBottomBandLabel => 'Faixa inferior (Nome / Visto)';

  @override
  String get hankoSquareTextLabel => 'Texto do selo quadrado';

  @override
  String get hankoCalendarGregorian => 'AAAA.MM.DD';

  @override
  String get hankoCalendarReiwa => 'Era Reiwa';

  @override
  String get hankoPickDateButton => 'Alterar data';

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
  String get stampScaleSmaller => 'Tamanho −';

  @override
  String get stampScaleLarger => 'Tamanho +';

  @override
  String get stampRotateLeft => '−15°';

  @override
  String get stampRotateRight => '+15°';

  @override
  String get stampDuplicate => 'Duplicar';

  @override
  String applyAndSavePdfCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar e salvar PDF ($count itens)',
      one: 'Aplicar e salvar PDF (1 item)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'Proteger PDF com senha';

  @override
  String get tabLockPdf => 'Proteger (AES)';

  @override
  String get tabUnlockPdf => 'Remover senha';

  @override
  String get openPasswordLabel => 'Senha de abertura (obrigatória)';

  @override
  String get confirmOpenPasswordLabel => 'Confirmar senha de abertura';

  @override
  String get ownerPasswordOptionalLabel => 'Senha de permissões (opcional)';

  @override
  String get currentPdfPasswordLabel => 'Senha atual do PDF';

  @override
  String get offlineAesReminder =>
      'Criptografia AES 100% offline • As senhas nunca são enviadas nem salvas; guarde sua senha em local seguro.';

  @override
  String get passwordMismatchError => 'As senhas não coincidem.';

  @override
  String get passwordEmptyError => 'Digite uma senha.';

  @override
  String get lockPdfCta => 'Criptografar e salvar PDF';

  @override
  String get unlockPdfCta => 'Desbloquear e remover senha';

  @override
  String get vaultUnlockedTitle => 'Cofre privado (Desbloqueado)';

  @override
  String get vaultAutoLockNotice =>
      'Bloqueia imediatamente ao ir para segundo plano';

  @override
  String get vaultLockNowTooltip => 'Bloquear agora';

  @override
  String get vaultAddFromLibraryButton => '+ Adicionar PDF ao Cofre';

  @override
  String get vaultEmptyUnlocked =>
      'Seu Cofre privado está vazio. Mova PDFs confidenciais para cá para ocultá-los da Biblioteca.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'Nenhuma biometria ou bloqueio de tela configurado neste aparelho. Ative o bloqueio nos Ajustes do sistema.';

  @override
  String get vaultAuthFailedError => 'Autenticação cancelada ou falhou.';

  @override
  String get vaultAuthReason =>
      'Autentique-se para abrir seu Cofre privado offline';

  @override
  String get onboardingSkipButton => 'Pular';

  @override
  String get onboardingNextButton => 'Avançar';

  @override
  String get onboardingStartButton => 'Começar';

  @override
  String get onboardingSlide1Title => 'Digitalize e converta 100% offline';

  @override
  String get onboardingSlide1Body =>
      'Transforme digitalizações, fotos e arquivos HEIC em PDFs nítidos e sem marca d\'água no seu aparelho — sem nuvem.';

  @override
  String get onboardingSlide2Title => 'Compressão inteligente < 2 MB';

  @override
  String get onboardingSlide2Body =>
      'Reduza PDFs grandes para portais públicos e vagas, ou junte, divida e gire páginas em segundos.';

  @override
  String get onboardingSlide3Title => 'Assinatura, carimbos e Cofre Privado';

  @override
  String get onboardingSlide3Body =>
      'Adicione assinaturas em tinta vetorial, proteção com senha AES e Cofre Privado com biometria.';

  @override
  String get onboardingPaperPrompt => 'Tamanho de papel padrão';

  @override
  String get celebrationSaveToDeviceCta => 'Salvar cópia no aparelho';

  @override
  String get celebrationSavedToDeviceToast =>
      'Cópia do PDF salva no seu aparelho.';

  @override
  String get celebrationRenameTooltip => 'Renomear PDF';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionados',
      one: '1 selecionado',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Selecionar tudo';

  @override
  String get libraryClearSelectionTooltip => 'Limpar seleção';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir $count PDFs?',
      one: 'Excluir 1 PDF?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Os PDFs selecionados serão removidos permanentemente da sua biblioteca local.';

  @override
  String get settingsReplayOnboardingButton => 'Rever tour de boas-vindas';

  @override
  String get proSubtitle =>
      '100% offline • Zero nuvem • Sem marca d’água no Grátis e no Pro';

  @override
  String get proActiveBadge => 'Pro Ativo';

  @override
  String get proActiveSubtitle =>
      'Todas as ferramentas PDF offline, carimbos, criptografia AES, Cofre e modo sem anúncios estão liberados.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Páginas ilimitadas, compressão < 2 MB, carimbos Hanko, senha AES, Cofre biométrico e 0 anúncios.';

  @override
  String get proBenefitUnlimitedPages =>
      'Páginas e exportações diárias ilimitadas';

  @override
  String get proBenefitPortalCompression =>
      'Compressão inteligente < 2 MB para portais';

  @override
  String get proBenefitHankoSuite =>
      'Suíte de 3 carimbos Hanko (Redondo, Data e Quadrado)';

  @override
  String get proBenefitAesPassword =>
      'Bloqueio e desbloqueio PDF com senha AES offline';

  @override
  String get proBenefitPrivateVault => 'Cofre Privado protegido por biometria';

  @override
  String get proBenefitAdFree => 'Estúdio 100% livre de anúncios';

  @override
  String get proBestValueBadge => 'Melhor valor';

  @override
  String get proYearlySubtitle => 'Cobrança anual • Economize 58%';

  @override
  String get proLifetimeSubtitle =>
      'Compra única vitalícia • Sem cobranças recorrentes';

  @override
  String get proMonthlySubtitle =>
      'Plano mensal flexível • Cancele quando quiser';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mês';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / ano';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Continuar — $price';
  }

  @override
  String get proProcessingLabel => 'Processando…';

  @override
  String get proPurchaseRestoredToast => 'Compras Pro restauradas.';

  @override
  String get proNoPurchasesFoundToast =>
      'Nenhuma compra Pro anterior encontrada nesta conta.';

  @override
  String get proPurchaseErrorToast =>
      'Não foi possível concluir a compra. Tente novamente.';

  @override
  String get proApple312ComplianceNotice =>
      'As assinaturas são renovadas automaticamente, a menos que sejam canceladas pelo menos 24 horas antes do término do período atual. A cobrança de renovação ocorre nas 24 horas anteriores ao fim do período. Gerencie ou cancele a qualquer momento nas configurações da sua conta da loja. O plano Vitalício é uma compra única não recorrente.';

  @override
  String get privacyPolicyTitle => 'Política de Privacidade';

  @override
  String get termsOfUseTitle => 'Termos de Uso';
}
