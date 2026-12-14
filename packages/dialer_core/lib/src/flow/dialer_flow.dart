/// The main screen as a pure state machine (plan, 11, "data flow").
///
/// The screen sends events; [DialerFlow.next] returns the new state and the
/// effects to run; the controller in the library runs them with the
/// platform's services and feeds their answers back as events. Nothing here
/// waits, reads a clock or touches the system, so every row of the plan's
/// "unhappy paths" table is a unit test, and the core promise is a
/// property test over random event sequences.
///
/// The core promise: a call is placed only after the person tapped a
/// contact that was on screen, with a number of that contact, and with the
/// one SIM there is or the SIM the person chose (checked again just before
/// the call). There is no path from what was heard to a call without taps.
library;

import 'package:dialer_core/src/calls/phone_number.dart';
import 'package:dialer_core/src/calls/sim.dart';
import 'package:dialer_core/src/contacts/contact.dart';
import 'package:dialer_core/src/matching/matcher.dart';
import 'package:meta/meta.dart';

// ------------------------------------------------------------------ inputs

/// Why listening ended without words.
enum ListenFailure {
  /// Nothing was said.
  noSpeech,

  /// Something was said but not understood.
  notUnderstood,

  /// The recogniser needs the network and has none, or timed out.
  network,

  /// The recogniser does not know the language.
  languageUnsupported,

  /// The language is known but its data is not on the device.
  languageNotDownloaded,

  /// The recogniser is busy with someone else.
  busy,

  /// The microphone permission is missing.
  noPermission,

  /// No recogniser at all.
  unavailable,

  /// Anything else.
  internal,
}

/// How an attempt to place a call ended.
enum CallOutcome {
  /// The system took the call.
  placed,

  /// The system refused or failed.
  failed,

  /// The call permission was withdrawn in the meantime.
  permissionMissing,
}

/// A one-time message to show the person.
enum DialerNotice {
  /// The contact was edited or deleted between showing and tapping.
  contactChanged,

  /// An emergency number or a code with * or #: handed to the dialer.
  specialNumber,

  /// No permission to call directly: the number was handed to the dialer.
  openedInDialer,

  /// The SIMs could not be listed: the system chooses.
  simUnknown,

  /// The chosen SIM is gone: choose again.
  simGone,

  /// No SIM can place a call.
  noSim,
}

/// What the platform can do, as far as the flow needs it.
@immutable
class FlowConfig {
  const FlowConfig({required this.canCallDirectly});

  /// Whether this build and device can place a call itself (Android with
  /// the call permission declared). Otherwise every call goes through the
  /// system's dialer or "tel:" handler, where the person confirms again.
  final bool canCallDirectly;
}

// ------------------------------------------------------------------ events

@immutable
sealed class DialerEvent {
  const DialerEvent();
}

final class MicPressed extends DialerEvent {
  const MicPressed();
}

final class CancelPressed extends DialerEvent {
  const CancelPressed();
}

final class PartialHeard extends DialerEvent {
  const PartialHeard(this.text);
  final String text;
}

/// The recogniser's final guesses, best first.
final class Heard extends DialerEvent {
  Heard(List<String> hypotheses) : hypotheses = List.unmodifiable(hypotheses);
  final List<String> hypotheses;
}

final class ListenFailed extends DialerEvent {
  const ListenFailed(this.failure);
  final ListenFailure failure;
}

final class QueryTyped extends DialerEvent {
  const QueryTyped(this.text);
  final String text;
}

final class MatchReady extends DialerEvent {
  const MatchReady(this.requestId, this.result);
  final int requestId;
  final MatchResult result;
}

final class ContactTapped extends DialerEvent {
  const ContactTapped(this.key);
  final String key;
}

/// The contact as the address book holds it now ([contact] is null when it
/// is gone), and which of its numbers the system calls emergency numbers.
final class ContactRefreshed extends DialerEvent {
  ContactRefreshed(this.key, this.contact, {Set<String> emergency = const {}})
    : emergency = Set.unmodifiable(emergency);
  final String key;
  final Contact? contact;
  final Set<String> emergency;
}

