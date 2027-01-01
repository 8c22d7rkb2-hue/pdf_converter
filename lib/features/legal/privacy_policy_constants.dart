import 'package:material_ui/material_ui.dart';

import '../../core/config/app_legal_config.dart';

/// Identifies which offline legal document to display in `LegalDocumentScreen`.
enum LegalDocumentType {
  privacyPolicy,
  termsOfUse,
}

/// Structured section inside an offline legal document.
@immutable
class LegalSectionContent {
  const LegalSectionContent({
    required this.heading,
    required this.body,
  });

  final String heading;
  final String body;
}

/// Complete, 100%-offline localized Privacy Policy and Terms of Use across all
/// 14 supported locales (`en`, `ja`, `de`, `ar`, `es`, `fr`, `pt`, `ko`, `it`,
/// `zh`, `tr`, `nl`, `id`, `pl`), strictly isolated per platform via
/// [AppLegalIdentity] (`ArcaGames` + `mohamedwooous@gmail.com` on Android;
/// `© 2026 Hassan Attia` with zero Android strings on iOS).
abstract final class PrivacyPolicyConstants {
  static const String effectiveDateIso = '2026-01-01';

  static List<LegalSectionContent> buildSections({
    required LegalDocumentType type,
    required Locale locale,
    required AppLegalIdentity legalIdentity,
  }) {
    final code = locale.languageCode.toLowerCase();
    return switch (type) {
      LegalDocumentType.privacyPolicy =>
        _privacySectionsFor(code, legalIdentity),
      LegalDocumentType.termsOfUse => _termsSectionsFor(code, legalIdentity),
    };
  }

