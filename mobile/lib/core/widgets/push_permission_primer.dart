import 'package:flutter/material.dart';
import 'package:labees/core/services/push_notification_service.dart';

/// Zero-size widget that requests notification permission on mount of the
/// landing screen. Owner requirement: ask on EVERY app launch until the user
/// grants (not gated on login, no 3-denial cap). Once authorized it just
/// (re)registers the device token. The OS shows its system dialog only once and
/// silently no-ops afterwards, so a permanently-denied user isn't spammed with a
/// visible popup — but the moment they enable it in settings, we register.
class PushPermissionPrimer extends StatefulWidget {
  const PushPermissionPrimer({super.key});

  @override
  State<PushPermissionPrimer> createState() => _PushPermissionPrimerState();
}

class _PushPermissionPrimerState extends State<PushPermissionPrimer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final push = PushNotificationService.instance;

    // Already granted → make sure the backend has our token, no prompt.
    if (!await push.shouldPrompt()) {
      await push.registerToken();
      return;
    }

    // Not yet granted → ask now (every launch until they allow).
    await push.requestPermissionAndRegister();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
