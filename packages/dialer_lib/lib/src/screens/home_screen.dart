import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/screens/contacts_file.dart';
import 'package:dialer_lib/src/screens/settings_screen.dart';
import 'package:dialer_lib/src/state/address_book_controller.dart';
import 'package:dialer_lib/src/state/dialer_controller.dart';
import 'package:dialer_lib/src/ui/dialogs.dart';
import 'package:dialer_lib/src/ui/theme.dart';
import 'package:dialer_lib/src/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The main screen: say or type a name, pick the person, call.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  late final AppModel _model;
  late final AppLifecycleListener _lifecycle;
  bool _speechExists = true;
  String? _checkedTag;

  /// A microphone press is being handled (the system may be asking for the
  /// permission): a second press waits for it instead of asking again.
  bool _micBusy = false;

  @override
  void initState() {
    super.initState();
    _model = AppScope.of(context);
    _lifecycle = AppLifecycleListener(
      // Leaving the app closes the microphone (plan, 11).
      onInactive: _model.dialer.appPaused,
      onHide: _model.dialer.appPaused,
      onResume: () => unawaited(_model.addressBook.onResume()),
    );
    _model.dialer.addListener(_onDialer);
    _model.settings.addListener(_onSettings);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onSettings();
      unawaited(_checkSpeech());
    });
  }

  @override
  void dispose() {
    _model.dialer.removeListener(_onDialer);
    _model.settings.removeListener(_onSettings);
    _lifecycle.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Whether a speech service exists here for the language listened for.
  /// Only "none at all" hides the microphone; a missing language is said
  /// when the person tries.
  Future<void> _checkSpeech() async {
    final kind = _model.services.capabilities.speechKind;
    if (kind == SpeechKind.none) {
      if (_speechExists) setState(() => _speechExists = false);
      return;
    }
    final tag = _model.speechLanguageTag;
    if (tag == _checkedTag) return;
    _checkedTag = tag;
    SpeechAvailability answer;
    try {
      answer = await _model.services.speech.availability(tag);
    } on Object {
      answer = SpeechAvailability.unavailable;
    }
    if (!mounted) return;
    setState(() => _speechExists = answer != SpeechAvailability.unavailable);
  }

  void _onSettings() {
    if (!mounted) return;
    unawaited(_checkSpeech());
    final settings = _model.settings;
    final l10n = AppLocalizations.of(context);
    if (settings.damagedOnLoad || settings.writeFailed) {
      final text = settings.damagedOnLoad
          ? l10n.settingsDamaged
          : l10n.storageWriteFailed;
      settings.acknowledgeProblems();
      _snack(text);
    }
  }

  void _onDialer() {
    if (!mounted) return;
    final dialer = _model.dialer;
    final state = dialer.state;
    final l10n = AppLocalizations.of(context);
    // Back to the start (a call was placed, or the person went back): the
    // field empties with the list.
    if (state.phase is Idle &&
        state.lastQuery.isEmpty &&
        _search.text.isNotEmpty) {
      _search.clear();
    }
    // Speaking replaces what was typed.
    if (state.phase is Listening && _search.text.isNotEmpty) {
      _search.clear();
    }
    final notice = state.notice;
    final extra = dialer.controllerNotice;
    if (notice == null && extra == null) return;
    final texts = [
      if (notice != null) _noticeText(l10n, notice),
      if (extra == ControllerNotice.dialerMissing) l10n.noticeDialerMissing,
    ];
    dialer.acknowledgeNotice();
    texts.forEach(_snack);
  }

  void _snack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _onMic() async {
    final dialer = _model.dialer;
    if (dialer.state.phase is Listening) {
      dialer.send(const CancelPressed());
      return;
    }
    if (_micBusy) return;
    _micBusy = true;
    try {
      await _startListening();
    } finally {
      _micBusy = false;
    }
  }

  Future<void> _startListening() async {
    final dialer = _model.dialer;
    FocusScope.of(context).unfocus();
    var answer = await dialer.micPressed();
    if (!mounted) return;
    if (answer == MicAnswer.needsSpeechNotice) {
      final on = await askToTurnOnSpeech(context);
      if (!on || !mounted) return;
      answer = await dialer.micPressed();
      if (!mounted) return;
    }
    final l10n = AppLocalizations.of(context);
    switch (answer) {
      case MicAnswer.needsMicrophone:
        _snack(l10n.errorMicPermission);
      case MicAnswer.microphoneDeniedForever:
        _snack(
          l10n.errorMicPermission,
          action: SnackBarAction(
            label: l10n.openSystemSettings,
            onPressed: () =>
                unawaited(_model.services.permissions.openAppSettings()),
          ),
        );
      case MicAnswer.started ||
          MicAnswer.ignored ||
          MicAnswer.needsSpeechNotice:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_model.dialer, _model.addressBook]),
      builder: (context, _) {
        final book = _model.addressBook;
        final phase = _model.dialer.state.phase;
        final ready = book.isReady;
        // In the call steps typing is dropped and the microphone does
        // nothing, so neither is offered; after a failed call both are.
        final resting = phase is CallPhase && phase is! CallFailed;
        final showMic = ready && _speechExists && !resting;
        return PopScope(
          canPop: phase is Idle,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _model.dialer.send(const BackPressed());
          },
          child: Scaffold(
            appBar: AppBar(
              titleSpacing: 16,
              title: Row(
                children: [
                  const BrandMark(size: 32),
                  const SizedBox(width: 12),
                  Text(
                    l10n.appName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: l10n.settings,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
            floatingActionButton: showMic
                ? _MicButton(listening: phase is Listening, onPressed: _onMic)
                : null,
            body: SafeArea(
              child: ContentWidth(
                child: ready
                    ? _dialerBody(context, phase, resting: resting)
                    : _AddressBookPanel(book: book),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dialerBody(
    BuildContext context,
    DialerPhase phase, {
    required bool resting,
  }) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _search,
            readOnly: resting,
            onChanged: _model.dialer.typed,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: ListenableBuilder(
                listenable: _search,
                builder: (context, _) => _search.text.isEmpty || resting
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          _model.dialer.typed('');
                        },
                      ),
              ),
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: KeyedSubtree(
              key: ValueKey(phase.runtimeType),
              child: _phaseBody(context, phase),
            ),
          ),
        ),
      ],
    );
  }

  Widget _phaseBody(BuildContext context, DialerPhase phase) {
    final l10n = AppLocalizations.of(context);
    final caps = _model.services.capabilities;
    final dialer = _model.dialer;
    switch (phase) {
      case Idle():
        return _Scroll(
          child: MessagePanel(
            icon: Icons.record_voice_over_outlined,
            title: l10n.homeIdleTitle,
            body: [
              if (_speechExists)
                l10n.homeIdleBody
              else
                l10n.homeIdleBodyTypeOnly,
              // An Android device without a modem cannot call at all; web
              // and desktop hand the number to the system's phone link.
              if (caps.readsAddressBook && !caps.hasTelephony)
                l10n.noTelephony
              else if (!caps.canCallDirectly)
                l10n.telHandoff,
            ].join('\n\n'),
          ),
        );
      case Listening(:final partial):
        return _Scroll(
          child: Semantics(
            liveRegion: true,
            child: MessagePanel(
              icon: Icons.graphic_eq,
              title: l10n.micListening,
              body: partial.isEmpty ? null : partial,
            ),
          ),
        );
      case Matching():
        return _Scroll(
          child: Column(
            children: [
              const SizedBox(height: 32),
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.matching),
            ],
          ),
        );
      case ShowingResults():
        return _ResultsList(results: phase, onCopy: _copy);
      case NoMatch(:final heard, :final typed):
        return _Scroll(
          child: Semantics(
            liveRegion: true,
            child: MessagePanel(
              icon: Icons.person_search_outlined,
              title: typed ? l10n.noMatchTyped(heard) : l10n.noMatch(heard),
              actions: [
                if (!typed && _speechExists)
                  FilledButton.tonalIcon(
                    onPressed: _onMic,
                    icon: const Icon(Icons.mic),
                    label: Text(l10n.tryAgain),
                  ),
              ],
            ),
          ),
        );
      case ListenError(:final failure):
        return _Scroll(
          child: Semantics(
            liveRegion: true,
            child: MessagePanel(
              icon: Icons.mic_off_outlined,
              title: _failureText(l10n, failure),
              actions: [
                if (failure == ListenFailure.noPermission)
                  FilledButton(
                    onPressed: _onMic,
                    child: Text(l10n.allowMicrophone),
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: _onMic,
                    icon: const Icon(Icons.mic),
                    label: Text(l10n.tryAgain),
                  ),
              ],
            ),
          ),
        );
      case CallPhase():
        return _CallPanel(phase: phase, onSend: dialer.send, onCopy: _copy);
    }
  }

  Future<void> _copy(String number) async {
    await Clipboard.setData(ClipboardData(text: latinDigits(number)));
    if (!mounted) return;
    _snack(AppLocalizations.of(context).numberCopied);
  }
}

