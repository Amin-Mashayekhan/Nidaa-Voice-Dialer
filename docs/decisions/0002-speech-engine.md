# 0002 — Speech: the system recogniser now, an offline engine after spike A1

**Status:** accepted for 0.1.0; to be revisited after spike A1

## Context

The plan prefers an offline engine (question B2: the owner's default is
"no, the voice should not go to Google's servers") and leaves the choice to
spike A1, which needs a real phone, recorded speech (M3) and ideally a
network inside Iran. None of that is available to the builder.

## Decision

- **Android:** the system `SpeechRecognizer`, **off by default**. The first
  tap on the microphone shows a notice that says where the voice goes
  (`speechNoticeDevice`); only "Turn on" enables it, and the acceptance is
  versioned (`currentSpeechNoticeVersion`). Typing always works.
- **Web:** the browser's Web Speech API, under the same opt-in.
- **Linux / macOS:** typing only.
- The recogniser gets the audio and a language tag only — never contact
  names (no `EXTRA_BIASING_STRINGS`; CI checks).
- `SpeechEngine` is an interface; an offline engine slots in as one more
  implementation and a new `SpeechChoice`.

## Open

- Spike A1 decides the offline engine (Vosk, sherpa-onnx, whisper.cpp) by
  the plan's rule: an offline engine that reaches 90% top-5 on quiet M3
  speech becomes the default.
- On Android 13+ the app asks the recogniser whether it supports the
  language (`checkRecognitionSupport`); older systems report it when
  listening fails.
