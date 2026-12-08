# Manual test checklist

Fakes cannot show real SIMs, microphones or permission dialogs. Run this on
at least two dual-SIM phones from different makers and one single-SIM
phone; one of them on Android 10 or older (plan, 12). Record the phone,
Android version and result of each line in `docs/spikes/` or the release
notes.

## Android

1. Fresh install. Three intro pages; the language button works on the first
   page; nothing is asked before "Agree and continue".
2. After agreeing, the contacts explanation appears; "Allow access" shows
   the system dialog. Refuse once: the explanation stays. Refuse again (or
   "don't ask again"): "Open settings" appears and works.
3. Allow contacts: the main screen appears. Add a contact in the Contacts
   app while Nidaa is open, come back: the new name is found.
4. Tap the microphone: the speech notice appears; "Type instead" keeps it
   off; "Turn on" then asks for the microphone.
5. Say ten names of real contacts on this phone (Persian, a Finglish one,
   an Arabic one, one with "آقای"/"دکتر", one with "زنگ بزن به …"). Note how
   many were in the top five.
6. Call a one-number contact on each SIM. Check the system call log: the
   right SIM was used.
7. Call a contact with several numbers: the number list appears; the chosen
   number is called.
8. Single-SIM phone: no SIM chooser.
9. Remove or disable a SIM while the SIM chooser is open, then choose it:
   "That SIM is no longer available".
10. Refuse the phone permission: the number opens in the phone app instead.
11. A contact saved as 112/110/115 or `*123#`: it always opens in the phone
    app.
12. Incoming call while listening; turning the screen off while listening:
    the microphone indicator goes off.
13. Close and reopen; restart the phone; flight mode (speech: "needs an
    internet connection" for an online recogniser).
14. Install a newer build over this one: settings kept.
15. TalkBack: every button is announced; a call can be made without seeing
    the screen.
16. Large font and display size: nothing is cut off.
17. "Ask every time" as the default SIM and SIM unknown to the app: note
    what the system does.
18. `DIAL_ONLY=true` build: no call or phone-state permission in the system
    settings; every tap opens the phone app.

## Web (Chrome, Firefox, Safari)

1. Intro in each language; refresh keeps the choice.
2. Open a `.vcf` exported from Google Contacts and from an iPhone: the
   count is right; cards without a number are reported as skipped.
3. Cancel the file chooser: nothing breaks.
4. Speech (Chrome/Safari): notice, browser microphone prompt, a name found.
   Firefox: no microphone button.
5. Tap a contact: the system's phone-link handler opens.

## Linux and macOS

1. The file chooser opens (zenity or kdialog on Linux). Without either:
   the path box appears.
2. Restart: the same file is read again. Move the file: "moved or deleted".
3. "Forget this file" in Settings.
4. Tap a contact: `tel:` opens the phone-link app if one is set up.
