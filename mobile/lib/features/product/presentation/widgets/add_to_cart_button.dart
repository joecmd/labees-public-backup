import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';
import 'package:labees/features/cart/presentation/screens/cart_screen.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/product/presentation/widgets/measurements_bottom_sheet.dart';

class AddToCartButton extends StatefulWidget {
  const AddToCartButton({super.key, required this.quantity});

  final int quantity;

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton> {
  Timer? _hideTimer;
  CartSummaryModel? _summary;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _handlePressed(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final product = cubit.currentProduct;

    if (product?.madeToOrder != true) {
      cubit.addToCart(widget.quantity);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: MeasurementsBottomSheet(
          product: product!,
          quantity: widget.quantity,
        ),
      ),
    );
  }

  void _showSummary(CartSummaryModel summary) {
    _hideTimer?.cancel();
    setState(() => _summary = summary);
    _hideTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _summary = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductCubit, ProductState>(
      listenWhen: (previous, current) =>
          current is ProductAddToCartSuccess ||
          current is ProductAddToCartError,
      listener: (context, state) {
        state.maybeWhen(
          addToCartSuccess: (_, summary) => _showSummary(summary),
          addToCartError: (message) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message))),
          orElse: () {},
        );
      },
      buildWhen: (previous, current) =>
          current is ProductAddingToCart ||
          current is ProductAddToCartSuccess ||
          current is ProductAddToCartError,
      builder: (context, state) {
        final summary = _summary;
        if (summary != null) {
          final count = summary.totalItems ?? 0;
          final total = summary.grandTotal ?? 0;
          return Material(
            color: AppColors.mainDarkBlueColor,
            borderRadius: BorderRadius.circular(16.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(16.r),
              onTap: () => context.router.pushPath(CartScreen.path),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
                child: Row(
                  children: [
                    Container(
                      width: 34.r,
                      height: 34.r,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: AppColors.mainDarkBlueColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        LocaleKeys.cart_itemsTotal.tr(
                          namedArgs: {
                            'count': '$count',
                            'total': total.toStringAsFixed(2),
                          },
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      LocaleKeys.cart_viewCart.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ),
            ),
          );
        }

        final isAdding = state is ProductAddingToCart;
        return AppTextButton(
          text: context.tr(LocaleKeys.product_addToCart),
          onPressed: isAdding ? null : () => _handlePressed(context),
          child: isAdding
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : null,
        );
      },
    );
  }
}
