import 'dart:io';

import 'package:dialer_lib/dialer_lib.dart';
import 'package:dialer_lib/io.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voice_dialer/src/platform/android/android_services.dart';
import 'package:voice_dialer/src/platform/desktop/desktop_services.dart';

/// Start-up on Android and on the desktop systems. The only place that
/// knows which implementation serves which platform.
Future<void> runOnPlatform() async {
  WidgetsFlutterBinding.ensureInitialized();
  final documents = FileDocumentStore(await getApplicationSupportDirectory());
  final PlatformServices services;
  if (Platform.isAndroid) {
    services = await buildAndroidServices(documents);
  } else {
    services = buildDesktopServices(documents);
  }
  await runDialer(services);
}
