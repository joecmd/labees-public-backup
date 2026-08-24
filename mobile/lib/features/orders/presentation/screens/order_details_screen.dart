import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees/features/orders/presentation/widgets/order_info_row.dart';
import 'package:labees/features/orders/presentation/widgets/order_product_item.dart';
import 'package:easy_localization/easy_localization.dart' as loc;
import 'package:labees/core/localization/locale_keys.g.dart';

@RoutePage()
class OrderDetailsScreen extends StatelessWidget implements AutoRouteWrapper {
  const OrderDetailsScreen({
    super.key,
    @PathParam('orderId') required this.orderId,
  });
  static const String path = '/order-details/:orderId';

  final String orderId;

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrdersCubit>()..getOrderDetails(orderId),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              return state.maybeWhen(
                orderDetailsLoading: () => Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                orderDetailsSuccess: (data) {
                  final order = data.data;
                  final status = order?.status ?? OrderStatus.pending;

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LabeesAppBar(
                              title: context.tr(LocaleKeys.orders_orderDetails),
                            ),
                            // Order Info Section
                            OrderInfoRow(
                              label: context.tr(LocaleKeys.orders_orderNumber),
                              value:
                                  order?.trackingId ??
                                  context.tr(LocaleKeys.common_na),
                            ),
                            Gap(16.h),
                            OrderInfoRow(
                              label: context.tr(LocaleKeys.orders_date),
                              value: order?.createdAt != null
                                  ? DateFormat(
                                      kAppDateFormat,
                                    ).format(order!.createdAt!)
                                  : context.tr(LocaleKeys.common_na),
                            ),
                            Gap(16.h),
                            OrderInfoRow(
                              label: context.tr(LocaleKeys.orders_items),
                              value: order?.items?.length.toString() ?? '0',
                            ),
                            Gap(16.h),
                            OrderInfoRow(
                              label: context.tr(LocaleKeys.checkout_total),
                              value:
                                  'QAR ${order?.total?.toStringAsFixed(2) ?? '0.00'}',
                            ),
                            Gap(24.h),

                            // Order Status Section — words + subtitle (no %)
                            Text(
                              context.tr(LocaleKeys.orders_orderStatus),
                              style: TextStyles.cairo18DarkBlueBold,
                            ),
                            Gap(8.h),
                            Text(
                              context.tr(status.labelKey),
                              style: TextStyles.cairo16BlackBold,
                            ),
                            Gap(4.h),
                            Text(
                              context.tr(status.subtitleKey),
                              style: TextStyles.cairo16OffWhiteRegular,
                            ),
                            Gap(24.h),
                          ],
                        ),
                      ),
                      SliverList.separated(
                        itemCount: order?.items?.length ?? 0,
                        itemBuilder: (context, index) {
                          final item = order!.items![index];
                          return OrderProductItem(
                            item: item,
                            brand: order.brand,
                          );
                        },
                        separatorBuilder: (context, index) => Gap(24.h),
                      ),
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            Gap(24.h),

                            // Shipping Address
                            OrderInfoRow(
                              label: context.tr(
                                LocaleKeys.checkout_shippingAddress,
                              ),
                              value:
                                  order?.shippingAddress?.formatted
                                          .isNotEmpty ==
                                      true
                                  ? order!.shippingAddress!.formatted
                                  : context.tr(LocaleKeys.common_na),
                            ),
                            Gap(24.h),

                            // Track Order Button
                            AppTextButton(
                              onPressed: () {
                                context.router.push(
                                  OrderTrackingRoute(order: order!),
                                );
                              },
                              text: context.tr(LocaleKeys.orders_trackMyOrder),
                              textStyle: TextStyles.cairo16WhiteBold,
                              buttonMinSize: Size(double.maxFinite, 48.h),
                            ),
                            Gap(30.h),
                          ],
                        ),
                      ),
                    ],
                  );
                },
                orderDetailsError: (error) => CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          LabeesAppBar(
                            title: context.tr(LocaleKeys.orders_orderDetails),
                          ),
                          Gap(32.h),
                          Text(
                            error,
                            style: TextStyles.cairo16BlackBold,
                            textAlign: TextAlign.center,
                          ),
                          Gap(24.h),
                          AppTextButton(
                            onPressed: () {
                              context.read<OrdersCubit>().getOrderDetails(
                                orderId,
                              );
                            },
                            text: context.tr(LocaleKeys.common_retry),
                            textStyle: TextStyles.cairo16WhiteBold,
                            buttonMinSize: Size(double.maxFinite, 48.h),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                orElse: () => const SizedBox.shrink(),
              );
            },
          ),
        ),
      ),
    );
  }
}
