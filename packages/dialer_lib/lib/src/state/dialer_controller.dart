import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/state/address_book_controller.dart';
import 'package:dialer_lib/src/state/app_log.dart';
import 'package:dialer_lib/src/state/settings_controller.dart';
import 'package:flutter/foundation.dart';

/// What happened when the person pressed the microphone.
enum MicAnswer {
  /// Listening started.
  started,

  /// Speech is off: show the speech notice first.
  needsSpeechNotice,

  /// The microphone permission is missing; the screen offers to ask.
  needsMicrophone,

  /// Refused for good: only the system settings can help.
  microphoneDeniedForever,

  /// Not now (contacts not ready, or busy).
  ignored,
}

/// A message the screen shows once that the flow itself does not know.
enum ControllerNotice { dialerMissing }

/// Runs the main screen's state machine ([DialerFlow]) with the platform's
/// services: each effect becomes a service call, and each answer an event.
/// Owns the listening session and closes it on cancel, error, result,
/// leaving the app, and dispose (plan, 11).
class DialerController extends ChangeNotifier {
  DialerController({
    required this._services,
    required this._settings,
    required this._addressBook,
    required this._memory,
    required this._log,
    required this.speechLanguageTag,
    this.busyRetryDelay = const Duration(milliseconds: 700),
  }) : _config = FlowConfig(
         canCallDirectly: _services.capabilities.canCallDirectly,
       );

  final PlatformServices _services;
  final SettingsController _settings;
  final AddressBookController _addressBook;
  final CallMemoryStore _memory;
  final AppLog _log;
  final FlowConfig _config;

  /// The language to listen for, such as "fa-IR". Read at each press, so a
  /// change of settings applies at once.
  final String Function() speechLanguageTag;

  /// How long to wait before the one retry when the recogniser is busy
  /// (plan, 10).
  final Duration busyRetryDelay;

  DialerState _state = const DialerState();
  DialerState get state => _state;

  ControllerNotice? controllerNotice;

  // Cancelled in _stopListening, which dispose calls.
  // ignore: cancel_subscriptions
  StreamSubscription<SpeechEvent>? _listening;
  Timer? _retry;
  bool _retried = false;
  bool _disposed = false;

  RunMatch? _pendingMatch;
  bool _matching = false;

  /// Sends [event] through the state machine and runs what it asks for.
  void send(DialerEvent event) {
    if (_disposed) return;
    final (next, effects) = DialerFlow.next(_state, event, _config);
    final changed = !identical(next, _state);
    _state = next;
    if (changed) notifyListeners();
    effects.forEach(_run);
  }

  /// The microphone button. Checks what the flow cannot know: whether
  /// speech is on and the microphone allowed.
  Future<MicAnswer> micPressed() async {
    if (!_addressBook.isReady) return MicAnswer.ignored;
    if (_state.phase is Listening) return MicAnswer.ignored;
    if (!_settings.settings.systemSpeechAllowed) {
      return MicAnswer.needsSpeechNotice;
    }
    if (_services.capabilities.hasPermissions) {
      final state = await _services.permissions.status(
        AppPermission.microphone,
      );
      if (state == PermissionState.deniedForever) {
        return MicAnswer.microphoneDeniedForever;
      }
      if (state == PermissionState.denied) {
        // The tap on the microphone is the moment the reason is clear
        // (plan, 9): ask now.
        final asked = await _services.permissions.request(
          AppPermission.microphone,
        );
        if (asked == PermissionState.deniedForever) {
          return MicAnswer.microphoneDeniedForever;
        }
        if (asked != PermissionState.granted) return MicAnswer.needsMicrophone;
      }
    }
    _retried = false;
    send(const MicPressed());
    return MicAnswer.started;
  }

  void typed(String text) => send(QueryTyped(text));

  void appPaused() => send(const AppPaused());

  void acknowledgeNotice() {
    if (_state.notice != null) send(const NoticeShown());
    if (controllerNotice != null) {
      controllerNotice = null;
      notifyListeners();
    }
  }

  void _run(DialerEffect effect) {
    switch (effect) {
      case StartListening():
        _startListening();
      case CancelListening():
        _stopListening();
      case RunMatch():
        _queueMatch(effect);
      case RefreshContact(:final key):
        unawaited(_refresh(key));
      case EnsureCallPermission():
        unawaited(_ensureCallPermission());
      case LoadSims():
        unawaited(_loadSims());
      case PlaceCall(:final number, :final simId):
        unawaited(_place(number, simId));
      case OpenDialer(:final number):
        unawaited(_openDialer(number));
      case RecordCall(:final contactKey):
        _memory.recordCall(contactKey);
    }
  }

  // ------------------------------------------------------------ speech

