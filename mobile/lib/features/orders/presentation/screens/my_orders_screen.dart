import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/widgets/guest_gate.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees/features/orders/presentation/widgets/order_card_widget.dart';
import 'package:labees/features/orders/data/models/order_details_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

@RoutePage()
class MyOrdersScreen extends StatelessWidget implements AutoRouteWrapper {
  const MyOrdersScreen({super.key});
  static const String path = '/my-orders';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrdersCubit>()..getUserOrders(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GuestGate(
          message: 'You are not logged in',
          subtitle: 'Sign in to view your orders.',
          onAuthenticated: context.read<OrdersCubit>().getUserOrders,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: BlocBuilder<OrdersCubit, OrdersState>(
              builder: (context, state) {
                return state.maybeWhen(
                  ordersLoading: () => Center(
                    child: CircularProgressIndicator(
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  ordersSuccess: (data) {
                    final orders = data.data?.orders ?? [];
                    if (orders.isEmpty) {
                      return Center(
                        child: Text(
                          context.tr(LocaleKeys.orders_noOrdersFound),
                          style: TextStyles.cairo16BlackSemiBold,
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async {
                        await context.read<OrdersCubit>().getUserOrders();
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: LabeesAppBar(
                              title: context.tr(LocaleKeys.profile_myOrders),
                            ),
                          ),
                          SliverList.separated(
                            itemBuilder: (context, index) {
                              final order = orders[index];
                              return OrderCardWidget(
                                order: order,
                                onMoreDetails: () {
                                  context.router.push(
                                    OrderDetailsRoute(orderId: order.id ?? ''),
                                  );
                                },
                                onTrackOrder:
                                    order.id == null || order.id!.isEmpty
                                    ? null
                                    : () {
                                        // The tracking endpoint supplies live
                                        // delivery data. Pass the preview ID so
                                        // the shopper opens tracking directly,
                                        // without the extra details-screen tap.
                                        context.router.push(
                                          OrderTrackingRoute(
                                            order: OrderDetailsModel(
                                              id: order.id,
                                              trackingId: order.trackingId,
                                              status: order.status,
                                            ),
                                          ),
                                        );
                                      },
                              );
                            },
                            separatorBuilder: (context, index) => Gap(12.h),
                            itemCount: orders.length,
                          ),
                          SliverToBoxAdapter(child: Gap(12.h)),
                          SliverToBoxAdapter(
                            child: Text(
                              context.tr(LocaleKeys.orders_supportNote),
                              style: TextStyles.cairo16BlackSemiBold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  ordersError: (message) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          message,
                          style: TextStyles.cairo14RedBold,
                          textAlign: TextAlign.center,
                        ),
                        Gap(16.h),
                        AppTextButton(
                          onPressed: () {
                            context.read<OrdersCubit>().getUserOrders();
                          },
                          text: context.tr(LocaleKeys.common_retry),
                          textStyle: TextStyles.cairo16WhiteBold,
                          padding: EdgeInsets.symmetric(
                            vertical: 8.h,
                            horizontal: 16.w,
                          ),
                          buttonMinSize: Size(0, 0),
                          borderRadius: 200,
                        ),
                      ],
                    ),
                  ),
                  orElse: () => const SizedBox.shrink(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
