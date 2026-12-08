import 'dart:io';

import 'package:dialer_lib/src/platform/services.dart';

/// Documents as files in one folder (the app's support folder). A write
/// goes to a temporary file first and is then renamed over the old one, so
/// a crash mid-write leaves the old document whole. Writes run one after
/// another.
class FileDocumentStore implements DocumentStore {
  FileDocumentStore(this.folder);

  final Directory folder;
  Future<void> _queue = Future.value();

  File _file(String name) =>
      File('${folder.path}${Platform.pathSeparator}$name.json');

  Future<T> _serial<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Future<String?> read(String name) => _serial(() async {
    final file = _file(name);
    if (!file.existsSync()) return null;
    return await file.readAsString();
  });

  @override
  Future<void> write(String name, String text) => _serial(() async {
    await folder.create(recursive: true);
    final target = _file(name);
    final temp = File('${target.path}.tmp');
    await temp.writeAsString(text, flush: true);
    await temp.rename(target.path);
  });

  @override
  Future<void> setAside(String name) => _serial(() async {
    final file = _file(name);
    if (!file.existsSync()) return;
    var n = 1;
    File aside;
    do {
      aside = File('${file.path}.damaged-$n');
      n++;
    } while (aside.existsSync());
    await file.rename(aside.path);
  });
}