  void _startListening() {
    _stopListening();
    final stream = _services.speech.listen(speechLanguageTag());
    _listening = stream.listen(
      (event) {
        switch (event) {
          case SpeechStarted():
            break;
          case SpeechPartial(:final text):
            send(PartialHeard(text));
          case SpeechFinal(:final hypotheses):
            _listening = null;
            send(Heard(hypotheses));
          case SpeechFailed(:final failure):
            _listening = null;
            _failed(failure);
        }
      },
      onError: (Object e) {
        _log.warn('speech stream error: ${e.runtimeType}');
        _listening = null;
        send(const ListenFailed(ListenFailure.internal));
      },
      onDone: () {
        // Ended without an answer: count it as silence.
        if (_listening != null) {
          _listening = null;
          send(const ListenFailed(ListenFailure.noSpeech));
        }
      },
    );
  }

  void _failed(ListenFailure failure) {
    _log.info('listening failed: ${failure.name}');
    if (failure == ListenFailure.busy && !_retried) {
      // Plan, 10: one retry after a short pause, then the message.
      _retried = true;
      _retry = Timer(busyRetryDelay, () {
        if (_state.phase is Listening) _startListening();
      });
      return;
    }
    send(ListenFailed(failure));
  }

  void _stopListening() {
    _retry?.cancel();
    final active = _listening;
    _listening = null;
    if (active != null) {
      unawaited(active.cancel());
      unawaited(_services.speech.cancel());
    }
  }

  // ------------------------------------------------------------- match

  /// One search at a time. A newer request replaces one that waits; the
  /// flow drops any answer that is not for its latest request.
  void _queueMatch(RunMatch request) {
    if (_matching) {
      _pendingMatch = request;
      return;
    }
    unawaited(_match(request));
  }

  Future<void> _match(RunMatch request) async {
    _matching = true;
    MatchResult result;
    try {
      result = await _addressBook.worker.match(
        request.hypotheses,
        typed: request.typed,
        callCounts: _memory.counts,
      );
    } on Object catch (e) {
      _log.warn('match failed: ${e.runtimeType}');
      result = MatchResult(heard: request.hypotheses.first, matches: const []);
    }
    _matching = false;
    send(MatchReady(request.requestId, result));
    final pending = _pendingMatch;
    _pendingMatch = null;
    if (pending != null && pending.requestId == _state.requestId) {
      unawaited(_match(pending));
    }
  }

  // ------------------------------------------------------------- calls

  Future<void> _refresh(String key) async {
    Contact? fresh;
    var emergency = <String>{};
    try {
      fresh = await _addressBook.lookup(key);
      if (fresh != null) {
        emergency = await _services.calls.emergencyAmong([
          for (final p in fresh.phones) p.number,
        ]);
      }
    } on Object catch (e) {
      _log.warn('contact reread failed: ${e.runtimeType}');
      fresh = null;
    }
    send(ContactRefreshed(key, fresh, emergency: emergency));
  }

  Future<void> _ensureCallPermission() async {
    var granted = false;
    try {
      final state = await _services.permissions.status(AppPermission.phone);
      if (state == PermissionState.granted) {
        granted = true;
      } else if (state == PermissionState.denied) {
        // The tap on a contact is the moment the reason is clear.
        granted =
            await _services.permissions.request(AppPermission.phone) ==
            PermissionState.granted;
      }
    } on Object catch (e) {
      _log.warn('call permission check failed: ${e.runtimeType}');
    }
    send(CallPermissionAnswered(granted: granted));
  }

  Future<void> _loadSims() async {
    SimLookup lookup;
    try {
      lookup = _services.capabilities.choosesSim
          ? await _services.sims.sims()
          : const SimsUnknown();
    } on Object catch (e) {
      _log.warn('sim list failed: ${e.runtimeType}');
      lookup = const SimsUnknown();
    }
    send(SimsLoaded(lookup));
  }

  Future<void> _place(String number, String? simId) async {
    CallOutcome outcome;
    try {
      outcome = await _services.calls.placeCall(number, simId: simId);
    } on Object catch (e) {
      _log.warn('place call failed: ${e.runtimeType}');
      outcome = CallOutcome.failed;
    }
    _log.info('call: ${outcome.name}${simId == null ? ', system SIM' : ''}');
    send(CallFinished(outcome));
  }

  Future<void> _openDialer(String number) async {
    var opened = false;
    try {
      opened = await _services.calls.openDialer(number);
    } on Object catch (e) {
      _log.warn('open dialer failed: ${e.runtimeType}');
    }
    if (!opened && !_disposed) {
      controllerNotice = ControllerNotice.dialerMissing;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _stopListening();
    _disposed = true;
    super.dispose();
  }
}
