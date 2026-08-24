import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';

class PickerFormField extends StatefulWidget {
  final String label;
  final String? displayText;
  final String placeholder;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isDisabled;

  const PickerFormField({
    super.key,
    required this.label,
    required this.placeholder,
    this.displayText,
    this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
  });

  @override
  State<PickerFormField> createState() => _PickerFormFieldState();
}

class _PickerFormFieldState extends State<PickerFormField> {
  late final TextEditingController _controller;

  static final OutlineInputBorder _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.offWhiteColor),
  );

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.displayText ?? '');
  }

  @override
  void didUpdateWidget(PickerFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.displayText != widget.displayText) {
      _controller.text = widget.displayText ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: TextStyles.cairo18DarkBlueBold),
        Gap(8.h),
        AppTextFormField(
          controller: _controller,
          hintText: widget.placeholder,
          hintStyle: TextStyles.cairo16GreyBlueRegular,
          readOnly: true,
          onTap: (widget.isDisabled || widget.isLoading) ? null : widget.onTap,
          fillColor: widget.isDisabled
              ? AppColors.offWhiteColor.withValues(alpha: 0.3)
              : null,
          enabledBorder: _border,
          focusedBorder: _border,
          borderRadius: 12,
          validator: (_) => null,
          suffixWidget: widget.isLoading
              ? Padding(
                  padding: EdgeInsets.all(12.r),
                  child: SizedBox(
                    width: 16.w,
                    height: 16.h,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                )
              : const Icon(Icons.arrow_drop_down),
        ),
      ],
    );
  }
}
