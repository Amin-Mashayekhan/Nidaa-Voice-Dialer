// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nidaa';

  @override
  String get appTagline => 'Say a name. Make the call.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get continueLabel => 'Continue';

  @override
  String get notNow => 'Not now';

  @override
  String get tryAgain => 'Try again';

  @override
  String get settings => 'Settings';

  @override
  String get close => 'Close';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Same as device';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get onbWelcomeTitle => 'Say a name. Make the call.';

  @override
  String get onbWelcomeBody =>
      'Tap the microphone, say who you want to call, and pick them from a short list. Or type a few letters of the name.';

  @override
  String get onbPromiseTitle => 'Only you place the call';

  @override
  String get onbPromiseBody =>
      'Nidaa never calls by itself. A call starts only when you tap a name that shows its number, and it goes to the number and SIM you saw.';

  @override
  String get onbPrivacyTitle => 'Your contacts stay with you';

  @override
  String get onbPrivacyBodyDevice =>
      'To find the name you say, Nidaa reads the names and numbers in your contacts. They are kept only in the app\'s memory while it is open. Nidaa never saves them, never sends them anywhere, and has no internet access.';

  @override
  String get onbPrivacyBodyFile =>
      'To find the name you look for, Nidaa reads a contacts file (.vcf) that you choose. The file is read on this device, kept only in memory while the app is open, and never uploaded.';

  @override
  String get onbAgree => 'Agree and continue';

  @override
  String get onbReadPrivacy => 'Read the full privacy notice';

  @override
  String onbStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get homeIdleTitle => 'Who do you want to call?';

  @override
  String get homeIdleBody =>
      'Tap the microphone and say a name, or type a few letters.';

  @override
  String get homeIdleBodyTypeOnly => 'Type a few letters of a name.';

  @override
  String get searchHint => 'Type a name';

  @override
  String get clearSearch => 'Clear';

  @override
  String get micSpeak => 'Speak a name';

  @override
  String get micListening => 'Listening…';

  @override
  String get micStop => 'Stop listening';

  @override
  String get matching => 'Looking for the name…';

  @override
  String heard(String text) {
    return 'Heard: “$text”';
  }

  @override
  String noMatch(String text) {
    return 'No contact sounds like “$text”.';
  }

  @override
  String noMatchTyped(String text) {
    return 'No contact matches “$text”.';
  }

  @override
  String get starred => 'Favourite';

  @override
  String callContact(String name) {
    return 'Call $name';
  }

  @override
  String numbersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers',
      one: '1 number',
    );
    return '$_temp0';
  }

  @override
  String get errorNoSpeech => 'I didn\'t hear anything.';

  @override
  String get errorNotUnderstood => 'I didn\'t catch that.';

  @override
  String get errorNetwork =>
      'The speech service needs an internet connection. You can type the name instead.';

  @override
  String get errorLanguageUnsupported =>
      'The speech service here doesn\'t support this language. You can type the name instead, or choose another language to listen for in Settings.';

  @override
  String get errorLanguageNotDownloaded =>
      'The speech data for this language isn\'t on this device yet. You can add it in the system\'s speech settings, or type the name.';

  @override
  String get errorBusy => 'The speech service is busy. Try again in a moment.';

  @override
  String get errorMicPermission =>
      'Nidaa needs the microphone to hear the name. You can allow it, or type instead.';

  @override
  String get errorSpeechUnavailable =>
      'No speech service is available here. You can type the name.';

  @override
  String get errorSpeechInternal =>
      'Something went wrong with speech recognition. Try again, or type the name.';

  @override
  String get allowMicrophone => 'Allow microphone';

  @override
  String get loadingContacts => 'Reading your contacts…';

  @override
  String get contactsEmpty => 'No contacts with a phone number were found.';

  @override
  String get openContactsApp => 'Open Contacts';

  @override
  String get contactsPermissionTitle => 'Allow access to contacts';

  @override
  String get contactsPermissionBody =>
      'Nidaa needs your contacts to find the name you say. They stay on this device.';

  @override
  String get allowAccess => 'Allow access';

  @override
  String get openSystemSettings => 'Open settings';

  @override
  String get contactsDeniedForever =>
      'Access to contacts is turned off for Nidaa. You can turn it on in the system settings.';

  @override
  String get contactsError => 'Your contacts could not be read. Try again.';

  @override
  String get importTitle => 'Open your contacts file';

  @override
  String get importBody =>
      'Export your contacts from your phone or email account as a .vcf file, then open it here. It is read on this device and never uploaded.';

  @override
  String get importButton => 'Open contacts file';

  @override
  String get importRemembers =>
      'Nidaa reads this file again each time it starts. It remembers where the file is, not what is in it.';

  @override
  String get importEachTime =>
      'This page forgets the file when it closes. Open it again next time.';

  @override
  String get importFailed =>
      'This file has no contacts with a name and a number.';

  @override
  String get importTooLarge => 'This file is too large to be a contacts file.';

  @override
  String importLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts loaded.',
      one: '1 contact loaded.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards without a name or number were skipped.',
      one: '1 card without a name or number was skipped.',
    );
    return '$_temp0';
  }

  @override
  String importTruncated(int count) {
    return 'Only the first $count contacts were read.';
  }

  @override
  String get addressBookMissing =>
      'The contacts file was moved or deleted. Please open it again.';

  @override
  String get filePickerUnavailable =>
      'No file chooser was found on this computer. Type the full path of the .vcf file:';

  @override
  String get filePathLabel => 'Path of the contacts file';

  @override
  String get chooseNumberTitle => 'Which number?';

  @override
  String get chooseSimTitle => 'Call with which SIM?';

  @override
  String simSlot(int slot) {
    return 'SIM $slot';
  }

  @override
  String get phoneMobile => 'Mobile';

  @override
  String get phoneHome => 'Home';

  @override
  String get phoneWork => 'Work';

  @override
  String get phoneOther => 'Other';

  @override
  String get primaryNumber => 'Default';

  @override
  String get checking => 'Checking…';

  @override
  String calling(String name) {
    return 'Calling $name…';
  }

  @override
  String get callFailed => 'The call could not be started.';

  @override
  String get openInDialer => 'Open in phone app';

  @override
  String get copyNumber => 'Copy number';

  @override
  String get numberCopied => 'Number copied';

  @override
  String get telHandoff =>
      'Calls open in the app your system uses for phone links. You press call there.';

  @override
  String get noTelephony =>
      'This device can\'t make phone calls. You can still search and copy a number.';

  @override
  String get noticeContactChanged =>
      'This contact has changed. The list was updated.';

  @override
  String get noticeSpecialNumber =>
      'This number opens in your phone app, where you can call it.';

  @override
  String get noticeOpenedInDialer =>
      'Opened in your phone app. Press call there.';

  @override
  String get noticeSimUnknown =>
      'Nidaa can\'t see which SIMs you have, so your phone chooses.';

  @override
  String get noticeSimGone =>
      'That SIM is no longer available. Please choose again.';

  @override
  String get noticeNoSim =>
      'No SIM can make a call right now. Check flight mode and your SIMs.';

  @override
  String get noticeDialerMissing => 'No app for phone calls was found.';

  @override
  String get speechNoticeTitle => 'Use the speech service?';

  @override
  String get speechNoticeDevice =>
      'When you tap the microphone, your voice goes to the speech service built into this device. That service may send the recording to its maker\'s servers to turn it into text. Nidaa itself never stores or sends your voice, and never gives that service your contacts\' names. You can turn this off in Settings.';

  @override
  String get speechNoticeBrowser =>
      'When you tap the microphone, this browser\'s speech service hears your voice. Most browsers send the recording to their maker\'s servers to turn it into text. Nidaa itself never stores or sends your voice, and never gives that service your contacts\' names. You can turn this off in Settings.';

  @override
  String get speechTurnOn => 'Turn on';

  @override
  String get typeInstead => 'Type instead';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'Same as device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsSpeech => 'Speech recognition';

  @override
  String get speechOff => 'Off — type only';

  @override
  String get speechSystemDevice => 'This device\'s speech service';

  @override
  String get speechSystemBrowser => 'This browser\'s speech service';

  @override
  String get speechNotAvailableHere => 'No speech service is available here.';

  @override
  String get settingsSpeechLanguage => 'Listen for';

  @override
  String get speechLanguageAuto => 'Same as the app\'s language';

  @override
  String get settingsPermissions => 'Permissions';

  @override
  String get permContacts => 'Contacts';

  @override
  String get permMicrophone => 'Microphone';

  @override
  String get permPhone => 'Phone calls';

  @override
  String get permGranted => 'Allowed';

  @override
  String get permDenied => 'Not allowed';

  @override
  String get permDeniedForever =>
      'Turned off — change it in the system settings';

  @override
  String get settingsAddressBook => 'Contacts file';

  @override
  String get addressBookNone => 'No file open';

  @override
  String get addressBookOpenOther => 'Open another file';

  @override
  String get addressBookForget => 'Forget this file';

  @override
  String addressBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '1 contact',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacy => 'Privacy notice';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutTitle => 'About Nidaa';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBody =>
      'Nidaa helps you call people by saying their name. It is made to be simple for anyone who finds typing or scrolling hard.';

  @override
  String get aboutNotHandsFree =>
      'Nidaa needs you to look at the screen and tap. Do not use it while driving.';

  @override
  String get aboutDiagnostics => 'Copy a diagnostics report';

  @override
  String get aboutDiagnosticsHelp =>
      'For a bug report. It holds no names, no numbers and nothing you said.';

  @override
  String get diagnosticsCopied => 'Report copied.';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String get privacyTitle => 'Privacy notice';

  @override
  String get privacyIntro =>
      'This notice says what Nidaa does with your information. In short: everything stays on your device, and nothing is sent by Nidaa.';

  @override
  String get privacyContactsHeading => 'Contacts';

  @override
  String get privacyContactsBody =>
      'Nidaa reads the names and phone numbers of your contacts so that it can find the name you say or type. They are held only in the app\'s memory while it is open and are never written to storage, logs or reports. On a computer or in a browser, Nidaa reads a contacts file that you open; on a computer it remembers where that file is, not what is in it.';

  @override
  String get privacyVoiceHeading => 'Your voice';

  @override
  String get privacyVoiceBody =>
      'Speech recognition is off until you turn it on. The microphone is on only after you tap it, and only for a few seconds. When it is on, your voice goes to the speech service of your device or browser, which may send it to its maker\'s servers to turn it into text. Nidaa never stores or sends your voice, and never gives that service your contacts\' names.';

  @override
  String get privacyCallsHeading => 'Calls';

  @override
  String get privacyCallsBody =>
      'A call starts only when you tap a contact. Your operator\'s normal charges apply. Nidaa counts how often you called each contact from the app, to order equal results; it keeps a code for the contact, never the name or number.';

  @override
  String get privacyNetworkHeading => 'Network';

  @override
  String get privacyNetworkDevice =>
      'The Android app has no internet permission. It cannot send anything anywhere.';

  @override
  String get privacyNetworkWeb =>
      'The web version is a page loaded from its server like any website. After it loads, your contacts file is read in your browser and is never uploaded.';

  @override
  String get privacyStorageHeading => 'What is saved';

  @override
  String get privacyStorageBody =>
      'Only your settings (language, appearance, speech choice, that you accepted this notice) and the call counts described above. Uninstalling the app or clearing its data removes them.';

  @override
  String get privacyQuestionsHeading => 'Questions';

  @override
  String privacyQuestionsBody(String email, String telegram) {
    return 'Write to $email, or on Telegram to $telegram.';
  }

  @override
  String get storageWriteFailed =>
      'Your settings could not be saved. They apply until Nidaa closes.';

  @override
  String get settingsDamaged =>
      'The settings file was damaged and was set aside. Nidaa started with its default settings.';

  @override
  String get onbWelcomeTitleTyping => 'Type a name. Make the call.';

  @override
  String get onbWelcomeBodyTyping =>
      'Type a few letters of the name of the person you want to call, and pick them from a short list.';

  @override
  String get importCouldNotOpen => 'This file could not be opened.';

  @override
  String get permChecking => 'Checking…';

  @override
  String get privacyVoiceNone =>
      'On a computer Nidaa has no speech recognition and never uses the microphone: you type the name.';

  @override
  String get privacyNetworkDesktop =>
      'The app on a computer makes no network connections. Your contacts file is read on this computer and nothing is sent anywhere.';

  @override
  String get aboutAuthorTitle => 'About the developer';

  @override
  String get aboutAuthorIntro =>
      'Nidaa is made and maintained by an independent developer. Get in touch to report a problem, suggest something or work together.';

  @override
  String get aboutContactName => 'Name';

  @override
  String get aboutContactGithub => 'GitHub';

  @override
  String get aboutContactTelegram => 'Telegram';

  @override
  String get aboutContactEmail => 'Email';

  @override
  String get aboutContactPhone => 'Mobile';

  @override
  String get aboutPhoneNote =>
      'Calls and text messages only from Iran. From outside Iran, please use Telegram.';

  @override
  String get aboutLicenceNote =>
      'Nidaa is released under the MIT licence: you may use, change and share it freely.';

  @override
  String get aboutCopy => 'Copy';

  @override
  String get aboutCopied => 'Copied.';

  @override
  String get supportTitle => 'Support the project';

  @override
  String get supportIntro =>
      'Nidaa is free, has no ads, needs no account and keeps no feature behind a payment. If it is useful to you and you would like to help it keep growing, you can use one of the ways below. Support is entirely optional and any amount is appreciated.';

  @override
  String get supportCardTitle => 'Iranian bank card';

  @override
  String get supportCardCountries =>
      'Iran only: Iranian bank cards on the Shetab network. It cannot be paid from outside Iran; use the cryptocurrency option instead.';

  @override
  String get supportCardNumberLabel => 'Card number';

  @override
  String get supportCryptoTitle => 'USDT (Tether) cryptocurrency';

  @override
  String get supportCryptoCountries =>
      'All countries: from anywhere a crypto wallet or exchange is available, with no bank card needed.';

  @override
  String get supportCryptoNetworkLabel => 'Network';

  @override
  String get supportCryptoNetworkValue =>
      'BEP20 (BNB Smart Chain, also called BSC)';

  @override
  String get supportCryptoAddressLabel => 'Wallet address';

  @override
  String get supportCryptoWarning =>
      'Send only USDT over the BEP20 network. Sending another coin, or using another network, to this address loses the money.';

  @override
  String get supportCheckNote =>
      'Before paying, compare the number or address with the project\'s official page on GitHub. Thank you for your support.';

  @override
  String get contributeTitle => 'Contribute';

  @override
  String get contributeIntro =>
      'Nidaa\'s code is on GitHub and every kind of help is welcome. Ways to take part:';

  @override
  String get contributeWayIssues =>
      'Report a bug or an idea: open an Issue on GitHub and attach the version and the diagnostics report from this page (it holds no names, numbers or anything you said).';

  @override
  String get contributeWayCode =>
      'Code: fork the repository, make the change on a branch, run the tests and send a Pull Request. Build and test steps are in the README.';

  @override
  String get contributeWayTranslate =>
      'Translation: the app\'s texts are in packages/dialer_lib/lib/l10n. Send a fix or a new language; a review by a native speaker is very valuable.';

  @override
  String get contributeWayTest =>
      'Testing: try Nidaa on phones from different makers, with one or two SIM cards and with names in your language, and report what you see.';

  @override
  String get contributeRepoLabel => 'Code repository';

  @override
  String get contributeIssuesLabel => 'Bugs and ideas';
}
