import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_filter_chip.dart';

class ReturnFilterRow extends StatelessWidget {
  final IssueStatus? selectedStatus;
  final IssueType? selectedType;
  final ValueChanged<IssueStatus?> onStatusChanged;
  final ValueChanged<IssueType?> onTypeChanged;

  const ReturnFilterRow({
    super.key,
    this.selectedStatus,
    this.selectedType,
    required this.onStatusChanged,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ReturnFilterChip<IssueStatus>(
            label: 'returns.status'.tr(),
            value: selectedStatus,
            items: [
              DropdownMenuItem(value: null, child: Text('returns.all'.tr())),
              DropdownMenuItem(
                value: IssueStatus.submitted,
                child: Text('returns.submitted'.tr()),
              ),
              DropdownMenuItem(
                value: IssueStatus.underReview,
                child: Text('returns.under_review'.tr()),
              ),
              DropdownMenuItem(
                value: IssueStatus.resolved,
                child: Text('returns.resolved'.tr()),
              ),
              DropdownMenuItem(
                value: IssueStatus.rejected,
                child: Text('returns.rejected'.tr()),
              ),
            ],
            onChanged: onStatusChanged,
          ),
        ),
        Gap(8.w),
        Expanded(
          child: ReturnFilterChip<IssueType>(
            label: 'returns.type'.tr(),
            value: selectedType,
            items: [
              DropdownMenuItem(value: null, child: Text('returns.all'.tr())),
              DropdownMenuItem(
                value: IssueType.missingItem,
                child: Text('returns.missing_item'.tr()),
              ),
              DropdownMenuItem(
                value: IssueType.wrongItem,
                child: Text('returns.wrong_item'.tr()),
              ),
              DropdownMenuItem(
                value: IssueType.damagedItem,
                child: Text('returns.damaged_item'.tr()),
              ),
              DropdownMenuItem(
                value: IssueType.lateOrder,
                child: Text('returns.late_order'.tr()),
              ),
            ],
            onChanged: onTypeChanged,
          ),
        ),
      ],
    );
  }
}
