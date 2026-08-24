import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/features/brands/presentation/widgets/favorite_brand.dart';

class FavoriteBrandListView extends StatelessWidget {
  const FavoriteBrandListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 370.h,
      child: ListView.separated(
        padding: EdgeInsets.only(left: 14.w),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => const FavoriteBrand(),
        separatorBuilder: (context, index) => Gap(12.w),
        itemCount: 5,
      ),
    );
  }
}