class _Scroll extends StatelessWidget {
  const _Scroll({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    // Room for the microphone button below.
    padding: const EdgeInsets.only(bottom: 120),
    child: child,
  );
}

/// The large microphone button: at least 72 dp, with its state in words
/// for screen readers.
class _MicButton extends StatelessWidget {
  const _MicButton({required this.listening, required this.onPressed});
  final bool listening;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: listening ? l10n.micStop : l10n.micSpeak,
      // The button's own semantics are excluded for one clear label, so
      // the tap action is given here.
      onTap: onPressed,
      excludeSemantics: true,
      child: SizedBox(
        width: 80,
        height: 80,
        child: FloatingActionButton.large(
          heroTag: null,
          tooltip: listening ? l10n.micStop : l10n.micSpeak,
          backgroundColor: listening ? scheme.tertiary : scheme.primary,
          foregroundColor: listening ? scheme.onTertiary : scheme.onPrimary,
          shape: const CircleBorder(),
          onPressed: onPressed,
          child: Icon(listening ? Icons.stop_rounded : Icons.mic, size: 36),
        ),
      ),
    );
  }
}

/// The matches, best first. A tap starts the call steps; nothing calls
/// without a tap (plan, 7).
class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results, required this.onCopy});
  final ShowingResults results;
  final void Function(String number) onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = AppScope.of(context);
    final matches = results.result.matches;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 120),
      itemCount: matches.length + (results.typed ? 0 : 1),
      itemBuilder: (context, row) {
        var i = row;
        if (!results.typed) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.heard(results.result.heard),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          i--;
        }
        final contact = matches[i].contact;
        final phones = contact.phonesPrimaryFirst;
        final first = phones.first;
        return ListTile(
          minTileHeight: 72,
          leading: ContactAvatar(contact),
          title: Text(
            contact.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          // Wraps rather than overflows with large text.
          subtitle: Wrap(
            spacing: 8,
            children: [
              PhoneNumberText(first.number),
              if (phones.length > 1)
                Text('· ${l10n.numbersCount(phones.length)}'),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (contact.starred)
                Icon(
                  Icons.star,
                  semanticLabel: l10n.starred,
                  color: starColor(Theme.of(context).brightness),
                ),
              IconButton(
                tooltip: l10n.copyNumber,
                icon: const Icon(Icons.copy_outlined),
                onPressed: () => onCopy(first.number),
              ),
            ],
          ),
          onTap: () => model.dialer.send(ContactTapped(contact.key)),
        );
      },
    );
  }
}

