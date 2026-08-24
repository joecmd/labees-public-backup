import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class FaqTile extends StatelessWidget {
  const FaqTile({
    super.key,
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.offWhiteColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
          title: Text(question, style: TextStyles.cairo16DarkBlueMedium),
          trailing: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.mainDarkBlueColor,
            size: 22.sp,
          ),
          children: [
            Text(answer, style: TextStyles.cairo16GreyMedium),
          ],
        ),
      ),
    );
  }
}
