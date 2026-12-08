import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/ui/widgets.dart';
import 'package:flutter/material.dart';

/// The full privacy notice, in the app's language, readable before and
/// after agreeing. The store's privacy policy (docs/legal) says the same
/// at more length.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = AppScope.of(context);
    final readsDevice = model.services.capabilities.readsAddressBook;
    final theme = Theme.of(context);
    final sections = [
      (l10n.privacyContactsHeading, l10n.privacyContactsBody),
      (l10n.privacyVoiceHeading, l10n.privacyVoiceBody),
      (l10n.privacyCallsHeading, l10n.privacyCallsBody),
      (
        l10n.privacyNetworkHeading,
        readsDevice ? l10n.privacyNetworkDevice : l10n.privacyNetworkWeb,
      ),
      (l10n.privacyStorageHeading, l10n.privacyStorageBody),
      (l10n.privacyQuestionsHeading, l10n.privacyQuestionsBody),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(l10n.privacyIntro, style: theme.textTheme.bodyLarge),
            for (final (heading, body) in sections) ...[
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(heading, style: theme.textTheme.titleMedium),
              ),
              const SizedBox(height: 8),
              Text(body, style: theme.textTheme.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
