import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/styles.dart';

class AppSectionWithHeader extends StatelessWidget {
  const AppSectionWithHeader({
    super.key,
    required this.sectionName,
    this.children = const [],
  });
  final String sectionName;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sectionName, style: TextStyles.cairo20DarkBlueBold),
        Gap(16.h),
        ...children,
      ],
    );
  }
}
