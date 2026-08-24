import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/help_center/data/models/cancel_order_request_model.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';
import 'package:labees/features/help_center/presentation/widgets/order_picker.dart';

@RoutePage()
class CancelOrderScreen extends StatelessWidget implements AutoRouteWrapper {
  const CancelOrderScreen({super.key});
  static const String path = '/cancel-order';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<HelpCenterCubit>(), child: this);
  }

  static final OutlineInputBorder _inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.offWhiteColor),
  );

  bool _isCancelSubmitState(HelpCenterState s) => s.maybeWhen(
    cancelSubmitting: () => true,
    cancelSubmitSuccess: (_) => true,
    cancelSubmitError: (_) => true,
    orElse: () => false,
  );

  bool _isOrderPickerState(HelpCenterState s) => s.maybeWhen(
    orderSelected: (_) => true,
    initial: () => true,
    orElse: () => false,
  );

  void _submit(BuildContext context) {
    final cubit = context.read<HelpCenterCubit>();
    final reason = cubit.reasonController.text.trim();
    if (cubit.selectedOrderId == null || reason.isEmpty) return;

    cubit.cancelOrder(
      CancelOrderRequestModel(
        reason: reason,
        comments: cubit.commentsController.text.trim().isEmpty
            ? null
            : cubit.commentsController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HelpCenterCubit>();

    return BlocListener<HelpCenterCubit, HelpCenterState>(
      listener: (context, state) {
        state.maybeWhen(
          cancelSubmitSuccess: (_) => AppDialogs.showDialogSuccess(
            context,
            context.tr(LocaleKeys.order_issues_cancel_success),
          ),
          cancelSubmitError: (message) =>
              AppDialogs.showDialogError(context, message),
          orElse: () {},
        );
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabeesAppBar(title: context.tr(LocaleKeys.help_center_cancel_order_title)),
                        Text(
                          context.tr(LocaleKeys.help_center_cancel_order_header),
                          style: TextStyles.cairo16DarkBlueRegular,
                        ),
                        Gap(16.h),
                        const OrderPicker(),
                        Gap(16.h),
                        Text(
                          context.tr(LocaleKeys.help_center_reason_for_cancellation),
                          style: TextStyles.cairo18DarkBlueBold,
                        ),
                        Gap(8.h),
                        AppTextFormField(
                          controller: cubit.reasonController,
                          hintText: context.tr(LocaleKeys.help_center_reason_hint),
                          borderRadius: 12,
                          enabledBorder: _inputBorder,
                          focusedBorder: _inputBorder,
                          validator: (_) => null,
                        ),
                        Gap(12.h),
                        Text(
                          context.tr(LocaleKeys.help_center_additional_comments),
                          style: TextStyles.cairo18DarkBlueBold,
                        ),
                        Gap(8.h),
                        AppTextFormField(
                          controller: cubit.commentsController,
                          hintText: context.tr(LocaleKeys.help_center_additional_comments_hint),
                          hintStyle: TextStyles.cairo16GreyBlueRegular,
                          inputStyle: TextStyles.cairo16DarkBlueRegular,
                          borderRadius: 12,
                          enabledBorder: _inputBorder,
                          focusedBorder: _inputBorder,
                          validator: (_) => null,
                          height: 144.h,
                          textAlignVertical: TextAlignVertical.top,
                        ),
                        Gap(16.h),
                      ],
                    ),
                  ),
                ),
                BlocBuilder<HelpCenterCubit, HelpCenterState>(
                  buildWhen: (_, curr) =>
                      _isCancelSubmitState(curr) || _isOrderPickerState(curr),
                  builder: (context, state) {
                    final isSubmitting = state.maybeWhen(
                      cancelSubmitting: () => true,
                      orElse: () => false,
                    );
                    final canSubmit = cubit.selectedOrderId != null;
                    return AppTextButton(
                      text: context.tr(LocaleKeys.help_center_cancel_order_title),
                      backgroundColor: canSubmit
                          ? AppColors.mainDarkBlueColor
                          : AppColors.greyColor,
                      textStyle: TextStyles.cairo16WhiteSemiBold,
                      borderRadius: 24,
                      buttonMinSize: Size(double.maxFinite, 48.h),
                      onPressed: (isSubmitting || !canSubmit)
                          ? () {}
                          : () => _submit(context),
                    );
                  },
                ),
                Gap(12.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
