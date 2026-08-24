import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class BrandCategoriesTabBar extends StatefulWidget {
  const BrandCategoriesTabBar({
    super.key,
    required this.pageController,
    required this.categories,
  });
  final PageController pageController;
  final List<CategoryModel> categories;

  @override
  State<BrandCategoriesTabBar> createState() => _BrandCategoriesTabBarState();
}

class _BrandCategoriesTabBarState extends State<BrandCategoriesTabBar> {
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return BrandCategory(
            isSelected: selectedIndex == index,
            title: widget.categories[index].content ?? '',
            onTap: () {
              setState(() {
                if (selectedIndex != index) {
                  selectedIndex = index;
                  widget.pageController.jumpToPage(index);
                }
              });
            },
          );
        },
        separatorBuilder: (context, index) => Gap(32.w),
        itemCount: widget.categories.length,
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
  });
  final bool isSelected;
  final String title;
  final VoidCallback? onTap;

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
              Text(
                title,
                style: isSelected
                    ? TextStyles.cairo14DarkBlueBold
                    : TextStyles.cairo14greyBlueMedium,
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 8.h - (isSelected ? 3.h : 1.h),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: isSelected ? 3.h : 1.h,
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
