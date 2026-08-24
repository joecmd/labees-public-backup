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

class ProductSize extends StatelessWidget {
  const ProductSize({
    super.key,
    this.selectedSize,
    required this.onSizeSelected,
    required this.indexes,
  });
  final String? selectedSize;
  final Function(String) onSizeSelected;
  final ProductVariantsIndexes indexes;

  @override
  Widget build(BuildContext context) {
    final normalizedSize = selectedSize?.trim().toUpperCase() ?? '';
    final isVolume = RegExp(
      r'(^|\s)(ML|L|OZ|G|KG)($|\s)',
    ).hasMatch(normalizedSize);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(
            isVolume ? LocaleKeys.product_volume : LocaleKeys.product_size,
          ),
          style: TextStyles.cairo18BlackBold,
        ),
        Gap(12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: indexes.sizes.keys.map((size) {
            bool isOption = true;
            final intersection = indexes
                .colors[context.read<ProductCubit>().selectedVariant!.color]!
                .intersection(indexes.sizes[size]!);
            if (intersection.isEmpty) {
              isOption = false;
            }
            return Opacity(
              opacity: isOption ? 1 : 0.5,
              child: GestureDetector(
                onTap: () {
                  if (size != selectedSize) {
                    onSizeSelected(size);
                  }
                },
                child: Container(
                  constraints: BoxConstraints(minWidth: 46.w),
                  height: 32.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: selectedSize == size
                        ? AppColors.mainDarkBlueColor
                        : AppColors.whiteColor,
                    border: Border.all(
                      color: AppColors.greyBlueColor,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    size,
                    style: selectedSize == size
                        ? TextStyles.cairo14WhiteMedium
                        : TextStyles.cairo14greyBlueMedium,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
