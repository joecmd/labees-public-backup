import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/themes/app_colors.dart';
import 'core/routing/app_router.dart';
import 'core/services/dashboard_push_service.dart';

class LabeesApp extends StatelessWidget {
  const LabeesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1280, 900),
      minTextAdapt: true,
      // Adapt to the actual window so browser zoom / resizing reflows the UI
      // instead of scaling a fixed canvas (which broke hit-testing until a
      // refresh at 100%). splitScreenMode keeps sizes sane on very wide windows.
      splitScreenMode: true,
      child: MaterialApp.router(
        title: "Labees Dashboard",
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: dashboardScaffoldMessengerKey,
        routerConfig: appRouter,
        // Make all text selectable/copyable app-wide (Flutter web text is not
        // selectable by default). Addresses "can't select/copy the email".
        // SelectionArea needs an Overlay ancestor; the MaterialApp.router
        // `builder` runs ABOVE the router's Navigator/Overlay, so we provide a
        // local Overlay here (via Overlay.wrap) before SelectionArea.
        builder: (context, child) {
          final content = child ?? const SizedBox.shrink();
          return Overlay.wrap(child: SelectionArea(child: content));
        },
        theme: ThemeData(
          primaryColor: AppColors.mainDarkBlueColor,
          scaffoldBackgroundColor: AppColors.whiteColor,
          // FR-001: brand text-selection app-wide (replaces Material violet/pink).
          textSelectionTheme: const TextSelectionThemeData(
            selectionColor: AppColors.textSelectionColor,
            cursorColor: AppColors.tealColor,
            selectionHandleColor: AppColors.tealColor,
          ),
        ),
      ),
    );
  }
}
