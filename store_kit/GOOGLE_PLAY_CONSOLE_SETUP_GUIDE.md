# دليل إعداد ورفع تطبيق PDF Converter: Photo, Compress على متجر Google Play (`ArcaGames`)

هذا الدليل يجمع كل المعرّفات، الملفات الجاهزة للرفع، وإجابات استبيانات **Google Play Console** المطابقة للكود البرمجي الفعلي للتطبيق (`com.scanbinder.pdfconverter`) بنسبة 100%.

---

## 1. البيانات الأساسية وملفات الرفع الجاهزة (`store_kit/`)

- **مسار المشروع الفعلي:** `C:\SoraApps\pdf_converter`
- **Package Name (`applicationId`):** `com.scanbinder.pdfconverter`
- **الإصدار الأول:** `1.0.0` (`versionCode = 1`)
- **حزمة الرفع الموقّعة الجاهزة للإنتاج:** `store_kit/PdfConverter-1.0.0+1.aab`
- **مفتاح التوقيع المستقل (محفوظ داخل المشروع):** `keystore/pdf-converter-release.jks`
  *(منفصل 100% عن Sora Labs — كلمات المرور وبصمات `SHA-1` / `SHA-256` محفوظة في `keystore/KEYSTORE_INFO.txt`، احفظ نسخة احتياطية آمنة منهما لجميع التحديثات القادمة)*
- **أيقونة المتجر عالية الدقة (`512×512 RGB24` بدون قناة شفافية):** `store_kit/app_icon_512x512.png`
- **ملف استيراد صفحة المتجر بـ 24 لغة دفعة واحدة (`UTF-8-BOM CSV`):**
  `store_kit/GOOGLE_PLAY_STORE_LISTING_IMPORT.csv` *(وموجود أيضاً في `aso/GOOGLE_PLAY_STORE_LISTING_IMPORT.csv` مع لوحة النسخ التفاعلية `aso/ASO_COPY_CENTER.html`)*
  - **طريقة الاستيراد بنقرة واحدة في Play Console:**
    `Grow users → Store presence → Store listings → Edit store listing → Manage translations → Import translations` ثم ارفع ملف `GOOGLE_PLAY_STORE_LISTING_IMPORT.csv`.
- **لقطات الشاشة وبانر `Feature Graphic` لـ 14 لغة جاهزة (`RGB24`):**
  موجودة داخل `screenshots/google_play/<locale>/` (`ar`, `de-DE`, `en-US`, `es-ES`, `fr-FR`, `id`, `it-IT`, `ja-JP`, `ko-KR`, `nl-NL`, `pl-PL`, `pt-BR`, `tr-TR`, `zh-TW`):
  - `01` إلى `08`: 8 صور هاتف أندرويد عمودية بمقاس `1080×1920` (`24-bit RGB`).
  - `feature_graphic.png`: البانر الترويجي بمقاس `1024×500` (`24-bit RGB`) مخصّص لكل لغة وثقافة.
- **ملاحظات الإصدار الأول بجميع اللغات (`Release Notes`):**
  `store_kit/release_notes_google_play.txt` — انسخ محتوى الملف كاملاً والصقه دفعة واحدة داخل حقل `Release notes` عند إنشاء إصدار `Production`.
- **الفئة المقترحة (App Category):** `Productivity` (الإنتاجية) — أو `Tools` (الأدوات) كبديل
- **الوسوم المقترحة (Tags):** `PDF`, `Scanner`, `Productivity`, `Tools`
- **اسم الناشر (Developer Name):** `ArcaGames`
- **بريد الدعم الفني والخصوصية:** `mohamedwooous@gmail.com`
- **رابط سياسة الخصوصية وشروط الاستخدام (Privacy Policy URL):**
  `https://sorastudioad.blogspot.com/2026/12/pdf-converter-signer-privacy-policy.html`
  *(كود الـ HTML الكامل الجاهز للنشر مباشرة على مدونة Blogger بنفس الرابط محفوظ في `store_kit/privacy_policy.html` و `legal/privacy_policy.html`)*.

---

## 2. إعداد المشتريات والاشتراكات في Play Console (`Monetize → Products`)

يجب إنشاء المنتجات الثلاثة التالية **بنفس المعرّفات (`Product IDs`) حرفياً** حتى يتعرف عليها التطبيق تلقائياً في شاشة `ProPaywallScreen` (`ProProductCatalog`):

### أ. الاشتراك السنوي — الخيار الافتراضي الأفضل قيمة (`Monetize → Products → Subscriptions`)
- **Product ID:** `scanbinder_pro_yearly`
- **Billing Period (Base Plan):** `1 Year` (يتجدد تلقائياً `Auto-renewing`)
- **العرض الترويجي المقترح (Offer — اختياري وموصى به):** `Free trial` لمدة **`3 Days`** أو **`7 Days`** للمشتركين الجدد
- **السعر المرجعي المقترح:** `$14.99 / year` (`¥2,000 / year` في اليابان — مع تفعيل التسعير التلقائي لباقي الدول)

