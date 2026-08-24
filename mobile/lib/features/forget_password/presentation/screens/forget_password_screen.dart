import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/widgets/app_phone_number_field.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/forget_password/presentation/cubits/foreget_password_cubit.dart';
import 'package:labees/features/forget_password/presentation/cubits/forget_password_state.dart';

@RoutePage()
class ForgetPasswordScreen extends StatelessWidget implements AutoRouteWrapper {
  const ForgetPasswordScreen({super.key});
  static const String path = '/forget_password';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ForgetPasswordCubit>(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<ForgetPasswordCubit, ForgetPasswordState>(
          listenWhen: (previous, current) =>
              current is SubmitNumberError ||
              current is SubmitNumberSuccess ||
              current is SubmitNumberLoading,
          listener: (context, state) {
            state.whenOrNull(
              submitNumberLoading: () {
                AppDialogs.showLoadingDialog(context);
              },
              submitNumberSuccess: (data) {
                context.pop();
                context.router.push(
                  ForgetPasswordCodeRoute(
                    phoneNumber: ForgetPasswordCubit.qatarPhone(
                      context
                          .read<ForgetPasswordCubit>()
                          .phoneNumberController
                          .text,
                    ),
                  ),
                );
              },
              submitNumberError: (_) {
                context.pop();
                AppDialogs.showDialogError(
                  context,
                  context.tr(LocaleKeys.auth_recoveryError),
                );
              },
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 26.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Gap(70.h),
                  Hero(
                    tag: kLogoTag,
                    child: Image.asset(
                      AppImages.wordmarkNavy,
                      width: 126.w,
                      height: 85.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Gap(100.h),
                  AppPhoneNumberField(
                    controller: context
                        .read<ForgetPasswordCubit>()
                        .phoneNumberController,
                    hintText: context.tr(LocaleKeys.auth_phoneHint),
                    invalidNumberMessage: context.tr(
                      LocaleKeys.auth_phoneErrorMessage,
                    ),
                  ),
                  Gap(32.h),
                  AppTextButton(
                    onPressed: () {
                      _validateAndContinue(context);
                    },
                    text: context.tr(LocaleKeys.common_continueWord),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _validateAndContinue(BuildContext context) {
    if (context.read<ForgetPasswordCubit>().phoneNumberController.text.length ==
        8) {
      context.read<ForgetPasswordCubit>().submitPhoneNumber();
    }
  }
}
