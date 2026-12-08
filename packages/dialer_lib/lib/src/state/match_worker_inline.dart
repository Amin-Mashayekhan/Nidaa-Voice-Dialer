import 'package:dialer_lib/src/state/match_worker.dart';

/// In a browser: the work runs on the page's thread.
MatchWorker createMatchWorker() => InlineMatchWorker();
