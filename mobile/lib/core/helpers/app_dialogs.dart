import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:lottie/lottie.dart';
import 'package:material_dialogs/material_dialogs.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class AppDialogs {
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: CircularProgressIndicator(
            color: AppColors.mainDarkBlueColor,
          ),
        );
      },
    );
  }
  
  static void showDialogError(BuildContext context, String errorMessage, {void Function()? onPressed}) {
    Dialogs.materialDialog(
      color: Colors.white,
      msg: errorMessage,
      msgAlign: TextAlign.center,
      msgStyle: TextStyles.cairo15DarkBlueRegular,
      titleStyle: TextStyles.cairo15DarkBlueSemiBold,
      title: context.tr(LocaleKeys.dialog_error),
      lottieBuilder: Lottie.asset(AppImages.lottieFailed, fit: BoxFit.contain),
      context: context,
      actionsBuilder: (context) {
        return [
          AppTextButton(
            text: context.tr(LocaleKeys.common_ok),
            backgroundColor: Colors.red,
            textStyle: TextStyles.cairo15WhiteRegular,
            buttonMinSize: Size(double.maxFinite, 0),
            onPressed: () {
              Navigator.pop(context);
              if (onPressed != null) {
                onPressed();
              }
            },
          ),
        ];
      },
    );
  }

  static void showDialogSuccess(
    BuildContext context,
    String message, {
    void Function()? onPressed,
    String? primaryText,
    String? secondaryText,
    void Function()? onSecondaryPressed,
  }) {
    Dialogs.materialDialog(
      color: Colors.white,
      msg: message,
      msgStyle: TextStyles.cairo15DarkBlueRegular,
      titleStyle: TextStyles.cairo15DarkBlueSemiBold,
      title: context.tr(LocaleKeys.dialog_success),
      lottieBuilder: Lottie.asset(AppImages.lottieSuccess, fit: BoxFit.contain),
      context: context,
      actionsBuilder: (context) {
        return [
          AppTextButton(
            text: primaryText ?? context.tr(LocaleKeys.common_ok),
            backgroundColor: AppColors.mainDarkBlueColor,
            textStyle: TextStyles.cairo15WhiteRegular,
            buttonMinSize: Size(double.maxFinite, 0),
            onPressed: () {
              Navigator.pop(context);
              if (onPressed != null) {
                onPressed();
              }
            },
          ),
          // Optional secondary action (e.g. "Continue Shopping"): a lighter
          // outlined button shown beneath the primary one when provided.
          if (secondaryText != null)
            AppTextButton(
              text: secondaryText,
              backgroundColor: AppColors.whiteColor,
              textStyle: TextStyles.cairo15DarkBlueRegular,
              borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
              buttonMinSize: Size(double.maxFinite, 0),
              onPressed: () {
                Navigator.pop(context);
                if (onSecondaryPressed != null) {
                  onSecondaryPressed();
                }
              },
            ),
        ];
      },
    );
  }

  static void showDatePickerDialog(
    BuildContext context, {
    required Function(DateTime) onDateSelected,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.offWhiteColor,
          content: SizedBox(
            height: 400.h,
            width: double.maxFinite,
            child: SfDateRangePicker(
              backgroundColor: Colors.transparent,
              // Header style
              headerStyle: DateRangePickerHeaderStyle(
                backgroundColor: Colors.transparent,
                textStyle: TextStyles.cairo18DarkBlueSemiBold,
              ),
              headerHeight: 40.h,
              // Selected date
              selectionShape: DateRangePickerSelectionShape.rectangle,
              selectionTextStyle: TextStyles.cairo15WhiteRegular,
              selectionColor: AppColors.mainDarkBlueColor,
              // Other Month Days Style
              monthCellStyle: DateRangePickerMonthCellStyle(
                textStyle: TextStyles.cairo15DarkBlueRegular,
                todayTextStyle: TextStyles.cairo15DarkBlueRegular,
              ),
              todayHighlightColor: AppColors.mainDarkBlueColor,
              // Action Buttons
              showActionButtons: true,
              onCancel: () => context.router.pop(),
              onSubmit: (data) {
                if (data == null) {
                  return;
                }
                final selectedDate = data as DateTime;
                onDateSelected(selectedDate);
                context.pop();
              },
              // Year Months Style
              yearCellStyle: DateRangePickerYearCellStyle(
                textStyle: TextStyles.cairo18DarkBlueRegular,
                todayTextStyle: TextStyles.cairo18DarkBlueRegular,
              ),
              toggleDaySelection: true,
              showNavigationArrow: true,
            ),
          ),
        );
      },
    );
  }
}
