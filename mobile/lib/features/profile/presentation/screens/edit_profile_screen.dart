import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees/features/profile/presentation/widgets/change_password_form.dart';
import 'package:labees/features/profile/presentation/widgets/edit_profile_form.dart';

@RoutePage()
class EditProfileScreen extends StatelessWidget implements AutoRouteWrapper {
  const EditProfileScreen({super.key});
  static const String path = '/edit-profile';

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
        child: BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              current is UpdateProfileLoading ||
              current is UpdateProfileSuccess ||
              current is UpdateProfileError,
          listener: (context, state) {
            state.whenOrNull(
              updateProfileLoading: () {
                AppDialogs.showLoadingDialog(context);
              },
              updateProfileSuccess: (data) {
                context.pop();
                AppDialogs.showDialogSuccess(context, data);
              },
              updateProfileError: (message) {
                context.pop();
                AppDialogs.showDialogError(context, message);
              },
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                LabeesAppBar(
                  title: context.tr(LocaleKeys.profile_editProfile_editProfile),
                ),
                Gap(16.h),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        EditProfileForm(),
                        Gap(24.h),
                        ChangePasswordForm(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
