import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/image_url_helper.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/notifications/data/models/notification_model.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.notification});
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!notification.isRead &&
                    notification.badge.toLowerCase() == "new") ...[
                  Text(
                    "New",
                    style: TextStyles.cairo14greyBlueRegular.copyWith(
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  Gap(2.h),
                ],
                Text(notification.title, style: TextStyles.cairo16BlackBold),
                Gap(2.h),
                Text(
                  notification.body,
                  style: TextStyles.cairo14greyBlueRegular,
                ),
                if (notification.cta != null &&
                    notification.cta!.targetType !=
                        NotificationTargetType.none) ...[
                  Gap(20.h),
                  AppTextButton(
                    text: notification.cta!.label,
                    textStyle: TextStyles.cairo14DarkBlueMedium,
                    borderRadius: 20,
                    backgroundColor: AppColors.offWhiteColor,
                    padding: EdgeInsets.symmetric(
                      vertical: 6.h,
                      horizontal: 20.w,
                    ),
                    buttonMinSize: Size(0, 0),
                    onPressed: () {
                      final cta = notification.cta!;
                      switch (cta.targetType) {
                        case NotificationTargetType.order:
                          context.router.push(
                            OrderDetailsRoute(orderId: cta.targetId!),
                          );
                          break;
                        case NotificationTargetType.product:
                          context.router.push(
                            ProductRoute(
                              product: ProductEntity(
                                id: cta.targetId!,
                                name: '',
                                description: '',
                                originalPrice: 0,
                                price: 0,
                                discount: 0,
                                discountType: '',
                                brand: BrandModel(),
                                imagePaths: [],
                                variants: [],
                                indexes: ProductVariantsIndexes(
                                  colors: {},
                                  sizes: {},
                                ),
                              ),
                            ),
                          );
                          break;
                        case NotificationTargetType.brand:
                          context.router.push(
                            BrandProfileRoute(
                              brand: BrandModel(id: cta.targetId!),
                            ),
                          );
                          break;
                        case NotificationTargetType.none:
                          break;
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          notification.cta!.label,
                          style: TextStyles.cairo14DarkBlueMedium,
                          textAlign: TextAlign.center,
                        ),
                        Gap(4.w),
                        SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: FittedBox(
                            child: Icon(
                              Icons.arrow_forward,
                              size: 16.sp,
                              color: AppColors.mainDarkBlueColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Gap(24.w),
          Container(
            clipBehavior: Clip.hardEdge,
            width: 130.w,
            height: 180.h,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: CachedNetworkImage(
              imageUrl: ImageHelper.getFullImageUrl(notification.imageUrl),
              errorWidget: (context, url, error) {
                return Container(
                  color: AppColors.greyColor,
                  child: Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 50.w,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                );
              },
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
