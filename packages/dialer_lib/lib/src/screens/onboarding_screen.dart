import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/screens/privacy_screen.dart';
import 'package:dialer_lib/src/ui/widgets.dart';
import 'package:flutter/material.dart';

/// Three short pages before anything is read: what the app does, that only
/// the person places a call, and what happens to the contacts. Nothing is
/// read and no permission is asked until "agree" on the last page.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _pages = 3;
  final _controller = PageController();
  int _page = 0;
  bool _accepting = false;

  /// A page is turning: taps on the buttons are ignored until it rests, so
  /// a double tap on "continue" cannot reach "agree" on the next page.
  bool _turning = false;
  Timer? _rest;

  /// How long the buttons stay still after a page turn without animation.
  static const Duration _restAfterJump = Duration(milliseconds: 400);
  static const Duration _turnDuration = Duration(milliseconds: 280);

  @override
  void dispose() {
    _rest?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (_turning) return;
    setState(() {
      _page = page;
      _turning = true;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
      _rest?.cancel();
      _rest = Timer(_restAfterJump, _rested);
    } else {
      unawaited(
        _controller
            .animateToPage(
              page,
              duration: _turnDuration,
              curve: Curves.easeOutCubic,
            )
            .whenComplete(_rested),
      );
    }
  }

  void _rested() {
    if (mounted) setState(() => _turning = false);
  }

  Future<void> _accept() async {
    if (_accepting || _turning) return;
    setState(() => _accepting = true);
    await AppScope.of(context).acceptPrivacy();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = AppScope.of(context);
    final caps = model.services.capabilities;
    final fromFile = caps.opensContactsFile;
    // Where no speech service can exist, the introduction speaks of typing.
    final typing = caps.speechKind == SpeechKind.none;
    final last = _page == _pages - 1;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _go(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: ContentWidth(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.onbStep(_page + 1, _pages),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const _LanguageButton(),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (p) => setState(() => _page = p),
                    children: [
                      _Page(
                        top: const BrandMark(size: 112),
                        title: typing
                            ? l10n.onbWelcomeTitleTyping
                            : l10n.onbWelcomeTitle,
                        body: typing
                            ? l10n.onbWelcomeBodyTyping
                            : l10n.onbWelcomeBody,
                      ),
                      _Page(
                        top: const _PageIcon(Icons.touch_app_outlined),
                        title: l10n.onbPromiseTitle,
                        body: l10n.onbPromiseBody,
                      ),
                      _Page(
                        top: const _PageIcon(Icons.lock_outline),
                        title: l10n.onbPrivacyTitle,
                        body: fromFile
                            ? l10n.onbPrivacyBodyFile
                            : l10n.onbPrivacyBodyDevice,
                        extra: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const PrivacyScreen(),
                            ),
                          ),
                          child: Text(l10n.onbReadPrivacy),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  // Stacks the buttons when long text leaves no room.
                  child: OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowSpacing: 8,
                    children: [
                      if (_page > 0)
                        TextButton(
                          onPressed: () => _go(_page - 1),
                          child: Text(l10n.back),
                        )
                      else
                        const SizedBox.shrink(),
                      FilledButton(
                        onPressed: _accepting
                            ? null
                            : last
                            ? _accept
                            : () => _go(_page + 1),
                        child: Text(last ? l10n.onbAgree : l10n.continueLabel),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.top,
    required this.title,
    required this.body,
    this.extra,
  });
  final Widget top;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          top,
          const SizedBox(height: 32),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            body,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          if (extra != null) ...[const SizedBox(height: 12), extra!],
        ],
      ),
    );
  }
}

class _PageIcon extends StatelessWidget {
  const _PageIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 56, color: scheme.onPrimaryContainer),
      ),
    );
  }
}

/// The language choice, reachable before anything else (plan, 6).
class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppScope.of(context).settings;
    final names = languageNames(l10n);
    return PopupMenuButton<AppLanguage>(
      tooltip: l10n.languageLabel,
      initialValue: settings.settings.language,
      onSelected: settings.setLanguage,
      itemBuilder: (_) => [
        for (final MapEntry(:key, :value) in names.entries)
          PopupMenuItem(value: key, child: Text(value)),
      ],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language),
            const SizedBox(width: 8),
            Text(l10n.languageLabel),
          ],
        ),
      ),
    );
  }
}

/// Each language in its own script, so a person who cannot read the
/// current one still finds theirs.
Map<AppLanguage, String> languageNames(AppLocalizations l10n) => {
  AppLanguage.system: l10n.languageSystem,
  AppLanguage.fa: 'فارسی',
  AppLanguage.ar: 'العربية',
  AppLanguage.en: 'English',
};
