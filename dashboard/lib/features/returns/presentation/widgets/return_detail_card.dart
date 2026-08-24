import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_detail_model.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_detail_field.dart';

class ReturnDetailCard extends StatelessWidget {
  final IssueDetailModel? issue;
  final String? customerName;

  const ReturnDetailCard({super.key, this.issue, this.customerName});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'returns.details'.tr(),
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.changa,
                    fontSize: 25.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                Gap(16.h),
                Row(
                  children: [
                    ReturnDetailField(
                      label: 'returns.customer'.tr(),
                      // customerName comes from selected list item (not in detail response)
                      value: customerName ?? '',
                    ),
                    Gap(20.w),
                    ReturnDetailField(
                      label: 'returns.order_date'.tr(),
                      value: issue == null
                          ? ''
                          : DateFormat(
                              'MMMM d, y',
                            ).format(issue!.orderCreatedAt),
                    ),
                  ],
                ),
                Gap(16.h),
                Row(
                  children: [
                    ReturnDetailField(
                      label: 'returns.ticket'.tr(),
                      value: issue != null ? '#${issue!.ticketNumber}' : '#',
                    ),
                    Gap(20.w),
                    ReturnDetailField(
                      label: 'returns.return_requested'.tr(),
                      value: issue != null
                          ? DateFormat('MMMM d, y').format(issue!.createdAt)
                          : '',
                    ),
                  ],
                ),
                Gap(16.h),
                Row(
                  children: [
                    ReturnDetailField(
                      label: 'returns.issue_reason'.tr(),
                      value: _issueTypeLabel(issue?.type),
                    ),
                    if (issue?.resolution != null) ...[
                      Gap(20.w),
                      ReturnDetailField(
                        label: 'returns.requested_resolution'.tr(),
                        value: 'returns.${issue!.resolution}'.tr(),
                      ),
                    ] else
                      const Spacer(),
                  ],
                ),
                Gap(16.h),
                Text(
                  'returns.customer_comments'.tr(),
                  style: TextStyles.cairo16GreyBlueRegular,
                ),
                Gap(8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Text(
                    issue?.notes?.trim().isNotEmpty == true
                        ? issue!.notes!
                        : 'returns.no_comment'.tr(),
                    style: TextStyles.cairo16GreyBlueRegular,
                  ),
                ),
                Gap(16.h),
                Divider(
                  color: AppColors.greyBlueColor.withValues(alpha: 0.3),
                  thickness: 0.5,
                ),
                Gap(12.h),
                Text(
                  'returns.product_information'.tr(),
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.changa,
                    fontSize: 25.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                Gap(16.h),
                if (issue?.orderItem == null)
                  Text(
                    'returns.order_level_issue'.tr(),
                    style: TextStyles.cairo16GreyBlueRegular,
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProductImage(issue!.orderItem?.imagePath),
                      Gap(16.w),
                      Expanded(
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  issue!.orderItem?.name ?? '',
                                  style: TextStyles.cairo18BlackBold.copyWith(
                                    color: AppColors.mainDarkBlueColor,
                                  ),
                                ),
                                Gap(4.h),
                                Text(
                                  '${'returns.size'.tr()}: ${issue!.orderItem?.variantDetails?.size ?? '-'}',
                                  style: TextStyles.cairo16GreyBlueRegular,
                                ),
                              ],
                            ),
                            MaxGap(60.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${'returns.price_paid'.tr()}: ${issue!.priceAtPurchase?.toStringAsFixed(2) ?? '-'} QAR',
                                  style: TextStyles.cairo16GreyBlueRegular,
                                ),
                                Gap(4.h),
                                Text(
                                  '${'returns.color'.tr()}: ${issue!.orderItem?.variantDetails?.color ?? '-'}',
                                  style: TextStyles.cairo16GreyBlueRegular,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                if (issue != null && issue!.attachmentUrls.isNotEmpty) ...[
                  Gap(16.h),
                  Divider(
                    color: AppColors.greyBlueColor.withValues(alpha: 0.3),
                    thickness: 0.5,
                  ),
                  Gap(12.h),
                  Text(
                    'returns.attachments'.tr(),
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.changa,
                      fontSize: 20.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  Gap(8.h),
                  SizedBox(
                    height: 90.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: issue!.attachmentUrls.length,
                      separatorBuilder: (_, _) => Gap(8.w),
                      itemBuilder: (_, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: CachedNetworkImage(
                          imageUrl: issue!.attachmentUrls[i],
                          width: 80.w,
                          height: 90.h,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              Container(color: AppColors.offWhiteColor),
                          errorWidget: (context, url, err) => Container(
                            color: AppColors.offWhiteColor,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.greyBlueColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (issue?.adminNote?.trim().isNotEmpty == true) ...[
                  Gap(16.h),
                  Divider(
                    color: AppColors.greyBlueColor.withValues(alpha: 0.3),
                    thickness: 0.5,
                  ),
                  Gap(12.h),
                  Text(
                    'returns.internal_note'.tr(),
                    style: TextStyles.cairo16GreyBlueRegular,
                  ),
                  Gap(6.h),
                  Text(
                    issue!.adminNote!,
                    style: TextStyles.cairo16DarkBlueMedium,
                  ),
                ],
              ],
            ),
          ),
          Gap(30.h),
        ],
      ),
    );
  }

  String _issueTypeLabel(IssueType? type) {
    return switch (type) {
      IssueType.missingItem => 'returns.missing_item'.tr(),
      IssueType.wrongItem => 'returns.wrong_item'.tr(),
      IssueType.damagedItem => 'returns.damaged_item'.tr(),
      IssueType.lateOrder => 'returns.late_order'.tr(),
      null => '-',
    };
  }

  Widget _buildProductImage(String? url) {
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: CachedNetworkImage(
          imageUrl: url,
          width: 90.w,
          height: 120.h,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: 90.w,
            height: 120.h,
            color: AppColors.offWhiteColor,
          ),
          errorWidget: (context, url, err) => _placeholderBox(),
        ),
      );
    }
    return _placeholderBox();
  }

  Widget _placeholderBox() {
    return Container(
      width: 90.w,
      height: 120.h,
      decoration: BoxDecoration(
        color: AppColors.offWhiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(
        FontAwesomeIcons.shoePrints,
        size: 36.sp,
        color: AppColors.greyBlueColor,
      ),
    );
  }
}