/// The steps after a tap: which number, which SIM, waiting, calling, or
/// "could not call". Back returns to the list.
class _CallPanel extends StatelessWidget {
  const _CallPanel({
    required this.phase,
    required this.onSend,
    required this.onCopy,
  });
  final CallPhase phase;
  final void Function(DialerEvent event) onSend;
  final void Function(String number) onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final contact = phase.contact;
    final header = ListTile(
      leading: ContactAvatar(contact),
      title: Text(contact.name, style: theme.textTheme.titleLarge),
      subtitle: phase is NumberPhase
          ? PhoneNumberText((phase as NumberPhase).phone.number)
          : null,
    );
    final body = switch (phase) {
      ChoosingNumber() => _choices(context, l10n.chooseNumberTitle, [
        for (final (i, p) in contact.phonesPrimaryFirst.indexed)
          ListTile(
            minTileHeight: 64,
            leading: const Icon(Icons.phone_outlined),
            title: PhoneNumberText(
              p.number,
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text(
              [
                phoneLabel(l10n, p),
                if (p.primary) l10n.primaryNumber,
              ].join(' · '),
            ),
            trailing: IconButton(
              tooltip: l10n.copyNumber,
              icon: const Icon(Icons.copy_outlined),
              onPressed: () => onCopy(p.number),
            ),
            onTap: () => onSend(NumberChosen(i)),
          ),
      ]),
      ChoosingSim(:final sims) => _choices(context, l10n.chooseSimTitle, [
        for (final sim in sims)
          ListTile(
            minTileHeight: 64,
            leading: Icon(
              Icons.sim_card_outlined,
              color: sim.color == null ? null : Color(sim.color!),
            ),
            title: Text(sim.label),
            subtitle: sim.slot == null ? null : Text(l10n.simSlot(sim.slot!)),
            onTap: () => onSend(SimChosen(sim.id)),
          ),
      ]),
      Calling() => _status(context, l10n.calling(contact.name), busy: true),
      CallFailed() => Column(
        children: [
          MessagePanel(
            icon: Icons.phone_disabled_outlined,
            title: l10n.callFailed,
            actions: [
              FilledButton(
                onPressed: () => onSend(const OpenInDialerPressed()),
                child: Text(l10n.openInDialer),
              ),
            ],
          ),
        ],
      ),
      Confirming() ||
      CheckingPermission() ||
      LoadingSims() => _status(context, l10n.checking, busy: true),
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const Divider(),
          body,
          if (phase is! Calling)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => onSend(const BackPressed()),
                  icon: const BackButtonIcon(),
                  label: Text(l10n.back),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _choices(BuildContext context, String title, List<Widget> tiles) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          ...tiles,
        ],
      );

