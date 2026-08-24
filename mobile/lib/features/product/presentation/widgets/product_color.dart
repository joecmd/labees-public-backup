import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';

class ProductColor extends StatelessWidget {
  const ProductColor({
    super.key,
    this.selectedColor,
    this.selectedColorName,
    this.colorNames = const {},
    required this.onColorSelected,
    required this.indexes,
  });
  final String? selectedColor;
  final String? selectedColorName;
  final Map<String, String> colorNames;
  final Function(String) onColorSelected;
  final ProductVariantsIndexes indexes;

  @override
  Widget build(BuildContext context) {
    final selectedLabel = selectedColorName ?? colorNames[selectedColor];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          selectedLabel?.trim().isNotEmpty == true
              ? '${context.tr(LocaleKeys.product_color)}: $selectedLabel'
              : context.tr(LocaleKeys.product_color),
          style: TextStyles.cairo18BlackBold,
        ),
        Gap(12.h),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12.w,
          runSpacing: 12.h,
          children: indexes.colors.keys
              // Only show colours actually available for the selected size —
              // unavailable ones are removed entirely (no red X).
              .where((color) {
                final selectedSize = context
                    .read<ProductCubit>()
                    .selectedVariant!
                    .size;
                final intersection = indexes.sizes[selectedSize]!.intersection(
                  indexes.colors[color]!,
                );
                return intersection.isNotEmpty;
              })
              .map((color) {
                final swatch = _parseHexColor(color);
                final bool isSelected = selectedColor == color;
                return GestureDetector(
                  onTap: () {
                    if (!isSelected) onColorSelected(color);
                  },
                  // Outer subtle ring keeps the swatch visible on the white page;
                  // the inner contrast ring (white on dark / black on light)
                  // marks the SELECTED swatch clearly.
                  child: Container(
                    width: 52.r,
                    height: 52.r,
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(13.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.mainDarkBlueColor
                            : AppColors.heavyOffWhiteColor,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: swatch,
                        borderRadius: BorderRadius.circular(9.r),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                  ),
                );
              })
              .toList(),
        ),
      ],
    );
  }

  Color _parseHexColor(String value) {
    var hex = value.replaceAll('#', '').trim();
    if (hex.length == 3) {
      hex = hex.split('').map((character) => '$character$character').join();
    }
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) {
      return AppColors.greyColor;
    }
    return Color(int.parse('FF$hex', radix: 16));
  }
}