/// The index into [Contact.phonesPrimaryFirst] of the number chosen.
final class NumberChosen extends DialerEvent {
  const NumberChosen(this.index);
  final int index;
}

final class CallPermissionAnswered extends DialerEvent {
  const CallPermissionAnswered({required this.granted});
  final bool granted;
}

final class SimsLoaded extends DialerEvent {
  const SimsLoaded(this.lookup);
  final SimLookup lookup;
}

final class SimChosen extends DialerEvent {
  const SimChosen(this.simId);
  final String simId;
}

final class CallFinished extends DialerEvent {
  const CallFinished(this.outcome);
  final CallOutcome outcome;
}

final class OpenInDialerPressed extends DialerEvent {
  const OpenInDialerPressed();
}

final class BackPressed extends DialerEvent {
  const BackPressed();
}

/// The app left the screen (a call came in, the person switched apps).
final class AppPaused extends DialerEvent {
  const AppPaused();
}

final class NoticeShown extends DialerEvent {
  const NoticeShown();
}

// ----------------------------------------------------------------- effects

@immutable
sealed class DialerEffect {
  const DialerEffect();
}

final class StartListening extends DialerEffect {
  const StartListening();
}

final class CancelListening extends DialerEffect {
  const CancelListening();
}

final class RunMatch extends DialerEffect {
  RunMatch(this.requestId, List<String> hypotheses, {required this.typed})
    : hypotheses = List.unmodifiable(hypotheses);
  final int requestId;
  final List<String> hypotheses;
  final bool typed;
}

/// Read the contact again by its key, with its emergency numbers.
final class RefreshContact extends DialerEffect {
  const RefreshContact(this.key);
  final String key;
}

/// Ask for the call permission if it is not held, then answer with
/// [CallPermissionAnswered].
final class EnsureCallPermission extends DialerEffect {
  const EnsureCallPermission();
}

final class LoadSims extends DialerEffect {
  const LoadSims();
}

/// Place the call. [simId] null means: let the system choose.
final class PlaceCall extends DialerEffect {
  const PlaceCall({
    required this.number,
    required this.simId,
    required this.contactKey,
  });
  final String number;
  final String? simId;
  final String contactKey;
}

/// Hand the number to the system's dialer, where the person presses call.
final class OpenDialer extends DialerEffect {
  const OpenDialer(this.number);
  final String number;
}

/// Count one call to this contact, for ranking ties.
final class RecordCall extends DialerEffect {
  const RecordCall(this.contactKey);
  final String contactKey;
}

// ------------------------------------------------------------------ phases

@immutable
sealed class DialerPhase {
  const DialerPhase();
}

/// Waiting for the person.
final class Idle extends DialerPhase {
  const Idle();
}

final class Listening extends DialerPhase {
  const Listening(this.partial);
  final String partial;
}

/// Waiting for the matcher.
final class Matching extends DialerPhase {
  const Matching();
}

final class ShowingResults extends DialerPhase {
  const ShowingResults(this.result, {required this.typed});
  final MatchResult result;
  final bool typed;

  bool shows(String key) => result.matches.any((m) => m.contact.key == key);
}

final class NoMatch extends DialerPhase {
  const NoMatch(this.heard, {required this.typed});
  final String heard;
  final bool typed;
}

final class ListenError extends DialerPhase {
  const ListenError(this.failure);
  final ListenFailure failure;
}

/// The phases between a tap on a contact and the call. Each keeps the list
/// to go back to, the contact as it was shown, and its emergency numbers.
sealed class CallPhase extends DialerPhase {
  const CallPhase(this.results, this.contact);
  final ShowingResults results;
  final Contact contact;
}

/// Reading the contact again before going on.
final class Confirming extends CallPhase {
  const Confirming(super.results, super.contact);
}

final class ChoosingNumber extends CallPhase {
  const ChoosingNumber(super.results, super.contact, this.emergency);
  final Set<String> emergency;
}

/// A call phase that has its number.
sealed class NumberPhase extends CallPhase {
  const NumberPhase(super.results, super.contact, this.phone);
  final PhoneEntry phone;
}

final class CheckingPermission extends NumberPhase {
  const CheckingPermission(super.results, super.contact, super.phone);
}

