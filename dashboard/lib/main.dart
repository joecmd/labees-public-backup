import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'core/di/dependency_injection.dart';
import 'core/helpers/shared_pref_helper.dart';
import 'core/localization/app_languages.dart';
import 'core/localization/codegen_loader.g.dart';
import 'labees_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    EasyLocalization.ensureInitialized(),
    SharedPrefHelper.initialiseSharedPreferences(),
  ]);
  setupGetIt();
  // ScreenUtil.ensureScreenSize();
  runApp(
    EasyLocalization(
      supportedLocales: AppLanguages.supportedLocales,
      path: 'assets/langs',
      saveLocale: true,
      fallbackLocale: AppLanguages.english,
      assetLoader: CodegenLoader(),
      child: LabeesApp(),
    ),
  );
}