  Widget _status(BuildContext context, String text, {required bool busy}) =>
      Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              if (busy) const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
}

/// Shown until the contacts are ready: the permission, the file, loading,
/// empty, or an error.
class _AddressBookPanel extends StatelessWidget {
  const _AddressBookPanel({required this.book});
  final AddressBookController book;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = AppScope.of(context);
    final caps = model.services.capabilities;
    final panel = switch (book.status) {
      AddressBookStatus.notStarted || AddressBookStatus.loading => Column(
        children: [
          const SizedBox(height: 48),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(l10n.loadingContacts),
        ],
      ),
      AddressBookStatus.needsPermission => MessagePanel(
        icon: Icons.contacts_outlined,
        title: l10n.contactsPermissionTitle,
        body: l10n.contactsPermissionBody,
        actions: [
          FilledButton(
            onPressed: () => unawaited(book.requestPermission()),
            child: Text(l10n.allowAccess),
          ),
        ],
      ),
      AddressBookStatus.deniedForever => MessagePanel(
        icon: Icons.contacts_outlined,
        title: l10n.contactsPermissionTitle,
        body: l10n.contactsDeniedForever,
        actions: [
          FilledButton(
            onPressed: () =>
                unawaited(model.services.permissions.openAppSettings()),
            child: Text(l10n.openSystemSettings),
          ),
        ],
      ),
      AddressBookStatus.needsFile ||
      AddressBookStatus.fileMissing => MessagePanel(
        icon: Icons.upload_file_outlined,
        title: l10n.importTitle,
        body: [
          if (book.status == AddressBookStatus.fileMissing)
            l10n.addressBookMissing,
          l10n.importBody,
          if (caps.remembersContactsFile)
            l10n.importRemembers
          else
            l10n.importEachTime,
        ].join('\n\n'),
        actions: [
          FilledButton.icon(
            onPressed: () => unawaited(openContactsFile(context)),
            icon: const Icon(Icons.folder_open_outlined),
            label: Text(l10n.importButton),
          ),
        ],
      ),
      AddressBookStatus.empty => MessagePanel(
        icon: Icons.person_off_outlined,
        title: l10n.contactsEmpty,
        actions: [
          if (model.services.addressBook != null)
            FilledButton(
              onPressed: () =>
                  unawaited(model.services.addressBook!.openContactsApp()),
              child: Text(l10n.openContactsApp),
            ),
          if (caps.opensContactsFile)
            FilledButton(
              onPressed: () => unawaited(openContactsFile(context)),
              child: Text(l10n.importButton),
            ),
          OutlinedButton(
            onPressed: () => unawaited(book.retry()),
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
      AddressBookStatus.error => MessagePanel(
        icon: Icons.error_outline,
        title: l10n.contactsError,
        actions: [
          FilledButton(
            onPressed: () => unawaited(book.retry()),
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
      AddressBookStatus.ready => const SizedBox.shrink(),
    };
    return SingleChildScrollView(child: panel);
  }
}

String _noticeText(AppLocalizations l10n, DialerNotice notice) =>
    switch (notice) {
      DialerNotice.contactChanged => l10n.noticeContactChanged,
      DialerNotice.specialNumber => l10n.noticeSpecialNumber,
      DialerNotice.openedInDialer => l10n.noticeOpenedInDialer,
      DialerNotice.simUnknown => l10n.noticeSimUnknown,
      DialerNotice.simGone => l10n.noticeSimGone,
      DialerNotice.noSim => l10n.noticeNoSim,
    };

String _failureText(AppLocalizations l10n, ListenFailure failure) =>
    switch (failure) {
      ListenFailure.noSpeech => l10n.errorNoSpeech,
      ListenFailure.notUnderstood => l10n.errorNotUnderstood,
      ListenFailure.network => l10n.errorNetwork,
      ListenFailure.languageUnsupported => l10n.errorLanguageUnsupported,
      ListenFailure.languageNotDownloaded => l10n.errorLanguageNotDownloaded,
      ListenFailure.busy => l10n.errorBusy,
      ListenFailure.noPermission => l10n.errorMicPermission,
      ListenFailure.unavailable => l10n.errorSpeechUnavailable,
      ListenFailure.internal => l10n.errorSpeechInternal,
    };
