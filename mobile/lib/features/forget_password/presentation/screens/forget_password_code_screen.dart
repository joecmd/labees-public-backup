import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/app_code_field.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/forget_password/presentation/cubits/foreget_password_cubit.dart';
import 'package:labees/features/forget_password/presentation/cubits/forget_password_state.dart';
import 'package:labees/features/forget_password/presentation/widgets/didnt_receive_code.dart';

@RoutePage()
class ForgetPasswordCodeScreen extends StatefulWidget
    implements AutoRouteWrapper {
  const ForgetPasswordCodeScreen({super.key, required this.phoneNumber});
  static const String path = '/forget_password_code';

  final String phoneNumber;

  @override
  Widget wrappedRoute(BuildContext context) =>
      BlocProvider(create: (_) => getIt<ForgetPasswordCubit>(), child: this);

  @override
  State<ForgetPasswordCodeScreen> createState() =>
      _ForgetPasswordCodeScreenState();
}

class _ForgetPasswordCodeScreenState extends State<ForgetPasswordCodeScreen> {
  bool _verified = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ForgetPasswordCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(LocaleKeys.auth_forgetPassword))),
      body: SafeArea(
        child: BlocListener<ForgetPasswordCubit, ForgetPasswordState>(
          listener: (context, state) => state.whenOrNull(
            codeError: (_) => AppDialogs.showDialogError(
              context,
              context.tr(LocaleKeys.auth_recoveryError),
            ),
            submitCodeSuccess: (_) => setState(() => _verified = true),
            resetSuccess: (_) => AppDialogs.showDialogSuccess(
              context,
              context.tr(LocaleKeys.auth_resetSuccess),
              onPressed: () => context.router.popUntilRoot(),
            ),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Gap(30.h),
                Text(
                  _verified
                      ? context.tr(LocaleKeys.auth_createNewPassword)
                      : context.tr(
                          LocaleKeys.auth_pleaseEnterTheVerificationCode,
                        ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Gap(32.h),
                if (!_verified) ...[
                  AppCodeField(
                    controller: cubit.forgetPasswordCodeController,
                    validator: (_) => null,
                  ),
                  Gap(24.h),
                  AppTextButton(
                    text: context.tr(LocaleKeys.common_continueWord),
                    onPressed: () => cubit.submitCode(widget.phoneNumber),
                  ),
                  Gap(30.h),
                  DidntReceiveCode(phoneNumber: widget.phoneNumber),
                ] else ...[
                  AppTextFormField(
                    controller: cubit.newPasswordController,
                    hintText: context.tr(LocaleKeys.auth_newPassword),
                    isObscure: true,
                    validator: (_) => null,
                  ),
                  Gap(16.h),
                  AppTextFormField(
                    controller: cubit.confirmPasswordController,
                    hintText: context.tr(LocaleKeys.auth_confirmNewPassword),
                    isObscure: true,
                    validator: (_) => null,
                  ),
                  Gap(24.h),
                  AppTextButton(
                    text: context.tr(LocaleKeys.auth_resetPassword),
                    onPressed: () {
                      final password = cubit.newPasswordController.text;
                      if (password.length < 6 ||
                          password != cubit.confirmPasswordController.text) {
                        AppDialogs.showDialogError(
                          context,
                          context.tr(LocaleKeys.auth_passwordResetValidation),
                        );
                        return;
                      }
                      cubit.resetPassword();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
