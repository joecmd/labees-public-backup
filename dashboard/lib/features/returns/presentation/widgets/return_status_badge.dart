import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

extension IssueStatusBadgeX on IssueStatus {
  Color get bgColor {
    switch (this) {
      case IssueStatus.submitted:
        return AppColors.pendingBadgeBg;
      case IssueStatus.underReview:
        return const Color(0xFFDBEAFE);
      case IssueStatus.resolved:
        return AppColors.approvedBadgeBg;
      case IssueStatus.rejected:
        return AppColors.rejectedBadgeBg;
    }
  }

  Color get textColor {
    switch (this) {
      case IssueStatus.submitted:
        return AppColors.pendingBadgeText;
      case IssueStatus.underReview:
        return const Color(0xFF1D4ED8);
      case IssueStatus.resolved:
        return AppColors.approvedBadgeText;
      case IssueStatus.rejected:
        return AppColors.rejectedBadgeText;
    }
  }

  String get label {
    switch (this) {
      case IssueStatus.submitted:
        return 'returns.submitted'.tr();
      case IssueStatus.underReview:
        return 'returns.under_review'.tr();
      case IssueStatus.resolved:
        return 'returns.resolved'.tr();
      case IssueStatus.rejected:
        return 'returns.rejected'.tr();
    }
  }
}

/// FR-033: the issue-type badge that replaces the status badge on the left
/// return cards. Colours reuse the existing app badge palette.
extension IssueTypeBadgeX on IssueType {
  Color get bgColor {
    switch (this) {
      case IssueType.missingItem:
        return AppColors.pendingBadgeBg;
      case IssueType.wrongItem:
        return const Color(0xFFDBEAFE);
      case IssueType.damagedItem:
        return AppColors.rejectedBadgeBg;
      case IssueType.lateOrder:
        return AppColors.approvedBadgeBg;
    }
  }

  Color get textColor {
    switch (this) {
      case IssueType.missingItem:
        return AppColors.pendingBadgeText;
      case IssueType.wrongItem:
        return const Color(0xFF1D4ED8);
      case IssueType.damagedItem:
        return AppColors.rejectedBadgeText;
      case IssueType.lateOrder:
        return AppColors.approvedBadgeText;
    }
  }

  String get label {
    switch (this) {
      case IssueType.missingItem:
        return 'returns.missing_item'.tr();
      case IssueType.wrongItem:
        return 'returns.wrong_item'.tr();
      case IssueType.damagedItem:
        return 'returns.damaged_item'.tr();
      case IssueType.lateOrder:
        return 'returns.late_order'.tr();
    }
  }
}

class IssueTypeBadge extends StatelessWidget {
  final IssueType type;

  const IssueTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: type.bgColor,
        borderRadius: BorderRadius.circular(15.r),
      ),
      alignment: Alignment.center,
      child: Text(
        type.label,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 10.sp,
          fontWeight: FontWeightHelper.regular,
          color: type.textColor,
        ),
      ),
    );
  }
}

class ReturnStatusBadge extends StatelessWidget {
  final IssueStatus status;

  const ReturnStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: status.bgColor,
        borderRadius: BorderRadius.circular(15.r),
      ),
      alignment: Alignment.center,
      child: Text(
        status.label,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 10.sp,
          fontWeight: FontWeightHelper.regular,
          color: status.textColor,
        ),
      ),
    );
  }
}
