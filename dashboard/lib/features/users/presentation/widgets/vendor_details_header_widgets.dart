import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';

/// Status badge shown in the Vendor Details header.
class VendorDetailsStatusBadge extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const VendorDetailsStatusBadge({
    super.key,
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 12.sp,
              fontWeight: FontWeightHelper.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined icon button used in the Vendor Details header.
class VendorDetailsOutlineButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color textColor;
  final VoidCallback onTap;

  const VendorDetailsOutlineButton({
    super.key,
    required this.label,
    required this.icon,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextButton(
      text: label,
      prefixIcon: Icon(icon, size: 16.sp, color: textColor),
      onPressed: onTap,
      backgroundColor: Colors.white,
      borderRadius: 8.r,
      buttonMinSize: Size.zero,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
      textStyle: TextStyle(
        fontFamily: FontFamilyHelper.cairo,
        fontSize: 14.sp,
        fontWeight: FontWeightHelper.medium,
        color: textColor,
      ),
    );
  }
}

/// Filled icon button using [AppTextButton] for the Vendor Details header.
class VendorDetailsFilledButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bgColor;
  final VoidCallback onTap;

  /// While true, the button shows an in-button spinner and is non-tappable —
  /// prevents a second save request firing mid-flight.
  final bool isLoading;

  const VendorDetailsFilledButton({
    super.key,
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextButton(
      text: label,
      isLoading: isLoading,
      prefixIcon: Icon(icon, size: 16.sp, color: Colors.white),
      onPressed: isLoading ? null : onTap,
      backgroundColor: bgColor,
      borderRadius: 8.r,
      buttonMinSize: Size.zero,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
      textStyle: TextStyle(
        fontFamily: FontFamilyHelper.cairo,
        fontSize: 14.sp,
        fontWeight: FontWeightHelper.medium,
        color: Colors.white,
      ),
    );
  }
}

/// Generic confirmation dialog for destructive actions on Vendor Details.
class VendorDetailsConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final Color confirmColor;
  final VoidCallback onConfirm;

  const VendorDetailsConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 18.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      content: Text(
        message,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 14.sp,
          color: AppColors.greyBlueColor,
        ),
      ),
      actions: [
        AppTextButton(
          text: 'Cancel',
          onPressed: () => Navigator.pop(context),
          backgroundColor: Colors.transparent,
          textStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        AppTextButton(
          text: confirmLabel,
          onPressed: onConfirm,
          backgroundColor: confirmColor,
          borderRadius: 8.r,
          textStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
