import 'package:dialer_lib/src/app/dialer_app.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Starts the app with the platform's [services]. The app package calls
/// this from `main` after building its platform glue.
Future<void> runDialer(PlatformServices services) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerBundledLicences();
  final model = AppModel(services: services);
  await model.load();
  runApp(DialerApp(model: model));
}

bool _licencesRegistered = false;

/// Adds the bundled font's licence to the licences page.
void registerBundledLicences() {
  if (_licencesRegistered) return;
  _licencesRegistered = true;
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(
      'packages/dialer_lib/assets/fonts/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(const ['Vazirmatn'], text);
  });
}
