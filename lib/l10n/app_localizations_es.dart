// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Convertidor PDF y Firma';

  @override
  String get studioSubtitle => 'Estudio de documentos 100 % sin conexión';

  @override
  String get offlinePrivacyBadge =>
      '100 % sin conexión • Cero subidas a la nube';

  @override
  String get navStudio => 'Estudio';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navVault => 'Bóveda';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get sectionCoreTools => 'Herramientas PDF';

  @override
  String get sectionSecurityAndVault => 'Seguridad y sellos';

  @override
  String get toolPhotoToPdfTitle => 'Fotos a PDF';

  @override
  String get toolPhotoToPdfSubtitle => 'Convierte HEIC, JPG y PNG por lotes';

  @override
  String get toolCameraScanTitle => 'Escáner de cámara';

  @override
  String get toolCameraScanSubtitle =>
      'Recorte automático y filtros B/N nítidos';

  @override
  String get toolCompressPdfTitle => 'Comprimir PDF';

  @override
  String get toolCompressPdfSubtitle => 'Reduce a menos de 2 MB para portales';

  @override
  String get toolMergeSplitTitle => 'Unir y organizar';

  @override
  String get toolMergeSplitSubtitle => 'Combina, divide, reordena y gira';

  @override
  String get toolPdfToImageTitle => 'PDF a imágenes';

  @override
  String get toolPdfToImageSubtitle => 'JPG o PNG a 150 / 300 DPI en ZIP';

  @override
  String get toolHankoSignTitle => 'Firma y sello Hanko';

  @override
  String get toolHankoSignSubtitle => 'Firma vectorial y sellos bermellón';

  @override
  String get toolPasswordLockTitle => 'Proteger con clave';

  @override
  String get toolPasswordLockSubtitle => 'Cifrado PDF AES local sin conexión';

  @override
  String get toolPrivateVaultTitle => 'Bóveda privada';

  @override
  String get toolPrivateVaultSubtitle => 'Carpeta local con bloqueo biométrico';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperUsLetter => 'Carta EE. UU.';

  @override
  String get paperFitImage => 'Ajustar a imagen';

  @override
  String defaultPaperBadge(String paper) {
    return 'Papel predeterminado: $paper';
  }

  @override
  String get compressionLightTitle => 'Ligera (~200 DPI)';

  @override
  String get compressionLightSubtitle =>
      'Alta nitidez de impresión con ahorro moderado';

  @override
  String get compressionBalancedTitle => 'Equilibrada (< 2 MB portales)';

  @override
  String get compressionBalancedSubtitle =>
      'Ideal para trámites oficiales, visados y empleo';

  @override
  String get compressionMaxTitle => 'Máxima (~96 DPI)';

  @override
  String get compressionMaxSubtitle => 'Tamaño mínimo para correo y mensajería';

  @override
  String get compressionBeforeLabel => 'Antes';

  @override
  String get compressionAfterLabel => 'Después';

  @override
  String compressionSavedPercent(String percent) {
    return '$percent % menos';
  }

  @override
  String compressionSummaryTemplate(
    String before,
    String after,
    String percent,
  ) {
    return '$before → $after ($percent % menos)';
  }

  @override
  String get hankoStyleMaruin => 'Sello redondo (Maruin)';

  @override
  String get hankoStyleHizukein => 'Sello fechador (Hizukein)';

  @override
  String get hankoStyleKakuin => 'Sello cuadrado (Kakuin)';

  @override
  String get hankoLegalNotice =>
      'Los sellos electrónicos visuales creados aquí están diseñados para flujos documentales cotidianos y no constituyen certificados criptográficos emitidos por una autoridad oficial.';

  @override
  String get proTitle => 'Desbloquea Offline Pro ilimitado';

  @override
  String get proZeroWatermarkBadge =>
      'Sin marcas de agua — incluso en el plan gratuito';

  @override
  String get proPlanMonthlyTitle => 'Mensual';

  @override
  String get proPlanYearlyTitle => 'Anual';

  @override
  String get proPlanLifetimeTitle => 'De por vida';

  @override
  String get proPlanLifetimeLabel => 'Pago único';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get settingsLegalSectionTitle => 'Acerca de e información legal';

  @override
  String get settingsPublisherLabel => 'Editor';

  @override
  String get settingsSupportEmailLabel => 'Soporte';

  @override
  String get settingsOfflineGuarantee =>
      'Toda conversión, compresión y firma de PDF se ejecuta 100 % en tu dispositivo sin conexión.';

  @override
  String get themeLightLabel => 'Claro';

  @override
  String get themeDarkLabel => 'Oscuro';

  @override
  String get themeSystemLabel => 'Sistema';

  @override
  String get languageSelectorLabel => 'Idioma';

  @override
  String get foundationReadyBanner => 'Motor nativo PDF sin conexión listo';

  @override
  String get importPdfButton => 'Importar PDF';

  @override
  String get recentDocumentsTitle => 'Documentos recientes';

  @override
  String get viewAllLibraryButton => 'Ver todo';

  @override
  String get emptyRecentTitle => 'Aún no hay archivos PDF en tu estudio';

  @override
  String get emptyRecentSubtitle =>
      'Importa un PDF existente o inicia Escáner de cámara o Fotos a PDF arriba — 100 % sin conexión.';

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
  String get librarySearchHint => 'Buscar PDF por título…';

  @override
  String get filterAllLabel => 'Todos';

  @override
  String get filterFavoritesLabel => 'Favoritos';

  @override
  String get newFolderButton => '+ Nueva carpeta';

  @override
  String get newFolderDialogTitle => 'Nueva carpeta';

  @override
  String get renameFolderDialogTitle => 'Cambiar nombre de carpeta';

  @override
  String get deleteFolderDialogTitle => '¿Eliminar carpeta?';

  @override
  String get deleteFolderDialogBody =>
      'Los documentos dentro de esta carpeta permanecerán seguros en tu Biblioteca.';

  @override
  String get folderNameHint => 'Nombre de la carpeta';

  @override
  String get noFolderUnassigned => 'Sin carpeta (Biblioteca general)';

  @override
  String get sortRecentLabel => 'Recientes';

  @override
  String get sortNameAscLabel => 'Nombre A–Z';

  @override
  String get sortSizeDescLabel => 'Mayor tamaño';

  @override
  String get emptyLibraryFilteredTitle => 'No hay documentos coincidentes';

  @override
  String get sourceImported => 'Importado';

  @override
  String get sourceCameraScan => 'Escaneo';

  @override
  String get sourcePhotoToPdf => 'Foto PDF';

  @override
  String get sourceCompressed => 'Comprimido';

  @override
  String get sourceMerged => 'Unido';

  @override
  String get sourceOrganized => 'Organizado';

  @override
  String get sourceSignedHanko => 'Firmado';

  @override
  String get sourcePasswordLocked => 'Cifrado AES';

  @override
  String get sourcePasswordUnlocked => 'Desbloqueado';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionShare => 'Compartir';

  @override
  String get actionRename => 'Cambiar nombre';

  @override
  String get actionMoveToFolder => 'Mover a carpeta';

  @override
  String get actionMoveToVault => 'Mover a la Bóveda';

  @override
  String get actionRemoveFromVault => 'Restaurar a Biblioteca';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionCreate => 'Crear';

  @override
  String get renameDocumentDialogTitle => 'Cambiar nombre del PDF';

  @override
  String get deleteDocumentDialogTitle => '¿Eliminar PDF permanentemente?';

  @override
  String get deleteDocumentDialogBody =>
      'Esto eliminará la copia local del PDF del almacenamiento de la aplicación.';

  @override
  String get movedToVaultNotice => 'Movido a la Bóveda privada';

  @override
  String get viewerEncryptedTitle => 'PDF protegido con contraseña';

  @override
  String get viewerEncryptedSubtitle =>
      'Introduce la contraseña para mostrar las páginas localmente en memoria. Tu contraseña nunca se guarda.';

  @override
  String get viewerPasswordHint => 'Contraseña del documento';

  @override
  String get viewerUnlockButton => 'Desbloquear y ver';

  @override
  String get viewerInvalidPasswordError =>
      'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String viewerPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get viewerQuickActionsBanner =>
      'PDF externo abierto — Herramientas rápidas:';

  @override
  String get viewerDismissBanner => 'Cerrar';

  @override
  String get vaultGateTitle => 'Bóveda privada biométrica';

  @override
  String get vaultGateSubtitle =>
      'Los PDF confidenciales movidos a tu Bóveda quedan ocultos de Recientes y Biblioteca hasta desbloquearlos con huella, rostro o biometría.';

  @override
  String vaultLockedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF protegidos en la Bóveda',
      one: '1 PDF protegido en la Bóveda',
      zero: '0 PDF protegidos en la Bóveda',
    );
    return '$_temp0';
  }

  @override
  String get vaultUnlockCta => 'Desbloquear Bóveda privada';

  @override
  String get vaultPhaseReadyNote => 'Escudo biométrico local activo.';

  @override
  String get settingsAppearanceSection => 'Apariencia e idioma';

  @override
  String get settingsPaperSection => 'Formato de papel predeterminado';

  @override
  String get settingsPaperAutoNote =>
      'Ajustado automáticamente según tu región (A4 internacional o Carta EE. UU.) o personalízalo abajo.';

  @override
  String settingsUseLocaleDefault(String paper) {
    return 'Automático ($paper)';
  }

  @override
  String get toolWorkspaceReadyTitle => 'Espacio de trabajo sin conexión';

  @override
  String toolWorkspaceTargetDocument(String title) {
    return 'PDF seleccionado: $title';
  }

  @override
  String get toolWorkspaceNoDocument =>
      'Listo para seleccionar o escanear archivos localmente.';

  @override
  String get scanIntakeCameraTitle => 'Escaneo inteligente con cámara';

  @override
  String get scanIntakeCameraSubtitle =>
      'Detección automática de bordes e iluminación nítida';

  @override
  String get scanIntakeGalleryTitle => 'Galería de fotos y HEIC';

  @override
  String get scanIntakeGallerySubtitle =>
      'Selección múltiple de fotos JPG, PNG y HEIC';

  @override
  String get scanIntakeFilesTitle => 'Explorar archivos de imagen';

  @override
  String get scanIntakeFilesSubtitle =>
      'Importa archivos HEIC, PNG o JPG desde Archivos';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterCrispBw => 'B/N nítido';

  @override
  String get filterMagicContrast => 'Contraste mágico';

  @override
  String get filterGrayscale => 'Escala de grises';

  @override
  String get filterApplyToAll => 'Aplicar filtro a todas las páginas';

  @override
  String get cropEditorTitle => 'Recorte de perspectiva y filtro';

  @override
  String get cropResetFullPage => 'Página completa';

  @override
  String get cropRotate90 => 'Girar 90°';

  @override
  String get cropApplyButton => 'Aplicar';

  @override
  String get cropBadgeAdjusted => 'Recortado';

  @override
  String get pageMoveLeftTooltip => 'Mover antes';

  @override
  String get pageMoveRightTooltip => 'Mover después';

  @override
  String get pageCropFilterAction => 'Recortar';

  @override
  String get addMorePagesButton => 'Añadir páginas';

  @override
  String get clearAllPagesButton => 'Vaciar todo';

  @override
  String get marginPresetLabel => 'Márgenes';

  @override
  String get marginNone => 'Sin margen';

  @override
  String get marginCompact => 'Estrecho';

  @override
  String get marginStandard => 'Estándar';

  @override
  String get outputFileNameLabel => 'Nombre del PDF';

  @override
  String createPdfCtaPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crear PDF ($count páginas)',
      one: 'Crear PDF (1 página)',
    );
    return '$_temp0';
  }

  @override
  String get exportingPdfProgress => 'Generando PDF sin conexión…';

  @override
  String freePageLimitBanner(int limit) {
    return 'Plan gratuito: hasta $limit páginas por PDF (sin marcas de agua). Desbloquea Pro para páginas ilimitadas.';
  }

  @override
  String get upgradeToProShort => 'Obtener Pro';

  @override
  String get celebrationHeadline => 'PDF listo • Sin marcas de agua';

  @override
  String get celebrationStoredLocallyPill =>
      'Sin marcas de agua • Guardado localmente';

  @override
  String get celebrationSharePdfCta => 'Compartir PDF';

  @override
  String get celebrationOpenViewerCta => 'Abrir documento';

  @override
  String get celebrationDoneCta => 'Listo';

  @override
  String get pickerSelectPdfTitle => 'Selecciona un documento PDF';

  @override
  String get pickerSelectPdfSubtitle =>
      'Elige desde tu Biblioteca local o explora los archivos del dispositivo.';

  @override
  String get pickerChooseFromLibrary => 'Elegir de la Biblioteca';

  @override
  String get pickerBrowseDeviceFiles => 'Explorar archivos';

  @override
  String unlockedCopyTitle(String title) {
    return '$title (Desbloqueado)';
  }

  @override
  String get changePdfButton => 'Cambiar';

  @override
  String get compressorScreenTitle => 'Comprimir PDF';

  @override
  String get compressorCtaButton => 'Comprimir PDF';

  @override
  String get compressingProgressLabel => 'Comprimiendo sin conexión…';

  @override
  String compressionComparisonHeadline(
    String before,
    String after,
    String percent,
  ) {
    return 'Antes: $before → Después: $after (¡$percent % menos!)';
  }

  @override
  String get portalReadyUnder2MbBadge => '< 2,0 MB • Listo para portales';

  @override
  String get proBadgeShort => 'PRO';

  @override
  String get openCelebrationCardButton => 'Resumen';

  @override
  String quotaRemainingAdvancedBanner(int remaining, int total) {
    return 'Exportaciones gratuitas hoy: $remaining de $total disponibles (sin marcas de agua)';
  }

  @override
  String get quotaDailyLimitReachedBanner =>
      'Has usado tus 2 exportaciones gratuitas de hoy. Desbloquea Pro para compresión, unión y firma ilimitadas sin conexión.';

  @override
  String get quotaProPortalTierBanner =>
      'El nivel < 2 MB para portales oficiales es una función Pro. Elige Ligera o Máxima gratis, o pasa a Pro.';

  @override
  String get mergeSplitScreenTitle => 'Unir, dividir y organizar';

  @override
  String get tabMergePdfs => 'Unir PDF';

  @override
  String get tabSplitOrganize => 'Dividir y organizar';

  @override
  String get mergeAddPdfsButton => 'Añadir PDF';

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
      other: '$pageCount páginas en total',
      one: '1 página en total',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get mergeCtaButton => 'Unir archivos PDF';

  @override
  String get mergeNeedAtLeastTwoHint =>
      'Añade al menos 2 archivos PDF para reordenarlos y unirlos.';

  @override
  String get rangeInputHint => 'Rango de páginas (ej. 1-3, 5)';

  @override
  String get rangeSelectAction => 'Seleccionar rango';

  @override
  String get rangeExtractKeepAction => 'Extraer solo rango';

  @override
  String get rangeErrorInvalid =>
      'Introduce páginas válidas dentro de los límites del documento.';

  @override
  String get organizeSelectAll => 'Seleccionar todo';

  @override
  String get organizeRotateSelected => 'Girar 90°';

  @override
  String get organizeDeleteSelected => 'Eliminar selección';

  @override
  String get organizeResetOriginal => 'Restablecer';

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
  String get pdfToImagesScreenTitle => 'PDF a imágenes';

  @override
  String get formatJpgLabel => 'JPG';

  @override
  String get formatPngLabel => 'PNG';

  @override
  String get dpi150Label => '150 DPI (Rápido)';

  @override
  String get dpi300Label => '300 DPI (Impresión)';

  @override
  String get exportAllPagesToggle => 'Exportar todas las páginas';

  @override
  String get convertToImagesCta => 'Convertir a imágenes';

  @override
  String exportedImagesSummaryPill(int count, int dpi, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes',
      one: '1 imagen',
    );
    return '$_temp0 • $dpi DPI $format';
  }

  @override
  String get saveToPhotosCta => 'Guardar en Fotos';

  @override
  String get exportZipCta => 'Exportar .ZIP';

  @override
  String get shareImagesCta => 'Compartir imágenes';

  @override
  String savedToPhotosSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se guardaron $count imágenes en Fotos',
      one: 'Se guardó 1 imagen en Fotos',
    );
    return '$_temp0';
  }

  @override
  String get quotaHankoProBanner =>
      'Los sellos electrónicos japoneses Hanko (Maruin, fechador y Kakuin) forman parte de Offline Pro. Las firmas manuscritas están incluidas en el plan gratuito.';

  @override
  String get quotaPasswordProBanner =>
      'El cifrado y desbloqueo de PDF con contraseña AES forma parte de Offline Pro.';

  @override
  String get quotaVaultProBanner =>
      'La Bóveda privada biométrica forma parte de Offline Pro.';

  @override
  String get signHankoScreenTitle => 'Firma y sello electrónico';

  @override
  String get addSignatureButton => '+ Dibujar firma';

  @override
  String get addHankoButton => '+ Sello Hanko';

  @override
  String get savedStampsButton => 'Guardados';

  @override
  String get noSavedStampsEmpty => 'Aún no tienes firmas ni sellos guardados.';

  @override
  String get saveToStampsToggle => 'Guardar para reutilizar';

  @override
  String get defaultSignatureStampLabel => 'Firma';

  @override
  String get signaturePadTitle => 'Dibujar firma manuscrita';

  @override
  String get inkColorBlack => 'Negro';

  @override
  String get inkColorNavy => 'Azul marino';

  @override
  String get inkColorVermilion => 'Bermellón';

  @override
  String get nibWeightFine => 'Fino';

  @override
  String get nibWeightMedium => 'Medio';

  @override
  String get nibWeightBold => 'Grueso';

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionClear => 'Borrar';

  @override
  String get placeOnDocumentButton => 'Colocar en la página';

  @override
  String pageChipLabel(int page) {
    return 'Pág. $page';
  }

  @override
  String pageChipWithStampsLabel(int page, int count) {
    return 'Pág. $page ($count)';
  }

  @override
  String get hankoGeneratorTitle => 'Crear sello japonés Hanko';

  @override
  String get hankoTextFieldLabel => 'Texto del sello (1–4 caracteres)';

  @override
  String get hankoTopBandLabel => 'Banda superior (Depto. / Cargo)';

  @override
  String get hankoBottomBandLabel => 'Banda inferior (Nombre / Firma)';

  @override
  String get hankoSquareTextLabel => 'Texto del sello cuadrado';

  @override
  String get hankoCalendarGregorian => 'AAAA.MM.DD';

  @override
  String get hankoCalendarReiwa => 'Era Reiwa';

  @override
  String get hankoPickDateButton => 'Cambiar fecha';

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
  String get stampScaleSmaller => 'Tamaño −';

  @override
  String get stampScaleLarger => 'Tamaño +';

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
      other: 'Aplicar y guardar PDF ($count elementos)',
      one: 'Aplicar y guardar PDF (1 elemento)',
    );
    return '$_temp0';
  }

  @override
  String get passwordStudioTitle => 'Proteger PDF con contraseña';

  @override
  String get tabLockPdf => 'Cifrar PDF (AES)';

  @override
  String get tabUnlockPdf => 'Quitar contraseña';

  @override
  String get openPasswordLabel => 'Contraseña de apertura (obligatoria)';

  @override
  String get confirmOpenPasswordLabel => 'Confirmar contraseña de apertura';

  @override
  String get ownerPasswordOptionalLabel => 'Contraseña de permisos (opcional)';

  @override
  String get currentPdfPasswordLabel => 'Contraseña actual del PDF';

  @override
  String get offlineAesReminder =>
      'Cifrado AES 100 % sin conexión • Las contraseñas nunca se suben ni se guardan; consérvala en un lugar seguro.';

  @override
  String get passwordMismatchError => 'Las contraseñas no coinciden.';

  @override
  String get passwordEmptyError => 'Introduce una contraseña.';

  @override
  String get lockPdfCta => 'Cifrar y guardar PDF';

  @override
  String get unlockPdfCta => 'Desbloquear y quitar clave';

  @override
  String get vaultUnlockedTitle => 'Bóveda privada (Abierta)';

  @override
  String get vaultAutoLockNotice =>
      'Se bloquea al instante al pasar a segundo plano';

  @override
  String get vaultLockNowTooltip => 'Bloquear ahora';

  @override
  String get vaultAddFromLibraryButton => '+ Añadir PDF a la Bóveda';

  @override
  String get vaultEmptyUnlocked =>
      'Tu Bóveda privada está vacía. Mueve aquí tus PDF confidenciales para ocultarlos de la Biblioteca.';

  @override
  String get vaultDeviceNotConfiguredError =>
      'No hay biometría ni bloqueo de pantalla configurados en este dispositivo. Actívalos primero en Ajustes del sistema.';

  @override
  String get vaultAuthFailedError => 'Autenticación cancelada o fallida.';

  @override
  String get vaultAuthReason =>
      'Autentícate para abrir tu Bóveda privada sin conexión';

  @override
  String get onboardingSkipButton => 'Omitir';

  @override
  String get onboardingNextButton => 'Siguiente';

  @override
  String get onboardingStartButton => 'Empezar';

  @override
  String get onboardingSlide1Title => 'Escanea y convierte 100 % sin conexión';

  @override
  String get onboardingSlide1Body =>
      'Convierte escaneos, fotos y archivos HEIC en PDF nítidos y sin marcas de agua en tu dispositivo, sin subir nada a la nube.';

  @override
  String get onboardingSlide2Title => 'Compresión inteligente < 2 MB';

  @override
  String get onboardingSlide2Body =>
      'Reduce PDF pesados para portales oficiales y de empleo, o combina, divide y gira páginas en segundos.';

  @override
  String get onboardingSlide3Title => 'Firma, sellos y Bóveda Privada';

  @override
  String get onboardingSlide3Body =>
      'Añade firmas manuscritas, cifrado con contraseña AES y protección biométrica en tu Bóveda Privada.';

  @override
  String get onboardingPaperPrompt => 'Tamaño de papel predeterminado';

  @override
  String get celebrationSaveToDeviceCta => 'Guardar copia en el dispositivo';

  @override
  String get celebrationSavedToDeviceToast =>
      'Copia del PDF guardada en tu dispositivo.';

  @override
  String get celebrationRenameTooltip => 'Renombrar PDF';

  @override
  String librarySelectedCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAllTooltip => 'Seleccionar todo';

  @override
  String get libraryClearSelectionTooltip => 'Borrar selección';

  @override
  String batchDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count PDF?',
      one: '¿Eliminar 1 PDF?',
    );
    return '$_temp0';
  }

  @override
  String get batchDeleteConfirmBody =>
      'Los archivos PDF seleccionados se eliminarán permanentemente de tu biblioteca local.';

  @override
  String get settingsReplayOnboardingButton => 'Ver guía de bienvenida';

  @override
  String get proSubtitle =>
      '100 % sin conexión • Cero nube • Sin marcas de agua en Gratis y Pro';

  @override
  String get proActiveBadge => 'Pro Activo';

  @override
  String get proActiveSubtitle =>
      'Todas las herramientas PDF sin conexión, sellos, cifrado AES, Bóveda y modo sin anuncios están activos.';

  @override
  String get proSettingsUpgradeSubtitle =>
      'Páginas ilimitadas, compresión < 2 MB, sellos Hanko, bloqueo AES, Bóveda y 0 anuncios.';

  @override
  String get proBenefitUnlimitedPages =>
      'Páginas y exportaciones diarias ilimitadas';

  @override
  String get proBenefitPortalCompression =>
      'Compresión inteligente < 2 MB para portales';

  @override
  String get proBenefitHankoSuite =>
      'Suite de 3 sellos Hanko (Redondo, Fecha y Cuadrado)';

  @override
  String get proBenefitAesPassword =>
      'Bloqueo y desbloqueo PDF con cifrado AES local';

  @override
  String get proBenefitPrivateVault => 'Bóveda privada protegida con biometría';

  @override
  String get proBenefitAdFree => 'Estudio 100 % libre de anuncios';

  @override
  String get proBestValueBadge => 'Mejor valor';

  @override
  String get proYearlySubtitle => 'Facturación anual • Ahorra 58 %';

  @override
  String get proLifetimeSubtitle =>
      'Pago único para siempre • Sin cargos recurrentes';

  @override
  String get proMonthlySubtitle =>
      'Plan mensual flexible • Cancela cuando quieras';

  @override
  String proPeriodPerMonth(String price) {
    return '$price / mes';
  }

  @override
  String proPeriodPerYear(String price) {
    return '$price / año';
  }

  @override
  String proContinueWithPlanCta(String price) {
    return 'Continuar — $price';
  }

  @override
  String get proProcessingLabel => 'Procesando…';

  @override
  String get proPurchaseRestoredToast => 'Compras Pro restauradas.';

  @override
  String get proNoPurchasesFoundToast =>
      'No se encontraron compras Pro previas en esta cuenta.';

  @override
  String get proPurchaseErrorToast =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get proApple312ComplianceNotice =>
      'Las suscripciones se renuevan automáticamente a menos que se cancelen al menos 24 horas antes del final del período actual. El cargo de renovación se realiza dentro de las 24 horas previas al fin del período. Administra o cancela en los ajustes de tu cuenta de la tienda. El plan Vitalicio es un pago único no recurrente.';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String get termsOfUseTitle => 'Términos de uso';
}
