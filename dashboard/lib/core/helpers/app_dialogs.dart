import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:lottie/lottie.dart';
import 'package:material_dialogs/material_dialogs.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../localization/locale_keys.g.dart';
import '../themes/app_colors.dart';
import '../themes/app_text_styles.dart';
import '../widgets/app_text_button.dart';

class AppDialogs {
  /// Shows an app-themed dialog whose [builder] receives the dialog's **own**
  /// `dialogContext`. Always dismiss it with [dismiss] (or
  /// `Navigator.of(dialogContext).pop()`) — never pop the screen's route
  /// context, which is the root cause of the "Cancel blanks the screen" bug
  /// (FR-035, FR-046).
  ///
  /// The dialog surface is white with rounded corners, matching the app theme.
  static Future<T?> showAppDialog<T>(
    BuildContext context, {
    required Widget Function(BuildContext dialogContext) builder,
    bool barrierDismissible = true,
    EdgeInsetsGeometry? contentPadding,
    double? width,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: SizedBox(
          width: width ?? 480.w,
          child: Padding(
            padding: contentPadding ?? EdgeInsets.all(24.w),
            child: builder(dialogContext),
          ),
        ),
      ),
    );
  }

  /// Context-safe dismissal: pops the dialog using its own [dialogContext].
  /// Use this from inside a dialog's buttons so Cancel/Save never tears down
  /// the underlying screen route.
  static void dismiss(BuildContext dialogContext) {
    Navigator.of(dialogContext).pop();
  }

  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
        );
      },
    );
  }

  static void showDialogError(
    BuildContext context,
    String errorMessage, {
    void Function()? onPressed,
  }) {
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
            text: context.tr(LocaleKeys.common_ok),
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
        ];
      },
    );
  }

  /// Material date picker restyled with the app palette (dark-navy primary
  /// instead of the default purple/pink accents). Returns the picked date, or
  /// `null` if the dialog was dismissed.
  static Future<DateTime?> showThemedDatePicker(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.mainDarkBlueColor,
            onPrimary: Colors.white,
            onSurface: AppColors.mainDarkBlueColor,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.mainDarkBlueColor,
            ),
          ),
        ),
        child: child!,
      ),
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
              onCancel: () => context.pop(),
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
