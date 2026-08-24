import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/services/auth_intent_service.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/core/widgets/error_retry_widget.dart';
import 'package:labees/core/widgets/sign_in_nudge_sheet.dart';
import 'package:labees/features/cart/data/guest_cart_store.dart';
import 'package:labees/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:labees/features/cart/presentation/cubits/cart_state.dart';
import 'package:labees/features/cart/presentation/widgets/brand_cart_section.dart';

@RoutePage()
class CartScreen extends StatelessWidget implements AutoRouteWrapper {
  const CartScreen({super.key});
  static const String path = '/cart';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<CartCubit>()..getCart(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Column(
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.cart_cart)),
              Expanded(
                // Guest-first (Stage 2.5): guests build a LOCAL cart. Rendering
                // it with full product detail + checkout needs an account, so a
                // guest sees a sign-in panel; logging in merges the local cart
                // into the backend cart, which then renders normally.
                child: AnimatedBuilder(
                  animation: AuthIntentService.instance,
                  builder: (context, _) => FutureBuilder<bool>(
                    key: ValueKey(AuthIntentService.instance.revision),
                    future: SharedPrefHelper.isLoggedIn(),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const SizedBox.shrink();
                      }
                      if (snap.data == false) {
                        return _GuestCartPanel();
                      }
                      return _buildAuthedCart(context);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthedCart(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
                  buildWhen: (previous, current) =>
                      current is CartLoading ||
                      current is CartLoaded ||
                      current is CartError,
                  builder: (context, state) {
                    return state.maybeWhen(
                      loading: () => Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                      loaded: (cart) {
                        final brandGroups = cart.data?.brandGroups ?? [];
                        if (brandGroups.isEmpty) {
                          return Center(
                            child: Text(context.tr(LocaleKeys.cart_empty)),
                          );
                        }
                        return ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: brandGroups.length,
                          separatorBuilder: (context, index) => Gap(40.h),
                          itemBuilder: (context, index) {
                            final brandGroup = brandGroups[index];
                            return BrandCartSection(
                              brandGroup: brandGroup,
                              onCheckout: () => context.router.push(
                                CheckoutRoute(brandGroup: brandGroup),
                              ),
                            );
                          },
                        );
                      },
                      error: (message) => ErrorRetryWidget(
                        message: message,
                        onRetry: () {
                          context.read<CartCubit>().getCart();
                        },
                      ),
                      orElse: () => SizedBox.shrink(),
                    );
                  },
                );
  }
}

/// Guest cart panel (Stage 2.5): shows the local item count + a prompt to sign
/// in (needed to check out; login merges the local cart into the account).
class _GuestCartPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: GuestCartStore.instance.itemCount(),
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_bag_outlined,
                    size: 64.sp, color: AppColors.greyColor),
                Gap(16.h),
                Text(
                  count == 0
                      ? context.tr(LocaleKeys.cart_empty)
                      : '$count item(s) in your cart',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mainDarkBlueColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                Gap(8.h),
                Text(
                  'Sign in to review your cart and check out. Your items are '
                  'saved and will move to your account.',
                  style: TextStyle(fontSize: 13.sp, color: AppColors.greyColor),
                  textAlign: TextAlign.center,
                ),
                Gap(20.h),
                SizedBox(
                  width: double.infinity,
                  child: AppTextButton(
                    text: 'Sign in to check out',
                    backgroundColor: AppColors.mainDarkBlueColor,
                    onPressed: () => showSignInNudge(
                      context,
                      onAuthenticated: () {
                        if (context.mounted) {
                          context.read<CartCubit>().getCart();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
