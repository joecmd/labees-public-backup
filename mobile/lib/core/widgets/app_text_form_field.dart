import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppTextFormField extends StatefulWidget {
  const AppTextFormField({
    super.key,
    this.contentPadding,
    this.hintStyle,
    required this.hintText,
    this.suffixIcon,
    this.preffixIcon,
    this.isObscure = false,
    required this.validator,
    this.enabledBorder,
    this.focusedBorder,
    this.inputStyle,
    this.preffixWidget,
    this.suffixWidget,
    this.controller,
    this.errorWidgetBuilder,
    this.readOnly = false,
    this.onTap,
    this.fillColor,
    this.borderRadius,
    this.onChanged,
    this.onTextChangingStops,
    this.focusNode,
    this.autoFocus = false,
    this.maxLines = 1,
    this.minLines,
    this.textAlignVertical,
    this.height,
    this.onTapUpOutside,
    this.keyboardType,
  });
  final EdgeInsets? contentPadding;
  final TextStyle? hintStyle;
  final String hintText;
  final IconData? preffixIcon;
  final Widget? preffixWidget;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final TextStyle? inputStyle;
  final bool isObscure;
  final String? Function(String?) validator;
  final TextEditingController? controller;
  final Widget Function(BuildContext, String)? errorWidgetBuilder;
  final bool readOnly;
  final void Function()? onTap;
  final Color? fillColor;
  final double? borderRadius;
  final void Function(String)? onChanged;
  final void Function(String)? onTextChangingStops;
  final FocusNode? focusNode;
  final bool autoFocus;
  final int? maxLines;
  final int? minLines;
  final TextAlignVertical? textAlignVertical;
  final double? height;
  final void Function(PointerUpEvent)? onTapUpOutside;
  final TextInputType? keyboardType;

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  Timer? _debounce;

  void onSearchChanged(String query) {
    if (widget.onTextChangingStops == null) return;
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      // 🔍 Perform search here
      widget.onTextChangingStops?.call(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isExpanded = widget.height != null;
    return SizedBox(
      height: widget.height,
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        onTapUpOutside: widget.onTapUpOutside,
        readOnly: widget.readOnly,
        keyboardType: widget.keyboardType,
        autofocus: widget.autoFocus,
        onTap: widget.onTap,
        maxLines: isExpanded ? null : widget.maxLines,
        minLines: isExpanded ? null : widget.minLines,
        expands: isExpanded,
        textAlignVertical: widget.textAlignVertical,
        onTapOutside: (event) {
          FocusScope.of(context).unfocus();
        },
        onChanged: (String value) {
          if (widget.onChanged != null) {
            widget.onChanged!(value);
          }
          onSearchChanged(value);
        },
        errorBuilder: widget.errorWidgetBuilder,
        cursorColor: AppColors.mainDarkBlueColor,
        decoration: InputDecoration(
          isDense: true,
          filled: widget.fillColor != null,
          fillColor: widget.fillColor,
          contentPadding:
              widget.contentPadding ??
              EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
          hintStyle:
              widget.hintStyle?.copyWith(overflow: TextOverflow.ellipsis) ??
              TextStyles.cairo15DarkBlueRegular.copyWith(
                overflow: TextOverflow.ellipsis,
              ),
          hintText: widget.hintText,
          prefixIcon: widget.preffixIcon != null
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.contentPadding?.horizontal ?? 12.w,
                  ),
                  child: Icon(
                    widget.preffixIcon,
                    size: 20.sp,
                    color: AppColors.mainDarkBlueColor,
                  ),
                )
              : widget.preffixWidget != null
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.contentPadding?.horizontal ?? 12.w,
                  ),
                  child: widget.preffixWidget,
                )
              : null,
          prefixIconConstraints: BoxConstraints(),
          suffixIcon: widget.suffixIcon != null
              ? Icon(
                  widget.suffixIcon,
                  size: 24.sp,
                  color: AppColors.mainDarkBlueColor,
                )
              : widget.suffixWidget,
          enabledBorder:
              widget.enabledBorder ??
              OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
                borderSide: BorderSide(
                  color: AppColors.mainDarkBlueColor,
                  width: 1.3,
                ),
              ),
          focusedBorder:
              widget.focusedBorder ??
              OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
                borderSide: BorderSide(
                  color: AppColors.mainDarkBlueColor,
                  width: 1.3,
                ),
              ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
            borderSide: BorderSide(color: AppColors.redColor, width: 1.3),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
            borderSide: BorderSide(color: AppColors.redColor, width: 1.3),
          ),
        ),
        style: widget.inputStyle ?? TextStyles.cairo15DarkBlueRegular,
        obscureText: widget.isObscure,
        validator: (value) {
          return widget.validator(value);
        },
      ),
    );
  }
}
