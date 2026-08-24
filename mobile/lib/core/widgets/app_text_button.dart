import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    this.onPressed,
    required this.text,
    this.textStyle,
    this.borderRadius,
    this.backgroundColor,
    this.padding,
    this.buttonMinSize,
    this.borderSide,
    this.child,
  });
  final VoidCallback? onPressed;
  final String text;
  final TextStyle? textStyle;
  final double? borderRadius;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final Size? buttonMinSize;
  final BorderSide? borderSide;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 8.0),
          side: borderSide ?? BorderSide.none,
        ),
        backgroundColor: backgroundColor ?? AppColors.mainDarkBlueColor,
        minimumSize: buttonMinSize ?? Size(double.maxFinite, 50.h),
        padding:
            padding ?? EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child:
              child ??
              Text(
                text,
                key: ValueKey(text),
                style: textStyle ?? TextStyles.cairo24WhiteSemiBold,
                textAlign: TextAlign.center,
              ),
        ),
      ),
    );
  }
}
