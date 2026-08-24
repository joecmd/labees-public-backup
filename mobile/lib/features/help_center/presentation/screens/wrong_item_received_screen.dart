import 'dart:io';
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
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';
import 'package:labees/features/help_center/presentation/widgets/brand_name_field.dart';
import 'package:labees/features/help_center/presentation/widgets/order_item_picker.dart';
import 'package:labees/features/help_center/presentation/widgets/order_picker.dart';
import 'package:labees/features/help_center/presentation/widgets/photo_upload_box.dart';

@RoutePage()
class WrongItemReceivedScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const WrongItemReceivedScreen({super.key});
  static const String path = '/wrong-item-received';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<HelpCenterCubit>(), child: this);
  }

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
                        LabeesAppBar(title: context.tr(LocaleKeys.help_center_wrong_item_title)),
                        Text(
                          context.tr(LocaleKeys.help_center_wrong_item_header),
                          style: TextStyles.cairo16DarkBlueRegular,
                        ),
                        Gap(16.h),
                        const OrderPicker(),
                        Gap(12.h),
                        const BrandNameField(),
                        Gap(12.h),
                        BlocBuilder<HelpCenterCubit, HelpCenterState>(
                          buildWhen: (_, curr) => curr.maybeWhen(
                            itemIndexSelected: (_) => true,
                            orderSelected: (_) => true,
                            orElse: () => false,
                          ),
                          builder: (context, state) {
                            return OrderItemPicker(
                              selectedIndex: cubit.wrongSelectedItemIndex,
                              onChanged: (index) =>
                                  cubit.selectWrongItem(index),
                            );
                          },
                        ),
                        Gap(16.h),
                        Text(context.tr(LocaleKeys.help_center_photos), style: TextStyles.cairo18DarkBlueBold),
                        Gap(8.h),
                        BlocBuilder<HelpCenterCubit, HelpCenterState>(
                          buildWhen: (_, curr) => curr.maybeWhen(
                            imageFilePicked: () => true,
                            orElse: () => false,
                          ),
                          builder: (context, state) {
                            return PhotoUploadBox(
                              title: context.tr(LocaleKeys.help_center_upload_photos),
                              subtitle: context.tr(LocaleKeys.help_center_upload_photos_hint),
                              pendingFile: cubit.wrongPendingImage,
                              uploadedFiles: const [],
                              isUploading: false,
                              maxFiles: 1,
                              onImagePicked: (File file) =>
                                  cubit.selectWrongImage(file),
                            );
                          },
                        ),
                        Gap(16.h),
                        Text(
                          context.tr(LocaleKeys.help_center_what_to_do),
                          style: TextStyles.cairo18DarkBlueBold,
                        ),
                        Gap(12.h),
                        BlocBuilder<HelpCenterCubit, HelpCenterState>(
                          buildWhen: (_, curr) => curr.maybeWhen(
                            resolutionSelected: (_) => true,
                            orElse: () => false,
                          ),
                          builder: (context, state) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppTextButton(
                                  text: context.tr(LocaleKeys.help_center_refund),
                                  backgroundColor:
                                      cubit.wrongResolution ==
                                          WrongItemResolution.refund
                                      ? AppColors.mainDarkBlueColor
                                      : AppColors.offWhiteColor,
                                  textStyle:
                                      cubit.wrongResolution ==
                                          WrongItemResolution.refund
                                      ? TextStyles.cairo15WhiteRegular
                                      : TextStyles.cairo15DarkBlueSemiBold,
                                  borderRadius: 20,
                                  buttonMinSize: const Size(0, 0),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 32.w,
                                    vertical: 12.h,
                                  ),
                                  onPressed: () => cubit.selectWrongResolution(
                                    WrongItemResolution.refund,
                                  ),
                                ),
                                AppTextButton(
                                  text: context.tr(LocaleKeys.help_center_exchange),
                                  backgroundColor:
                                      cubit.wrongResolution ==
                                          WrongItemResolution.exchange
                                      ? AppColors.mainDarkBlueColor
                                      : AppColors.offWhiteColor,
                                  textStyle:
                                      cubit.wrongResolution ==
                                          WrongItemResolution.exchange
                                      ? TextStyles.cairo15WhiteRegular
                                      : TextStyles.cairo15DarkBlueSemiBold,
                                  borderRadius: 20,
                                  buttonMinSize: const Size(0, 0),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 32.w,
                                    vertical: 12.h,
                                  ),
                                  onPressed: () => cubit.selectWrongResolution(
                                    WrongItemResolution.exchange,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        Gap(16.h),
                      ],
                    ),
                  ),
                ),
                BlocBuilder<HelpCenterCubit, HelpCenterState>(
                  buildWhen: (_, curr) => curr.maybeWhen(
                    issueSubmitting: () => true,
                    issueSubmitSuccess: (_) => true,
                    issueSubmitError: (_) => true,
                    itemIndexSelected: (_) => true,
                    imageFilePicked: () => true,
                    orderSelected: (_) => true,
                    orElse: () => false,
                  ),
                  builder: (context, state) {
                    final isSubmitting = state.maybeWhen(
                      issueSubmitting: () => true,
                      orElse: () => false,
                    );
                    final canSubmit =
                        cubit.selectedOrderId != null &&
                        cubit.wrongSelectedItemIndex != null &&
                        cubit.wrongPendingImage != null;
                    return AppTextButton(
                      text: context.tr(LocaleKeys.help_center_submit_report),
                      backgroundColor: canSubmit
                          ? AppColors.mainDarkBlueColor
                          : AppColors.greyColor,
                      textStyle: TextStyles.cairo16WhiteSemiBold,
                      borderRadius: 24,
                      buttonMinSize: Size(double.maxFinite, 48.h),
                      onPressed: (isSubmitting || !canSubmit)
                          ? () {}
                          : () => cubit.reportWrongItem(),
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
