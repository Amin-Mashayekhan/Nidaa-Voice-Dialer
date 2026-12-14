// Each test reads as a list of steps, one `send` per line.
// ignore_for_file: cascade_invocations

import 'dart:math';

import 'package:dialer_core/dialer_core.dart';
import 'package:test/test.dart';

const direct = FlowConfig(canCallDirectly: true);
const dialOnly = FlowConfig(canCallDirectly: false);

final ali = Contact(
  key: 'ali',
  name: 'علی رضایی',
  phones: const [PhoneEntry(number: '+999 000 0001', label: PhoneLabel.mobile)],
);
final sara = Contact(
  key: 'sara',
  name: 'سارا',
  phones: const [
    PhoneEntry(number: '+999 000 0002', label: PhoneLabel.home),
    PhoneEntry(
      number: '+999 000 0003',
      label: PhoneLabel.mobile,
      primary: true,
    ),
  ],
);
final police = Contact(
  key: 'police',
  name: 'پلیس',
  phones: const [PhoneEntry(number: '110')],
);

const simA = SimCard(id: 'A', label: 'Irancell', slot: 1);
const simB = SimCard(id: 'B', label: 'Hamrah', slot: 2);

MatchResult resultOf(List<Contact> contacts) => MatchResult(
  heard: 'heard',
  matches: [for (final c in contacts) ContactMatch(c, 0.9)],
);

/// Runs events and keeps every effect.
class Run {
  Run([this.config = direct]);
  final FlowConfig config;
  DialerState state = const DialerState();
  final List<DialerEffect> effects = [];

  List<DialerEffect> send(DialerEvent e) {
    final (next, out) = DialerFlow.next(state, e, config);
    state = next;
    effects.addAll(out);
    return out;
  }

  DialerPhase get phase => state.phase;

  /// Mic, a guess, and the match answer with [contacts].
  void showResults(List<Contact> contacts) {
    send(const MicPressed());
    send(Heard(const ['x']));
    send(MatchReady(state.requestId, resultOf(contacts)));
  }

  void tapAndRefresh(
    Contact c, {
    Contact? fresh,
    Set<String> emergency = const {},
  }) {
    send(ContactTapped(c.key));
    send(ContactRefreshed(c.key, fresh ?? c, emergency: emergency));
  }
}

