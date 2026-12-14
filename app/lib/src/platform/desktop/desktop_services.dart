import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';

/// Linux, macOS (and Windows, for development): contacts from a .vcf file,
/// typing only, numbers handed to the system's "tel:" handler.
PlatformServices buildDesktopServices(DocumentStore documents) =>
    PlatformServices(
      capabilities: PlatformCapabilities.desktop,
      speech: const NoSpeechEngine(),
      permissions: const NoPermissionGate(),
      addressBook: null,
      filePicker: DesktopFilePicker(),
      sims: const NoSimDirectory(),
      calls: const TelLinkCallPlacer(),
      documents: documents,
      platformLabel: Platform.operatingSystem,
    );

/// No speech service in this build (an offline engine is future work:
/// docs/decisions/0002).
class NoSpeechEngine implements SpeechEngine {
  const NoSpeechEngine();

  @override
  Future<SpeechAvailability> availability(String languageTag) async =>
      SpeechAvailability.unavailable;

  @override
  Stream<SpeechEvent> listen(String languageTag) =>
      Stream.value(const SpeechFailed(ListenFailure.unavailable));

  @override
  Future<void> cancel() async {}
}

/// A system without run-time permissions.
class NoPermissionGate implements PermissionGate {
  const NoPermissionGate();

  @override
  Future<PermissionState> status(AppPermission permission) async =>
      PermissionState.granted;

  @override
  Future<PermissionState> request(AppPermission permission) async =>
      PermissionState.granted;

  @override
  Future<void> openAppSettings() async {}
}

class NoSimDirectory implements SimDirectory {
  const NoSimDirectory();

  @override
  Future<SimLookup> sims() async => const SimsUnknown();
}

