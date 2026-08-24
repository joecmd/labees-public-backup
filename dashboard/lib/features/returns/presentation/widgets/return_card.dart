import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_status_badge.dart';

class ReturnCard extends StatelessWidget {
  final String customerName;
  final String orderNumber;
  final String productName;
  final String requestedDate;
  // FR-032/FR-033: the card badge shows the issue TYPE, not the status.
  final IssueType? type;
  final IssueStatus status;
  final bool isSelected;

  const ReturnCard({
    super.key,
    required this.customerName,
    required this.orderNumber,
    required this.productName,
    required this.requestedDate,
    required this.type,
    required this.status,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: isSelected
            ? Border.all(color: AppColors.mainDarkBlueColor, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                customerName,
                style: TextStyles.cairo18BlackBold.copyWith(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              ReturnStatusBadge(status: status),
            ],
          ),
          Text(orderNumber, style: TextStyles.cairo16GreyBlueRegular),
          Gap(8.h),
          Row(
            children: [
              Container(
                width: 60.w,
                height: 80.h,
                decoration: BoxDecoration(
                  color: AppColors.offWhiteColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  FontAwesomeIcons.shirt,
                  size: 24.sp,
                  color: AppColors.greyBlueColor,
                ),
              ),
              Gap(10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (productName.isNotEmpty)
                    Text(productName, style: TextStyles.cairo16DarkBlueMedium),
                  Gap(2.h),
                  if (type != null) ...[IssueTypeBadge(type: type!), Gap(4.h)],
                  Text(
                    '${'returns.requested'.tr()}: $requestedDate',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 10.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