### ب. الاشتراك الشهري (`Monetize → Products → Subscriptions`)
- **Product ID:** `scanbinder_pro_monthly`
- **Billing Period (Base Plan):** `1 Month` (يتجدد تلقائياً `Auto-renewing`)
- **السعر المرجعي المقترح:** `$2.99 / month` (`¥400 / month` في اليابان)

### ج. فتح مدى الحياة — دفعة واحدة (`Monetize → Products → In-app products`)
- **Product ID:** `scanbinder_pro_lifetime`
- **النوع:** منتج داخل التطبيق لمرة واحدة غير مستهلك (Non-consumable One-Time Unlock / `買い切り`)
- **السعر المرجعي المقترح:** `$29.99` (`¥4,200` في اليابان — مع تفعيل التسعير التلقائي لباقي الدول)

> **مهم جداً:** بعد حفظ كل اشتراك اضغط على **`Activate base plan`**، وبعد حفظ منتج مدى الحياة اضغط على **`Activate`** حتى تظهر الأسعار الحقيقية فوراً داخل التطبيق.

---

## 3. إعدادات Google AdMob و `app-ads.txt` وموافقة GDPR (`UMP`)

- **Android AdMob App ID:** `ca-app-pub-7700041399481940~9124067464`
- **Android App Open Ad Unit:** `ca-app-pub-7700041399481940/6577795176`
- **Android Interstitial Ad Unit:** `ca-app-pub-7700041399481940/4412506697`
- *(لا توجد إعلانات Banner نهائياً داخل التطبيق، ويتم كتم الإعلانات تلقائياً أثناء مسح الكاميرا أو اختيار الملفات أو المشاركة، وتتوقف الإعلانات بالكامل فور تفعيل Pro)*
- **سطر ملف `app-ads.txt` على دومين موقع المطور المرتبط بالحساب:**
  ```text
  google.com, pub-7700041399481940, DIRECT, f08c47fec0942fa0
  ```
- **رسالة موافقة الخصوصية الأوروبية (GDPR UMP):**
  من لوحة **AdMob → Privacy & messaging → European regulations (GDPR)**، تأكد من نشر رسالة الموافقة (`Publish`) وربط تطبيق `com.scanbinder.pdfconverter` بها حتى تعمل الإعلانات في الاتحاد الأوروبي وبريطانيا وسويسرا بسلاسة.

---

## 4. إجابات استبيانات `App Content` في Google Play Console

### أ. سياسة الخصوصية (`Privacy Policy`)
- الصق الرابط: `https://sorastudioad.blogspot.com/2026/12/pdf-converter-signer-privacy-policy.html` (بعد نشر ملف `store_kit/privacy_policy.html` على Blogger).

### ب. يحتوي على إعلانات (`Ads`)
- **Yes, my app contains ads** (الخطة المجانية تعرض إعلانات AdMob `App Open` + `Interstitial`).

### ج. الوصول إلى التطبيق (`App Access`)
- **All functionality is available without special access**
  *(لا يوجد تسجيل دخول أو إنشاء حساب مستخدم؛ جميع الأدوات تعمل فور التثبيت بدون حساب، والخزنة البيومترية `Private Vault` اختيارية يفتحها المستخدم ببصمة جهازه محلياً فقط)*.

### د. تصنيف المحتوى (`Content Ratings — IARC`)
- **الفئة:** `Utility, Productivity, Communication, or Other`
- أجب بـ **`No`** على جميع أسئلة العنف، المحتوى الجنسي، الألفاظ، المواد الخاضعة للرقابة، مشاركة المحتوى العام بين المستخدمين (`User-generated content`)، أو مشاركة الموقع الجغرافي.
- أجب بـ **`Yes`** فقط على سؤال المشتريات الرقمية داخل التطبيق (`Does the app allow users to purchase digital goods?` → **Yes**).

### هـ. الفئة العمرية المستهدفة (`Target Audience and Content`)
- اختر **`18 and over`** (أو `16-17` + `18 and over` — **لا تحدد أقل من 13 سنة نهائياً** لتجنب قيود `Designed for Families` على إعلانات AdMob).
- `Appeal to children`: **No**.

### و. معرّف الإعلانات (`Advertising ID`)
- **Does your app use advertising ID?** → **Yes**
- **الأغراض (Purposes):**
  - `Advertising or marketing` (الإعلانات والتسويق عبر Google AdMob SDK)
  - `Analytics`
  - `Fraud prevention, security, and compliance`