/// Reading the SIMs. With [chosenSimId], to check that the chosen one is
/// still there.
final class LoadingSims extends NumberPhase {
  const LoadingSims(
    super.results,
    super.contact,
    super.phone, {
    this.chosenSimId,
  });
  final String? chosenSimId;
}

final class ChoosingSim extends NumberPhase {
  ChoosingSim(super.results, super.contact, super.phone, List<SimCard> sims)
    : sims = List.unmodifiable(sims);
  final List<SimCard> sims;
}

final class Calling extends NumberPhase {
  const Calling(super.results, super.contact, super.phone, this.sim);
  final SimCard? sim;
}

final class CallFailed extends NumberPhase {
  const CallFailed(super.results, super.contact, super.phone);
}

// ------------------------------------------------------------------- state

/// The whole state of the main screen.
@immutable
class DialerState {
  const DialerState({
    this.phase = const Idle(),
    this.requestId = 0,
    this.lastQuery = const [],
    this.lastQueryTyped = false,
    this.notice,
  });

  final DialerPhase phase;

  /// The id of the last match asked for. An answer with another id is late
  /// and dropped.
  final int requestId;

  /// What was last matched, to match again when a contact changed.
  final List<String> lastQuery;
  final bool lastQueryTyped;

  /// A message to show once.
  final DialerNotice? notice;

  DialerState copyWith({
    DialerPhase? phase,
    int? requestId,
    List<String>? lastQuery,
    bool? lastQueryTyped,
    DialerNotice? notice,
    bool clearNotice = false,
  }) => DialerState(
    phase: phase ?? this.phase,
    requestId: requestId ?? this.requestId,
    lastQuery: lastQuery ?? this.lastQuery,
    lastQueryTyped: lastQueryTyped ?? this.lastQueryTyped,
    notice: clearNotice ? null : (notice ?? this.notice),
  );
}

/// A state and the effects that lead out of it.
typedef Step = (DialerState, List<DialerEffect>);

// ----------------------------------------------------------------- machine

