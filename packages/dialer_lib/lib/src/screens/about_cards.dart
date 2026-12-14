import 'dart:async';

import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/project_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Who makes Nidaa and how to reach them. Values are copied, not opened:
/// the Android app has no internet permission and no link opener, and a
/// copied address works in any mail or chat app.
class AuthorCard extends StatelessWidget {
  const AuthorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final latin = Localizations.localeOf(context).languageCode == 'en';
    return _SectionCard(
      title: l10n.aboutAuthorTitle,
      children: [
        Text(l10n.aboutAuthorIntro, style: theme.textTheme.bodyMedium),
        _ValueRow(
          label: l10n.aboutContactName,
          value: latin ? ProjectInfo.authorNameLatin : ProjectInfo.authorNameFa,
          leftToRight: latin,
        ),
        _ValueRow(
          label: l10n.aboutContactEmail,
          value: ProjectInfo.authorEmail,
        ),
        _ValueRow(
          label: l10n.aboutContactTelegram,
          value: ProjectInfo.authorTelegram,
        ),
        _ValueRow(
          label: l10n.aboutContactGithub,
          value: ProjectInfo.authorGithub,
        ),
        if (ProjectInfo.authorPhone.isNotEmpty) ...[
          _ValueRow(
            label: l10n.aboutContactPhone,
            value: ProjectInfo.authorPhone,
          ),
          _Note(icon: Icons.info_outline, text: l10n.aboutPhoneNote),
        ],
        Text(l10n.aboutLicenceNote, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// The optional ways to support the project.
class SupportCard extends StatelessWidget {
  const SupportCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _SectionCard(
      title: l10n.supportTitle,
      children: [
        Text(l10n.supportIntro, style: theme.textTheme.bodyMedium),
        _Method(
          icon: Icons.credit_card,
          title: l10n.supportCardTitle,
          where: l10n.supportCardCountries,
          children: [
            _ValueRow(
              label: l10n.supportCardNumberLabel,
              value: ProjectInfo.bankCardGrouped,
              copyValue: ProjectInfo.bankCard,
            ),
          ],
        ),
        _Method(
          icon: Icons.currency_bitcoin,
          title: l10n.supportCryptoTitle,
          where: l10n.supportCryptoCountries,
          children: [
            _ValueRow(
              label: l10n.supportCryptoNetworkLabel,
              value: l10n.supportCryptoNetworkValue,
              copyable: false,
            ),
            _ValueRow(
              label: l10n.supportCryptoAddressLabel,
              value: ProjectInfo.usdtAddress,
            ),
            _Note(
              icon: Icons.warning_amber_rounded,
              text: l10n.supportCryptoWarning,
            ),
          ],
        ),
        Text(l10n.supportCheckNote, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// How to take part: report, translate, test, change the code.
class ContributeCard extends StatelessWidget {
  const ContributeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ways = [
      (Icons.bug_report_outlined, l10n.contributeWayIssues),
      (Icons.translate, l10n.contributeWayTranslate),
      (Icons.phone_android_outlined, l10n.contributeWayTest),
      (Icons.code, l10n.contributeWayCode),
    ];
    return _SectionCard(
      title: l10n.contributeTitle,
      children: [
        Text(l10n.contributeIntro, style: theme.textTheme.bodyMedium),
        for (final (icon, text) in ways) _Note(icon: icon, text: text),
        _ValueRow(
          label: l10n.contributeRepoLabel,
          value: ProjectInfo.repository,
        ),
        _ValueRow(label: l10n.contributeIssuesLabel, value: ProjectInfo.issues),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final child in children) ...[const SizedBox(height: 12), child],
        ],
      ),
    ),
  );
}

/// One way to pay, with where it can be used.
class _Method extends StatelessWidget {
  const _Method({
    required this.icon,
    required this.title,
    required this.where,
    required this.children,
  });
  final IconData icon;
  final String title;
  final String where;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              ],
            ),
            const SizedBox(height: 8),
            Text(where, style: theme.textTheme.bodySmall),
            for (final child in children) ...[const SizedBox(height: 8), child],
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}

/// A label, a value and a copy button, which copies the exact value (the
/// card number without its spaces). Addresses and numbers are shown left
/// to right in every language.
class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.copyValue,
    this.copyable = true,
    this.leftToRight = true,
  });
  final String label;
  final String value;
  final String? copyValue;
  final bool copyable;
  final bool leftToRight;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context).aboutCopied;
    await Clipboard.setData(ClipboardData(text: copyValue ?? value));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = Text(value, style: theme.textTheme.bodyLarge);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              if (leftToRight)
                Directionality(textDirection: TextDirection.ltr, child: text)
              else
                text,
            ],
          ),
        ),
        if (copyable)
          IconButton(
            tooltip: '${l10n.aboutCopy}: $label',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => unawaited(_copy(context)),
          ),
      ],
    );
  }
}
