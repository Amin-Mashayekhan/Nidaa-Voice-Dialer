/// The documents on a real disk (Android, desktop). Real files, so nothing
/// here uses fake time.
@TestOn('vm')
library;

import 'dart:io';

import 'package:dialer_lib/io.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late FileDocumentStore store;

  setUp(() {
    root = Directory.systemTemp.createTempSync('nidaa_store_test');
    // A folder that does not exist yet: the first write makes it.
    store = FileDocumentStore(
      Directory('${root.path}${Platform.pathSeparator}support'),
    );
    addTearDown(() => root.deleteSync(recursive: true));
  });

  List<String> names() => [
    for (final e in store.folder.listSync())
      e.path.split(Platform.pathSeparator).last,
  ]..sort();

  test('nothing saved yet: null, and no folder is made by reading', () async {
    expect(await store.read('settings'), isNull);
    expect(store.folder.existsSync(), isFalse);
  });

  test('a document is written, read back and replaced whole', () async {
    await store.write('settings', '{"a":1}');
    expect(await store.read('settings'), '{"a":1}');
    await store.write('settings', '{"a":2,"متن":"ندا"}');
    expect(await store.read('settings'), '{"a":2,"متن":"ندا"}');
    // No temporary file is left behind.
    expect(names(), ['settings.json']);
  });

  test('writes asked for at once end in the order asked', () async {
    final all = [
      for (var i = 0; i < 40; i++) store.write('settings', 'v$i'),
      for (var i = 0; i < 40; i++) store.write('memory', 'm$i'),
    ];
    await Future.wait(all);
    expect(await store.read('settings'), 'v39');
    expect(await store.read('memory'), 'm39');
    expect(names(), ['memory.json', 'settings.json']);
  });

  test('a write that fails does not block the next one', () async {
    await store.write('settings', 'first');
    // A folder where the temporary file should go makes the write fail.
    final inTheWay = Directory(
      '${store.folder.path}${Platform.pathSeparator}settings.json.tmp',
    )..createSync();
    await expectLater(
      store.write('settings', 'second'),
      throwsA(isA<FileSystemException>()),
    );
    // The old document is whole.
    expect(await store.read('settings'), 'first');
    inTheWay.deleteSync();
    await store.write('settings', 'third');
    expect(await store.read('settings'), 'third');
  });

  test('a damaged document is kept under another name', () async {
    await store.write('settings', '{broken');
    await store.setAside('settings');
    expect(await store.read('settings'), isNull);
    await store.write('settings', '{"a":1}');
    await store.write('settings', '{broken again');
    await store.setAside('settings');
    expect(names(), ['settings.json.damaged-1', 'settings.json.damaged-2']);
    expect(
      File(
        '${store.folder.path}${Platform.pathSeparator}settings.json.damaged-1',
      ).readAsStringSync(),
      '{broken',
    );
  });

  test('setting aside a document that is not there does nothing', () async {
    await store.setAside('settings');
    expect(store.folder.existsSync(), isFalse);
  });

  test(
    'a file that is not text fails the read, and can be set aside',
    () async {
      await store.write('settings', 'x');
      File('${store.folder.path}${Platform.pathSeparator}settings.json')
          .writeAsBytesSync([0x7b, 0xff, 0xfe, 0x7d]);
      await expectLater(store.read('settings'), throwsA(isA<Exception>()));
      await store.setAside('settings');
      expect(names(), ['settings.json.damaged-1']);
    },
  );
}
