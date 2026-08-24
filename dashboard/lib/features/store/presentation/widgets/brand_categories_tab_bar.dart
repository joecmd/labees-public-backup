import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/features/store/data/models/brand_category_model.dart';

class BrandCategoriesTabBar extends StatefulWidget {
  const BrandCategoriesTabBar({
    super.key,
    required this.categories,
    this.selectedCategoryId,
    this.onTabSelected,
    this.onAddSection,
    this.onRemoveSection,
  });

  final List<BrandCategoryModel> categories;
  final String? selectedCategoryId;
  final void Function(String categoryId)? onTabSelected;
  final VoidCallback? onAddSection;
  final void Function(BrandCategoryModel category)? onRemoveSection;

  @override
  State<BrandCategoriesTabBar> createState() => _BrandCategoriesTabBarState();
}

class _BrandCategoriesTabBarState extends State<BrandCategoriesTabBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0)),
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...List.generate(widget.categories.length, (index) {
              final cat = widget.categories[index];
              final label = cat.content ?? cat.slug ?? '';
              return Padding(
                padding: EdgeInsetsDirectional.only(
                  start: index == 0 ? 0 : 32.w,
                ),
                child: BrandCategory(
                  isSelected: widget.selectedCategoryId == cat.id,
                  title: label,
                  onTap: () {
                    if (widget.selectedCategoryId != cat.id) {
                      widget.onTabSelected?.call(cat.id);
                    }
                  },
                  onRemove: widget.onRemoveSection == null
                      ? null
                      : () => widget.onRemoveSection!(cat),
                ),
              );
            }),
            Gap(32.w),
            InkWell(
              onTap: widget.onAddSection,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text(
                      'Add Section +',
                      style: TextStyles.cairo22DarkBlueBold.copyWith(
                        color: AppColors.greyBlueColor.withAlpha(150),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BrandCategory extends StatelessWidget {
  const BrandCategory({
    super.key,
    this.isSelected = false,
    required this.title,
    this.onTap,
    this.onRemove,
  });
  final bool isSelected;
  final String title;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              Gap(8.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: isSelected
                        ? TextStyles.cairo22DarkBlueBold
                        : TextStyles.cairo22DarkBlueBold.copyWith(
                            color: AppColors.greyBlueColor,
                          ),
                  ),
                  if (onRemove != null) ...[
                    Gap(6.w),
                    Tooltip(
                      message: 'store.remove_section'.tr(),
                      child: InkWell(
                        onTap: onRemove,
                        borderRadius: BorderRadius.circular(16.r),
                        child: Padding(
                          padding: EdgeInsets.all(3.r),
                          child: Icon(
                            Icons.close,
                            size: 16.sp,
                            color: AppColors.greyBlueColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 8.h - (isSelected ? 3.h : 0.h),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: isSelected ? 3.h : 0.h,
                width: double.infinity,
                color: isSelected
                    ? AppColors.mainDarkBlueColor
                    : AppColors.greyBlueColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