abstract final class DialerFlow {
  /// The state after [event], and what to do. Events that do not fit the
  /// current phase change nothing: a second tap, a late answer.
  static Step next(DialerState s, DialerEvent event, FlowConfig config) {
    final phase = s.phase;
    switch (event) {
      case MicPressed():
        if (!_accepting(phase)) return (s, const []);
        return (
          s.copyWith(phase: const Listening(''), requestId: s.requestId + 1),
          const [StartListening()],
        );

      case CancelPressed():
        if (phase is Listening) {
          return (s.copyWith(phase: const Idle()), const [CancelListening()]);
        }
        if (phase is Matching) {
          return (
            s.copyWith(phase: const Idle(), requestId: s.requestId + 1),
            const [],
          );
        }
        return (s, const []);

      case PartialHeard(:final text):
        if (phase is! Listening) return (s, const []);
        return (s.copyWith(phase: Listening(text)), const []);

      case Heard(:final hypotheses):
        if (phase is! Listening) return (s, const []);
        final said = hypotheses.where((h) => h.trim().isNotEmpty).toList();
        if (said.isEmpty) {
          return (
            s.copyWith(phase: const ListenError(ListenFailure.noSpeech)),
            const [],
          );
        }
        return _match(s, said, typed: false);

      case ListenFailed(:final failure):
        if (phase is! Listening) return (s, const []);
        return (s.copyWith(phase: ListenError(failure)), const []);

      case QueryTyped(:final text):
        // Also while a search runs: the field has changed, and the answer
        // that is on its way is for text the person no longer sees.
        if (!_accepting(phase) && phase is! Listening && phase is! Matching) {
          return (s, const []);
        }
        final cancel = phase is Listening
            ? const [CancelListening()]
            : const <DialerEffect>[];
        if (text.trim().isEmpty) {
          return (
            s.copyWith(
              phase: const Idle(),
              requestId: s.requestId + 1,
              lastQuery: const [],
            ),
            cancel,
          );
        }
        final (next, effects) = _match(
          s,
          [text],
          typed: true,
          keepPhase: phase is! Listening,
        );
        return (next, [...cancel, ...effects]);

      case MatchReady(:final requestId, :final result):
        if (requestId != s.requestId) return (s, const []);
        if (phase is! Matching && !_accepting(phase)) return (s, const []);
        final typed = s.lastQueryTyped;
        return (
          s.copyWith(
            phase: result.isEmpty
                ? NoMatch(result.heard, typed: typed)
                : ShowingResults(result, typed: typed),
          ),
          const [],
        );

      case ContactTapped(:final key):
        if (phase is! ShowingResults || !phase.shows(key)) return (s, const []);
        final shown = phase.result.matches
            .firstWhere((m) => m.contact.key == key)
            .contact;
        return (
          s.copyWith(phase: Confirming(phase, shown)),
          [RefreshContact(key)],
        );

      case ContactRefreshed(:final key, :final contact, :final emergency):
        if (phase is! Confirming || phase.contact.key != key) {
          return (s, const []);
        }
        if (contact == null || !_sameNumbers(contact, phase.contact)) {
          final (next, effects) = _match(
            s,
            s.lastQuery,
            typed: s.lastQueryTyped,
          );
          return (next.copyWith(notice: DialerNotice.contactChanged), effects);
        }
        final phones = phase.contact.phonesPrimaryFirst;
        if (phones.length == 1) {
          return _withNumber(
            s,
            phase.results,
            phase.contact,
            phones.single,
            emergency,
            config,
          );
        }
        return (
          s.copyWith(
            phase: ChoosingNumber(phase.results, phase.contact, emergency),
          ),
          const [],
        );

      case NumberChosen(:final index):
        if (phase is! ChoosingNumber) return (s, const []);
        final phones = phase.contact.phonesPrimaryFirst;
        if (index < 0 || index >= phones.length) return (s, const []);
        return _withNumber(
          s,
          phase.results,
          phase.contact,
          phones[index],
          phase.emergency,
          config,
        );

      case CallPermissionAnswered(:final granted):
        if (phase is! CheckingPermission) return (s, const []);
        if (!granted) {
          return (
            s.copyWith(
              phase: phase.results,
              notice: DialerNotice.openedInDialer,
            ),
            [OpenDialer(phase.phone.number)],
          );
        }
        return (
          s.copyWith(
            phase: LoadingSims(phase.results, phase.contact, phase.phone),
          ),
          const [LoadSims()],
        );

      case SimsLoaded(:final lookup):
        if (phase is! LoadingSims) return (s, const []);
        return _withSims(s, phase, lookup);

      case SimChosen(:final simId):
        if (phase is! ChoosingSim || !phase.sims.any((x) => x.id == simId)) {
          return (s, const []);
        }
        return (
          s.copyWith(
            phase: LoadingSims(
              phase.results,
              phase.contact,
              phase.phone,
              chosenSimId: simId,
            ),
          ),
          const [LoadSims()],
        );

      case CallFinished(:final outcome):
        if (phase is! Calling) return (s, const []);
        switch (outcome) {
          case CallOutcome.placed:
            return (
              s.copyWith(phase: const Idle(), lastQuery: const []),
              [RecordCall(phase.contact.key)],
            );
          case CallOutcome.failed:
            return (
              s.copyWith(
                phase: CallFailed(phase.results, phase.contact, phase.phone),
              ),
              const [],
            );
          case CallOutcome.permissionMissing:
            return (
              s.copyWith(
                phase: phase.results,
                notice: DialerNotice.openedInDialer,
              ),
              [OpenDialer(phase.phone.number)],
            );
        }

      case OpenInDialerPressed():
        if (phase is! CallFailed) return (s, const []);
        return (
          s.copyWith(phase: phase.results),
          [OpenDialer(phase.phone.number)],
        );

      case BackPressed():
        return switch (phase) {
          Listening() => (
            s.copyWith(phase: const Idle()),
            const [CancelListening()],
          ),
          // A call in flight is the system's now; going back changes nothing.
          Calling() => (s, const []),
          CallPhase(:final results) => (s.copyWith(phase: results), const []),
          ShowingResults() || NoMatch() || ListenError() || Matching() => (
            s.copyWith(
              phase: const Idle(),
              requestId: s.requestId + 1,
              lastQuery: const [],
            ),
            const [],
          ),
          Idle() => (s, const []),
        };

      case AppPaused():
        if (phase is Listening) {
          return (s.copyWith(phase: const Idle()), const [CancelListening()]);
        }
        return (s, const []);

      case NoticeShown():
        return (s.copyWith(clearNotice: true), const []);
    }
  }