/// The number as a "tel:" link: only the characters a dialer uses, with
/// "#" escaped. Nothing else from the contact goes into the command line.
/// Null when nothing of the number can be dialled.
Uri? telUri(String number) {
  final dialable = latinDigits(number).replaceAll(RegExp('[^0-9+*#,;]'), '');
  if (dialable.isEmpty) return null;
  return Uri.parse('tel:${dialable.replaceAll('#', '%23')}');
}

/// Runs a program and gives its exit code, or null when it is still
/// running after the time it was given.
typedef ProgramRunner = Future<int?> Function(
  String executable,
  List<String> arguments,
);

/// How long the program that opens a link may take. Most return at once;
/// some (xdg-open without a desktop environment) stay until the program
/// they opened is closed, and that must not hold the call screen.
const Duration linkOpenerLimit = Duration(seconds: 5);

/// Starts [executable] without a shell and waits for it, at most [limit].
/// A program that outlives the limit is left running: by then it is
/// showing whatever it opens.
Future<int?> runWithLimit(
  String executable,
  List<String> arguments, {
  Duration limit = linkOpenerLimit,
}) async {
  final process = await Process.start(executable, arguments);
  // Nothing is read from it; unread output would fill the pipe and hold
  // the program.
  unawaited(process.stdout.drain<void>().catchError((Object _) {}));
  unawaited(process.stderr.drain<void>().catchError((Object _) {}));
  final code = await process.exitCode
      .then<int?>((code) => code)
      .timeout(limit, onTimeout: () => null);
  return code;
}

/// Hands numbers to whatever the system opens "tel:" links with (a phone
/// link app, a softphone). Emergency checks come from the shared rules.
class TelLinkCallPlacer implements CallPlacer {
  const TelLinkCallPlacer({this.run = runWithLimit});

  final ProgramRunner run;

  @override
  Future<CallOutcome> placeCall(String number, {String? simId}) async =>
      await openDialer(number) ? CallOutcome.placed : CallOutcome.failed;

  @override
  Future<bool> openDialer(String number) async {
    final link = telUri(number)?.toString();
    if (link == null) return false;
    final (exe, args) = switch (Platform.operatingSystem) {
      'macos' => ('open', [link]),
      'windows' => ('rundll32', ['url.dll,FileProtocolHandler', link]),
      _ => ('xdg-open', [link]),
    };
    try {
      // Still running after the limit: it is showing the handler.
      final exitCode = await run(exe, args);
      return exitCode == null || exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  @override
  Future<Set<String>> emergencyAmong(List<String> numbers) async => const {};
}

/// The system's own file chooser, run as a separate program: zenity or
/// kdialog on Linux, AppleScript on macOS, PowerShell on Windows. With none
/// of them, the screen asks for the path instead.
class DesktopFilePicker implements ContactsFilePicker {
  @override
  Future<PickedFile?> pick() async {
    for (final (exe, args) in _choosers()) {
      ProcessResult result;
      try {
        result = await Process.run(exe, args, stdoutEncoding: utf8);
      } on ProcessException {
        continue; // Not installed: try the next one.
      }
      // Any other exit is "cancelled" (zenity 1, kdialog 1, osascript 1).
      if (result.exitCode != 0) return null;
      final path = chosenPath(result.stdout as String);
      if (path == null) return null;
      final text = await read(path);
      if (text == null) return null;
      return PickedFile(
        text: text,
        path: path,
        name: path.split(RegExp(r'[\\/]')).last,
      );
    }
    throw const FilePickerUnavailable();
  }

  List<(String, List<String>)> _choosers() =>
      switch (Platform.operatingSystem) {
        'macos' => [
          (
            'osascript',
            [
              '-e',
              'POSIX path of (choose file of type {"vcf", "public.vcard"} with prompt "Contacts file (.vcf)")',
            ],
          ),
        ],
        'windows' => [
          ('powershell', ['-NoProfile', '-STA', '-Command', _windowsChooser]),
        ],
        _ => [
          (
            'zenity',
            [
              '--file-selection',
              '--title=Contacts file (.vcf)',
              '--file-filter=vCard | *.vcf *.VCF',
              '--file-filter=* | *',
            ],
          ),
          (
            'kdialog',
            [
              '--getopenfilename',
              Platform.environment['HOME'] ?? '.',
              '*.vcf *.VCF|vCard',
            ],
          ),
        ],
      };

  static const String _windowsChooser =
      'Add-Type -AssemblyName System.Windows.Forms; '
      r'$d = New-Object System.Windows.Forms.OpenFileDialog; '
      r"$d.Filter = 'Contacts (*.vcf)|*.vcf|All files (*.*)|*.*'; "
      r"if ($d.ShowDialog() -eq 'OK') { [Console]::OutputEncoding = [Text.Encoding]::UTF8; $d.FileName } else { exit 1 }";

  /// A UTF-8 byte-order mark, which is not part of the text.
  static const List<int> _byteOrderMark = [0xEF, 0xBB, 0xBF];

  /// Reads at most one byte more than a contacts file may weigh (not
  /// counting a byte-order mark), so a huge file is reported as too large
  /// instead of filling the memory.
  @override
  Future<String?> read(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final raf = await file.open();
    try {
      final bytes = await raf.read(
        maxContactsFileBytes + _byteOrderMark.length + 1,
      );
      var start = 0;
      if (bytes.length >= _byteOrderMark.length &&
          bytes[0] == _byteOrderMark[0] &&
          bytes[1] == _byteOrderMark[1] &&
          bytes[2] == _byteOrderMark[2]) {
        start = _byteOrderMark.length;
      }
      return utf8.decode(
        Uint8List.sublistView(bytes, start),
        allowMalformed: true,
      );
    } finally {
      await raf.close();
    }
  }
}

/// The path a file chooser printed: its output without the line break at
/// the end. Spaces belong to the name. Null when it printed nothing.
String? chosenPath(String output) {
  var end = output.length;
  while (end > 0 && (output[end - 1] == '\n' || output[end - 1] == '\r')) {
    end--;
  }
  return end == 0 ? null : output.substring(0, end);
}
