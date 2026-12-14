import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fa'),
  ];

  /// The product name. Written in each language's own script.
  ///
  /// In en, this message translates to:
  /// **'Nidaa'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Say a name. Make the call.'**
  String get appTagline;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get languagePersian;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Say a name. Make the call.'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone, say who you want to call, and pick them from a short list. Or type a few letters of the name.'**
  String get onbWelcomeBody;

  /// No description provided for @onbPromiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Only you place the call'**
  String get onbPromiseTitle;

  /// No description provided for @onbPromiseBody.
  ///
  /// In en, this message translates to:
  /// **'Nidaa never calls by itself. A call starts only when you tap a name that shows its number, and it goes to the number and SIM you saw.'**
  String get onbPromiseBody;

  /// No description provided for @onbPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your contacts stay with you'**
  String get onbPrivacyTitle;

  /// No description provided for @onbPrivacyBodyDevice.
  ///
  /// In en, this message translates to:
  /// **'To find the name you say, Nidaa reads the names and numbers in your contacts. They are kept only in the app\'s memory while it is open. Nidaa never saves them, never sends them anywhere, and has no internet access.'**
  String get onbPrivacyBodyDevice;

  /// No description provided for @onbPrivacyBodyFile.
  ///
  /// In en, this message translates to:
  /// **'To find the name you look for, Nidaa reads a contacts file (.vcf) that you choose. The file is read on this device, kept only in memory while the app is open, and never uploaded.'**
  String get onbPrivacyBodyFile;

  /// No description provided for @onbAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get onbAgree;

  /// No description provided for @onbReadPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy notice'**
  String get onbReadPrivacy;

  /// No description provided for @onbStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onbStep(int current, int total);

  /// No description provided for @homeIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to call?'**
  String get homeIdleTitle;

  /// No description provided for @homeIdleBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone and say a name, or type a few letters.'**
  String get homeIdleBody;

  /// No description provided for @homeIdleBodyTypeOnly.
  ///
  /// In en, this message translates to:
  /// **'Type a few letters of a name.'**
  String get homeIdleBodyTypeOnly;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Type a name'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSearch;

  /// No description provided for @micSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak a name'**
  String get micSpeak;

  /// No description provided for @micListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get micListening;

  /// No description provided for @micStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get micStop;

  /// No description provided for @matching.
  ///
  /// In en, this message translates to:
  /// **'Looking for the name…'**
  String get matching;

  /// No description provided for @heard.
  ///
  /// In en, this message translates to:
  /// **'Heard: “{text}”'**
  String heard(String text);

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'No contact sounds like “{text}”.'**
  String noMatch(String text);

  /// No description provided for @noMatchTyped.
  ///
  /// In en, this message translates to:
  /// **'No contact matches “{text}”.'**
  String noMatchTyped(String text);

  /// No description provided for @starred.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get starred;

  /// No description provided for @callContact.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callContact(String name);

  /// No description provided for @numbersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 number} other{{count} numbers}}'**
  String numbersCount(int count);

  /// No description provided for @errorNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t hear anything.'**
  String get errorNoSpeech;

  /// No description provided for @errorNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t catch that.'**
  String get errorNotUnderstood;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'The speech service needs an internet connection. You can type the name instead.'**
  String get errorNetwork;

  /// No description provided for @errorLanguageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The speech service here doesn\'t support this language. You can type the name instead, or choose another language to listen for in Settings.'**
  String get errorLanguageUnsupported;

  /// No description provided for @errorLanguageNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'The speech data for this language isn\'t on this device yet. You can add it in the system\'s speech settings, or type the name.'**
  String get errorLanguageNotDownloaded;

  /// No description provided for @errorBusy.
  ///
  /// In en, this message translates to:
  /// **'The speech service is busy. Try again in a moment.'**
  String get errorBusy;

  /// No description provided for @errorMicPermission.
  ///
  /// In en, this message translates to:
  /// **'Nidaa needs the microphone to hear the name. You can allow it, or type instead.'**
  String get errorMicPermission;

  /// No description provided for @errorSpeechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No speech service is available here. You can type the name.'**
  String get errorSpeechUnavailable;

  /// No description provided for @errorSpeechInternal.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with speech recognition. Try again, or type the name.'**
  String get errorSpeechInternal;

  /// No description provided for @allowMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone'**
  String get allowMicrophone;

  /// No description provided for @loadingContacts.
  ///
  /// In en, this message translates to:
  /// **'Reading your contacts…'**
  String get loadingContacts;

  /// No description provided for @contactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts with a phone number were found.'**
  String get contactsEmpty;

  /// No description provided for @openContactsApp.
  ///
  /// In en, this message translates to:
  /// **'Open Contacts'**
  String get openContactsApp;

  /// No description provided for @contactsPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access to contacts'**
  String get contactsPermissionTitle;

  /// No description provided for @contactsPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Nidaa needs your contacts to find the name you say. They stay on this device.'**
  String get contactsPermissionBody;

  /// No description provided for @allowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get allowAccess;

  /// No description provided for @openSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSystemSettings;

  /// No description provided for @contactsDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Access to contacts is turned off for Nidaa. You can turn it on in the system settings.'**
  String get contactsDeniedForever;

  /// No description provided for @contactsError.
  ///
  /// In en, this message translates to:
  /// **'Your contacts could not be read. Try again.'**
  String get contactsError;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Open your contacts file'**
  String get importTitle;

  /// No description provided for @importBody.
  ///
  /// In en, this message translates to:
  /// **'Export your contacts from your phone or email account as a .vcf file, then open it here. It is read on this device and never uploaded.'**
  String get importBody;

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Open contacts file'**
  String get importButton;

  /// No description provided for @importRemembers.
  ///
  /// In en, this message translates to:
  /// **'Nidaa reads this file again each time it starts. It remembers where the file is, not what is in it.'**
  String get importRemembers;

  /// No description provided for @importEachTime.
  ///
  /// In en, this message translates to:
  /// **'This page forgets the file when it closes. Open it again next time.'**
  String get importEachTime;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'This file has no contacts with a name and a number.'**
  String get importFailed;

  /// No description provided for @importTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to be a contacts file.'**
  String get importTooLarge;

  /// No description provided for @importLoaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact loaded.} other{{count} contacts loaded.}}'**
  String importLoaded(int count);

  /// No description provided for @importSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card without a name or number was skipped.} other{{count} cards without a name or number were skipped.}}'**
  String importSkipped(int count);

  /// No description provided for @importTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the first {count} contacts were read.'**
  String importTruncated(int count);

  /// No description provided for @addressBookMissing.
  ///
  /// In en, this message translates to:
  /// **'The contacts file was moved or deleted. Please open it again.'**
  String get addressBookMissing;

  /// No description provided for @filePickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No file chooser was found on this computer. Type the full path of the .vcf file:'**
  String get filePickerUnavailable;

  /// No description provided for @filePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Path of the contacts file'**
  String get filePathLabel;

  /// No description provided for @chooseNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Which number?'**
  String get chooseNumberTitle;

  /// No description provided for @chooseSimTitle.
  ///
  /// In en, this message translates to:
  /// **'Call with which SIM?'**
  String get chooseSimTitle;

  /// No description provided for @simSlot.
  ///
  /// In en, this message translates to:
  /// **'SIM {slot}'**
  String simSlot(int slot);

  /// No description provided for @phoneMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get phoneMobile;

  /// No description provided for @phoneHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get phoneHome;

  /// No description provided for @phoneWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get phoneWork;

  /// No description provided for @phoneOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get phoneOther;

  /// No description provided for @primaryNumber.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get primaryNumber;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @calling.
  ///
  /// In en, this message translates to:
  /// **'Calling {name}…'**
  String calling(String name);

  /// No description provided for @callFailed.
  ///
  /// In en, this message translates to:
  /// **'The call could not be started.'**
  String get callFailed;

  /// No description provided for @openInDialer.
  ///
  /// In en, this message translates to:
  /// **'Open in phone app'**
  String get openInDialer;

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get copyNumber;

  /// No description provided for @numberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get numberCopied;

  /// No description provided for @telHandoff.
  ///
  /// In en, this message translates to:
  /// **'Calls open in the app your system uses for phone links. You press call there.'**
  String get telHandoff;

  /// No description provided for @noTelephony.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t make phone calls. You can still search and copy a number.'**
  String get noTelephony;

  /// No description provided for @noticeContactChanged.
  ///
  /// In en, this message translates to:
  /// **'This contact has changed. The list was updated.'**
  String get noticeContactChanged;

  /// No description provided for @noticeSpecialNumber.
  ///
  /// In en, this message translates to:
  /// **'This number opens in your phone app, where you can call it.'**
  String get noticeSpecialNumber;

  /// No description provided for @noticeOpenedInDialer.
  ///
  /// In en, this message translates to:
  /// **'Opened in your phone app. Press call there.'**
  String get noticeOpenedInDialer;

  /// No description provided for @noticeSimUnknown.
  ///
  /// In en, this message translates to:
  /// **'Nidaa can\'t see which SIMs you have, so your phone chooses.'**
  String get noticeSimUnknown;

  /// No description provided for @noticeSimGone.
  ///
  /// In en, this message translates to:
  /// **'That SIM is no longer available. Please choose again.'**
  String get noticeSimGone;

  /// No description provided for @noticeNoSim.
  ///
  /// In en, this message translates to:
  /// **'No SIM can make a call right now. Check flight mode and your SIMs.'**
  String get noticeNoSim;

  /// No description provided for @noticeDialerMissing.
  ///
  /// In en, this message translates to:
  /// **'No app for phone calls was found.'**
  String get noticeDialerMissing;

  /// No description provided for @speechNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the speech service?'**
  String get speechNoticeTitle;

  /// No description provided for @speechNoticeDevice.
  ///
  /// In en, this message translates to:
  /// **'When you tap the microphone, your voice goes to the speech service built into this device. That service may send the recording to its maker\'s servers to turn it into text. Nidaa itself never stores or sends your voice, and never gives that service your contacts\' names. You can turn this off in Settings.'**
  String get speechNoticeDevice;

  /// No description provided for @speechNoticeBrowser.
  ///
  /// In en, this message translates to:
  /// **'When you tap the microphone, this browser\'s speech service hears your voice. Most browsers send the recording to their maker\'s servers to turn it into text. Nidaa itself never stores or sends your voice, and never gives that service your contacts\' names. You can turn this off in Settings.'**
  String get speechNoticeBrowser;

  /// No description provided for @speechTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get speechTurnOn;

  /// No description provided for @typeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type instead'**
  String get typeInstead;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition'**
  String get settingsSpeech;

  /// No description provided for @speechOff.
  ///
  /// In en, this message translates to:
  /// **'Off — type only'**
  String get speechOff;

  /// No description provided for @speechSystemDevice.
  ///
  /// In en, this message translates to:
  /// **'This device\'s speech service'**
  String get speechSystemDevice;

  /// No description provided for @speechSystemBrowser.
  ///
  /// In en, this message translates to:
  /// **'This browser\'s speech service'**
  String get speechSystemBrowser;

  /// No description provided for @speechNotAvailableHere.
  ///
  /// In en, this message translates to:
  /// **'No speech service is available here.'**
  String get speechNotAvailableHere;

  /// No description provided for @settingsSpeechLanguage.
  ///
  /// In en, this message translates to:
  /// **'Listen for'**
  String get settingsSpeechLanguage;

  /// No description provided for @speechLanguageAuto.
  ///
  /// In en, this message translates to:
  /// **'Same as the app\'s language'**
  String get speechLanguageAuto;

  /// No description provided for @settingsPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get settingsPermissions;

  /// No description provided for @permContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get permContacts;

  /// No description provided for @permMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permMicrophone;

  /// No description provided for @permPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone calls'**
  String get permPhone;

  /// No description provided for @permGranted.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permGranted;

  /// No description provided for @permDenied.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get permDenied;

  /// No description provided for @permDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Turned off — change it in the system settings'**
  String get permDeniedForever;

  /// No description provided for @settingsAddressBook.
  ///
  /// In en, this message translates to:
  /// **'Contacts file'**
  String get settingsAddressBook;

  /// No description provided for @addressBookNone.
  ///
  /// In en, this message translates to:
  /// **'No file open'**
  String get addressBookNone;

  /// No description provided for @addressBookOpenOther.
  ///
  /// In en, this message translates to:
  /// **'Open another file'**
  String get addressBookOpenOther;

  /// No description provided for @addressBookForget.
  ///
  /// In en, this message translates to:
  /// **'Forget this file'**
  String get addressBookForget;

  /// No description provided for @addressBookCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact} other{{count} contacts}}'**
  String addressBookCount(int count);

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Nidaa'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Nidaa helps you call people by saying their name. It is made to be simple for anyone who finds typing or scrolling hard.'**
  String get aboutBody;

  /// No description provided for @aboutNotHandsFree.
  ///
  /// In en, this message translates to:
  /// **'Nidaa needs you to look at the screen and tap. Do not use it while driving.'**
  String get aboutNotHandsFree;

  /// No description provided for @aboutDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Copy a diagnostics report'**
  String get aboutDiagnostics;

  /// No description provided for @aboutDiagnosticsHelp.
  ///
  /// In en, this message translates to:
  /// **'For a bug report. It holds no names, no numbers and nothing you said.'**
  String get aboutDiagnosticsHelp;

  /// No description provided for @diagnosticsCopied.
  ///
  /// In en, this message translates to:
  /// **'Report copied.'**
  String get diagnosticsCopied;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicenses;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyTitle;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'This notice says what Nidaa does with your information. In short: everything stays on your device, and nothing is sent by Nidaa.'**
  String get privacyIntro;

  /// No description provided for @privacyContactsHeading.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get privacyContactsHeading;

  /// No description provided for @privacyContactsBody.
  ///
  /// In en, this message translates to:
  /// **'Nidaa reads the names and phone numbers of your contacts so that it can find the name you say or type. They are held only in the app\'s memory while it is open and are never written to storage, logs or reports. On a computer or in a browser, Nidaa reads a contacts file that you open; on a computer it remembers where that file is, not what is in it.'**
  String get privacyContactsBody;

  /// No description provided for @privacyVoiceHeading.
  ///
  /// In en, this message translates to:
  /// **'Your voice'**
  String get privacyVoiceHeading;

  /// No description provided for @privacyVoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is off until you turn it on. The microphone is on only after you tap it, and only for a few seconds. When it is on, your voice goes to the speech service of your device or browser, which may send it to its maker\'s servers to turn it into text. Nidaa never stores or sends your voice, and never gives that service your contacts\' names.'**
  String get privacyVoiceBody;

  /// No description provided for @privacyCallsHeading.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get privacyCallsHeading;

  /// No description provided for @privacyCallsBody.
  ///
  /// In en, this message translates to:
  /// **'A call starts only when you tap a contact. Your operator\'s normal charges apply. Nidaa counts how often you called each contact from the app, to order equal results; it keeps a code for the contact, never the name or number.'**
  String get privacyCallsBody;

  /// No description provided for @privacyNetworkHeading.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get privacyNetworkHeading;

  /// No description provided for @privacyNetworkDevice.
  ///
  /// In en, this message translates to:
  /// **'The Android app has no internet permission. It cannot send anything anywhere.'**
  String get privacyNetworkDevice;

  /// No description provided for @privacyNetworkWeb.
  ///
  /// In en, this message translates to:
  /// **'The web version is a page loaded from its server like any website. After it loads, your contacts file is read in your browser and is never uploaded.'**
  String get privacyNetworkWeb;

  /// No description provided for @privacyStorageHeading.
  ///
  /// In en, this message translates to:
  /// **'What is saved'**
  String get privacyStorageHeading;

  /// No description provided for @privacyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Only your settings (language, appearance, speech choice, that you accepted this notice) and the call counts described above. Uninstalling the app or clearing its data removes them.'**
  String get privacyStorageBody;

  /// No description provided for @privacyQuestionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get privacyQuestionsHeading;

  /// No description provided for @privacyQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'Write to {email}, or on Telegram to {telegram}.'**
  String privacyQuestionsBody(String email, String telegram);

  /// No description provided for @storageWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Your settings could not be saved. They apply until Nidaa closes.'**
  String get storageWriteFailed;

  /// No description provided for @settingsDamaged.
  ///
  /// In en, this message translates to:
  /// **'The settings file was damaged and was set aside. Nidaa started with its default settings.'**
  String get settingsDamaged;

  /// No description provided for @onbWelcomeTitleTyping.
  ///
  /// In en, this message translates to:
  /// **'Type a name. Make the call.'**
  String get onbWelcomeTitleTyping;

  /// No description provided for @onbWelcomeBodyTyping.
  ///
  /// In en, this message translates to:
  /// **'Type a few letters of the name of the person you want to call, and pick them from a short list.'**
  String get onbWelcomeBodyTyping;

  /// No description provided for @importCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'This file could not be opened.'**
  String get importCouldNotOpen;

  /// No description provided for @permChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get permChecking;

  /// No description provided for @privacyVoiceNone.
  ///
  /// In en, this message translates to:
  /// **'On a computer Nidaa has no speech recognition and never uses the microphone: you type the name.'**
  String get privacyVoiceNone;

  /// No description provided for @privacyNetworkDesktop.
  ///
  /// In en, this message translates to:
  /// **'The app on a computer makes no network connections. Your contacts file is read on this computer and nothing is sent anywhere.'**
  String get privacyNetworkDesktop;

  /// No description provided for @aboutAuthorTitle.
  ///
  /// In en, this message translates to:
  /// **'About the developer'**
  String get aboutAuthorTitle;

  /// No description provided for @aboutAuthorIntro.
  ///
  /// In en, this message translates to:
  /// **'Nidaa is made and maintained by an independent developer. Get in touch to report a problem, suggest something or work together.'**
  String get aboutAuthorIntro;

  /// No description provided for @aboutContactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aboutContactName;

  /// No description provided for @aboutContactGithub.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get aboutContactGithub;

  /// No description provided for @aboutContactTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get aboutContactTelegram;

  /// No description provided for @aboutContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get aboutContactEmail;

  /// No description provided for @aboutContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get aboutContactPhone;

  /// No description provided for @aboutPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'Calls and text messages only from Iran. From outside Iran, please use Telegram.'**
  String get aboutPhoneNote;

  /// No description provided for @aboutLicenceNote.
  ///
  /// In en, this message translates to:
  /// **'Nidaa is released under the MIT licence: you may use, change and share it freely.'**
  String get aboutLicenceNote;

  /// No description provided for @aboutCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aboutCopy;

  /// No description provided for @aboutCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get aboutCopied;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the project'**
  String get supportTitle;

  /// No description provided for @supportIntro.
  ///
  /// In en, this message translates to:
  /// **'Nidaa is free, has no ads, needs no account and keeps no feature behind a payment. If it is useful to you and you would like to help it keep growing, you can use one of the ways below. Support is entirely optional and any amount is appreciated.'**
  String get supportIntro;

  /// No description provided for @supportCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Iranian bank card'**
  String get supportCardTitle;

  /// No description provided for @supportCardCountries.
  ///
  /// In en, this message translates to:
  /// **'Iran only: Iranian bank cards on the Shetab network. It cannot be paid from outside Iran; use the cryptocurrency option instead.'**
  String get supportCardCountries;

  /// No description provided for @supportCardNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get supportCardNumberLabel;

  /// No description provided for @supportCryptoTitle.
  ///
  /// In en, this message translates to:
  /// **'USDT (Tether) cryptocurrency'**
  String get supportCryptoTitle;

  /// No description provided for @supportCryptoCountries.
  ///
  /// In en, this message translates to:
  /// **'All countries: from anywhere a crypto wallet or exchange is available, with no bank card needed.'**
  String get supportCryptoCountries;

  /// No description provided for @supportCryptoNetworkLabel.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get supportCryptoNetworkLabel;

  /// No description provided for @supportCryptoNetworkValue.
  ///
  /// In en, this message translates to:
  /// **'BEP20 (BNB Smart Chain, also called BSC)'**
  String get supportCryptoNetworkValue;

  /// No description provided for @supportCryptoAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet address'**
  String get supportCryptoAddressLabel;

  /// No description provided for @supportCryptoWarning.
  ///
  /// In en, this message translates to:
  /// **'Send only USDT over the BEP20 network. Sending another coin, or using another network, to this address loses the money.'**
  String get supportCryptoWarning;

  /// No description provided for @supportCheckNote.
  ///
  /// In en, this message translates to:
  /// **'Before paying, compare the number or address with the project\'s official page on GitHub. Thank you for your support.'**
  String get supportCheckNote;

  /// No description provided for @contributeTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get contributeTitle;

  /// No description provided for @contributeIntro.
  ///
  /// In en, this message translates to:
  /// **'Nidaa\'s code is on GitHub and every kind of help is welcome. Ways to take part:'**
  String get contributeIntro;

  /// No description provided for @contributeWayIssues.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or an idea: open an Issue on GitHub and attach the version and the diagnostics report from this page (it holds no names, numbers or anything you said).'**
  String get contributeWayIssues;

  /// No description provided for @contributeWayCode.
  ///
  /// In en, this message translates to:
  /// **'Code: fork the repository, make the change on a branch, run the tests and send a Pull Request. Build and test steps are in the README.'**
  String get contributeWayCode;

  /// No description provided for @contributeWayTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translation: the app\'s texts are in packages/dialer_lib/lib/l10n. Send a fix or a new language; a review by a native speaker is very valuable.'**
  String get contributeWayTranslate;

  /// No description provided for @contributeWayTest.
  ///
  /// In en, this message translates to:
  /// **'Testing: try Nidaa on phones from different makers, with one or two SIM cards and with names in your language, and report what you see.'**
  String get contributeWayTest;

  /// No description provided for @contributeRepoLabel.
  ///
  /// In en, this message translates to:
  /// **'Code repository'**
  String get contributeRepoLabel;

  /// No description provided for @contributeIssuesLabel.
  ///
  /// In en, this message translates to:
  /// **'Bugs and ideas'**
  String get contributeIssuesLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
