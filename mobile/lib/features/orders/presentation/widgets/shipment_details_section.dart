import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

class ShipmentDetailsSection extends StatelessWidget {
  const ShipmentDetailsSection({
    super.key,
    required this.trackingNumber,
    required this.shippingAddress,
  });

  final String trackingNumber;
  final String shippingAddress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.orders_shipmentDetails),
          style: TextStyles.cairo18DarkBlueBold,
        ),
        Gap(16.h),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(color: AppColors.heavyOffWhiteColor),
                      Text(
                        context.tr(LocaleKeys.orders_trackingNumber),
                        style: TextStyles.cairo14greyBlueRegular,
                      ),
                      Gap(8.h),
                      Text(
                        trackingNumber,
                        style: TextStyles.cairo14BlackRegular,
                      ),
                    ],
                  ),
                ),
                Gap(16.w),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(color: AppColors.heavyOffWhiteColor),
                      Text(
                        context.tr(LocaleKeys.orders_shippingAddress),
                        style: TextStyles.cairo14greyBlueRegular,
                      ),
                      Gap(8.h),
                      Text(
                        shippingAddress,
                        style: TextStyles.cairo14BlackRegular,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Gap(24.h),
            // Row(
            //   children: [
            //     Expanded(
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Divider(color: AppColors.heavyOffWhiteColor),
            //           Text(
            //             'Shipping Address',
            //             style: TextStyles.cairo14greyBlueRegular,
            //           ),
            //           Gap(8.h),
            //           Text(
            //             shippingAddress,
            //             style: TextStyles.cairo14BlackRegular,
            //           ),
            //         ],
            //       ),
            //     ),
            //   ],
            // ),
          ],
        ),
      ],
    );
  }
}
