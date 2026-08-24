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
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';
import 'package:labees/features/help_center/presentation/widgets/brand_name_field.dart';
import 'package:labees/features/help_center/presentation/widgets/order_picker.dart';

@RoutePage()
class OrderLateScreen extends StatelessWidget implements AutoRouteWrapper {
  const OrderLateScreen({super.key});
  static const String path = '/order-late';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<HelpCenterCubit>(), child: this);
  }

  static final OutlineInputBorder _inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.offWhiteColor),
  );

  bool _isSubmitState(HelpCenterState s) => s.maybeWhen(
        issueSubmitting: () => true,
        issueSubmitSuccess: (_) => true,
        issueSubmitError: (_) => true,
        orElse: () => false,
      );

  bool _isOrderPickerState(HelpCenterState s) => s.maybeWhen(
        orderSelected: (_) => true,
        initial: () => true,
        orElse: () => false,
      );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HelpCenterCubit>();

    return BlocListener<HelpCenterCubit, HelpCenterState>(
      listener: (context, state) {
        state.maybeWhen(
          issueSubmitSuccess: (_) => AppDialogs.showDialogSuccess(
            context,
            context.tr(LocaleKeys.order_issues_submit_success),
          ),
          issueSubmitError: (message) =>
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
                        LabeesAppBar(title: context.tr(LocaleKeys.help_center_order_late_title)),
                        Text(
                          context.tr(LocaleKeys.help_center_order_late_header),
                          style: TextStyles.cairo16DarkBlueRegular,
                        ),
                        Gap(16.h),
                        const OrderPicker(),
                        Gap(12.h),
                        const BrandNameField(),
                        Gap(16.h),
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppColors.offWhiteColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr(LocaleKeys.help_center_important_info),
                                style: TextStyles.cairo18DarkBlueBold,
                              ),
                              Gap(8.h),
                              Text(
                                context.tr(LocaleKeys.help_center_late_order_note),
                                style: TextStyles.cairo16GreyBlueRegular,
                              ),
                            ],
                          ),
                        ),
                        Gap(16.h),
                        Text(
                          context.tr(LocaleKeys.help_center_additional_notes),
                          style: TextStyles.cairo18DarkBlueBold,
                        ),
                        Gap(8.h),
                        AppTextFormField(
                          controller: cubit.lateNotesController,
                          hintText: context.tr(LocaleKeys.help_center_additional_notes_hint),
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
                      _isSubmitState(curr) || _isOrderPickerState(curr),
                  builder: (context, state) {
                    final isSubmitting = state.maybeWhen(
                      issueSubmitting: () => true,
                      orElse: () => false,
                    );
                    final canSubmit = cubit.selectedOrderId != null;
                    return AppTextButton(
                      text: context.tr(LocaleKeys.help_center_report_late_order),
                      backgroundColor: canSubmit
                          ? AppColors.mainDarkBlueColor
                          : AppColors.greyColor,
                      textStyle: TextStyles.cairo16WhiteSemiBold,
                      borderRadius: 24,
                      buttonMinSize: Size(double.maxFinite, 48.h),
                      onPressed: (isSubmitting || !canSubmit)
                          ? () {}
                          : () => cubit.reportLateOrder(),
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
