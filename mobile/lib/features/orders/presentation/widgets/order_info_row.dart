import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/styles.dart';

class OrderInfoRow extends StatelessWidget {
  const OrderInfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Text(label, style: TextStyles.cairo14greyBlueMedium),
          Gap(50.w),
          Expanded(
            child: Text(
              value,
              style: TextStyles.cairo14DarkBlueBold,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
