import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/cart/data/models/cart_brand_group_model.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_cubit.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_state.dart';
import 'package:labees/features/checkout/presentation/widgets/order_summary_section.dart';
import 'package:labees/features/checkout/presentation/widgets/shipping_address_section.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

@RoutePage()
class CheckoutScreen extends StatelessWidget implements AutoRouteWrapper {
  const CheckoutScreen({super.key, required this.brandGroup});

  final CartBrandGroupModel brandGroup;
  static const String path = '/checkout';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<CheckoutCubit>()
        ..fetchAddresses()
        ..fetchQuote(brandGroup.brand!.id!),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listener: (context, state) {
        state.maybeWhen(
          orderPlaced: (response) {
            AppDialogs.showDialogSuccess(
              context,
              context.tr(LocaleKeys.checkout_orderPlacedSuccessfully),
              onPressed: () {
                context.router.replaceAll([ProfileRoute(), MyOrdersRoute()]);
              },
            );
          },
          orderError: (message, isPriceChanged) {
            AppDialogs.showDialogError(context, context.tr(message));
          },
          orElse: () {},
        );
      },
      builder: (context, state) {
        final isPlacingOrder = state.maybeWhen(
          placingOrder: () => true,
          orElse: () => false,
        );

        return Scaffold(
          backgroundColor: AppColors.whiteColor,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    LabeesAppBar(
                      title: context.tr(LocaleKeys.checkout_checkout),
                    ),
                    ShippingAddressSection(),
                    Gap(12.h),
                    OrderSummarySection(brandGroup: brandGroup),
                    Gap(16.h),
                    AppTextButton(
                      text: isPlacingOrder
                          ? ""
                          : context.tr(LocaleKeys.checkout_placeOrder),
                      onPressed: isPlacingOrder
                          ? null
                          : () {
                              final brandId = brandGroup.brand?.id;
                              if (brandId != null) {
                                context.read<CheckoutCubit>().completeCheckout(
                                  brandId,
                                );
                              }
                            },
                      textStyle: TextStyles.cairo16WhiteBold,
                      buttonMinSize: Size(double.maxFinite, 48.h),
                      child: isPlacingOrder
                          ? SizedBox(
                              width: 24.w,
                              height: 24.h,
                              child: CircularProgressIndicator(
                                color: AppColors.whiteColor,
                                strokeWidth: 2,
                              ),
                            )
                          : null,
                    ),
                    Gap(30.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
