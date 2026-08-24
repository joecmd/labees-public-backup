import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/help_center/presentation/widgets/picker_form_field.dart';

class AppPickerField<T> extends StatelessWidget {
  final String label;
  final String placeholder;
  final String? displayText;
  final bool isLoading;
  final bool isDisabled;
  final String sheetTitle;
  final double initialSize;
  final double minSize;
  final double maxSize;
  final Widget Function(ScrollController scrollController) sheetBodyBuilder;
  final VoidCallback? onOpen;

  const AppPickerField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.sheetTitle,
    required this.sheetBodyBuilder,
    this.displayText,
    this.isLoading = false,
    this.isDisabled = false,
    this.initialSize = 0.6,
    this.minSize = 0.4,
    this.maxSize = 0.9,
    this.onOpen,
  });

  void _openSheet(BuildContext context) {
    onOpen?.call();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: minSize,
        maxChildSize: maxSize,
        expand: false,
        builder: (_, scrollController) => _AppPickerSheet(
          title: sheetTitle,
          scrollController: scrollController,
          bodyBuilder: sheetBodyBuilder,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PickerFormField(
      label: label,
      displayText: displayText,
      placeholder: placeholder,
      isLoading: isLoading,
      isDisabled: isDisabled,
      onTap: (isDisabled || isLoading) ? null : () => _openSheet(context),
    );
  }
}

class _AppPickerSheet extends StatelessWidget {
  final String title;
  final ScrollController scrollController;
  final Widget Function(ScrollController) bodyBuilder;

  const _AppPickerSheet({
    required this.title,
    required this.scrollController,
    required this.bodyBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Gap(12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.greyColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Gap(16.h),
          Text(title, style: TextStyles.cairo18DarkBlueBold),
          Gap(12.h),
          Expanded(child: bodyBuilder(scrollController)),
          Gap(16.h),
        ],
      ),
    );
  }
}
