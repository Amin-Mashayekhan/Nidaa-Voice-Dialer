// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'نداء';

  @override
  String get appTagline => 'قل الاسم. وأجرِ المكالمة.';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get back => 'رجوع';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get settings => 'الإعدادات';

  @override
  String get close => 'إغلاق';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageSystem => 'مثل الجهاز';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get onbWelcomeTitle => 'قل الاسم. وأجرِ المكالمة.';

  @override
  String get onbWelcomeBody =>
      'اضغط على الميكروفون، وقل من تريد الاتصال به، ثم اخترْه من قائمة قصيرة. أو اكتب بضعة أحرف من الاسم.';

  @override
  String get onbPromiseTitle => 'أنت وحدك من يُجري المكالمة';

  @override
  String get onbPromiseBody =>
      'نداء لا يتصل أبدًا من تلقاء نفسه. لا تبدأ المكالمة إلا عندما تضغط على اسم يظهر رقمه، وتتجه إلى الرقم والشريحة اللذين رأيتهما.';

  @override
  String get onbPrivacyTitle => 'جهات اتصالك تبقى معك';

  @override
  String get onbPrivacyBodyDevice =>
      'للعثور على الاسم الذي تقوله، يقرأ نداء أسماء وأرقام جهات اتصالك. وتُحفظ في ذاكرة التطبيق فقط ما دام مفتوحًا. نداء لا يحفظها أبدًا، ولا يرسلها إلى أي مكان، وليس لديه وصول إلى الإنترنت.';

  @override
  String get onbPrivacyBodyFile =>
      'للعثور على الاسم الذي تبحث عنه، يقرأ نداء ملف جهات اتصال (.vcf) تختاره أنت. يُقرأ الملف على هذا الجهاز، ويبقى في الذاكرة فقط ما دام التطبيق مفتوحًا، ولا يُرفع أبدًا.';

  @override
  String get onbAgree => 'أوافق وأتابع';

  @override
  String get onbReadPrivacy => 'قراءة إشعار الخصوصية كاملًا';

  @override
  String onbStep(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get homeIdleTitle => 'بمن تريد الاتصال؟';

  @override
  String get homeIdleBody =>
      'اضغط على الميكروفون وقل اسمًا، أو اكتب بضعة أحرف.';

  @override
  String get homeIdleBodyTypeOnly => 'اكتب بضعة أحرف من اسم.';

  @override
  String get searchHint => 'اكتب اسمًا';

  @override
  String get clearSearch => 'مسح';

  @override
  String get micSpeak => 'قل اسمًا';

  @override
  String get micListening => 'جارٍ الاستماع…';

  @override
  String get micStop => 'إيقاف الاستماع';

  @override
  String get matching => 'جارٍ البحث عن الاسم…';

  @override
  String heard(String text) {
    return 'سمعت: «$text»';
  }

  @override
  String noMatch(String text) {
    return 'لا توجد جهة اتصال تشبه «$text» في النطق.';
  }

  @override
  String noMatchTyped(String text) {
    return 'لا توجد جهة اتصال تطابق «$text».';
  }

  @override
  String get starred => 'مفضّلة';

  @override
  String callContact(String name) {
    return 'اتصل بـ $name';
  }

  @override
  String numbersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رقم',
      many: '$count رقمًا',
      few: '$count أرقام',
      two: 'رقمان',
      one: 'رقم واحد',
      zero: 'لا أرقام',
    );
    return '$_temp0';
  }

  @override
  String get errorNoSpeech => 'لم أسمع شيئًا.';

  @override
  String get errorNotUnderstood => 'لم أفهم ما قلته.';

  @override
  String get errorNetwork =>
      'خدمة التعرف على الكلام تحتاج إلى اتصال بالإنترنت. يمكنك كتابة الاسم بدلًا من ذلك.';

  @override
  String get errorLanguageUnsupported =>
      'خدمة التعرف على الكلام هنا لا تدعم هذه اللغة. يمكنك كتابة الاسم، أو اختيار لغة أخرى للاستماع إليها من الإعدادات.';

  @override
  String get errorLanguageNotDownloaded =>
      'بيانات الكلام لهذه اللغة ليست على هذا الجهاز بعد. يمكنك إضافتها من إعدادات الكلام في النظام، أو كتابة الاسم.';

  @override
  String get errorBusy =>
      'خدمة التعرف على الكلام مشغولة. حاول مرة أخرى بعد لحظة.';

  @override
  String get errorMicPermission =>
      'يحتاج نداء إلى الميكروفون ليسمع الاسم. يمكنك السماح بذلك، أو الكتابة بدلًا منه.';

  @override
  String get errorSpeechUnavailable =>
      'لا تتوفر هنا أي خدمة للتعرف على الكلام. يمكنك كتابة الاسم.';

  @override
  String get errorSpeechInternal =>
      'حدث خطأ في التعرف على الكلام. حاول مرة أخرى، أو اكتب الاسم.';

  @override
  String get allowMicrophone => 'السماح بالميكروفون';

  @override
  String get loadingContacts => 'جارٍ قراءة جهات اتصالك…';

  @override
  String get contactsEmpty => 'لم يُعثر على أي جهة اتصال لها رقم هاتف.';

  @override
  String get openContactsApp => 'فتح جهات الاتصال';

  @override
  String get contactsPermissionTitle => 'السماح بالوصول إلى جهات الاتصال';

  @override
  String get contactsPermissionBody =>
      'يحتاج نداء إلى جهات اتصالك للعثور على الاسم الذي تقوله. وتبقى على هذا الجهاز.';

  @override
  String get allowAccess => 'السماح بالوصول';

  @override
  String get openSystemSettings => 'فتح الإعدادات';

  @override
  String get contactsDeniedForever =>
      'الوصول إلى جهات الاتصال متوقف لنداء. يمكنك تشغيله من إعدادات النظام.';

  @override
  String get contactsError => 'تعذّرت قراءة جهات اتصالك. حاول مرة أخرى.';

  @override
  String get importTitle => 'فتح ملف جهات الاتصال';

  @override
  String get importBody =>
      'صدِّر جهات اتصالك من هاتفك أو حساب بريدك الإلكتروني في ملف بصيغة .vcf، ثم افتحه هنا. يُقرأ على هذا الجهاز ولا يُرفع أبدًا.';

  @override
  String get importButton => 'فتح ملف جهات الاتصال';

  @override
  String get importRemembers =>
      'يقرأ نداء هذا الملف من جديد في كل مرة يبدأ فيها. يتذكر مكان الملف، لا ما بداخله.';

  @override
  String get importEachTime =>
      'تنسى هذه الصفحة الملف عند إغلاقها. افتحه مرة أخرى في المرة القادمة.';

  @override
  String get importFailed => 'لا توجد في هذا الملف أي جهة اتصال لها اسم ورقم.';

  @override
  String get importTooLarge => 'هذا الملف أكبر من أن يكون ملف جهات اتصال.';

  @override
  String importLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحميل $count جهة اتصال.',
      many: 'تم تحميل $count جهة اتصال.',
      few: 'تم تحميل $count جهات اتصال.',
      two: 'تم تحميل جهتي اتصال.',
      one: 'تم تحميل جهة اتصال واحدة.',
      zero: 'لم يتم تحميل أي جهة اتصال.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تخطي $count بطاقة بلا اسم أو رقم.',
      many: 'تم تخطي $count بطاقة بلا اسم أو رقم.',
      few: 'تم تخطي $count بطاقات بلا اسم أو رقم.',
      two: 'تم تخطي بطاقتين بلا اسم أو رقم.',
      one: 'تم تخطي بطاقة واحدة بلا اسم أو رقم.',
      zero: 'لم يتم تخطي أي بطاقة.',
    );
    return '$_temp0';
  }

  @override
  String importTruncated(int count) {
    return 'تمت قراءة أول $count جهة اتصال فقط.';
  }

  @override
  String get addressBookMissing =>
      'تم نقل ملف جهات الاتصال أو حذفه. من فضلك افتحه مرة أخرى.';

  @override
  String get filePickerUnavailable =>
      'لم يُعثر على أداة لاختيار الملفات في هذا الحاسوب. اكتب المسار الكامل لملف .vcf:';

  @override
  String get filePathLabel => 'مسار ملف جهات الاتصال';

  @override
  String get chooseNumberTitle => 'أي رقم؟';

  @override
  String get chooseSimTitle => 'الاتصال بأي شريحة؟';

  @override
  String simSlot(int slot) {
    return 'الشريحة $slot';
  }

  @override
  String get phoneMobile => 'جوال';

  @override
  String get phoneHome => 'المنزل';

  @override
  String get phoneWork => 'العمل';

  @override
  String get phoneOther => 'أخرى';

  @override
  String get primaryNumber => 'الافتراضي';

  @override
  String get checking => 'جارٍ التحقق…';

  @override
  String calling(String name) {
    return 'جارٍ الاتصال بـ $name…';
  }

  @override
  String get callFailed => 'تعذّر بدء المكالمة.';

  @override
  String get openInDialer => 'فتح في تطبيق الهاتف';

  @override
  String get copyNumber => 'نسخ الرقم';

  @override
  String get numberCopied => 'تم نسخ الرقم';

  @override
  String get telHandoff =>
      'تُفتح المكالمات في التطبيق الذي يستخدمه نظامك لروابط الهاتف. وتضغط على زر الاتصال هناك.';

  @override
  String get noTelephony =>
      'لا يستطيع هذا الجهاز إجراء مكالمات هاتفية. ما زال بإمكانك البحث ونسخ الرقم.';

  @override
  String get noticeContactChanged =>
      'تغيّرت جهة الاتصال هذه. تم تحديث القائمة.';

  @override
  String get noticeSpecialNumber =>
      'يُفتح هذا الرقم في تطبيق الهاتف لديك، حيث يمكنك الاتصال به.';

  @override
  String get noticeOpenedInDialer =>
      'تم الفتح في تطبيق الهاتف لديك. اضغط على زر الاتصال هناك.';

  @override
  String get noticeSimUnknown =>
      'لا يستطيع نداء معرفة الشرائح التي لديك، لذا يختار هاتفك بنفسه.';

  @override
  String get noticeSimGone =>
      'هذه الشريحة لم تعد متاحة. من فضلك اختر مرة أخرى.';

  @override
  String get noticeNoSim =>
      'لا توجد شريحة تستطيع إجراء مكالمة الآن. تحقق من وضع الطيران ومن شرائحك.';

  @override
  String get noticeDialerMissing => 'لم يُعثر على تطبيق للمكالمات الهاتفية.';

  @override
  String get speechNoticeTitle => 'استخدام خدمة التعرف على الكلام؟';

  @override
  String get speechNoticeDevice =>
      'عندما تضغط على الميكروفون، يذهب صوتك إلى خدمة التعرف على الكلام المدمجة في هذا الجهاز. قد ترسل هذه الخدمة التسجيل إلى خوادم الجهة المصنِّعة لها لتحويله إلى نص. نداء نفسه لا يحفظ صوتك ولا يرسله أبدًا، ولا يعطي تلك الخدمة أسماء جهات اتصالك أبدًا. يمكنك إيقاف هذا من الإعدادات.';

  @override
  String get speechNoticeBrowser =>
      'عندما تضغط على الميكروفون، تسمع خدمة التعرف على الكلام في هذا المتصفح صوتك. ترسل معظم المتصفحات التسجيل إلى خوادم الجهة المصنِّعة لها لتحويله إلى نص. نداء نفسه لا يحفظ صوتك ولا يرسله أبدًا، ولا يعطي تلك الخدمة أسماء جهات اتصالك أبدًا. يمكنك إيقاف هذا من الإعدادات.';

  @override
  String get speechTurnOn => 'تشغيل';

  @override
  String get typeInstead => 'الكتابة بدلًا من ذلك';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'مثل الجهاز';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsSpeech => 'التعرف على الكلام';

  @override
  String get speechOff => 'متوقف — كتابة فقط';

  @override
  String get speechSystemDevice => 'خدمة الكلام في هذا الجهاز';

  @override
  String get speechSystemBrowser => 'خدمة الكلام في هذا المتصفح';

  @override
  String get speechNotAvailableHere =>
      'لا تتوفر هنا أي خدمة للتعرف على الكلام.';

  @override
  String get settingsSpeechLanguage => 'الاستماع إلى';

  @override
  String get speechLanguageAuto => 'مثل لغة التطبيق';

  @override
  String get settingsPermissions => 'الأذونات';

  @override
  String get permContacts => 'جهات الاتصال';

  @override
  String get permMicrophone => 'الميكروفون';

  @override
  String get permPhone => 'المكالمات الهاتفية';

  @override
  String get permGranted => 'مسموح';

  @override
  String get permDenied => 'غير مسموح';

  @override
  String get permDeniedForever => 'متوقف — غيّره من إعدادات النظام';

  @override
  String get settingsAddressBook => 'ملف جهات الاتصال';

  @override
  String get addressBookNone => 'لا يوجد ملف مفتوح';

  @override
  String get addressBookOpenOther => 'فتح ملف آخر';

  @override
  String get addressBookForget => 'نسيان هذا الملف';

  @override
  String addressBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جهة اتصال',
      many: '$count جهة اتصال',
      few: '$count جهات اتصال',
      two: 'جهتا اتصال',
      one: 'جهة اتصال واحدة',
      zero: 'لا جهات اتصال',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacy => 'إشعار الخصوصية';

  @override
  String get settingsAbout => 'حول';

  @override
  String get aboutTitle => 'حول نداء';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutBody =>
      'يساعدك نداء على الاتصال بالناس بقول أسمائهم. صُمم ليكون بسيطًا لكل من يجد الكتابة أو التمرير صعبًا.';

  @override
  String get aboutNotHandsFree =>
      'يحتاج نداء إلى أن تنظر إلى الشاشة وتضغط عليها. لا تستخدمه أثناء القيادة.';

  @override
  String get aboutDiagnostics => 'نسخ تقرير التشخيص';

  @override
  String get aboutDiagnosticsHelp =>
      'للإبلاغ عن خلل. لا يحتوي على أي أسماء ولا أرقام ولا على أي شيء قلته.';

  @override
  String get diagnosticsCopied => 'تم نسخ التقرير.';

  @override
  String get aboutLicenses => 'تراخيص المصدر المفتوح';

  @override
  String get privacyTitle => 'إشعار الخصوصية';

  @override
  String get privacyIntro =>
      'يوضح هذا الإشعار ما يفعله نداء بمعلوماتك. باختصار: كل شيء يبقى على جهازك، ولا يرسل نداء أي شيء.';

  @override
  String get privacyContactsHeading => 'جهات الاتصال';

  @override
  String get privacyContactsBody =>
      'يقرأ نداء أسماء جهات اتصالك وأرقام هواتفها ليتمكن من العثور على الاسم الذي تقوله أو تكتبه. وتُحفظ في ذاكرة التطبيق فقط ما دام مفتوحًا، ولا تُكتب أبدًا في وحدة التخزين أو السجلات أو التقارير. على الحاسوب أو في المتصفح، يقرأ نداء ملف جهات اتصال تفتحه أنت؛ وعلى الحاسوب يتذكر مكان هذا الملف، لا ما بداخله.';

  @override
  String get privacyVoiceHeading => 'صوتك';

  @override
  String get privacyVoiceBody =>
      'التعرف على الكلام متوقف إلى أن تشغّله. ولا يعمل الميكروفون إلا بعد أن تضغط عليه، ولبضع ثوانٍ فقط. وعندما يعمل، يذهب صوتك إلى خدمة الكلام في جهازك أو متصفحك، وقد ترسله هذه الخدمة إلى خوادم الجهة المصنِّعة لها لتحويله إلى نص. نداء لا يحفظ صوتك ولا يرسله أبدًا، ولا يعطي تلك الخدمة أسماء جهات اتصالك أبدًا.';

  @override
  String get privacyCallsHeading => 'المكالمات';

  @override
  String get privacyCallsBody =>
      'لا تبدأ المكالمة إلا عندما تضغط على جهة اتصال. وتُطبَّق الرسوم المعتادة لمشغّل شبكتك. يحسب نداء عدد مرات اتصالك بكل جهة اتصال من التطبيق، ليرتّب النتائج المتساوية؛ ويحتفظ برمز لجهة الاتصال، لا بالاسم ولا بالرقم.';

  @override
  String get privacyNetworkHeading => 'الشبكة';

  @override
  String get privacyNetworkDevice =>
      'تطبيق أندرويد ليس لديه إذن الإنترنت. ولا يستطيع إرسال أي شيء إلى أي مكان.';

  @override
  String get privacyNetworkWeb =>
      'النسخة على الويب صفحة تُحمَّل من خادمها كأي موقع إلكتروني. وبعد التحميل، يُقرأ ملف جهات اتصالك في متصفحك ولا يُرفع أبدًا.';

  @override
  String get privacyStorageHeading => 'ما الذي يُحفظ';

  @override
  String get privacyStorageBody =>
      'إعداداتك فقط (اللغة، والمظهر، واختيار الكلام، وأنك قبلت هذا الإشعار) وعدّادات المكالمات الموصوفة أعلاه. يؤدي حذف التطبيق أو مسح بياناته إلى إزالتها.';

  @override
  String get privacyQuestionsHeading => 'أسئلة';

  @override
  String privacyQuestionsBody(String email, String telegram) {
    return 'راسلنا على $email، أو على تيليجرام عبر $telegram.';
  }

  @override
  String get storageWriteFailed =>
      'تعذّر حفظ إعداداتك. وتبقى سارية إلى أن يُغلق نداء.';

  @override
  String get settingsDamaged =>
      'كان ملف الإعدادات تالفًا فتم وضعه جانبًا. بدأ نداء بإعداداته الافتراضية.';

  @override
  String get onbWelcomeTitleTyping => 'اكتب الاسم. وأجرِ المكالمة.';

  @override
  String get onbWelcomeBodyTyping =>
      'اكتب بضعة أحرف من اسم الشخص الذي تريد الاتصال به، ثم اخترْه من قائمة قصيرة.';

  @override
  String get importCouldNotOpen => 'تعذّر فتح هذا الملف.';

  @override
  String get permChecking => 'جارٍ التحقق…';

  @override
  String get privacyVoiceNone =>
      'لا يتعرّف نداء على الكلام في الحاسوب ولا يستخدم الميكروفون أبدًا: تكتب الاسم بنفسك.';

  @override
  String get privacyNetworkDesktop =>
      'لا يجري التطبيق على الحاسوب أي اتصال بالشبكة. يُقرأ ملف جهات اتصالك على هذا الحاسوب ولا يُرسل أي شيء إلى أي مكان.';

  @override
  String get aboutAuthorTitle => 'عن المطوّر';

  @override
  String get aboutAuthorIntro =>
      'يطوّر نداء ويصونه مطوّر مستقل. تواصل معه للإبلاغ عن مشكلة أو لاقتراح فكرة أو للتعاون.';

  @override
  String get aboutContactName => 'الاسم';

  @override
  String get aboutContactGithub => 'GitHub';

  @override
  String get aboutContactTelegram => 'تيليجرام';

  @override
  String get aboutContactEmail => 'البريد الإلكتروني';

  @override
  String get aboutContactPhone => 'الجوال';

  @override
  String get aboutPhoneNote =>
      'المكالمات والرسائل النصية من داخل إيران فقط. من خارج إيران استخدم تيليجرام فقط.';

  @override
  String get aboutLicenceNote =>
      'يُنشر نداء برخصة MIT: يمكنك استخدامه وتعديله ومشاركته بحرية.';

  @override
  String get aboutCopy => 'نسخ';

  @override
  String get aboutCopied => 'تم النسخ.';

  @override
  String get supportTitle => 'ادعم المشروع';

  @override
  String get supportIntro =>
      'نداء مجاني وبلا إعلانات ولا يحتاج إلى حساب ولا يحجب أي ميزة خلف الدفع. إذا كان مفيدًا لك وتود مساعدته على مواصلة النمو، فيمكنك استخدام إحدى الطرق أدناه. الدعم اختياري تمامًا وأي مبلغ موضع تقدير.';

  @override
  String get supportCardTitle => 'بطاقة مصرفية إيرانية';

  @override
  String get supportCardCountries =>
      'إيران فقط: بطاقات المصارف الإيرانية على شبكة Shetab. لا يمكن الدفع بها من خارج إيران؛ استخدم خيار العملة المشفرة بدلًا منها.';

  @override
  String get supportCardNumberLabel => 'رقم البطاقة';

  @override
  String get supportCryptoTitle => 'العملة المشفرة USDT (تيثر)';

  @override
  String get supportCryptoCountries =>
      'كل الدول: من أي مكان تتوفر فيه محفظة عملات مشفرة أو منصة تداول، دون الحاجة إلى بطاقة مصرفية.';

  @override
  String get supportCryptoNetworkLabel => 'الشبكة';

  @override
  String get supportCryptoNetworkValue =>
      'BEP20 (BNB Smart Chain، وتسمى أيضًا BSC)';

  @override
  String get supportCryptoAddressLabel => 'عنوان المحفظة';

  @override
  String get supportCryptoWarning =>
      'أرسل USDT فقط عبر شبكة BEP20. إرسال عملة أخرى أو استخدام شبكة أخرى إلى هذا العنوان يؤدي إلى ضياع المبلغ.';

  @override
  String get supportCheckNote =>
      'قبل الدفع، قارن الرقم أو العنوان بالصفحة الرسمية للمشروع على GitHub. شكرًا لدعمك.';

  @override
  String get contributeTitle => 'المساهمة';

  @override
  String get contributeIntro =>
      'شيفرة نداء على GitHub وكل أشكال المساعدة موضع ترحيب. طرق المشاركة:';

  @override
  String get contributeWayIssues =>
      'الإبلاغ عن خطأ أو فكرة: افتح Issue على GitHub وأرفق رقم الإصدار وتقرير التشخيص من هذه الصفحة (لا يحتوي على أسماء أو أرقام أو أي شيء قلته).';

  @override
  String get contributeWayCode =>
      'الشيفرة: اعمل Fork للمستودع، وأجرِ التغيير في فرع، وشغّل الاختبارات ثم أرسل Pull Request. خطوات البناء والاختبار في ملف README.';

  @override
  String get contributeWayTranslate =>
      'الترجمة: نصوص التطبيق في المجلد packages/dialer_lib/lib/l10n. أرسل تصحيحًا أو لغة جديدة؛ ومراجعة متحدث أصلي لها قيمة كبيرة.';

  @override
  String get contributeWayTest =>
      'الاختبار: جرّب نداء على هواتف من شركات مختلفة، بشريحة واحدة أو شريحتين وبأسماء بلغتك، وأبلغ بما تراه.';

  @override
  String get contributeRepoLabel => 'مستودع الشيفرة';

  @override
  String get contributeIssuesLabel => 'الأخطاء والأفكار';
}
