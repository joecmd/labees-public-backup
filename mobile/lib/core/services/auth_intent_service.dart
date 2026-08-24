import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/core/services/push_notification_service.dart';

typedef PendingAuthAction = FutureOr<void> Function();

/// Holds one protected action while the sign-in screen is open.
///
/// The action is process-local by design: it may capture the product/cart
/// cubit underneath the login route. It is consumed exactly once after either
/// password or Google login succeeds. [revision] also lets protected screens
/// refresh without being replaced, preserving the shopper's exact position.
class AuthIntentService extends ChangeNotifier {
  AuthIntentService._();

  static final AuthIntentService instance = AuthIntentService._();

  PendingAuthAction? _pendingAction;
  int _revision = 0;

  int get revision => _revision;

  void remember([PendingAuthAction? action]) {
    _pendingAction = action;
  }

  void cancel() {
    _pendingAction = null;
  }

  Future<void> completeLogin() async {
    final action = _pendingAction;
    _pendingAction = null;
    _revision += 1;
    notifyListeners();
    unawaited(PushNotificationService.instance.registerToken());
    unawaited(FashionInteractionService.instance.flush());
    if (action != null) await action();
  }
}
