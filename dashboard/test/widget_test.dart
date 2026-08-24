import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/di/dependency_injection.dart';
import 'package:labees_dashboard/core/localization/app_languages.dart';
import 'package:labees_dashboard/core/localization/codegen_loader.g.dart';
import 'package:labees_dashboard/core/helpers/shared_pref_helper.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('login screen renders its form controls', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefHelper.initialiseSharedPreferences();
    setupGetIt();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLanguages.supportedLocales,
        path: 'assets/langs',
        fallbackLocale: AppLanguages.english,
        startLocale: AppLanguages.english,
        assetLoader: const CodegenLoader(),
        child: ScreenUtilInit(
          designSize: const Size(1280, 900),
          child: MaterialApp(
            localizationsDelegates: const [],
            supportedLocales: AppLanguages.supportedLocales,
            locale: AppLanguages.english,
            home: BlocProvider(
              create: (_) => getIt<AuthCubit>(),
              child: const LoginScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email_field')), findsOneWidget);
    expect(find.byKey(const Key('login_password_field')), findsOneWidget);
    expect(find.byKey(const Key('login_submit_button')), findsOneWidget);
  });
}
