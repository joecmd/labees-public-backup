import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/services/push_notification_service.dart';
import 'package:labees/core/themes/app_colors.dart';

class LabeesApp extends StatefulWidget {
  final AppRouter appRouter;
  const LabeesApp({super.key, required this.appRouter});

  @override
  State<LabeesApp> createState() => _LabeesAppState();
}

class _LabeesAppState extends State<LabeesApp> {
  @override
  void initState() {
    super.initState();
    final push = PushNotificationService.instance;
    // Foreground messages now render a HIGH-importance heads-up pop-up (handled
    // inside PushNotificationService), so no in-app snackbar is needed here.
    // Tapping a push (foreground heads-up, background, or terminated) → open the
    // order it references.
    push.onMessageOpened = _openFromMessage;
  }

  void _openFromMessage(RemoteMessage message) {
    final data = message.data;

    // Order push (existing behaviour).
    final orderId = data['orderId'];
    if (orderId is String && orderId.isNotEmpty) {
      widget.appRouter.push(OrderDetailsRoute(orderId: orderId));
      return;
    }

    // Admin broadcast deep-link: {targetType, targetId}.
    final targetType = data['targetType'];
    final targetId = data['targetId'];
    if (targetType is! String) return;

    switch (targetType) {
      case 'brand':
        if (targetId is String && targetId.isNotEmpty) {
          // The brand profile loads its own data by id; a minimal model with
          // the id is enough to open + populate it.
          widget.appRouter.push(
            BrandProfileRoute(brand: BrandModel(id: targetId)),
          );
        }
        break;
      case 'category':
        if (targetId is String && targetId.isNotEmpty) {
          widget.appRouter.push(
            CategoryProductsRoute(title: 'Collection', subCategoryId: targetId),
          );
        }
        break;
      // 'product' and 'none' fall through — product deep-linking needs a full
      // product fetch; for now these just open the app.
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      child: MaterialApp.router(
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        routerConfig: widget.appRouter.config(),
        theme: ThemeData(
          primaryColor: AppColors.mainDarkBlueColor,
          scaffoldBackgroundColor: AppColors.whiteColor,
        ),
      ),
    );
  }
}
