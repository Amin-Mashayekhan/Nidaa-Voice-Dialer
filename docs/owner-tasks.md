# کارهایی که فقط مالک انجام می‌دهد — گام‌به‌گام

این کارها را سازنده (Claude) انجام نداده و نباید انجام بدهد: کلید امضا، حساب‌ها، انتشار، پرداخت، تصمیم دربارهٔ نام و مشورت حقوقی. ترتیب زیر از کار فوری به کار بعدی است.

## ۱. انتشار خودکار در GitHub را راه بیندازید

مخزن ساخته شده (شاخهٔ `master`). از این به بعد هر `git push` که CI آن سبز شود، خودکار یک ریلیز تازه در GitHub می‌سازد و آن را «Latest» می‌کند؛ لینک‌های دانلود در `README.md` همیشه به تازه‌ترین نسخه اشاره می‌کنند. توضیح کامل (انگلیسی): `docs/release/automatic-releases.md`.

1. **اول گام ۳ (شناسهٔ اپ) را انجام دهید**، بعد کلید را بگذارید؛ گوشی‌ها اپ با شناسهٔ دیگر را اپ دیگری می‌دانند و به‌روزرسانی نصب نمی‌شود.
2. کلید امضا را طبق گام ۴ بسازید. سپس آن را به base64 تبدیل و در کلیپ‌بورد بگذارید:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\nidaa-release.jks")) | Set-Clipboard
```

3. در GitHub: مخزن ← **Settings ← Secrets and variables ← Actions ← New repository secret**، این چهار راز را بسازید:
   - `ANDROID_KEYSTORE_BASE64`: همان متن کلیپ‌بورد
   - `ANDROID_KEYSTORE_PASSWORD`: رمز فایل کلید
   - `ANDROID_KEY_ALIAS`: `nidaa`
   - `ANDROID_KEY_PASSWORD`: رمز کلید

   تا این رازها نباشند، ریلیز بدون فایل‌های اندروید منتشر می‌شود (با هشدار)؛ نسخهٔ امضاشده با کلید موقت قابل به‌روزرسانی نبود.
4. (اختیاری) نسخهٔ وب آماده روی `https://amin-mashayekhan.github.io/Nidaa-Voice-Dialer/`: در همان صفحه، زبانهٔ **Variables**، متغیر `DEPLOY_WEB_TO_PAGES` را با مقدار `true` بسازید؛ سپس **Settings ← Pages ← Source** را روی **GitHub Actions** بگذارید. اگر مخزن خصوصی است، Pages طرح پولی GitHub می‌خواهد.
5. (اختیاری) برای اینکه ریلیزهای هر کامیت انباشته نشوند، متغیر `KEEP_BUILD_RELEASES` را مثلاً `20` بگذارید.
6. فایل‌های تازه را کامیت و push کنید (یا از **Actions ← release ← Run workflow** دستی اجرا کنید). اولین اجرا حدود ۲۰ تا ۳۰ دقیقه طول می‌کشد. نتیجه را در **Actions** ببینید.

نکته‌ها:
- اپِ نصب‌شده خودش به‌روز نمی‌شود (اپ اندروید عمداً اجازهٔ اینترنت ندارد)؛ فقط لینک‌ها به نسخهٔ جدید می‌روند.
- نسخه‌های مک و ویندوز امضا نشده‌اند: در مک بار اول با کلیک راست ← Open، در ویندوز «More info ← Run anyway». امضای مک حساب پولی Apple Developer می‌خواهد.
- کامپیوتر حتی با سیم‌کارت یا مودم LTE خودش تماس صوتی نمی‌گیرد (سیستم‌عامل‌ها برای آن رابط استاندارد ندارند). نسخهٔ دسکتاپ تماس را به برنامهٔ لینک تلفن می‌دهد: Phone Link ویندوز با گوشی اندروید، آیفون از راه FaceTime در مک، KDE Connect یا softphone در لینوکس.
- شمارهٔ نسخه از `app/pubspec.yaml` و شمارهٔ build از شمارهٔ اجرای workflow می‌آید؛ نام فایل `release.yml` یا `name:` آن را عوض نکنید.