  static List<LegalSectionContent> _privacySectionsFor(
    String code,
    AppLegalIdentity legal,
  ) {
    final hasEmail = legal.hasSupportEmail;
    return switch (code) {
      'ja' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 100%端末内オフライン処理（クラウド送信ゼロ）',
            body:
                '本アプリにおけるPDF変換、書類スキャン、サイズ圧縮、結合・分割、手書き署名、電子印鑑（丸印・日付印・角印）、およびAESパスワード暗号化は、すべてお客様の端末内（オンデバイス）のみで実行されます。お客様のPDFファイル、画像、署名、印影、パスワードが外部サーバーへアップロード・保存されることは一切ありません。無料プラン・Proプランともに透かしは一切入りません。',
          ),
          const LegalSectionContent(
            heading: '2. 端末権限と生体認証金庫',
            body:
                'カメラ権限は書類スキャン時のみ、写真・ファイルアクセス権限はお客様が選択した読み込み・書き出し操作時のみに使用されます。プライベート金庫のロック解除にはOS標準の生体認証（顔認証・指紋認証などのOS生体認証）を利用し、生体認証データがOSのセキュア領域外へ出ることはありません。',
          ),
          const LegalSectionContent(
            heading: '3. 広告配信およびアプリ内課金',
            body:
                '無料プランではサービス維持のためGoogle AdMobによる広告（アプリ起動時・書き出し完了後のみ、バナー広告なし）を表示する場合があります。AdMob SDKがお客様のPDF内容やファイルにアクセスすることはありません。Proアップグレードおよび「購入を復元」はApple App StoreまたはGoogle Playの公式決済システムを通じて安全に処理されます。',
          ),
          LegalSectionContent(
            heading: '4. 著作権・運営情報・お問い合わせ',
            body: hasEmail
                ? '発行元: ${legal.publisherName}\nサポート窓口: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'サポートおよびお問い合わせはApp Storeの本アプリ製品ページ内サポートリンクよりご連絡いただけます。\n${legal.copyrightFooter}',
          ),
        ],
      'de' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 100 % Lokale Offline-Verarbeitung',
            body:
                'Alle Funktionen – Kamera-Scan, Foto-zu-PDF, PDF-Komprimierung, Zusammenfügen, Teilen, Unterschriften, Stempel sowie AES-Passwortschutz – werden vollständig lokal auf Ihrem Gerät ausgeführt. Es erfolgen keinerlei Cloud-Uploads Ihrer Dokumente, Bilder oder Passwörter. Weder im Gratis- noch im Pro-Tarif werden Wasserzeichen eingefügt.',
          ),
          const LegalSectionContent(
            heading: '2. Geräteberechtigungen & Biometrischer Tresor',
            body:
                'Kamerazugriff wird ausschließlich für Dokumentenscans genutzt; Foto- und Dateizugriff erfolgt nur auf Ihre aktive Auswahl hin. Der Private Tresor delegiert die Entsperrung an die Betriebssystem-Biometrie (Fingerabdruck-, Gesichts- oder Geräte-Biometrie); biometrische Daten verlassen niemals den sicheren Hardware-Speicher Ihres Geräts.',
          ),
          const LegalSectionContent(
            heading: '3. Werbung & In-App-Käufe',
            body:
                'In der kostenlosen Version unterstützt Google AdMob (ohne Bannerwerbung) die Weiterentwicklung; das Werbe-SDK hat keinen Zugriff auf Ihre PDF-Inhalte. Pro-Upgrades und „Käufe wiederherstellen“ werden sicher über die offizielle Abrechnung Ihres App-Stores abgewickelt.',
          ),
          LegalSectionContent(
            heading: '4. Anbieter, Urheberrecht & Kontakt',
            body: hasEmail
                ? 'Anbieter: ${legal.publisherName}\nSupport-Kontakt: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Support und Rückfragen erfolgen über die offizielle App-Store-Supportseite dieser Anwendung.\n${legal.copyrightFooter}',
          ),
        ],
      'ar' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. معالجة محلية 100% على جهازك (صفر رفع سحابي)',
            body:
                'تتم جميع عمليات مسح المستندات وتحويل الصور وضغط ملفات PDF ودمجها وتقسيمها وإضافة التوقيعات والأختام وتشفير AES محلياً بالكامل داخل جهازك دون اتصال بالإنترنت. لا يتم رفع أو إرسال أي مستندات أو صور أو كلمات مرور إلى أي خادم خارجي، ولا تُضاف أي علامة مائية في الخطة المجانية أو خطة Pro.',
          ),
          const LegalSectionContent(
            heading: '2. أذونات الجهاز والخزنة البيومترية',
            body:
                'يُستخدم إذن الكاميرا لمسح المستندات فقط، ويُستخدم الوصول للصور والملفات حصراً عند اختيارك استيراد أو حفظ ملف. تعتمد الخزنة الخاصة على نظام التحقق الحيوي في جهازك (بصمة الإصبع أو الوجه في النظام) دون أن يطّلع التطبيق على بياناتك الحيوية أو يخزنها.',
          ),
          const LegalSectionContent(
            heading: '3. الإعلانات والمشتريات داخل التطبيق',
            body:
                'تعرض النسخة المجانية إعلانات عبر Google AdMob لدعم استمرار التطبيق دون أي وصول لمحتوى مستنداتك، وتختفي الإعلانات تماماً فور تفعيل Pro. تتم عمليات الترقية إلى Pro واستعادة المشتريات بأمان عبر نظام الفوترة الرسمي لمتجر التطبيقات.',
          ),
          LegalSectionContent(
            heading: '4. حقوق النشر والتواصل والدعم',
            body: hasEmail
                ? 'الناشر: ${legal.publisherName}\nالبريد الإلكتروني للدعم: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'للدعم والاستفسارات يرجى مراجعة صفحة الدعم الرسمية للتطبيق على متجر App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'es' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Procesamiento 100 % local en tu dispositivo',
            body:
                'Toda conversión, escaneo, compresión, unión, firma, sellos Hanko y cifrado AES se ejecutan íntegramente sin conexión en tu dispositivo. Tus documentos, fotos y contraseñas jamás se suben a servidores en la nube y nunca se añaden marcas de agua.',
          ),
          const LegalSectionContent(
            heading: '2. Permisos del dispositivo y Bóveda biométrica',
            body:
                'La cámara y la galería se utilizan únicamente cuando inicias un escaneo o importación. La Bóveda Privada delega la autenticación en la biometría del sistema operativo (huella, rostro o biometría del dispositivo) sin almacenar datos biométricos.',
          ),
          const LegalSectionContent(
            heading: '3. Publicidad y compras integradas',
            body:
                'El plan gratuito muestra anuncios mediante Google AdMob sin acceso alguno al contenido de tus PDF. Las compras y la restauración de Pro se procesan directamente a través de la tienda oficial de tu dispositivo.',
          ),
          LegalSectionContent(
            heading: '4. Titularidad, derechos de autor y soporte',
            body: hasEmail
                ? 'Editor: ${legal.publisherName}\nSoporte: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Para asistencia técnica, consulta el enlace oficial de soporte en la ficha de App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'fr' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Traitement 100 % local hors ligne',
            body:
                'La numérisation, la conversion photo vers PDF, la compression, la fusion, la signature, les sceaux Hanko et le chiffrement AES s’exécutent exclusivement sur votre appareil. Aucun document ni mot de passe n’est envoyé dans le cloud et aucun filigrane n’est ajouté.',
          ),
          const LegalSectionContent(
            heading: '2. Autorisations et Coffre biométrique',
            body:
                'L’accès à la caméra, aux photos et aux fichiers n’intervient que lors de vos actions d’import ou d’export. Le Coffre Privé utilise l’authentification biométrique du système (empreinte digitale, reconnaissance faciale ou biométrie) sans jamais accéder aux données biométriques brutes.',
          ),
          const LegalSectionContent(
            heading: '3. Publicité et achats intégrés',
            body:
                'La version gratuite affiche des annonces Google AdMob sans aucun accès au contenu de vos documents. Les abonnements, l’achat unique Pro et la restauration d’achats sont gérés par la boutique officielle de votre appareil.',
          ),
          LegalSectionContent(
            heading: '4. Éditeur, droits d’auteur et assistance',
            body: hasEmail
                ? 'Éditeur : ${legal.publisherName}\nAssistance : ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Pour toute demande d’assistance, veuillez utiliser la page officielle d’assistance sur l’App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'pt' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Processamento 100% offline no aparelho',
            body:
                'Digitalização, conversão de fotos em PDF, compressão, junção, assinaturas, carimbos e criptografia AES rodam localmente no seu dispositivo. Nenhum arquivo ou senha é enviado para servidores externos e nenhuma marca d’água é aplicada.',
          ),
          const LegalSectionContent(
            heading: '2. Permissões e Cofre Biométrico',
            body:
                'Câmera, fotos e arquivos são acessados apenas quando você inicia uma ação. O Cofre Privado utiliza a biometria oficial do sistema operacional (impressão digital, reconhecimento facial ou biometria local), mantendo seus dados protegidos no hardware do aparelho.',
          ),
          const LegalSectionContent(
            heading: '3. Publicidade e compras no aplicativo',
            body:
                'O plano gratuito utiliza Google AdMob sem qualquer acesso ao conteúdo dos seus PDFs. Assinaturas, compra vitalícia e restauração de compras são processadas pela loja oficial do seu sistema.',
          ),
          LegalSectionContent(
            heading: '4. Direitos autorais e suporte',
            body: hasEmail
                ? 'Publicador: ${legal.publisherName}\nSuporte: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Para suporte, utilize o canal oficial disponível na página do aplicativo na App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'ko' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 100% 기기 내 오프라인 문서 처리',
            body:
                '문서 스캔, 사진 PDF 변환, 용량 압축, 병합·분할, 자필 서명, 전자도장 및 AES 암호화는 모두 사용자의 기기 내부에서만 오프라인으로 처리됩니다. 어떠한 문서나 이미지, 암호도 외부 클라우드 서버로 전송되지 않으며 무료·Pro 모두 워터마크가 없습니다.',
          ),
          const LegalSectionContent(
            heading: '2. 기기 권한 및 생체인증 보안 금고',
            body:
                '카메라 및 사진·파일 접근 권한은 사용자가 직접 스캔이나 불러오기/내보내기를 실행할 때만 사용됩니다. 보안 금고는 OS의 생체인증(지문·얼굴 등 기기 생체인증)에 인증을 위임하며 생체 정보는 보안 영역 밖으로 유출되지 않습니다.',
          ),
          const LegalSectionContent(
            heading: '3. 광고 및 인앱 결제',
            body:
                '무료 버전에서는 Google AdMob 광고가 표시될 수 있으나 문서 내용에는 절대 접근하지 않습니다. Pro 업그레이드 및 구매 복원은 공식 앱 스토어 결제 시스템을 통해 안전하게 처리됩니다.',
          ),
          LegalSectionContent(
            heading: '4. 저작권 및 고객 지원 안내',
            body: hasEmail
                ? '제공자: ${legal.publisherName}\n고객 지원: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : '지원 문의는 App Store 제품 페이지의 공식 지원 링크를 이용해 주시기 바랍니다.\n${legal.copyrightFooter}',
          ),
        ],
      'it' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Elaborazione 100% offline sul dispositivo',
            body:
                'Scansione, conversione foto in PDF, compressione, unione, firma, timbri Hanko e crittografia AES avvengono interamente sul tuo dispositivo. Nessun documento o password viene caricato sul cloud e non vengono applicate filigrane.',
          ),
          const LegalSectionContent(
            heading: '2. Autorizzazioni e Cassaforte biometrica',
            body:
                'Fotocamera, libreria foto e file vengono utilizzati solo su tua richiesta esplicita. La Cassaforte Privata delega lo sblocco alla biometria del sistema operativo (impronta digitale, riconoscimento facciale o biometria) senza conservare dati biometrici.',
          ),
          const LegalSectionContent(
            heading: '3. Pubblicità e acquisti in-app',
            body:
                'Il piano gratuito mostra annunci tramite Google AdMob senza alcun accesso ai contenuti dei tuoi PDF. Gli acquisti Pro e il ripristino acquisti sono gestiti direttamente dallo store ufficiale del dispositivo.',
          ),
          LegalSectionContent(
            heading: '4. Titolare, copyright e assistenza',
            body: hasEmail
                ? 'Editore: ${legal.publisherName}\nAssistenza: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Per assistenza, consulta la pagina di supporto ufficiale sull’App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'zh' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 100% 本機離線文件處理（零雲端上傳）',
            body:
                '本應用程式之相機掃描、照片轉 PDF、檔案壓縮、合併分割、手寫簽名、朱紅電子印章及 AES 密碼加密均完全於您的裝置本機執行。您的文件、圖片與密碼絕不會上傳至任何外部伺服器，免費版與 Pro 版皆無浮水印。',
          ),
          const LegalSectionContent(
            heading: '2. 裝置權限與生物辨識保險箱',
            body:
                '相機與相簿/檔案權限僅在您主動發起掃描、匯入或匯出時使用。私密保險箱透過作業系統原生生物辨識（指紋、臉部或裝置生物辨識）進行驗證，生物特徵資料絕不會離開系統安全區域。',
          ),
          const LegalSectionContent(
            heading: '3. 廣告服務與應用程式內購買',
            body:
                '免費版透過 Google AdMob 顯示全螢幕廣告以維持開發（無橫幅廣告），廣告 SDK 無法讀取您的任何 PDF 內容。Pro 升級與「恢復購買」均由官方應用程式商店帳務系統安全處理。',
          ),
          LegalSectionContent(
            heading: '4. 版權資訊與支援聯絡',
            body: hasEmail
                ? '發行者：${legal.publisherName}\n支援信箱：${legal.supportEmail}\n${legal.copyrightFooter}'
                : '如需技術支援，請透過 App Store 產品頁面的官方支援連結與我們聯繫。\n${legal.copyrightFooter}',
          ),
        ],
      'tr' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. %100 Cihaz İçi Çevrimdışı İşleme',
            body:
                'Belge tarama, fotoğraftan PDF oluşturma, sıkıştırma, birleştirme, imza, Hanko mühürleri ve AES şifreleme işlemlerinin tamamı yalnızca cihazınızda çevrimdışı çalışır. Dosyalarınız ve şifreleriniz hiçbir bulut sunucusuna yüklenmez; ücretsiz ve Pro sürümde filigran eklenmez.',
          ),
          const LegalSectionContent(
            heading: '2. Cihaz İzinleri ve Biyometrik Kasa',
            body:
                'Kamera, galeri ve dosya izinleri yalnızca siz tarama veya içe/dışa aktarma başlattığınızda kullanılır. Özel Kasa, işletim sisteminin güvenli biyometrik doğrulamasını (parmak izi veya yüz doğrulaması) kullanır.',
          ),
          const LegalSectionContent(
            heading: '3. Reklamlar ve Uygulama İçi Satın Alımlar',
            body:
                'Ücretsiz planda Google AdMob reklamları gösterilebilir; reklam bileşeni PDF içeriklerinize erişemez. Pro yükseltmeleri ve satın alımları geri yükleme işlemleri resmi mağaza ödeme altyapısıyla yürütülür.',
          ),
          LegalSectionContent(
            heading: '4. Telif Hakkı ve Destek İletişimi',
            body: hasEmail
                ? 'Yayıncı: ${legal.publisherName}\nDestek: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Destek talepleriniz için App Store ürün sayfasındaki resmi destek bağlantısını kullanabilirsiniz.\n${legal.copyrightFooter}',
          ),
        ],
      'nl' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 100% lokale offline verwerking op uw toestel',
            body:
                'Alle pdf-conversies, camerascans, compressie, samenvoegen, handtekeningen, Hanko-stempels en AES-versleuteling worden volledig lokaal op uw apparaat uitgevoerd. Uw documenten en wachtwoorden worden nooit naar de cloud geüpload en blijven vrij van watermerken.',
          ),
          const LegalSectionContent(
            heading: '2. Apparaatmachtigingen & Biometrische Kluis',
            body:
                'Camera-, foto- en bestandstoegang worden uitsluitend gebruikt wanneer u zelf een scan of import/export start. De Privékluis gebruikt de systeembiometrie (vingerafdruk, gezichtsherkenning of toestelbiometrie); biometrische gegevens verlaten nooit de beveiligde hardware van uw toestel.',
          ),
          const LegalSectionContent(
            heading: '3. Advertenties & in-app aankopen',
            body:
                'De gratis versie toont advertenties via Google AdMob zonder toegang tot uw pdf-inhoud. Pro-upgrades en het herstellen van aankopen verlopen veilig via het officiële betalingssysteem van uw appstore.',
          ),
          LegalSectionContent(
            heading: '4. Uitgever, auteursrecht & ondersteuning',
            body: hasEmail
                ? 'Uitgever: ${legal.publisherName}\nOndersteuning: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Voor ondersteuning kunt u terecht op de officiële App Store-ondersteuningspagina van deze app.\n${legal.copyrightFooter}',
          ),
        ],
      'id' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Pemrosesan Dokumen 100% Offline di Perangkat',
            body:
                'Seluruh pemindaian kamera, konversi foto ke PDF, kompresi, penggabungan, tanda tangan, stempel Hanko, dan enkripsi AES berjalan 100% lokal di perangkat Anda. Dokumen dan kata sandi Anda tidak pernah diunggah ke server cloud dan bebas watermark.',
          ),
          const LegalSectionContent(
            heading: '2. Izin Perangkat & Brankas Biometrik',
            body:
                'Akses kamera, galeri foto, dan file hanya digunakan saat Anda memilih memindai atau mengimpor/mengekspor dokumen. Brankas Pribadi menggunakan autentikasi biometrik resmi sistem operasi (sidik jari, pengenalan wajah, atau biometrik perangkat).',
          ),
          const LegalSectionContent(
            heading: '3. Periklanan & Pembelian Dalam Aplikasi',
            body:
                'Paket gratis menampilkan iklan Google AdMob tanpa akses apa pun ke isi dokumen PDF Anda. Peningkatan ke Pro dan pemulihan pembelian diproses secara aman melalui sistem penagihan resmi toko aplikasi.',
          ),
          LegalSectionContent(
            heading: '4. Hak Cipta & Kontak Dukungan',
            body: hasEmail
                ? 'Penerbit: ${legal.publisherName}\nDukungan: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'Untuk bantuan dan dukungan, silakan kunjungi halaman dukungan resmi aplikasi di App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'pl' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Przetwarzanie w 100% offline na urządzeniu',
            body:
                'Skanowanie dokumentów, konwersja zdjęć do PDF, kompresja, łączenie, podpisy, pieczęcie Hanko oraz szyfrowanie AES działają wyłącznie lokalnie na Twoim urządzeniu. Żadne pliki ani hasła nie są wysyłane do chmury, a dokumenty nie zawierają znaków wodnych.',
          ),
          const LegalSectionContent(
            heading: '2. Uprawnienia urządzenia i Biometryczny Sejf',
            body:
                'Dostęp do aparatu, zdjęć i plików jest używany tylko podczas operacji inicjowanych przez użytkownika. Prywatny Sejf korzysta z systemowego uwierzytelniania biometrycznego (odcisk palca, rozpoznawanie twarzy lub biometria urządzenia) bez dostępu do danych biometrycznych.',
          ),
          const LegalSectionContent(
            heading: '3. Reklamy i zakupy w aplikacji',
            body:
                'Plan darmowy wyświetla reklamy Google AdMob bez jakiegokolwiek dostępu do treści Twoich plików PDF. Zakup planu Pro oraz przywracanie zakupów odbywają się bezpiecznie przez oficjalny system płatności sklepu.',
          ),
          LegalSectionContent(
            heading: '4. Prawa autorskie i kontakt ze wsparciem',
            body: hasEmail
                ? 'Wydawca: ${legal.publisherName}\nWsparcie: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'W sprawach wsparcia technicznego prosimy o skorzystanie z oficjalnej strony pomocy w App Store.\n${legal.copyrightFooter}',
          ),
        ],
      _ => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 100% On-Device Document Processing',
            body:
                'All PDF conversion, camera scanning, compression, merging, page splitting, ink signatures, Japanese Hanko seals, and AES password encryption run 100% offline on your device. Zero documents, images, signatures, or passwords are ever uploaded to external cloud servers, and zero watermarks are added on either Free or Pro plans.',
          ),
          const LegalSectionContent(
            heading: '2. Device Permissions & Biometric Private Vault',
            body:
                'Camera permission is used strictly when you scan documents, and Photo Library / Files access is used solely for user-initiated imports and exports. The Private Vault delegates authentication directly to your operating system biometrics (fingerprint, face unlock, or device biometrics); biometric templates never leave the OS Secure Enclave or Keystore.',
          ),
          const LegalSectionContent(
            heading: '3. Advertising & In-App Purchases',
            body:
                'The Free tier displays Google AdMob full-screen ads (zero banner ads) to sustain development; the ad SDK never accesses your PDF files or document contents. Pro upgrades and Restore Purchases are processed securely by your platform store billing system and immediately disable all ads.',
          ),
          LegalSectionContent(
            heading: '4. Publisher, Copyright & Support Attribution',
            body: hasEmail
                ? 'Publisher: ${legal.publisherName}\nSupport Contact: ${legal.supportEmail}\n${legal.copyrightFooter}'
                : 'For support inquiries, please visit the official support link on this app’s App Store product page.\n${legal.copyrightFooter}',
          ),
        ],
    };
  }

  static List<LegalSectionContent> _termsSectionsFor(
    String code,
    AppLegalIdentity legal,
  ) {
    final hasEmail = legal.hasSupportEmail;
    return switch (code) {
      'ja' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. ライセンスおよびオフライン利用',
            body:
                '本アプリは日常業務および個人のPDF作成・圧縮・整理・署名・電子印鑑作成のためのローカルツールとして提供されます。作成される視覚的な電子印鑑は日常業務向けの印影であり、電子署名法に基づく認証局発行の電子証明書ではありません。',
          ),
          const LegalSectionContent(
            heading: '2. パスワードおよびローカルデータの管理責任',
            body:
                'AESパスワード保護機能ではクラウド上にパスワードを保存しないため、設定したパスワードを紛失した場合の復元はできません。重要な書類のバックアップおよびパスワード保管はお客様ご自身の責任で行ってください。',
          ),
          const LegalSectionContent(
            heading: '3. Proプラン（定期購読・買い切り）および解約',
            body:
                '月額・年額プランは現在の期間終了の24時間前までにストア設定で解約しない限り自動更新されます。「買い切り（ライフタイム）」プランは1回限りのお支払いで永続的にPro機能をご利用いただけます。機種変更時は「購入を復元」から無料で復元できます。',
          ),
          LegalSectionContent(
            heading: '4. 権利帰属および準拠表記',
            body: hasEmail
                ? '提供元: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : '公式サポートはApp Store製品ページのサポートリンクより提供されます。\n${legal.copyrightFooter}',
          ),
        ],
      'de' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Nutzungsumfang & Visuelle Stempel',
            body:
                'Diese Anwendung dient der lokalen Erstellung, Komprimierung, Organisation und Unterzeichnung von PDF-Dokumenten. Erzeugte visuelle Stempel und Hanko-Siegel sind für alltägliche Dokumentenabläufe bestimmt und ersetzen keine staatlich zertifizierte qualifizierte elektronische Signatur.',
          ),
          const LegalSectionContent(
            heading: '2. Lokale Datensicherung & AES-Passwörter',
            body:
                'Da sämtliche Dateien und AES-Passwörter ausschließlich lokal verarbeitet und niemals online gespeichert werden, können vergessene Passwörter nicht wiederhergestellt werden. Bitte bewahren Sie Ihre Passwörter und Sicherheitskopien sorgfältig auf.',
          ),
          const LegalSectionContent(
            heading: '3. Pro-Abonnements & Einmalkauf (Lifetime)',
            body:
                'Monats- und Jahresabonnements verlängern sich automatisch, sofern sie nicht mindestens 24 Stunden vor Ablauf des Zeitraums in den Kontoeinstellungen Ihres Stores gekündigt werden. Der Lifetime-Tarif ist ein einmaliger Kauf ohne wiederkehrende Gebühren.',
          ),
          LegalSectionContent(
            heading: '4. Anbieter & Urheberrecht',
            body: hasEmail
                ? 'Anbieter: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Support erfolgt über die offizielle App-Store-Produktseite.\n${legal.copyrightFooter}',
          ),
        ],
      'ar' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. نطاق الاستخدام والأختام المرئية',
            body:
                'يُوفّر التطبيق أدوات محلية لتحويل وضغط ودمج وتوقيع ملفات PDF على جهازك. الأختام المرئية المنشأة داخل التطبيق مخصصة لسير العمل اليومي ولا تُعد شهادة توقيع رقمي مشفّرة صادرة عن جهة تصديق حكومية.',
          ),
          const LegalSectionContent(
            heading: '2. مسؤولية حفظ الملفات وكلمات مرور AES',
            body:
                'نظراً لأن التشفير يعمل بدون إنترنت 100% ولا يتم تخزين كلمات المرور على أي خادم، لا يمكن استرجاع كلمة مرور PDF في حال نسيانها. يُرجى الاحتفاظ بنسخ احتياطية وكلمات المرور في مكان آمن.',
          ),
          const LegalSectionContent(
            heading: '3. اشتراكات Pro وخيار الشراء مدى الحياة',
            body:
                'تتجدد الخطط الشهرية والسنوية تلقائياً ما لم يتم إلغاؤها قبل 24 ساعة على الأقل من نهاية الفترة الحالية عبر إعدادات حساب المتجر. خطة مدى الحياة هي دفعة واحدة غير متكررة ويمكن استعادتها عبر زر استعادة المشتريات.',
          ),
          LegalSectionContent(
            heading: '4. الملكية الفكرية والتواصل',
            body: hasEmail
                ? 'الناشر: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'يُقدّم الدعم الفني عبر صفحة التطبيق الرسمية في متجر App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'es' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Licencia de uso y sellos visuales',
            body:
                'La aplicación proporciona herramientas locales sin conexión para convertir, comprimir, organizar y firmar archivos PDF. Los sellos electrónicos visuales están diseñados para flujos documentales cotidianos y no constituyen certificados criptográficos gubernamentales.',
          ),
          const LegalSectionContent(
            heading: '2. Custodia de archivos y contraseñas AES',
            body:
                'Dado que las contraseñas AES nunca se envían ni almacenan en servidores externos, no es posible recuperarlas si se olvidan. Mantén tus contraseñas y copias de seguridad a salvo.',
          ),
          const LegalSectionContent(
            heading: '3. Suscripciones Pro y compra única vitalicia',
            body:
                'Los planes mensual y anual se renuevan automáticamente salvo cancelación al menos 24 horas antes del cierre del período en tu cuenta de la tienda. El plan Vitalicio es un pago único sin cargos recurrentes.',
          ),
          LegalSectionContent(
            heading: '4. Derechos de autor y contacto',
            body: hasEmail
                ? 'Editor: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Soporte disponible en la página oficial de la aplicación en App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'fr' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Licence d’utilisation et sceaux visuels',
            body:
                'L’application fournit des outils hors ligne pour créer, compresser, organiser et signer vos PDF. Les sceaux visuels générés sont destinés aux flux documentaires courants et ne constituent pas un certificat électronique qualifié.',
          ),
          const LegalSectionContent(
            heading: '2. Sauvegarde locale et mots de passe AES',
            body:
                'Les mots de passe AES n’étant jamais stockés en ligne, aucun mot de passe oublié ne peut être récupéré. Veillez à conserver vos mots de passe et sauvegardes en lieu sûr.',
          ),
          const LegalSectionContent(
            heading: '3. Abonnements Pro et achat unique À vie',
            body:
                'Les forfaits mensuel et annuel se renouvellent automatiquement sauf résiliation au moins 24 heures avant l’échéance dans les réglages de votre compte store. L’offre À vie est un paiement unique non récurrent.',
          ),
          LegalSectionContent(
            heading: '4. Propriété intellectuelle et assistance',
            body: hasEmail
                ? 'Éditeur : ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Assistance officielle disponible via la fiche App Store de l’application.\n${legal.copyrightFooter}',
          ),
        ],
      'pt' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Licença de uso e carimbos visuais',
            body:
                'O aplicativo oferece ferramentas locais offline para converter, comprimir, organizar e assinar PDFs. Os carimbos visuais destinam-se ao fluxo diário de documentos e não substituem certificados digitais ICP governamentais.',
          ),
          const LegalSectionContent(
            heading: '2. Responsabilidade sobre arquivos e senhas AES',
            body:
                'Como nenhuma senha AES é enviada ou salva na nuvem, senhas esquecidas não podem ser recuperadas. Guarde suas senhas e cópias de segurança com cuidado.',
          ),
          const LegalSectionContent(
            heading: '3. Assinaturas Pro e compra única Vitalícia',
            body:
                'Os planos mensal e anual renovam-se automaticamente, salvo cancelamento pelo menos 24 horas antes do fim do período nas configurações da loja. O plano Vitalício é pago uma única vez.',
          ),
          LegalSectionContent(
            heading: '4. Direitos autorais e contato',
            body: hasEmail
                ? 'Publicador: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Suporte oficial disponível na página do aplicativo na App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'ko' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 이용 범위 및 시각적 전자도장 안내',
            body:
                '본 앱은 오프라인 PDF 생성, 압축, 편집 및 서명을 위한 로컬 생산성 도구입니다. 앱에서 생성되는 전자도장은 일상 업무용 시각적 인영이며 공인인증기관의 전자서명 인증서를 대체하지 않습니다.',
          ),
          const LegalSectionContent(
            heading: '2. 로컬 파일 및 AES 암호 보관 책임',
            body:
                'AES 암호는 서버에 저장되지 않으므로 분실 시 복구할 수 없습니다. 중요한 문서의 백업과 암호 관리는 사용자 본인의 책임하에 안전하게 보관해 주세요.',
          ),
          const LegalSectionContent(
            heading: '3. Pro 구독 및 평생 소장(1회 결제)',
            body:
                '월간 및 연간 구독은 현재 기간 종료 최소 24시간 전에 스토어 계정 설정에서 해지하지 않으면 자동 갱신됩니다. 평생 이용권은 추가 과금이 없는 1회성 결제 상품입니다.',
          ),
          LegalSectionContent(
            heading: '4. 저작권 및 문의처',
            body: hasEmail
                ? '제공자: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : '공식 지원은 App Store 제품 페이지의 지원 링크를 통해 제공됩니다.\n${legal.copyrightFooter}',
          ),
        ],
      'it' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Licenza d’uso e timbri visivi',
            body:
                'L’app offre strumenti offline per convertire, comprimere, organizzare e firmare file PDF. I timbri elettronici visivi sono pensati per la gestione documentale quotidiana e non costituiscono firma digitale qualificata.',
          ),
          const LegalSectionContent(
            heading: '2. Custodia dei file e password AES',
            body:
                'Poiché le password AES non vengono mai salvate online, non è possibile recuperare una password dimenticata. Conserva con cura password e copie di backup.',
          ),
          const LegalSectionContent(
            heading: '3. Abbonamenti Pro e acquisto singolo A vita',
            body:
                'I piani mensile e annuale si rinnovano automaticamente salvo disdetta almeno 24 ore prima della scadenza nelle impostazioni dello store. Il piano A vita è un pagamento unico non ricorrente.',
          ),
          LegalSectionContent(
            heading: '4. Copyright e contatti',
            body: hasEmail
                ? 'Editore: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Assistenza ufficiale disponibile nella scheda App Store dell’applicazione.\n${legal.copyrightFooter}',
          ),
        ],
      'zh' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. 授權使用範圍與視覺電子印章聲明',
            body:
                '本應用程式提供離線 PDF 轉檔、壓縮、整理與簽署功能。應用程式內製作之電子印章屬於日常商務與個人文件之視覺印影，並非政府憑證機構核發之數位憑證。',
          ),
          const LegalSectionContent(
            heading: '2. 本機檔案與 AES 密碼保管責任',
            body:
                '由於 AES 密碼完全不經雲端儲存，一旦遺忘密碼將無法復原檔案。請妥善保存您的密碼與重要文件備份。',
          ),
          const LegalSectionContent(
            heading: '3. Pro 訂閱方案與終身買斷條款',
            body:
                '月訂與年訂方案除非於當期結束前至少 24 小時在商店帳號設定中取消，否則將自動續訂。「終身買斷」為單次付費方案，無後續自動扣款，更換裝置時可透過「恢復購買」還原權限。',
          ),
          LegalSectionContent(
            heading: '4. 智慧財產權與聯絡資訊',
            body: hasEmail
                ? '發行者：${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : '官方技術支援請參閱 App Store 產品頁面的支援連結。\n${legal.copyrightFooter}',
          ),
        ],
      'tr' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Kullanım Lisansı ve Görsel Mühürler',
            body:
                'Uygulama; PDF dönüştürme, sıkıştırma, düzenleme ve imzalama için çevrimdışı araçlar sunar. Oluşturulan görsel mühürler günlük belge iş akışları içindir ve resmi nitelikli elektronik sertifika yerine geçmez.',
          ),
          const LegalSectionContent(
            heading: '2. Yerel Yedekleme ve AES Şifre Sorumluluğu',
            body:
                'AES şifreleri hiçbir sunucuda saklanmadığından unutulan şifrelerin kurtarılması mümkün değildir. Lütfen şifrelerinizi ve önemli belge yedeklerinizi güvenli şekilde saklayın.',
          ),
          const LegalSectionContent(
            heading: '3. Pro Abonelikler ve Ömür Boyu Tek Seferlik Plan',
            body:
                'Aylık ve yıllık abonelikler, dönem bitiminden en az 24 saat önce mağaza hesap ayarlarından iptal edilmezse otomatik yenilenir. Ömür Boyu plan tek seferlik ödemedir.',
          ),
          LegalSectionContent(
            heading: '4. Telif Hakkı ve İletişim',
            body: hasEmail
                ? 'Yayıncı: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Resmi destek App Store ürün sayfası üzerinden sunulmaktadır.\n${legal.copyrightFooter}',
          ),
        ],
      'nl' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Gebruikslicentie & visuele stempels',
            body:
                'Deze app biedt lokale offline hulpmiddelen voor het maken, comprimeren, ordenen en ondertekenen van pdf-bestanden. Visuele stempels zijn bedoeld voor dagelijks documentgebruik en vormen geen gekwalificeerd overheidscertificaat.',
          ),
          const LegalSectionContent(
            heading: '2. Wachtwoordbeheer & lokale back-ups',
            body:
                'Omdat AES-wachtwoorden nooit online worden opgeslagen, kunnen vergeten wachtwoorden niet worden hersteld. Bewaar uw wachtwoorden en reservekopieën zorgvuldig.',
          ),
          const LegalSectionContent(
            heading: '3. Pro-abonnementen & eenmalige Levenslang-aankoop',
            body:
                'Maand- en jaarabonnementen worden automatisch verlengd tenzij ze uiterlijk 24 uur voor afloop in uw store-account worden opgezegd. Het Levenslang-plan is een eenmalige aankoop zonder herhalende kosten.',
          ),
          LegalSectionContent(
            heading: '4. Auteursrecht & contact',
            body: hasEmail
                ? 'Uitgever: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Ondersteuning verloopt via de officiële App Store-productpagina.\n${legal.copyrightFooter}',
          ),
        ],
      'id' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Lisensi Penggunaan & Stempel Visual',
            body:
                'Aplikasi ini menyediakan alat offline lokal untuk membuat, mengompresi, mengatur, dan menandatangani PDF. Stempel visual yang dibuat ditujukan untuk alur dokumen sehari-hari dan bukan sertifikat kriptografi resmi pemerintah.',
          ),
          const LegalSectionContent(
            heading: '2. Tanggung Jawab Penyimpanan & Sandi AES',
            body:
                'Karena sandi AES tidak pernah disimpan di server mana pun, sandi yang terlupa tidak dapat dipulihkan. Simpan kata sandi dan cadangan dokumen penting Anda dengan aman.',
          ),
          const LegalSectionContent(
            heading: '3. Langganan Pro & Pembelian Sekali Bayar',
            body:
                'Paket bulanan dan tahunan diperpanjang otomatis kecuali dibatalkan minimal 24 jam sebelum akhir periode di pengaturan akun toko. Paket Selamanya adalah pembelian sekali bayar tanpa biaya berulang.',
          ),
          LegalSectionContent(
            heading: '4. Hak Cipta & Dukungan',
            body: hasEmail
                ? 'Penerbit: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Dukungan resmi tersedia melalui halaman produk aplikasi di App Store.\n${legal.copyrightFooter}',
          ),
        ],
      'pl' => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. Licencja użytkowania i pieczęcie wizualne',
            body:
                'Aplikacja udostępnia lokalne narzędzia offline do tworzenia, kompresji, porządkowania i podpisywania plików PDF. Tworzone pieczęcie wizualne służą do codziennego obiegu dokumentów i nie stanowią kwalifikowanego podpisu elektronicznego.',
          ),
          const LegalSectionContent(
            heading: '2. Odpowiedzialność za kopie zapasowe i hasła AES',
            body:
                'Ponieważ hasła AES nie są nigdzie przesyłane ani przechowywane, zapomnianego hasła nie można odzyskać. Przechowuj hasła oraz kopie ważnych dokumentów w bezpiecznym miejscu.',
          ),
          const LegalSectionContent(
            heading: '3. Subskrypcje Pro i zakup jednorazowy Dożywotni',
            body:
                'Plany miesięczny i roczny odnawiają się automatycznie, o ile nie zostaną anulowane co najmniej 24 godziny przed końcem okresu w ustawieniach konta sklepu. Plan Dożywotni to płatność jednorazowa bez odnowień.',
          ),
          LegalSectionContent(
            heading: '4. Prawa autorskie i wsparcie',
            body: hasEmail
                ? 'Wydawca: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Oficjalne wsparcie jest dostępne na stronie aplikacji w App Store.\n${legal.copyrightFooter}',
          ),
        ],
      _ => <LegalSectionContent>[
          const LegalSectionContent(
            heading: '1. License & Offline Document Workflows',
            body:
                'This application provides 100% offline tools for converting, scanning, compressing, merging, organizing, and signing PDF documents on your device. Visual electronic seals and Hanko stamps generated in the app are intended for everyday business and personal workflows and do not constitute government-issued cryptographic certificates.',
          ),
          const LegalSectionContent(
            heading: '2. Password Custody & Local Data Responsibility',
            body:
                'Because AES PDF encryption runs strictly offline with zero cloud storage or key escrow, forgotten document passwords cannot be recovered. You are responsible for safeguarding your passwords and maintaining backups of critical documents.',
          ),
          const LegalSectionContent(
            heading: '3. Pro Subscriptions & Lifetime One-Time Purchase',
            body:
                'Monthly and Annual Pro plans renew automatically unless cancelled at least 24 hours prior to the end of the active billing period in your App Store or Google Play account settings. The Lifetime plan is a non-recurring one-time purchase that can be restored across devices via Restore Purchases.',
          ),
          LegalSectionContent(
            heading: '4. Intellectual Property & Attribution',
            body: hasEmail
                ? 'Publisher: ${legal.publisherName} (${legal.supportEmail})\n${legal.copyrightFooter}'
                : 'Official support is available via this app’s App Store product support page.\n${legal.copyrightFooter}',
          ),
        ],
    };
  }
}
