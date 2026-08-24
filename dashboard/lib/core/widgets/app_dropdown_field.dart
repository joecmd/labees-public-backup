import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import '../themes/app_text_styles.dart';

/// Generic dropdown field used across vendor and admin screens.
///
/// Styled to match the design system: filled `#efefef` background, no border,
/// 8 px rounded corners, left-16 / right-8 asymmetric padding.
///
/// [onChanged] is only invoked when the newly selected value differs from
/// the current [value].
///
/// When [isClearable] is true and a [value] is selected, the trailing chevron
/// is replaced with a close icon that clears the selection.
///
/// When [validator] is provided, the field participates in the enclosing [Form]
/// (validated on `Form.validate()`). It is built on [DropdownButtonFormField]
/// with the same [InputDecoration] as `AppTextFormField`, so the error border
/// and error message render identically to the text fields.
class AppDropdownField<T> extends StatefulWidget {
  const AppDropdownField({
    super.key,
    required this.items,
    required this.hintText,
    required this.onChanged,
    this.value,
    this.isClearable = false,
    this.borderRadius,
    this.backgroundColor,
    this.textStyle,
    this.width = 200,
    this.validator,
  });

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final String hintText;
  final ValueChanged<T?> onChanged;
  final bool isClearable;
  final double? borderRadius;
  final Color? backgroundColor;
  final TextStyle? textStyle;

  /// Field width. Defaults to a fixed 200 px; pass [double.infinity] to fill the
  /// available width of a bounded parent (e.g. a card column).
  final double width;

  /// Optional validator. When set, the field joins the enclosing [Form] and is
  /// checked on `Form.validate()`. Validation always runs against the current
  /// selection, so programmatic changes (e.g. edit-mode preselect) validate too.
  final String? Function(T?)? validator;

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  // Keyed so the clear action can push the new (null) value into the field's
  // form state, which re-runs validation immediately.
  final GlobalKey<FormFieldState<T>> _fieldKey = GlobalKey<FormFieldState<T>>();

  late T? _value = widget.value;

  @override
  void didUpdateWidget(AppDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    // DropdownButton asserts the value matches exactly one item; guard against a
    // stale/unloaded selection (e.g. an edit-mode id whose option isn't in the
    // list yet) by falling back to the hint instead of crashing.
    final T? effectiveValue =
        _value != null &&
            widget.items.where((item) => item.value == _value).length == 1
        ? _value
        : null;

    final double radius = widget.borderRadius ?? 8.r;
    final Color fillColor = widget.backgroundColor ?? AppColors.offWhiteColor;
    final TextStyle style =
        widget.textStyle ?? TextStyles.cairo14DarkBlueMedium;

    // Borderless in normal/focused states (design system look); red border only
    // when the field is in error — mirrors AppTextFormField's error borders.
    OutlineInputBorder borderless() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide.none,
    );
    OutlineInputBorder errorBorder() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: AppColors.redColor, width: 1.3),
    );

    final Widget trailingIcon = widget.isClearable && effectiveValue != null
        ? GestureDetector(
            onTap: () {
              setState(() => _value = null);
              widget.onChanged(null);
              _fieldKey.currentState?.didChange(null);
            },
            child: Icon(
              Icons.close,
              size: 16.sp,
              color: AppColors.mainDarkBlueColor,
            ),
          )
        : Icon(
            Icons.keyboard_arrow_down,
            size: 20.sp,
            color: AppColors.mainDarkBlueColor,
          );

    return SizedBox(
      width: widget.width,
      child: DropdownButtonFormField<T>(
        key: _fieldKey,
        // Controlled value: we drive the selection (edit-mode preselect, clear,
        // and the exactly-one-item guard). `initialValue` would let the field
        // own its state and ignore those programmatic updates.
        // ignore: deprecated_member_use
        value: effectiveValue,
        isExpanded: true,
        hint: Text(widget.hintText, style: style),
        icon: trailingIcon,
        iconSize: 20.sp,
        style: style,
        dropdownColor: fillColor,
        borderRadius: BorderRadius.circular(8.r),
        menuMaxHeight: 300.h,
        // Validate the live selection (_value), not the widget's value arg, so
        // programmatic changes validate correctly on Save.
        validator: widget.validator == null
            ? null
            : (_) => widget.validator!(_value),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: (newValue) {
          if (newValue != _value) {
            setState(() => _value = newValue);
            widget.onChanged(newValue);
          }
        },
        items: widget.items,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: fillColor,
          contentPadding: EdgeInsets.only(
            left: 16.w,
            right: 8.w,
            top: 14.h,
            bottom: 14.h,
          ),
          border: borderless(),
          enabledBorder: borderless(),
          focusedBorder: borderless(),
          errorBorder: errorBorder(),
          focusedErrorBorder: errorBorder(),
        ),
      ),
    );
  }
}
