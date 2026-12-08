import 'package:voice_dialer/src/platform/entry.dart';

/// Builds the services of the platform this runs on and hands them to the
/// library, which does the whole start-up.
Future<void> main() => runOnPlatform();
