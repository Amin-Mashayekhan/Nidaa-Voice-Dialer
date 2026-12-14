import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/state/address_book_controller.dart';
import 'package:dialer_lib/src/ui/dialogs.dart';
import 'package:flutter/material.dart';

/// Lets the person choose a contacts file (or type its path where there is
/// no chooser), reads it, and says what was read.
Future<void> openContactsFile(BuildContext context) async {
  final model = AppScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  ImportReport? report;
  try {
    report = await model.addressBook.openFile();
  } on FilePickerUnavailable {
    if (!context.mounted) return;
    final path = await askForPath(context);
    if (path == null) return;
    try {
      report = await model.addressBook.openPath(path);
    } on Object catch (e) {
      // A locked file, a folder, a path to nowhere readable.
      model.log.warn('typed contacts file unreadable: ${e.runtimeType}');
      messenger.showSnackBar(SnackBar(content: Text(l10n.importCouldNotOpen)));
      return;
    }
    if (report == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.addressBookMissing)));
      return;
    }
  } on Object catch (e) {
    model.log.warn('contacts file open failed: ${e.runtimeType}');
    messenger.showSnackBar(SnackBar(content: Text(l10n.importCouldNotOpen)));
    return;
  }
  if (report == null) return;
  model.addressBook.clearImportReport();
  messenger.showSnackBar(
    SnackBar(content: Text(importReportText(l10n, report))),
  );
}

/// One sentence or a few about an import.
String importReportText(AppLocalizations l10n, ImportReport report) {
  if (report.tooLarge) return l10n.importTooLarge;
  if (report.loaded == 0) return l10n.importFailed;
  return [
    l10n.importLoaded(report.loaded),
    if (report.skipped > 0) l10n.importSkipped(report.skipped),
    if (report.truncated) l10n.importTruncated(report.loaded),
  ].join(' ');
}
