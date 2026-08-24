import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:labees_dashboard/core/network/dio_client.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/shared_pref_helper.dart';

final dashboardScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Fail-open Firebase Messaging integration for the dashboard web app.
/// Firebase's web values and VAPID public key are provided at build time; the
/// dashboard continues normally when they have not been configured yet.
class DashboardPushService {
  DashboardPushService._();

  static final DashboardPushService instance = DashboardPushService._();

  // Firebase web configuration values are public application identifiers, not
  // service-account credentials. dart-defines can still override them.
  static const _apiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
    defaultValue: 'AIzaSyBP4PIlsTcGu1-9PK79gUv3RribDu7499s',
  );
  static const _appId = String.fromEnvironment(
    'FIREBASE_WEB_APP_ID',
    defaultValue: '1:122730624227:web:340e13da52227ec4ba81d6',
  );
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '122730624227',
  );
  static const _projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'labees-43eaa',
  );
  static const _authDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
    // Keep Firebase Auth same-origin in production. Safari's tracking
    // protection can block the helper iframe when it is served from the
    // firebaseapp.com domain, while Firebase Hosting exposes the same
    // reserved /__/auth endpoints on portal.labees.qa.
    defaultValue: 'portal.labees.qa',
  );
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'labees-43eaa.firebasestorage.app',
  );
  static const _vapidKey = String.fromEnvironment('FIREBASE_WEB_VAPID_KEY');

  bool _available = false;
  bool _messagingCheckComplete = false;
  bool _listenersAttached = false;
  Future<bool>? _firebaseInitialization;
  Persistence? _authPersistence;
  String? _firebaseInitializationError;

  String? get firebaseInitializationError => _firebaseInitializationError;

  bool get hasFirebaseConfig =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _messagingSenderId.isNotEmpty &&
      _projectId.isNotEmpty;

  bool get isConfigured => hasFirebaseConfig && _vapidKey.isNotEmpty;

  /// Prepare Firebase Auth before a phone or email flow starts.
  ///
  /// SESSION keeps verification state in the current tab. If Safari rejects
  /// browser storage, NONE still allows the current tab to finish safely.
  Future<bool> prepareAuth({
    Persistence persistence = Persistence.SESSION,
  }) async {
    if (!await ensureFirebaseInitialized()) return false;
    if (!kIsWeb || _authPersistence == persistence) return true;

    try {
      await FirebaseAuth.instance.setPersistence(persistence);
      _authPersistence = persistence;
      return true;
    } catch (error) {
      if (persistence != Persistence.NONE) {
        try {
          await FirebaseAuth.instance.setPersistence(Persistence.NONE);
          _authPersistence = Persistence.NONE;
          debugPrint(
            '[Firebase] $persistence persistence was unavailable; '
            'using in-memory auth for this tab: $error',
          );
          return true;
        } catch (fallbackError) {
          _firebaseInitializationError =
              'Browser storage is unavailable for Firebase Auth: '
              '$fallbackError';
          debugPrint(
            '[Firebase] could not configure auth persistence: '
            '$error; fallback failed: $fallbackError',
          );
          return false;
        }
      }

      _firebaseInitializationError =
          'Browser storage is unavailable for Firebase Auth: $error';
      return false;
    }
  }

  /// Initializes the shared Firebase web app even when push/VAPID is not yet
  /// configured. Phone-auth invitations only need the core Firebase config.
  Future<bool> ensureFirebaseInitialized() async {
    // All screens share one initialization future. This prevents an auth or
    // messaging request from racing a second default-app creation.
    final existing = _firebaseInitialization;
    if (existing != null) {
      final initialized = await existing;
      if (initialized) return true;

      // A transient startup failure must not permanently disable phone auth
      // for the rest of this browser session. The invitation screen can call
      // this again after the page and Firebase SDK have finished loading.
      if (identical(_firebaseInitialization, existing)) {
        _firebaseInitialization = null;
      }
    }

    final initialization = _initializeFirebase();
    _firebaseInitialization = initialization;
    final initialized = await initialization;
    if (!initialized && identical(_firebaseInitialization, initialization)) {
      _firebaseInitialization = null;
    }
    return initialized;
  }

  Future<bool> _initializeFirebase() async {
    if (!kIsWeb || !hasFirebaseConfig) return false;
    _firebaseInitializationError = null;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: _apiKey,
            appId: _appId,
            messagingSenderId: _messagingSenderId,
            projectId: _projectId,
            authDomain: _authDomain,
            storageBucket: _storageBucket,
          ),
        );
      }
      return true;
    } catch (error, stackTrace) {
      // firebase_auth_web can throw during its initial auth-state listener on
      // Safari even after the default Firebase app has been created. Phone
      // authentication does not need that listener, so continue when the app
      // itself exists and let Firebase Auth report any real SMS error.
      try {
        if (Firebase.apps.isNotEmpty) {
          debugPrint(
            '[Firebase] startup listener failed after app creation; '
            'continuing for phone auth: $error',
          );
          return true;
        }
      } catch (_) {
        // Preserve the original initialization error below.
      }
      _firebaseInitializationError = error.toString();
      debugPrint('[Firebase] initialization skipped: $error\n$stackTrace');
      return false;
    }
  }

  Future<void> initialize() async {
    if (!await _ensureMessagingAvailable()) return;
    try {
      final token = await SharedPrefHelper.getSecuredString(
        SharedPrefKeys.userToken,
      );
      if (token.isNotEmpty) await registerAfterLogin();
    } catch (error) {
      debugPrint('[DashboardPush] initialization skipped: $error');
    }
  }

  Future<void> registerAfterLogin() async {
    if (!await _ensureMessagingAvailable()) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return;
      }
      final token = await messaging.getToken(vapidKey: _vapidKey);
      if (token != null) await _sendToken(token);
    } catch (error) {
      debugPrint('[DashboardPush] token registration failed: $error');
    }
  }

  Future<bool> _ensureMessagingAvailable() async {
    if (!await ensureFirebaseInitialized() || !isConfigured) return false;
    if (_messagingCheckComplete) return _available;

    try {
      _available = await FirebaseMessaging.instance.isSupported();
      _messagingCheckComplete = true;
      if (_available) _attachListeners();
      return _available;
    } catch (error) {
      // Push is optional. A Safari service-worker problem must not affect
      // login, vendor invitations, or email verification.
      debugPrint('[DashboardPush] support check skipped: $error');
      return false;
    }
  }

  void _attachListeners() {
    if (_listenersAttached) return;
    _listenersAttached = true;
    FirebaseMessaging.onMessage.listen(_showForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_openMessage);
    FirebaseMessaging.instance.onTokenRefresh.listen(_sendToken);
  }

  Future<void> _sendToken(String token) async {
    try {
      await DioClient.getDio().post(
        '/notifications/device-token',
        data: {'token': token},
      );
    } catch (error) {
      debugPrint('[DashboardPush] backend registration failed: $error');
    }
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ?? 'Labees';
    final body = message.notification?.body ?? 'You have a new update.';
    dashboardScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('$title\n$body'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: () => _openMessage(message),
        ),
      ),
    );
  }

  void _openMessage(RemoteMessage message) {
    final path = appRouter.routeInformationProvider.value.uri.path;
    final orderId = message.data['orderId'];
    if (orderId is String && orderId.isNotEmpty) {
      appRouter.go(
        path.startsWith('/admin') ? '/admin/orders' : '/vendor/orders',
      );
      return;
    }
    final targetType = message.data['targetType'];
    if (targetType == 'product') {
      appRouter.go(
        path.startsWith('/admin') ? '/admin/products' : '/vendor/products',
      );
    }
  }
}
