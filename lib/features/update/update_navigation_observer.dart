import 'package:flutter/widgets.dart';

import 'package:harmonoid/features/update/state/update_notifier.dart';

class UpdateNavigationObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    _checkUpdate();
  }

  void _checkUpdate() {
    final now = DateTime.now();
    if (now.difference(_lastCheck).inHours >= 6) {
      _lastCheck = now;
      UpdateNotifier.instance.check();
    }
  }

  DateTime _lastCheck = DateTime.now();
}