### ز. التصريحات الأخرى (`Government / Financial / Health / News / Photo & Video Permissions`)
- **News apps:** `No, my app is not a news app`
- **Government apps:** `No`
- **Financial features:** `My app doesn't provide any financial features`
- **Health apps:** `My app does not provide any health features`
- **صلاحيات الصور والملفات (`Photo & Video / All Files Access`):** التطبيق **لا يطلب** صلاحيات `READ_MEDIA_IMAGES` أو `READ_MEDIA_VIDEO` أو `MANAGE_EXTERNAL_STORAGE` إطلاقاً، بل يستخدم حصرياً منتقي النظام الآمن (`Android Photo Picker` / `Storage Access Framework`) وماسح `Google Play Services ML Kit Document Scanner`، لذا فهو متوافق 100% دون الحاجة لأي استمارة استثناء صلاحيات!

---

## 5. إجابات نموذج أمان البيانات (`Data Safety Form`)

التطبيق نفسه **أوفلاين 100% (`100% On-Device PDF & Image Engine`)**: جميع ملفات الـ PDF والصور الممسوحة والتوقيعات اليدوية وأختام الـ Hanko وكلمات مرور الـ AES والخزنة البيومترية تُعالج وتُحفظ محلياً داخل هاتف المستخدم فقط ولا تغادر الجهاز إلى أي خادم خارجي نهائياً. البيانات الوحيدة التي تُعالج شبكياً عبر طرف ثالث في الباقة المجانية هي الخاصة بحزمة **Google Mobile Ads (AdMob) SDK**:

### الخطوة 1: الأسئلة العامة (`Data collection and security`)
1. **Does your app collect or share any of the required user data types?** → **Yes** *(بسبب حزمة Google Mobile Ads SDK فقط)*
2. **Is all of the user data collected by your app encrypted in transit?** → **Yes** *(جميع اتصالات AdMob و Play Billing مشفرة عبر `HTTPS/TLS`)*
3. **Do you provide a way for users to request that their data be deleted?** → اختر الخيار الخاص بالتطبيقات التي لا تنشئ حسابات ولا تخزن بيانات على خوادم خارجية *(No / Not applicable — App does not create user accounts or store user files on developer servers; all documents remain on-device and can be deleted anytime inside the app or by uninstalling)*.

### الخطوة 2: الأنواع التي يتم تحديدها في جدول البيانات (`Data types` — خاصة بـ Google AdMob SDK فقط)
1. **`Device or other IDs` → `Device or other IDs` (Advertising ID):**
   - حدّد: **`Collected`** و **`Shared`**
   - هل تُعالَج مؤقتاً فقط (`Processed ephemerally`)؟ → **No**
   - هل جمعها إجباري أم اختياري؟ → **`Data collection is required (users can't turn off this data collection)`** *(أو `Optional` عبر نافذة موافقة الخصوصية GDPR UMP / إلغاء الإعلانات بترقية Pro)*
   - الأغراض (`Purposes` لكل من Collection و Sharing):
     - `Advertising or marketing`
     - `Analytics`
     - `Fraud prevention, security, and compliance`

2. **`Location` → `Approximate location` (تقدير المنطقة التقريبي عبر الـ IP بواسطة AdMob SDK فقط — التطبيق لا يطلب صلاحية GPS):**
   - حدّد: **`Collected`** و **`Shared`**
   - الأغراض (`Purposes`):
     - `Advertising or marketing`
     - `Analytics`
     - `Fraud prevention, security, and compliance`

3. **`App activity` → `App interactions` (تفاعلات عرض/نقر الإعلانات داخل AdMob SDK):**
   - حدّد: **`Collected`** و **`Shared`**
   - الأغراض (`Purposes`):
     - `Advertising or marketing`
     - `Analytics`
     - `Fraud prevention, security, and compliance`

4. **`App info and performance` → `Crash logs` و `Diagnostics` (سجلات أداء وتشخيص حزمة AdMob SDK):**
   - حدّد: **`Collected`** و **`Shared`**
   - الأغراض (`Purposes`):
     - `Analytics`
     - `Fraud prevention, security, and compliance`

> **تنبيه مهم جداً في جدول `Data Safety`:**
> اترك أقسام **`Files and docs`** و **`Photos and videos`** و **`Personal info`** **غير محددة (`Not collected`)**! لأن Google Play يعرّف `"Collected"` حصراً بالبيانات التي تُنقل خارج جهاز المستخدم إلى خادم خارجي (`transmitted off the user's device`). وبما أن جميع ملفات الـ PDF والصور والتوقيعات وكلمات مرور AES لا تغادر هاتف المستخدم أبداً، فهي **`On-device only / Not collected`**.
