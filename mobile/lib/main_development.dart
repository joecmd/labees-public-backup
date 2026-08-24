import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/localization/app_languages.dart';
import 'package:labees/core/localization/codegen_loader.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/services/push_notification_service.dart';
import 'package:labees/core/services/crash_reporting_service.dart';
import 'package:labees/labees_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    EasyLocalization.ensureInitialized(),
    SharedPrefHelper.initialiseSharedPreferences(),
  ]);
  // Firebase + FCM push (Stage 2.3). Best-effort — a failure must not block
  // startup (the app just runs without push).
  try {
    await Firebase.initializeApp();
    await CrashReportingService.initialize();
    await PushNotificationService.instance.init();
  } catch (_) {
    // ignore
  }
  setupGetIt();
  // ScreenUtil.ensureScreenSize();
  runApp(
    EasyLocalization(
      supportedLocales: AppLanguages.supportedLocales,
      path: 'assets/langs',
      saveLocale: true,
      fallbackLocale: AppLanguages.english,
      assetLoader: CodegenLoader(),
      child: LabeesApp(appRouter: appRouter),
    ),
  );
}