## ۲. نام «ندا / Nidaa» را بررسی کنید

پیش از هر انتشاری، چون عوض کردن نام بعد از انتشار گران است:

1. در کافه‌بازار، مایکت و گوگل‌پلی «ندا»، «نداء» و «Nidaa» را جست‌وجو کنید.
2. ثبت علامت تجاری را بررسی کنید (در ایران: سامانهٔ ثبت علائم تجاری).
3. دامنه را بررسی کنید (مثلاً `nidaa.app` یا `nidaa.ir`).
4. اگر نام را عوض کردید: متن‌های `appName` در سه فایل `packages/dialer_lib/lib/l10n/app_*.arb`، سه فایل `strings.xml` در `app/android/app/src/main/res/values*`، `AppInfo.name` در `packages/dialer_lib/lib/src/app/scope.dart` و متن‌های `docs/store` و `docs/brand`. کد داخلی نام خنثی دارد و لازم نیست عوض شود.

## ۳. شناسهٔ اپ (applicationId) را تعیین کنید

این شناسه بعد از اولین انتشار **هرگز** عوض نمی‌شود. یک دامنه که مال شماست را برعکس بنویسید، مثلاً `ir.yourname.nidaa`. سپس:

- `app/android/app/build.gradle.kts`: مقدار `applicationId`.
- `app/macos/Runner/Configs/AppInfo.xcconfig`: مقدار `PRODUCT_BUNDLE_IDENTIFIER`.
- `app/linux/CMakeLists.txt`: مقدار `APPLICATION_ID`.

## ۴. کلید امضا بسازید و از آن نسخهٔ پشتیبان بگیرید

کلید را **خودتان** بسازید؛ هیچ‌وقت آن را در مخزن نگذارید و برای کسی نفرستید. با JDK نصب‌شده:

```powershell
& "E:\Ermile\tools\jdk-17\bin\keytool.exe" -genkeypair -v -keystore "$HOME\nidaa-release.jks" -keyalg RSA -keysize 4096 -validity 10000 -alias nidaa
```

سپس فایل `app/android/key.properties` را بسازید (در Git نمی‌رود):

```
storePassword=رمز فایل کلید
keyPassword=رمز کلید
keyAlias=nidaa
storeFile=C:/Users/H/nidaa-release.jks
```

از فایل `.jks` و رمزها دو نسخهٔ پشتیبان در دو جای جدا نگه دارید. اگر کلید گم شود، دیگر نمی‌توانید اپ را در همان فروشگاه به‌روز کنید. بدون این فایل، نسخهٔ release با کلید debug امضا می‌شود و **قابل انتشار نیست**. برای ساخت خودکار در GitHub همین کلید را طبق گام ۱ به رازهای مخزن بدهید.

## ۵. جاهای خالی `[OWNER: …]` را پر کنید

1. داخل اپ: کلید `privacyQuestionsBody` در هر سه فایل `app_en.arb`، `app_fa.arb`، `app_ar.arb` («[OWNER: contact address]») را با نشانی تماس خودتان جایگزین کنید. بعد:

```powershell
cd "E:\Ermile\wamp64\www\projects\Main-Practice\Full-Stack\My Business Apps\Voice Dialer\packages\dialer_lib"; flutter gen-l10n
```

2. متن‌های فروشگاه (`docs/store/listing-*.md`) و سیاست حریم خصوصی (`docs/legal/privacy-policy-*.md`): نام شخص یا شرکت، ایمیل، وب‌سایت، تاریخ اجرا، محل میزبانی. فهرست کامل در `docs/store/README.md` است.

## ۶. سیاست حریم خصوصی را با وکیل بازبینی و منتشر کنید

