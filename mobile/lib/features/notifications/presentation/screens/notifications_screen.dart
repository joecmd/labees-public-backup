import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/core/widgets/error_retry_widget.dart';
import 'package:labees/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:labees/features/notifications/presentation/cubits/notifications_state.dart';
import 'package:labees/features/notifications/presentation/widgets/notification_card.dart';

@RoutePage()
class NotificationsScreen extends StatelessWidget implements AutoRouteWrapper {
  const NotificationsScreen({super.key});
  static const String path = '/notifications';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<NotificationsCubit>()..loadNotifications(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabeesAppBar(title: context.tr(LocaleKeys.notifications_title)),
                    Gap(16.h),
                  ],
                ),
              ),
              BlocBuilder<NotificationsCubit, NotificationsState>(
                buildWhen: (previous, current) =>
                    current is NotificationsLoading ||
                    current is NotificationsSuccess ||
                    current is NotificationsError,
                builder: (context, state) {
                  if (state is NotificationsLoading) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    );
                  } else if (state is NotificationsError) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorRetryWidget(
                        message: state.message,
                        onRetry: () {
                          context
                              .read<NotificationsCubit>()
                              .loadNotifications();
                        },
                      ),
                    );
                  } else if (state is NotificationsSuccess) {
                    final sections = state.data.data.sections;
                    if (!sections.any(
                      (section) => section.notifications.isNotEmpty,
                    )) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            context.tr(LocaleKeys.notifications_empty),
                            style: TextStyles.cairo16BlackMedium,
                          ),
                        ),
                      );
                    }
                    return SliverMainAxisGroup(
                      slivers: [
                        // continue if the section has no notifications
                        for (final section in sections)
                          if (section.notifications.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section.label,
                                    style: TextStyles.cairo20DarkBlueBold,
                                  ),
                                  Gap(16.h),
                                ],
                              ),
                            ),
                            SliverList.separated(
                              itemCount: section.notifications.length,
                              itemBuilder: (context, index) {
                                return NotificationCard(
                                  notification: section.notifications[index],
                                );
                              },
                              separatorBuilder: (context, index) => Gap(16.h),
                            ),
                            SliverToBoxAdapter(child: Gap(24.h)),
                          ],
                      ],
                    );
                  }
                  return const SliverToBoxAdapter(child: SizedBox());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
