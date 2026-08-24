import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:labees/features/help_center/presentation/widgets/order_item_picker.dart';
import 'package:labees/features/help_center/presentation/widgets/order_picker.dart';
import 'package:labees/features/help_center/presentation/widgets/photo_upload_box.dart';

@RoutePage()
class ItemMissingScreen extends StatelessWidget implements AutoRouteWrapper {
  const ItemMissingScreen({super.key});
  static const String path = '/item-missing';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<HelpCenterCubit>(), child: this);
  }

  static final OutlineInputBorder _inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.offWhiteColor),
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
                        LabeesAppBar(title: context.tr(LocaleKeys.help_center_item_missing_title)),
                        Text(
                          context.tr(LocaleKeys.help_center_item_missing_header),
                          style: TextStyles.cairo16DarkBlueRegular,
                        ),
                        Gap(16.h),
                        const OrderPicker(),
                        Gap(12.h),
                        OrderItemPicker(
                          selectedIndex: cubit.missingSelectedItemIndex,
                          onChanged: (index) => cubit.selectMissingItem(index),
                        ),
                        Gap(12.h),
                        const BrandNameField(),
                        Gap(16.h),
                        Text(
                          context.tr(LocaleKeys.help_center_upload_image_optional),
                          style: TextStyles.cairo18DarkBlueBold,
                        ),
                        Gap(8.h),
                        BlocBuilder<HelpCenterCubit, HelpCenterState>(
                          buildWhen: (_, curr) => curr.maybeWhen(
                            imageFilePicked: () => true,
                            orElse: () => false,
                          ),
                          builder: (context, state) {
                            return PhotoUploadBox(
                              title: context.tr(LocaleKeys.help_center_tap_to_upload),
                              subtitle: context.tr(LocaleKeys.help_center_upload_hint),
                              pendingFile: cubit.missingPendingImage,
                              uploadedFiles: const [],
                              isUploading: false,
                              maxFiles: 1,
                              onImagePicked: (File file) =>
                                  cubit.selectMissingImage(file),
                            );
                          },
                        ),
                        Gap(16.h),
                        Text(
                          context.tr(LocaleKeys.help_center_additional_notes),
                          style: TextStyles.cairo18DarkBlueBold,
                        ),
                        Gap(8.h),
                        AppTextFormField(
                          controller: cubit.missingNotesController,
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
                  buildWhen: (_, curr) => curr.maybeWhen(
                    issueSubmitting: () => true,
                    issueSubmitSuccess: (_) => true,
                    issueSubmitError: (_) => true,
                    itemIndexSelected: (_) => true,
                    imageFilePicked: () => true,
                    orElse: () => false,
                  ),
                  builder: (context, state) {
                    final isSubmitting = state.maybeWhen(
                      issueSubmitting: () => true,
                      orElse: () => false,
                    );
                    final canSubmit =
                        cubit.selectedOrderId != null &&
                        cubit.missingSelectedItemIndex != null;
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
                          : () => cubit.reportMissingItem(),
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