- بخش «کودکان» و جملهٔ مربوط به سرویس گفتار سیستم نیاز به نظر حقوقی دارد.
- سه نسخهٔ سیاست را روی یک نشانی عمومی وب بگذارید؛ فروشگاه‌ها این نشانی را می‌خواهند.

## ۷. حساب توسعه‌دهنده و پرسش از فروشگاه‌ها (آزمایش آ‌۴)

1. حساب توسعه‌دهنده در کافه‌بازار و مایکت بسازید (هزینه‌ها و مدارک با خودتان).
2. از پشتیبانی هر دو بپرسید آیا مجوز `CALL_PHONE` را با این توجیه می‌پذیرند: «تماس فقط بعد از لمس نام مخاطب، با انتخاب سیم‌کارت». متن توجیه در فایل‌های `docs/store/listing-*.md` آماده است.
3. اگر نپذیرفتند، نسخهٔ «فقط شماره‌گیر» را بفرستید که این مجوز را ندارد:

```powershell
cd "E:\Ermile\wamp64\www\projects\Main-Practice\Full-Stack\My Business Apps\Voice Dialer\app"; $env:DIAL_ONLY="true"; flutter build apk --release --split-per-abi; Remove-Item Env:DIAL_ONLY
```

## ۸. آزمون روی گوشی واقعی

فهرست `docs/manual-test-checklist.md` را روی دست‌کم دو گوشی دوسیم‌کارته از دو سازنده و یک گوشی تک‌سیم‌کارته اجرا کنید. بخش اندروید این اپ تا امروز روی هیچ گوشی اجرا نشده است. نتیجه را برای بازبینی بعدی نگه دارید. نصب نسخهٔ آزمایشی:

```powershell
cd "E:\Ermile\wamp64\www\projects\Main-Practice\Full-Stack\My Business Apps\Voice Dialer\app"; flutter run --release
```

## ۹. ضبط صدا (م‌۳) و آزمایش‌های آ‌۱ تا آ‌۳

- م‌۳: دست‌کم ۱۰۰ گفته از دست‌کم ۵ نفر، **با رضایت کتبی هر نفر**، زن و مرد، دو لهجه یا بیشتر، محیط آرام و پرصدا. نام‌ها از `seed/reference/contacts_m1.json`. هیچ صدا یا دفترچهٔ تلفن واقعی‌ای وارد مخزن نشود.
- آ‌۱ (کیفیت تشخیص گفتار فارسی، از جمله روی شبکهٔ داخل ایران)، آ‌۲ (تماس با سیم‌کارت مشخص) و آ‌۳ (برچسب سیم‌کارت در اندروید ۸ تا ۱۰) گوشی واقعی می‌خواهند. نتیجه‌ها تعیین می‌کنند موتور گفتار آفلاین (Vosk یا sherpa-onnx) پیش‌فرض شود یا نه.

## ۱۰. ساخت نسخهٔ انتشار و بارگذاری

بعد از گام‌های ۲ تا ۸:

```powershell
cd "E:\Ermile\wamp64\www\projects\Main-Practice\Full-Stack\My Business Apps\Voice Dialer\app"; flutter build apk --release --split-per-abi
```

برای گوشی‌های امروزی فایل `app-arm64-v8a-release.apk` در `build\app\outputs\flutter-apk` است. اگر فروشگاه فایل AAB می‌پذیرد: `flutter build appbundle`. متن «تازه‌ها» در `docs/release/v0.1.0.md` آماده است. پیش از انتشار واقعی، یک انتشار تمرینی کنید: نصب release، سپس نصب نسخهٔ بعدی روی آن.

نسخهٔ وب (`flutter build web --no-web-resources-cdn`، خروجی در `app/build/web`) را هم می‌توانید روی هر میزبان ایستا بگذارید.

## ۱۱. بازبینی با مدل دیگر

برای بازبینی با Fable 5.2، از او بخواهید اول `CLAUDE.md` و `docs/PROGRESS.md` (بخش «For the next reviewer») را بخواند.
