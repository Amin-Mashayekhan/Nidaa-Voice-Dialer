# Nidaa — Store listing (English)

Draft for the owner to review before publishing.

## App name and tagline

- Name: Nidaa
- Tagline: Say a name. Make the call.

## Short description

<!-- Character count: 59 -->
Say a contact's name, tap the right one, and make the call.

## Full description

Nidaa helps you call someone without typing or scrolling through a long list.

Tap the microphone and say a name, or type a few letters. Nidaa shows a short list of the contacts whose names sound most like it, even when the recognizer misspells the name or the contact was saved in another script, such as "Ali Rezaei" for «علی رضایی». Tap one. If it has several numbers, choose one. On a dual-SIM Android phone, choose the SIM each time. Then the call starts.

- Say a name or type a few letters
- Screens in English, Arabic and Persian, right-to-left supported
- Speech in Persian, Arabic and English

Our promise: Nidaa never calls by itself. A call starts only when you tap a contact that shows its number, and it uses that number and that SIM. Emergency numbers and codes with * or # are not called directly; they open in your phone's own dialer.

Privacy: contacts stay in the app's memory while it is open, and are never stored or sent anywhere. Speech recognition is off until you turn it on; then your voice goes to your device's speech service (or the browser's), which may send the recording to its maker's servers. Nidaa never records, stores or sends your voice, and never gives contact names to the speech service. No account, no ads, no analytics, no tracking. The Android app has no internet permission.

Made for people who find typing or scrolling hard: older people, people with low vision, people with one hand busy. It needs you to look and tap. It is not hands-free and not for driving.

Also on the web and for Linux and macOS, using a contacts file (.vcf) you open. Calls cost what your operator charges.

## Permissions and why

- Contacts (READ_CONTACTS): to search the names you say or type. Asked after an in-app explanation, at the end of the first-run screens.
- Microphone (RECORD_AUDIO): to hear the name you say. Asked at your first tap on the microphone, and only after you turned speech on.
- Phone (CALL_PHONE): to place the call directly, with the SIM you chose, in one tap. If you refuse, the number opens in the phone's dialer and you press call there.
- Phone state (READ_PHONE_STATE): only to list the SIMs and show their names so you can choose. If you refuse, the phone chooses the SIM.
- Phone numbers (READ_PHONE_NUMBERS, Android 10 and older only): only to list the SIMs and show their names so you can choose. If you refuse, the phone chooses the SIM.
- Internet: the Android app has no internet permission.

## Data safety answers (Google Play form)

- Does the app collect or share user data? The app itself collects nothing and shares nothing. Data that is processed only on the device (contacts held in memory while the app is open) is not "collected".
- Contacts: read into memory on the device only while the app is open. Not stored, not logged, not sent anywhere, not given to the speech service.
- Voice/audio: the app never records to a file, never stores and never sends the voice. Speech recognition is off by default. If the person turns it on (after a notice), the voice goes to the device's speech service (on Android, the system recognizer, for example Google's), and that service may send the recording to its maker's servers. This is the service's own handling, not the app's.
- Saved on the device only: settings (language, appearance, speech choice, acceptance of the privacy notice and its time) and how many times each contact was called from the app, keyed by an internal contact code, never a name or number.
- Account: none. Ads: none. Analytics: none. Crash-reporting service: none. Tracking: none.
- Internet permission: none in the Android app.
- Data deletion: uninstalling the app removes the saved data. There is no server-side data to delete.
- [OWNER: confirm how to tick the Play form for the system speech service, with a lawyer's help]

## What's new in version 0.1.0

First version.
