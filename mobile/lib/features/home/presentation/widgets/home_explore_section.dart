import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/features/home/presentation/widgets/lists/explore_brands_list.dart';
import 'package:labees/features/home/presentation/widgets/lists/explore_category_list.dart';

class HomeExploreSection extends StatelessWidget {
  const HomeExploreSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            context.tr(LocaleKeys.home_exploreCollections),
            style: TextStyles.cairo20DarkBlueBold,
          ),
        ),
        Gap(16.h),
        ExploreCategoryList(),
        Gap(40.h),
        ExploreBrandsList(),
      ],
    );
  }
}