void main() {
  group('listening', () {
    test('mic starts one session; a second press is ignored', () {
      final r = Run();
      expect(r.send(const MicPressed()), [isA<StartListening>()]);
      expect(r.send(const MicPressed()), isEmpty);
      expect(r.phase, isA<Listening>());
    });

    test('partial text is shown; final guesses go to the matcher', () {
      final r = Run()
        ..send(const MicPressed())
        ..send(const PartialHeard('عل'));
      expect((r.phase as Listening).partial, 'عل');
      final out = r.send(Heard(const ['علی', 'عالی']));
      expect(r.phase, isA<Matching>());
      expect((out.single as RunMatch).hypotheses, ['علی', 'عالی']);
    });

    test('silence is "nothing heard"', () {
      final r = Run()
        ..send(const MicPressed())
        ..send(Heard(const ['  ']));
      expect((r.phase as ListenError).failure, ListenFailure.noSpeech);
    });

    test('each failure is shown with its kind', () {
      for (final f in ListenFailure.values) {
        final r = Run()
          ..send(const MicPressed())
          ..send(ListenFailed(f));
        expect((r.phase as ListenError).failure, f);
      }
    });

    test('cancel and leaving the app release the microphone', () {
      final r = Run()..send(const MicPressed());
      expect(r.send(const CancelPressed()), [isA<CancelListening>()]);
      r.send(const MicPressed());
      expect(r.send(const AppPaused()), [isA<CancelListening>()]);
      expect(r.phase, isA<Idle>());
      r.send(const MicPressed());
      expect(r.send(const BackPressed()), [isA<CancelListening>()]);
    });

    test('typing while listening stops listening', () {
      final r = Run()..send(const MicPressed());
      final out = r.send(const QueryTyped('ali'));
      expect(out.first, isA<CancelListening>());
      expect(out.last, isA<RunMatch>());
    });
  });

  group('matching', () {
    test('a late answer is dropped', () {
      final r = Run()
        ..send(const MicPressed())
        ..send(Heard(const ['a']));
      final old = r.state.requestId;
      r.send(const CancelPressed());
      r.send(MatchReady(old, resultOf([ali])));
      expect(r.phase, isA<Idle>());
    });

    test('no result shows what was heard', () {
      final r = Run()
        ..send(const MicPressed())
        ..send(Heard(const ['z']));
      r.send(
        MatchReady(
          r.state.requestId,
          MatchResult(heard: 'z', matches: const []),
        ),
      );
      expect((r.phase as NoMatch).heard, 'z');
    });

    test('typing keeps the old list until the new one is ready', () {
      final r = Run()..showResults([ali]);
      r.send(const QueryTyped('sa'));
      expect(r.phase, isA<ShowingResults>());
      r.send(MatchReady(r.state.requestId, resultOf([sara])));
      expect((r.phase as ShowingResults).typed, isTrue);
      expect((r.phase as ShowingResults).shows('sara'), isTrue);
      r.send(const QueryTyped(''));
      expect(r.phase, isA<Idle>());
    });

    test('typing while a search runs replaces that search', () {
      final r = Run()
        ..send(const MicPressed())
        ..send(Heard(const ['x']));
      final spoken = r.state.requestId;
      final out = r.send(const QueryTyped('sa'));
      expect((out.single as RunMatch).hypotheses, ['sa']);
      expect(r.phase, isA<Matching>());
      r.send(MatchReady(spoken, resultOf([ali])));
      expect(r.phase, isA<Matching>(), reason: 'the spoken search is old now');
      r.send(MatchReady(r.state.requestId, resultOf([sara])));
      expect((r.phase as ShowingResults).shows('sara'), isTrue);
      expect((r.phase as ShowingResults).typed, isTrue);
    });

    test('emptying the field while a search runs drops that search', () {
      final r = Run()
        ..send(const MicPressed())
        ..send(Heard(const ['x']));
      final spoken = r.state.requestId;
      expect(r.send(const QueryTyped(' ')), isEmpty);
      expect(r.phase, isA<Idle>());
      r.send(MatchReady(spoken, resultOf([ali])));
      expect(r.phase, isA<Idle>());
    });
  });

  group('the path to a call', () {
    test('one number, one SIM: no picker, the call uses that SIM', () {
      final r = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      expect(r.phase, isA<CheckingPermission>());
      r.send(const CallPermissionAnswered(granted: true));
      r.send(SimsLoaded(SimsKnown(const [simA])));
      final place = r.effects.whereType<PlaceCall>().single;
      expect(place.number, '+999 000 0001');
      expect(place.simId, 'A');
      r.send(const CallFinished(CallOutcome.placed));
      expect(r.effects.last, isA<RecordCall>());
      expect(r.phase, isA<Idle>());
    });

    test(
      'two SIMs: the picker is always shown, and the choice is checked again',
      () {
        final r = Run()
          ..showResults([ali])
          ..tapAndRefresh(ali);
        r.send(const CallPermissionAnswered(granted: true));
        r.send(SimsLoaded(SimsKnown(const [simA, simB])));
        expect(r.phase, isA<ChoosingSim>());
        expect(r.effects.whereType<PlaceCall>(), isEmpty);
        r.send(const SimChosen('B'));
        expect(r.send(const SimChosen('B')), isEmpty, reason: 'second tap');
        expect(r.effects.last, isA<LoadSims>());
        r.send(SimsLoaded(SimsKnown(const [simA, simB])));
        expect(r.effects.whereType<PlaceCall>().single.simId, 'B');
      },
    );

    test('the chosen SIM was removed: choose again', () {
      final r = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      r.send(const CallPermissionAnswered(granted: true));
      r.send(SimsLoaded(SimsKnown(const [simA, simB])));
      r.send(const SimChosen('B'));
      r.send(SimsLoaded(SimsKnown(const [simA])));
      expect(r.phase, isA<ChoosingSim>());
      expect(r.state.notice, DialerNotice.simGone);
      expect(r.effects.whereType<PlaceCall>(), isEmpty);
    });

    test('the chosen SIM can no longer be checked: the dialer asks', () {
      final r = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      r.send(const CallPermissionAnswered(granted: true));
      r.send(SimsLoaded(SimsKnown(const [simA, simB])));
      r.send(const SimChosen('A'));
      r.send(const SimsLoaded(SimsUnknown()));
      expect(r.effects.whereType<PlaceCall>(), isEmpty);
      expect(r.effects.last, isA<OpenDialer>());
    });

    test('SIMs unknown: call without choosing, with a note', () {
      final r = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      r.send(const CallPermissionAnswered(granted: true));
      r.send(const SimsLoaded(SimsUnknown()));
      expect(r.effects.whereType<PlaceCall>().single.simId, isNull);
      expect(r.state.notice, DialerNotice.simUnknown);
    });

    test('no SIM: a message, no call', () {
      final r = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      r.send(const CallPermissionAnswered(granted: true));
      r.send(SimsLoaded(SimsKnown(const [])));
      expect(r.state.notice, DialerNotice.noSim);
      expect(r.effects.whereType<PlaceCall>(), isEmpty);
    });

    test('several numbers: the primary is first and the person picks', () {
      final r = Run()
        ..showResults([sara])
        ..tapAndRefresh(sara);
      expect(r.phase, isA<ChoosingNumber>());
      expect(sara.phonesPrimaryFirst.first.number, '+999 000 0003');
      r.send(const NumberChosen(1));
      r.send(const CallPermissionAnswered(granted: true));
      r.send(SimsLoaded(SimsKnown(const [simA])));
      expect(r.effects.whereType<PlaceCall>().single.number, '+999 000 0002');
    });

    test(
      'call permission refused: the system dialer opens with the number',
      () {
        final r = Run()
          ..showResults([ali])
          ..tapAndRefresh(ali);
        r.send(const CallPermissionAnswered(granted: false));
        expect((r.effects.last as OpenDialer).number, '+999 000 0001');
        expect(r.phase, isA<ShowingResults>());
      },
    );

    test('a build without direct calls always uses the dialer', () {
      final r = Run(dialOnly)
        ..showResults([ali])
        ..tapAndRefresh(ali);
      expect(r.effects.last, isA<OpenDialer>());
      expect(r.effects.whereType<EnsureCallPermission>(), isEmpty);
    });

    test('an emergency or short number goes to the dialer, never direct', () {
      final r = Run()
        ..showResults([police])
        ..tapAndRefresh(police);
      expect(r.effects.last, isA<OpenDialer>());
      expect(r.state.notice, DialerNotice.specialNumber);
      final s = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali, emergency: {'+999 000 0001'});
      expect(s.effects.last, isA<OpenDialer>());
    });

    test("the system's emergency answer holds when the number's spacing "
        'changed after it was shown', () {
      // The system is asked about the contact as it is now; the list holds
      // it as it was. Same digits, so the call goes on - but not directly.
      final shown = Contact(
        key: 'hotline',
        name: 'اورژانس',
        phones: const [PhoneEntry(number: '10111')],
      );
      final now = Contact(
        key: 'hotline',
        name: 'اورژانس',
        phones: const [PhoneEntry(number: '10 111')],
      );
      final r = Run()
        ..showResults([shown])
        ..tapAndRefresh(shown, fresh: now, emergency: {'10 111'});
      expect(r.effects.whereType<EnsureCallPermission>(), isEmpty);
      expect(r.effects.last, isA<OpenDialer>());
      expect(r.state.notice, DialerNotice.specialNumber);
    });

    test('the contact changed between showing and tapping: match again', () {
      final edited = Contact(
        key: 'ali',
        name: 'علی رضایی',
        phones: const [PhoneEntry(number: '+999 000 9999')],
      );
      final r = Run()..showResults([ali]);
      r.send(const ContactTapped('ali'));
      r.send(ContactRefreshed('ali', edited));
      expect(r.state.notice, DialerNotice.contactChanged);
      expect(r.effects.last, isA<RunMatch>());
      final s = Run()..showResults([ali]);
      s.send(const ContactTapped('ali'));
      s.send(ContactRefreshed('ali', null));
      expect(s.state.notice, DialerNotice.contactChanged);
    });

    test('a failed call offers the dialer', () {
      final r = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      r.send(const CallPermissionAnswered(granted: true));
      r.send(SimsLoaded(SimsKnown(const [simA])));
      r.send(const CallFinished(CallOutcome.failed));
      expect(r.phase, isA<CallFailed>());
      r.send(const OpenInDialerPressed());
      expect(r.effects.last, isA<OpenDialer>());
    });

    test('a double tap on a contact reads it once', () {
      final r = Run()..showResults([ali]);
      r.send(const ContactTapped('ali'));
      r.send(const ContactTapped('ali'));
      expect(r.effects.whereType<RefreshContact>(), hasLength(1));
    });

    test('a tap on a contact that is not on screen does nothing', () {
      final r = Run()..showResults([ali]);
      expect(r.send(const ContactTapped('sara')), isEmpty);
    });

    test('back from a picker returns to the list; a call in flight stays', () {
      final r = Run()
        ..showResults([sara])
        ..tapAndRefresh(sara);
      r.send(const BackPressed());
      expect(r.phase, isA<ShowingResults>());
      final s = Run()
        ..showResults([ali])
        ..tapAndRefresh(ali);
      s.send(const CallPermissionAnswered(granted: true));
      s.send(SimsLoaded(SimsKnown(const [simA])));
      s.send(const BackPressed());
      expect(s.phase, isA<Calling>());
    });

    test('a notice is shown once', () {
      final r = Run()
        ..showResults([police])
        ..tapAndRefresh(police);
      expect(r.state.notice, isNotNull);
      r.send(const NoticeShown());
      expect(r.state.notice, isNull);
    });
  });

  group('the core promise, over random event sequences', () {
    // Every event the screen or a service can send, with values that do and
    // do not fit. The machine must never place a call that the person did
    // not pick on screen, with a number of that contact and the SIM rule.
    final contacts = [ali, sara, police];
    List<DialerEvent> pool(DialerState s) => [
      const MicPressed(),
      const CancelPressed(),
      Heard(const ['x']),
      const ListenFailed(ListenFailure.busy),
      const QueryTyped('a'),
      const QueryTyped(''),
      MatchReady(s.requestId, resultOf(contacts)),
      MatchReady(s.requestId - 1, resultOf([ali])),
      for (final c in contacts) ContactTapped(c.key),
      const ContactTapped('stranger'),
      for (final c in contacts) ContactRefreshed(c.key, c),
      ContactRefreshed('ali', null),
      // The system calls one of Sara's two numbers an emergency number.
      ContactRefreshed('sara', sara, emergency: {sara.phones.first.number}),
      const NumberChosen(0),
      const NumberChosen(1),
      const NumberChosen(5),
      const CallPermissionAnswered(granted: true),
      const CallPermissionAnswered(granted: false),
      SimsLoaded(SimsKnown(const [simA])),
      SimsLoaded(SimsKnown(const [simA, simB])),
      SimsLoaded(SimsKnown(const [])),
      const SimsLoaded(SimsUnknown()),
      const SimChosen('A'),
      const SimChosen('B'),
      const SimChosen('Z'),
      const CallFinished(CallOutcome.placed),
      const CallFinished(CallOutcome.failed),
      const OpenInDialerPressed(),
      const BackPressed(),
      const AppPaused(),
      const NoticeShown(),
    ];

    List<DialerEvent> guided(DialerState s) => switch (s.phase) {
      Idle() || NoMatch() || ListenError() => [const MicPressed()],
      Listening() => [
        Heard(const ['x']),
      ],
      Matching() => [MatchReady(s.requestId, resultOf(contacts))],
      ShowingResults() => [for (final c in contacts) ContactTapped(c.key)],
      Confirming(:final contact) => [
        ContactRefreshed(contact.key, contact),
        ContactRefreshed(contact.key, contact),
        if (contact.key == 'sara')
          ContactRefreshed('sara', sara, emergency: {sara.phones.first.number}),
      ],
      ChoosingNumber() => [const NumberChosen(0), const NumberChosen(1)],
      CheckingPermission() => [const CallPermissionAnswered(granted: true)],
      LoadingSims() => [
        SimsLoaded(SimsKnown(const [simA])),
        SimsLoaded(SimsKnown(const [simA, simB])),
        const SimsLoaded(SimsUnknown()),
      ],
      ChoosingSim() => [const SimChosen('A'), const SimChosen('B')],
      _ => const [],
    };

    test('20,000 sequences of 40 events', () {
      final random = Random(7);
      var calls = 0;
      for (var run = 0; run < 20000; run++) {
        var state = const DialerState();
        // The contact tapped while shown, until the flow leaves the path
        // to the call: a later call needs a new tap.
        String? tappedKey;
        var emergencySaid = const <String>{};
        var shownKeys = <String>{};
        String? chosenSim;
        List<SimCard>? lastSims;
        var pickerSeen = false;
        for (var step = 0; step < 40; step++) {
          // Half the time an event that fits the phase, so that the runs
          // reach the call; the other half anything at all.
          final fitting = guided(state);
          final events = fitting.isNotEmpty && random.nextBool()
              ? fitting
              : pool(state);
          final event = events[random.nextInt(events.length)];
          final before = state.phase;
          final (next, effects) = DialerFlow.next(state, event, direct);
          if (before is ShowingResults) {
            shownKeys = {for (final m in before.result.matches) m.contact.key};
          }
          if (event is ContactTapped &&
              before is ShowingResults &&
              before.shows(event.key)) {
            tappedKey = event.key;
            chosenSim = null;
            pickerSeen = false;
          }
          if (event is ContactRefreshed &&
              before is Confirming &&
              before.contact.key == event.key) {
            emergencySaid = event.emergency;
          }
          if (event is SimChosen && before is ChoosingSim) {
            chosenSim = event.simId;
          }
          if (next.phase is ChoosingSim) {
            pickerSeen = true;
            lastSims = (next.phase as ChoosingSim).sims;
          }
          for (final effect in effects.whereType<PlaceCall>()) {
            calls++;
            expect(tappedKey, isNotNull, reason: 'a call with no tap');
            expect(effect.contactKey, tappedKey);
            expect(shownKeys, contains(tappedKey));
            final contact = contacts.firstWhere((c) => c.key == tappedKey);
            expect(
              contact.phones.map((p) => p.number),
              contains(effect.number),
            );
            expect(isSpecialNumber(effect.number), isFalse);
            expect(
              emergencySaid,
              isNot(contains(effect.number)),
              reason: 'a direct call to a number the system calls emergency',
            );
            final loaded = (event as SimsLoaded).lookup;
            if (pickerSeen) {
              expect(
                effect.simId,
                chosenSim,
                reason: 'the SIM the person chose',
              );
              expect(lastSims!.map((x) => x.id), contains(effect.simId));
            } else if (loaded is SimsKnown) {
              expect(
                loaded.sims,
                hasLength(1),
                reason: 'no picker means one SIM',
              );
              expect(effect.simId, loaded.sims.single.id);
            } else {
              expect(effect.simId, isNull);
            }
          }
          if (next.phase is! CallPhase) {
            tappedKey = null;
            emergencySaid = const {};
          }
          state = next;
        }
      }
      // The sequences must reach calls, or they prove nothing.
      expect(calls, greaterThan(2000));
    });

    test('a build without direct calls never places one', () {
      final random = Random(11);
      var handedOver = 0;
      for (var run = 0; run < 5000; run++) {
        var state = const DialerState();
        for (var step = 0; step < 40; step++) {
          final fitting = guided(state);
          final events = fitting.isNotEmpty && random.nextBool()
              ? fitting
              : pool(state);
          final event = events[random.nextInt(events.length)];
          final (next, effects) = DialerFlow.next(state, event, dialOnly);
          expect(effects.whereType<PlaceCall>(), isEmpty);
          expect(effects.whereType<EnsureCallPermission>(), isEmpty);
          expect(effects.whereType<LoadSims>(), isEmpty);
          handedOver += effects.whereType<OpenDialer>().length;
          state = next;
        }
      }
      expect(handedOver, greaterThan(500));
    });
  });
}
