import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:labees/core/network/dio_client.dart';

/// HIGH-importance channel so notifications pop up as a heads-up banner (with
/// sound/vibration) instead of landing silently. Must match the manifest's
/// `default_notification_channel_id`.
const AndroidNotificationChannel kOrdersChannel = AndroidNotificationChannel(
  'labees_orders',
  'Order updates',
  description: 'Order status and delivery notifications',
  importance: Importance.high,
);

/// Background/terminated message handler. MUST be a top-level (or static)
/// function annotated with @pragma('vm:entry-point') so it survives tree-shaking
/// and can run in the background isolate. Kept minimal — the OS renders the
/// notification tray entry itself for `notification` messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // The OS can still render notification payloads if Firebase was initialized
    // by the native app delegate.
  }
  // The background handler runs in a SEPARATE isolate that never ran the app's
  // init(), so the HIGH-importance channel may not exist here. Create it so the
  // OS-rendered notification uses labees_orders (heads-up + sound) instead of
  // the silent fallback channel.
  final local = FlutterLocalNotificationsPlugin();
  await local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(kOrdersChannel);
  debugPrint('[Push] background message: ${message.messageId}');
}

/// FCM push integration (Stage 2.3): permission priming (ask until denied 3×),
/// device-token registration with the backend, token refresh, and foreground /
/// background / tapped message handling. All best-effort — push never blocks the
/// app. Customer-facing (order status updates).
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  // Resolve Firebase lazily so constructing the app shell before Firebase
  // initialization does not access the Firebase singleton.
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  /// Optional extra hook the app can set for a foreground message (e.g. refresh
  /// a screen). The heads-up pop-up itself is shown by this service.
  void Function(RemoteMessage message)? onForegroundMessage;

  /// Callback the app sets to route when a notification is tapped.
  void Function(RemoteMessage message)? onMessageOpened;

  bool _initialised = false;

  /// Wire message handlers early (safe before login). Does NOT prompt for
  /// permission — that happens via the priming flow at a natural moment.
  Future<void> init() async {
    if (_initialised) return;
    _initialised = true;

    // Init the local-notifications plugin + create the HIGH channel so pop-ups
    // (heads-up + sound) work in foreground, background, and closed.
    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (resp) {
        final id = resp.payload;
        if (id != null && id.isNotEmpty) {
          onMessageOpened?.call(
            RemoteMessage(data: {'orderId': id, 'type': 'order_status'}),
          );
        }
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(kOrdersChannel);

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Foreground: FCM does NOT show a system notification while the app is open,
    // so render a HIGH-importance heads-up pop-up ourselves.
    FirebaseMessaging.onMessage.listen((message) {
      _showHeadsUp(message);
      onForegroundMessage?.call(message);
    });

    // App opened from a background notification tap.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onMessageOpened?.call(message);
    });

    // App launched from terminated by a notification tap.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      onMessageOpened?.call(initial);
    }

    // Keep the backend in sync if FCM rotates the token.
    _messaging.onTokenRefresh.listen(_sendTokenToBackend);
  }

  /// Show a HIGH-importance heads-up notification for a foreground message.
  void _showHeadsUp(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _local.show(
      n.hashCode,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          kOrdersChannel.id,
          kOrdersChannel.name,
          channelDescription: kOrdersChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['orderId'] as String?,
    );
  }

  /// Whether we should still show the OS prompt. We keep asking on every launch
  /// until the user grants (owner requirement). Once authorized/provisional we
  /// stop. Note: after a permanent OS-level denial the platform silently no-ops
  /// the request, so this won't nag with a system dialog in that case.
  Future<bool> shouldPrompt() async {
    final settings = await _messaging.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      return false;
    }
    return true;
  }

  /// Show the OS permission prompt (call AFTER the priming explainer). On grant,
  /// registers the token.
  Future<bool> requestPermissionAndRegister() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    final granted =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
    if (granted) {
      await registerToken();
    }
    return granted;
  }

  /// If already authorized, fetch + register the token (e.g. on login).
  Future<void> registerToken() async {
    try {
      final settings = await _messaging.getNotificationSettings();
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return;
      }
      final token = await _messaging.getToken();
      if (token != null) await _sendTokenToBackend(token);
    } catch (e) {
      debugPrint('[Push] registerToken failed: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      await DioClient.getDio().post(
        '/notifications/device-token',
        data: {'token': token},
      );
    } catch (e) {
      debugPrint('[Push] token register call failed: $e');
    }
  }

  /// On logout: tell the backend to drop this device's token.
  Future<void> unregisterToken() async {
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      await DioClient.getDio().delete(
        '/notifications/device-token',
        data: {'token': token},
      );
    } catch (e) {
      debugPrint('[Push] token unregister failed: $e');
    }
  }
}
