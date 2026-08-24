import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/localization/app_languages.dart';
import 'package:labees/core/localization/codegen_loader.g.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';

Widget wrapHelpCenterScreen(Widget screen, HelpCenterCubit cubit) {
  return EasyLocalization(
    supportedLocales: AppLanguages.supportedLocales,
    path: 'assets/langs',
    fallbackLocale: AppLanguages.english,
    startLocale: AppLanguages.english,
    assetLoader: const CodegenLoader(),
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, child) => MaterialApp(
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        home: BlocProvider.value(
          value: cubit,
          child: screen,
        ),
      ),
    ),
  );
}
