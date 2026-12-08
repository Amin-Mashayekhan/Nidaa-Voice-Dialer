import 'package:dialer_lib/dialer_lib.dart';
import 'package:flutter/widgets.dart';
import 'package:voice_dialer/src/platform/web/web_services.dart';

/// Start-up in a browser: the contacts come from a .vcf file the person
/// opens, speech from the browser (if it has it), calls go to "tel:" links.
Future<void> runOnPlatform() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runDialer(buildWebServices());
}
