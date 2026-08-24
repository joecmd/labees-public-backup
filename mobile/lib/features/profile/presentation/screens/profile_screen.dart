import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/widgets/guest_gate.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_section_item.dart';
import 'package:labees/core/widgets/app_section_with_header.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/orders/presentation/screens/my_orders_screen.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees/features/profile/presentation/widgets/profile_settings_section.dart';
import 'package:labees/features/profile/presentation/widgets/profile_text.dart';

@RoutePage()
class ProfileScreen extends StatelessWidget implements AutoRouteWrapper {
  const ProfileScreen({super.key});
  static const String path = 'profile';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProfileCubit>(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GuestGate(
          message: 'You are not logged in',
          subtitle: 'Sign in to view your profile.',
          child: BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              current is LogoutLoading || current is LogoutSuccess,
          listener: (context, state) {
            state.whenOrNull(
              logoutLoading: () {
                AppDialogs.showLoadingDialog(context);
              },
              logoutSuccess: () {
                context.router.pop();
                context.router.replaceAll([LoginRoute()]);
              },
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                LabeesAppBar(
                  title: context.tr(LocaleKeys.profile_profile),
                  showBackButton: false,
                ),
                Gap(16.h),
                ProfileText(),
                Gap(16.h),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        AppSectionWithHeader(
                          sectionName: context.tr(LocaleKeys.profile_myOrders),
                          children: [
                            AppSectionItem(
                              title: context.tr(LocaleKeys.profile_myOrders),
                              prefixIcon: CupertinoIcons.cube_box,
                              onTap: () {
                                context.router.pushPath(MyOrdersScreen.path);
                              },
                            ),
                          ],
                        ),
                        ProfileSettingsSection(),
                      ],
                    ),
                  ),
                ),
                Gap(16.h),
                AppTextButton(
                  text: context.tr(LocaleKeys.profile_logout),
                  onPressed: () {
                    context.read<ProfileCubit>().logout();
                  },
                  textStyle: TextStyles.cairo14RedBold,
                  borderRadius: 50,
                  backgroundColor: AppColors.offWhiteColor,
                  buttonMinSize: Size(double.maxFinite, 40.h),
                ),
                Gap(16.h),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
