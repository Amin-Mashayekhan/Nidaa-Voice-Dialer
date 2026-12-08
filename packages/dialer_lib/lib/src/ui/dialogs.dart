import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:flutter/material.dart';

/// Asks before the system's speech service is used (plan, 7): says where
/// the voice goes. True when the person turned it on.
Future<bool> askToTurnOnSpeech(BuildContext context) async {
  final model = AppScope.of(context);
  final l10n = AppLocalizations.of(context);
  final body = model.services.capabilities.speechKind == SpeechKind.browser
      ? l10n.speechNoticeBrowser
      : l10n.speechNoticeDevice;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.speechNoticeTitle),
      content: SingleChildScrollView(child: Text(body)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.typeInstead),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.speechTurnOn),
        ),
      ],
    ),
  );
  if (yes ?? false) {
    model.settings.enableSystemSpeech();
    return true;
  }
  return false;
}

/// A list of choices with the current one marked. Null when dismissed.
Future<T?> chooseOne<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T current,
}) => showDialog<T>(
  context: context,
  builder: (context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final MapEntry(:key, :value) in options.entries)
        ListTile(
          title: Text(value),
          selected: key == current,
          trailing: key == current ? const Icon(Icons.check) : null,
          onTap: () => Navigator.pop(context, key),
        ),
    ],
  ),
);

/// Asks for the path of a contacts file, where no file chooser exists.
Future<String?> askForPath(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _PathDialog());

/// Owns its text controller, so it is disposed only after the dialog's
/// closing animation.
class _PathDialog extends StatefulWidget {
  const _PathDialog();

  @override
  State<_PathDialog> createState() => _PathDialogState();
}

class _PathDialogState extends State<_PathDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final path = _controller.text.trim();
    Navigator.pop(context, path.isEmpty ? null : path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.filePickerUnavailable),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.filePathLabel),
            onSubmitted: (_) => _done(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _done, child: Text(l10n.ok)),
      ],
    );
  }
}
