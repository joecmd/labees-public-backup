import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import '../themes/app_text_styles.dart';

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
    this.isLoading = false,
    this.prefixIcon,
    this.loadingColor,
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
  final bool isLoading;
  final Widget? prefixIcon;

  /// Color of the in-button [CircularProgressIndicator] shown while
  /// [isLoading] is true. Defaults to white (contrasts the dark-navy fill);
  /// pass [AppColors.mainDarkBlueColor] for light/outlined buttons.
  final Color? loadingColor;

  Widget get _loadingIndicator => SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: loadingColor ?? Colors.white,
        ),
      );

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
        minimumSize: buttonMinSize ?? Size(double.infinity, 50.h),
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
          child: isLoading
              ? _loadingIndicator
              : child ??
                    (prefixIcon != null
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              prefixIcon!,
                              SizedBox(width: 8.w),
                              Text(
                                text,
                                key: ValueKey(text),
                                style:
                                    textStyle ??
                                    TextStyles.cairo24WhiteSemiBold,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          )
                        : Text(
                            text,
                            key: ValueKey(text),
                            style: textStyle ?? TextStyles.cairo24WhiteSemiBold,
                            textAlign: TextAlign.center,
                          )),
        ),
      ),
    );
  }
}
