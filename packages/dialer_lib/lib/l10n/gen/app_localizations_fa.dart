// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appName => 'ندا';

  @override
  String get appTagline => 'نام را بگویید. تماس بگیرید.';

  @override
  String get ok => 'تأیید';

  @override
  String get cancel => 'لغو';

  @override
  String get back => 'بازگشت';

  @override
  String get continueLabel => 'ادامه';

  @override
  String get notNow => 'حالا نه';

  @override
  String get tryAgain => 'تلاش دوباره';

  @override
  String get settings => 'تنظیمات';

  @override
  String get close => 'بستن';

  @override
  String get languageLabel => 'زبان';

  @override
  String get languageSystem => 'مانند دستگاه';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get onbWelcomeTitle => 'نام را بگویید. تماس بگیرید.';

  @override
  String get onbWelcomeBody =>
      'روی میکروفون بزنید، بگویید با چه کسی تماس می‌خواهید بگیرید و او را از یک فهرست کوتاه انتخاب کنید. یا چند حرف از نام را تایپ کنید.';

  @override
  String get onbPromiseTitle => 'فقط شما تماس می‌گیرید';

  @override
  String get onbPromiseBody =>
      'ندا هرگز خودش تماس نمی‌گیرد. تماس فقط وقتی شروع می‌شود که شما روی نامی بزنید که شماره‌اش نمایش داده شده است، و تماس به همان شماره و همان سیم‌کارتی می‌رود که دیده‌اید.';

  @override
  String get onbPrivacyTitle => 'مخاطبان شما نزد شما می‌مانند';

  @override
  String get onbPrivacyBodyDevice =>
      'برای پیدا کردن نامی که می‌گویید، ندا نام‌ها و شماره‌های مخاطبان شما را می‌خواند. این اطلاعات فقط تا وقتی برنامه باز است در حافظه برنامه نگه داشته می‌شود. ندا هرگز آن‌ها را ذخیره نمی‌کند، هرگز به جایی نمی‌فرستد و به اینترنت دسترسی ندارد.';

  @override
  String get onbPrivacyBodyFile =>
      'برای پیدا کردن نامی که دنبالش هستید، ندا پرونده‌ی مخاطبانی (.vcf) را می‌خواند که شما انتخاب می‌کنید. این پرونده روی همین دستگاه خوانده می‌شود، فقط تا وقتی برنامه باز است در حافظه می‌ماند و هرگز بارگذاری نمی‌شود.';

  @override
  String get onbAgree => 'موافقم و ادامه می‌دهم';

  @override
  String get onbReadPrivacy => 'خواندن متن کامل حریم خصوصی';

  @override
  String onbStep(int current, int total) {
    return 'مرحله $current از $total';
  }

  @override
  String get homeIdleTitle => 'با چه کسی تماس می‌گیرید؟';

  @override
  String get homeIdleBody =>
      'روی میکروفون بزنید و یک نام بگویید، یا چند حرف تایپ کنید.';

  @override
  String get homeIdleBodyTypeOnly => 'چند حرف از یک نام را تایپ کنید.';

  @override
  String get searchHint => 'یک نام تایپ کنید';

  @override
  String get clearSearch => 'پاک کردن';

  @override
  String get micSpeak => 'گفتن یک نام';

  @override
  String get micListening => 'در حال گوش دادن…';

  @override
  String get micStop => 'توقف گوش دادن';

  @override
  String get matching => 'در حال جست‌وجوی نام…';

  @override
  String heard(String text) {
    return 'شنیدم: «$text»';
  }

  @override
  String noMatch(String text) {
    return 'هیچ مخاطبی شبیه «$text» نیست.';
  }

  @override
  String noMatchTyped(String text) {
    return 'هیچ مخاطبی با «$text» جور نیست.';
  }

  @override
  String get starred => 'مورد علاقه';

  @override
  String callContact(String name) {
    return 'تماس با $name';
  }

  @override
  String numbersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شماره',
      one: '1 شماره',
    );
    return '$_temp0';
  }

  @override
  String get errorNoSpeech => 'چیزی نشنیدم.';

  @override
  String get errorNotUnderstood => 'متوجه نشدم.';

  @override
  String get errorNetwork =>
      'سرویس تشخیص گفتار به اینترنت نیاز دارد. می‌توانید به‌جای آن نام را تایپ کنید.';

  @override
  String get errorLanguageUnsupported =>
      'سرویس تشخیص گفتار در اینجا از این زبان پشتیبانی نمی‌کند. می‌توانید نام را تایپ کنید، یا در تنظیمات زبان دیگری را برای شنیدن انتخاب کنید.';

  @override
  String get errorLanguageNotDownloaded =>
      'داده‌های گفتاری این زبان هنوز روی این دستگاه نیست. می‌توانید آن را در تنظیمات گفتار سیستم اضافه کنید، یا نام را تایپ کنید.';

  @override
  String get errorBusy =>
      'سرویس تشخیص گفتار مشغول است. چند لحظه دیگر دوباره تلاش کنید.';

  @override
  String get errorMicPermission =>
      'ندا برای شنیدن نام به میکروفون نیاز دارد. می‌توانید اجازه بدهید، یا به‌جای آن تایپ کنید.';

  @override
  String get errorSpeechUnavailable =>
      'هیچ سرویس تشخیص گفتاری در اینجا در دسترس نیست. می‌توانید نام را تایپ کنید.';

  @override
  String get errorSpeechInternal =>
      'در تشخیص گفتار مشکلی پیش آمد. دوباره تلاش کنید، یا نام را تایپ کنید.';

  @override
  String get allowMicrophone => 'اجازه‌ی میکروفون';

  @override
  String get loadingContacts => 'در حال خواندن مخاطبان شما…';

  @override
  String get contactsEmpty => 'هیچ مخاطبی که شماره‌ی تلفن داشته باشد پیدا نشد.';

  @override
  String get openContactsApp => 'باز کردن مخاطبان';

  @override
  String get contactsPermissionTitle => 'اجازه‌ی دسترسی به مخاطبان';

  @override
  String get contactsPermissionBody =>
      'ندا برای پیدا کردن نامی که می‌گویید به مخاطبان شما نیاز دارد. آن‌ها روی همین دستگاه می‌مانند.';

  @override
  String get allowAccess => 'اجازه‌ی دسترسی';

  @override
  String get openSystemSettings => 'باز کردن تنظیمات';

  @override
  String get contactsDeniedForever =>
      'دسترسی ندا به مخاطبان خاموش است. می‌توانید آن را در تنظیمات سیستم روشن کنید.';

  @override
  String get contactsError => 'مخاطبان شما خوانده نشد. دوباره تلاش کنید.';

  @override
  String get importTitle => 'باز کردن پرونده‌ی مخاطبان';

  @override
  String get importBody =>
      'مخاطبان خود را از تلفن یا حساب ایمیل‌تان به‌صورت پرونده‌ی .vcf صادر کنید و سپس اینجا باز کنید. این پرونده روی همین دستگاه خوانده می‌شود و هرگز بارگذاری نمی‌شود.';

  @override
  String get importButton => 'باز کردن پرونده‌ی مخاطبان';

  @override
  String get importRemembers =>
      'ندا این پرونده را هر بار که شروع به کار می‌کند دوباره می‌خواند. جای پرونده را به یاد می‌سپارد، نه محتوای آن را.';

  @override
  String get importEachTime =>
      'این صفحه با بسته شدن، پرونده را فراموش می‌کند. دفعه‌ی بعد دوباره آن را باز کنید.';

  @override
  String get importFailed =>
      'این پرونده هیچ مخاطبی که هم نام و هم شماره داشته باشد ندارد.';

  @override
  String get importTooLarge =>
      'این پرونده برای یک پرونده‌ی مخاطبان بیش از حد بزرگ است.';

  @override
  String importLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مخاطب بارگذاری شد.',
      one: '1 مخاطب بارگذاری شد.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کارت که نام یا شماره نداشتند نادیده گرفته شدند.',
      one: '1 کارت که نام یا شماره نداشت نادیده گرفته شد.',
    );
    return '$_temp0';
  }

  @override
  String importTruncated(int count) {
    return 'فقط $count مخاطب اول خوانده شد.';
  }

  @override
  String get addressBookMissing =>
      'پرونده‌ی مخاطبان جابه‌جا یا حذف شده است. لطفاً دوباره آن را باز کنید.';

  @override
  String get filePickerUnavailable =>
      'در این رایانه ابزاری برای انتخاب پرونده پیدا نشد. مسیر کامل پرونده‌ی .vcf را تایپ کنید:';

  @override
  String get filePathLabel => 'مسیر پرونده‌ی مخاطبان';

  @override
  String get chooseNumberTitle => 'کدام شماره؟';

  @override
  String get chooseSimTitle => 'با کدام سیم‌کارت تماس بگیرم؟';

  @override
  String simSlot(int slot) {
    return 'سیم‌کارت $slot';
  }

  @override
  String get phoneMobile => 'همراه';

  @override
  String get phoneHome => 'خانه';

  @override
  String get phoneWork => 'محل کار';

  @override
  String get phoneOther => 'سایر';

  @override
  String get primaryNumber => 'پیش‌فرض';

  @override
  String get checking => 'در حال بررسی…';

  @override
  String calling(String name) {
    return 'در حال تماس با $name…';
  }

  @override
  String get callFailed => 'تماس شروع نشد.';

  @override
  String get openInDialer => 'باز کردن در برنامه‌ی تلفن';

  @override
  String get copyNumber => 'کپی شماره';

  @override
  String get numberCopied => 'شماره کپی شد';

  @override
  String get telHandoff =>
      'تماس‌ها در برنامه‌ای باز می‌شوند که سیستم شما برای پیوندهای تلفن استفاده می‌کند. دکمه‌ی تماس را همان‌جا می‌زنید.';

  @override
  String get noTelephony =>
      'این دستگاه نمی‌تواند تماس تلفنی برقرار کند. همچنان می‌توانید جست‌وجو کنید و شماره را کپی کنید.';

  @override
  String get noticeContactChanged =>
      'این مخاطب تغییر کرده است. فهرست به‌روز شد.';

  @override
  String get noticeSpecialNumber =>
      'این شماره در برنامه‌ی تلفن شما باز می‌شود و می‌توانید از آنجا با آن تماس بگیرید.';

  @override
  String get noticeOpenedInDialer =>
      'در برنامه‌ی تلفن شما باز شد. دکمه‌ی تماس را همان‌جا بزنید.';

  @override
  String get noticeSimUnknown =>
      'ندا نمی‌بیند چه سیم‌کارت‌هایی دارید، پس تلفن شما خودش انتخاب می‌کند.';

  @override
  String get noticeSimGone =>
      'آن سیم‌کارت دیگر در دسترس نیست. لطفاً دوباره انتخاب کنید.';

  @override
  String get noticeNoSim =>
      'اکنون هیچ سیم‌کارتی نمی‌تواند تماس بگیرد. حالت پرواز و سیم‌کارت‌هایتان را بررسی کنید.';

  @override
  String get noticeDialerMissing => 'هیچ برنامه‌ای برای تماس تلفنی پیدا نشد.';

  @override
  String get speechNoticeTitle => 'از سرویس تشخیص گفتار استفاده شود؟';

  @override
  String get speechNoticeDevice =>
      'وقتی روی میکروفون می‌زنید، صدای شما به سرویس تشخیص گفتار داخلی این دستگاه می‌رود. ممکن است این سرویس برای تبدیل صدا به متن، ضبط را به سرورهای سازنده‌ی خود بفرستد. خود ندا هرگز صدای شما را ذخیره یا ارسال نمی‌کند و هرگز نام مخاطبان شما را به آن سرویس نمی‌دهد. می‌توانید این را در تنظیمات خاموش کنید.';

  @override
  String get speechNoticeBrowser =>
      'وقتی روی میکروفون می‌زنید، سرویس تشخیص گفتار این مرورگر صدای شما را می‌شنود. بیشتر مرورگرها برای تبدیل صدا به متن، ضبط را به سرورهای سازنده‌ی خود می‌فرستند. خود ندا هرگز صدای شما را ذخیره یا ارسال نمی‌کند و هرگز نام مخاطبان شما را به آن سرویس نمی‌دهد. می‌توانید این را در تنظیمات خاموش کنید.';

  @override
  String get speechTurnOn => 'روشن کردن';

  @override
  String get typeInstead => 'تایپ می‌کنم';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsTheme => 'ظاهر';

  @override
  String get themeSystem => 'مانند دستگاه';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get settingsSpeech => 'تشخیص گفتار';

  @override
  String get speechOff => 'خاموش — فقط تایپ';

  @override
  String get speechSystemDevice => 'سرویس تشخیص گفتار این دستگاه';

  @override
  String get speechSystemBrowser => 'سرویس تشخیص گفتار این مرورگر';

  @override
  String get speechNotAvailableHere =>
      'هیچ سرویس تشخیص گفتاری در اینجا در دسترس نیست.';

  @override
  String get settingsSpeechLanguage => 'زبان شنیدن';

  @override
  String get speechLanguageAuto => 'مانند زبان برنامه';

  @override
  String get settingsPermissions => 'اجازه‌ها';

  @override
  String get permContacts => 'مخاطبان';

  @override
  String get permMicrophone => 'میکروفون';

  @override
  String get permPhone => 'تماس‌های تلفنی';

  @override
  String get permGranted => 'مجاز';

  @override
  String get permDenied => 'غیرمجاز';

  @override
  String get permDeniedForever =>
      'خاموش است — آن را در تنظیمات سیستم تغییر دهید';

  @override
  String get settingsAddressBook => 'پرونده‌ی مخاطبان';

  @override
  String get addressBookNone => 'هیچ پرونده‌ای باز نیست';

  @override
  String get addressBookOpenOther => 'باز کردن پرونده‌ی دیگر';

  @override
  String get addressBookForget => 'فراموش کردن این پرونده';

  @override
  String addressBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مخاطب',
      one: '1 مخاطب',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacy => 'حریم خصوصی';

  @override
  String get settingsAbout => 'درباره';

  @override
  String get aboutTitle => 'درباره‌ی ندا';

  @override
  String aboutVersion(String version) {
    return 'نسخه‌ی $version';
  }

  @override
  String get aboutBody =>
      'ندا به شما کمک می‌کند با گفتن نام افراد با آن‌ها تماس بگیرید. برای کسانی ساخته شده که تایپ کردن یا پیمایش فهرست برایشان دشوار است.';

  @override
  String get aboutNotHandsFree =>
      'ندا لازم دارد که به صفحه نگاه کنید و روی آن بزنید. هنگام رانندگی از آن استفاده نکنید.';

  @override
  String get aboutDiagnostics => 'کپی گزارش عیب‌یابی';

  @override
  String get aboutDiagnosticsHelp =>
      'برای گزارش خطا. هیچ نام، هیچ شماره و هیچ چیزی از آنچه گفته‌اید در آن نیست.';

  @override
  String get diagnosticsCopied => 'گزارش کپی شد.';

  @override
  String get aboutLicenses => 'پروانه‌های متن‌باز';

  @override
  String get privacyTitle => 'حریم خصوصی';

  @override
  String get privacyIntro =>
      'این متن می‌گوید ندا با اطلاعات شما چه می‌کند. خلاصه: همه‌چیز روی دستگاه شما می‌ماند و ندا چیزی ارسال نمی‌کند.';

  @override
  String get privacyContactsHeading => 'مخاطبان';

  @override
  String get privacyContactsBody =>
      'ندا نام‌ها و شماره‌های تلفن مخاطبان شما را می‌خواند تا بتواند نامی را که می‌گویید یا تایپ می‌کنید پیدا کند. این اطلاعات فقط تا وقتی برنامه باز است در حافظه برنامه نگه داشته می‌شود و هرگز در حافظه ذخیره‌سازی، گزارش‌های رویداد یا گزارش‌های عیب‌یابی نوشته نمی‌شود. در رایانه یا مرورگر، ندا پرونده‌ی مخاطبانی را می‌خواند که شما باز می‌کنید؛ در رایانه جای آن پرونده را به یاد می‌سپارد، نه محتوای آن را.';

  @override
  String get privacyVoiceHeading => 'صدای شما';

  @override
  String get privacyVoiceBody =>
      'تشخیص گفتار تا وقتی روشنش نکنید خاموش است. میکروفون فقط پس از آنکه روی آن بزنید روشن می‌شود و فقط برای چند ثانیه. وقتی روشن است، صدای شما به سرویس تشخیص گفتار دستگاه یا مرورگرتان می‌رود که ممکن است برای تبدیل آن به متن، آن را به سرورهای سازنده‌ی خود بفرستد. ندا هرگز صدای شما را ذخیره یا ارسال نمی‌کند و هرگز نام مخاطبان شما را به آن سرویس نمی‌دهد.';

  @override
  String get privacyCallsHeading => 'تماس‌ها';

  @override
  String get privacyCallsBody =>
      'تماس فقط وقتی شروع می‌شود که شما روی یک مخاطب بزنید. هزینه‌های عادی اپراتور شما اعمال می‌شود. ندا می‌شمارد که از طریق برنامه چند بار با هر مخاطب تماس گرفته‌اید تا نتیجه‌های برابر را مرتب کند؛ برای هر مخاطب یک کد نگه می‌دارد، نه نام یا شماره را.';

  @override
  String get privacyNetworkHeading => 'شبکه';

  @override
  String get privacyNetworkDevice =>
      'برنامه‌ی اندروید مجوز اینترنت ندارد. نمی‌تواند چیزی را به هیچ جایی بفرستد.';

  @override
  String get privacyNetworkWeb =>
      'نسخه‌ی وب صفحه‌ای است که مانند هر وب‌سایت دیگری از سرور خود بارگذاری می‌شود. پس از بارگذاری، پرونده‌ی مخاطبان شما در مرورگر شما خوانده می‌شود و هرگز بارگذاری نمی‌شود.';

  @override
  String get privacyStorageHeading => 'چه چیزی ذخیره می‌شود';

  @override
  String get privacyStorageBody =>
      'فقط تنظیمات شما (زبان، ظاهر، انتخاب گفتار، و اینکه این متن را پذیرفته‌اید) و شمارش تماس‌هایی که در بالا توضیح داده شد. حذف برنامه یا پاک کردن داده‌های آن، این‌ها را از بین می‌برد.';

  @override
  String get privacyQuestionsHeading => 'پرسش‌ها';

  @override
  String privacyQuestionsBody(String email, String telegram) {
    return 'به $email ایمیل بزنید یا در تلگرام به $telegram پیام دهید.';
  }

  @override
  String get storageWriteFailed =>
      'تنظیمات شما ذخیره نشد. تا وقتی ندا بسته نشود اعمال می‌شوند.';

  @override
  String get settingsDamaged =>
      'پرونده‌ی تنظیمات آسیب دیده بود و کنار گذاشته شد. ندا با تنظیمات پیش‌فرض شروع به کار کرد.';

  @override
  String get onbWelcomeTitleTyping => 'نام را تایپ کنید. تماس بگیرید.';

  @override
  String get onbWelcomeBodyTyping =>
      'چند حرف از نام کسی را که می‌خواهید با او تماس بگیرید تایپ کنید و او را از یک فهرست کوتاه انتخاب کنید.';

  @override
  String get importCouldNotOpen => 'این پرونده باز نشد.';

  @override
  String get permChecking => 'در حال بررسی…';

  @override
  String get privacyVoiceNone =>
      'ندا روی رایانه تشخیص گفتار ندارد و هرگز از میکروفون استفاده نمی‌کند: نام را تایپ می‌کنید.';

  @override
  String get privacyNetworkDesktop =>
      'برنامه روی رایانه هیچ اتصال شبکه‌ای برقرار نمی‌کند. پرونده‌ی مخاطبان شما روی همین رایانه خوانده می‌شود و چیزی به جایی فرستاده نمی‌شود.';

  @override
  String get aboutAuthorTitle => 'درباره‌ی سازنده';

  @override
  String get aboutAuthorIntro =>
      'ندا را یک توسعه‌دهنده‌ی مستقل می‌سازد و نگهداری می‌کند. برای گزارش مشکل، پیشنهاد یا همکاری با من در تماس باشید.';

  @override
  String get aboutContactName => 'نام';

  @override
  String get aboutContactGithub => 'GitHub';

  @override
  String get aboutContactTelegram => 'تلگرام';

  @override
  String get aboutContactEmail => 'ایمیل';

  @override
  String get aboutContactPhone => 'موبایل';

  @override
  String get aboutPhoneNote =>
      'تماس و پیامک فقط از داخل ایران. از خارج از ایران فقط تلگرام.';

  @override
  String get aboutLicenceNote =>
      'ندا با مجوز MIT منتشر شده است: می‌توانید آزادانه از آن استفاده کنید، آن را تغییر دهید و پخش کنید.';

  @override
  String get aboutCopy => 'کپی';

  @override
  String get aboutCopied => 'کپی شد.';

  @override
  String get supportTitle => 'حمایت مالی';

  @override
  String get supportIntro =>
      'ندا رایگان است، تبلیغ ندارد، حساب کاربری نمی‌خواهد و هیچ قابلیتی پشت پرداخت قفل نیست. اگر برایتان مفید بود و خواستید از ادامه‌ی توسعه‌ی آن حمایت کنید، از یکی از راه‌های زیر استفاده کنید. حمایت کاملاً اختیاری است و از هر مبلغی سپاسگزارم.';

  @override
  String get supportCardTitle => 'کارت بانکی ایران';

  @override
  String get supportCardCountries =>
      'فقط ایران: کارت‌های بانکی ایرانی عضو شبکه‌ی شتاب. از خارج از ایران با این کارت نمی‌شود پرداخت کرد؛ از رمزارز استفاده کنید.';

  @override
  String get supportCardNumberLabel => 'شماره‌ی کارت';

  @override
  String get supportCryptoTitle => 'رمزارز USDT (تتر)';

  @override
  String get supportCryptoCountries =>
      'همه‌ی کشورها: از هر جا که کیف پول یا صرافی رمزارز در دسترس باشد، بدون نیاز به کارت بانکی.';

  @override
  String get supportCryptoNetworkLabel => 'شبکه';

  @override
  String get supportCryptoNetworkValue => 'BEP20 (BNB Smart Chain یا BSC)';

  @override
  String get supportCryptoAddressLabel => 'آدرس کیف پول';

  @override
  String get supportCryptoWarning =>
      'فقط USDT را از طریق شبکه‌ی BEP20 بفرستید. ارسال رمزارز دیگر یا ارسال از شبکه‌ی دیگر به این آدرس باعث از دست رفتن مبلغ می‌شود.';

  @override
  String get supportCheckNote =>
      'پیش از پرداخت، شماره یا آدرس را با صفحه‌ی رسمی پروژه در GitHub تطبیق دهید. ممنون از حمایت شما.';

  @override
  String get contributeTitle => 'مشارکت در پروژه';

  @override
  String get contributeIntro =>
      'کد ندا در GitHub است و هر کمکی پذیرفته می‌شود. راه‌های مشارکت:';

  @override
  String get contributeWayIssues =>
      'گزارش خطا یا پیشنهاد: در GitHub یک Issue بسازید و شماره‌ی نسخه و گزارش عیب‌یابی همین صفحه را ضمیمه کنید (هیچ نام، شماره یا گفته‌ای از شما در آن نیست).';

  @override
  String get contributeWayCode =>
      'کد: مخزن را Fork کنید، تغییر را در یک شاخه انجام دهید، آزمون‌ها را اجرا کنید و Pull Request بفرستید. راهنمای ساخت و آزمون در README است.';

  @override
  String get contributeWayTranslate =>
      'ترجمه: متن‌های برنامه در پوشه‌ی packages/dialer_lib/lib/l10n هستند. اصلاح یا زبان تازه بفرستید؛ بازبینی یک گویشور بومی بسیار ارزشمند است.';

  @override
  String get contributeWayTest =>
      'آزمایش: ندا را روی گوشی‌های سازندگان مختلف، با یک یا دو سیم‌کارت و با نام‌هایی به زبان خودتان بیازمایید و نتیجه را گزارش کنید.';

  @override
  String get contributeRepoLabel => 'مخزن کد';

  @override
  String get contributeIssuesLabel => 'خطاها و پیشنهادها';
}
