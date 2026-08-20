import 'dart:async';

import 'package:flutter/foundation.dart';

/// Bridges any `Stream` (here, `AuthBloc.stream`) into a `Listenable` so
/// `GoRouter`'s `refreshListenable` re-runs `redirect` whenever auth status
/// changes, e.g. right after login/logout/mode-switch.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen(
      (_) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