  /// Phases in which the person may start a new search.
  static bool _accepting(DialerPhase phase) =>
      phase is Idle ||
      phase is ShowingResults ||
      phase is NoMatch ||
      phase is ListenError ||
      phase is CallFailed;

  static Step _match(
    DialerState s,
    List<String> hypotheses, {
    required bool typed,
    bool keepPhase = false,
  }) {
    final id = s.requestId + 1;
    if (hypotheses.isEmpty) {
      return (s.copyWith(phase: const Idle(), requestId: id), const []);
    }
    return (
      s.copyWith(
        // While typing, the old list stays until the new one is ready.
        phase: keepPhase && s.phase is! CallFailed ? s.phase : const Matching(),
        requestId: id,
        lastQuery: hypotheses,
        lastQueryTyped: typed,
      ),
      [RunMatch(id, hypotheses, typed: typed)],
    );
  }

  static bool _sameNumbers(Contact fresh, Contact shown) {
    if (fresh.phones.length != shown.phones.length) return false;
    for (final p in shown.phones) {
      if (!fresh.phones.any(
        (f) => dialableDigits(f.number) == dialableDigits(p.number),
      )) {
        return false;
      }
    }
    return true;
  }

  static Step _withNumber(
    DialerState s,
    ShowingResults results,
    Contact contact,
    PhoneEntry phone,
    Set<String> emergency,
    FlowConfig config,
  ) {
    // The system was asked about the contact as it is now, the number here
    // is the one that was shown: the same digits, perhaps spaced otherwise.
    final digits = dialableDigits(phone.number);
    final special = isSpecialNumber(
      phone.number,
      platformSaysEmergency: emergency.any((e) => dialableDigits(e) == digits),
    );
    if (special) {
      return (
        s.copyWith(phase: results, notice: DialerNotice.specialNumber),
        [OpenDialer(phone.number)],
      );
    }
    if (!config.canCallDirectly) {
      return (s.copyWith(phase: results), [OpenDialer(phone.number)]);
    }
    return (
      s.copyWith(phase: CheckingPermission(results, contact, phone)),
      const [EnsureCallPermission()],
    );
  }

  static Step _withSims(DialerState s, LoadingSims phase, SimLookup lookup) {
    final chosen = phase.chosenSimId;
    PlaceCall place(SimCard? sim) => PlaceCall(
      number: phase.phone.number,
      simId: sim?.id,
      contactKey: phase.contact.key,
    );
    Step calling(SimCard? sim, {DialerNotice? notice}) => (
      s.copyWith(
        phase: Calling(phase.results, phase.contact, phase.phone, sim),
        notice: notice,
      ),
      [place(sim)],
    );

    switch (lookup) {
      case SimsUnknown():
        if (chosen != null) {
          // The person chose a SIM and the app can no longer check it.
          // Calling without one might use the other SIM: the dialer asks.
          return (
            s.copyWith(phase: phase.results, notice: DialerNotice.simGone),
            [OpenDialer(phase.phone.number)],
          );
        }
        return calling(null, notice: DialerNotice.simUnknown);
      case SimsKnown(:final sims):
        if (sims.isEmpty) {
          return (
            s.copyWith(phase: phase.results, notice: DialerNotice.noSim),
            const [],
          );
        }
        if (chosen != null) {
          final still = sims.where((x) => x.id == chosen);
          if (still.isNotEmpty) return calling(still.first);
          return (
            s.copyWith(
              phase: ChoosingSim(
                phase.results,
                phase.contact,
                phase.phone,
                sims,
              ),
              notice: DialerNotice.simGone,
            ),
            const [],
          );
        }
        if (sims.length == 1) return calling(sims.single);
        return (
          s.copyWith(
            phase: ChoosingSim(phase.results, phase.contact, phase.phone, sims),
          ),
          const [],
        );
    }
  }
}
