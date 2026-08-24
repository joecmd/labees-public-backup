import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:labees/features/cart/presentation/cubits/cart_state.dart';

class CartQuantitySelector extends StatefulWidget {
  const CartQuantitySelector({
    super.key,
    required this.itemId,
    required this.initialQuantity,
    required this.availableStock,
    required this.inStock,
  });

  final String itemId;
  final int initialQuantity;
  final int availableStock;
  final bool inStock;

  @override
  State<CartQuantitySelector> createState() => _CartQuantitySelectorState();
}

class _CartQuantitySelectorState extends State<CartQuantitySelector> {
  late int quantity;
  late int confirmedQuantity;
  Timer? _updateDebounce;

  @override
  void initState() {
    super.initState();
    quantity = widget.initialQuantity;
    confirmedQuantity = quantity;
  }

  @override
  void dispose() {
    _updateDebounce?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(CartQuantitySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuantity != widget.initialQuantity) {
      quantity = widget.initialQuantity;
      confirmedQuantity = widget.initialQuantity;
    }
  }

  void _updateQuantity(int newQuantity) {
    setState(() => quantity = newQuantity);
    _updateDebounce?.cancel();
    _updateDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      context.read<CartCubit>().updateCartItem(
        itemId: widget.itemId,
        quantity: quantity,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // If item is not in stock, show out of stock message
    if (!widget.inStock) {
      return Text(
        context.tr(LocaleKeys.common_outOfStock),
        style: TextStyles.cairo14greyBlueRegular.copyWith(
          color: AppColors.redColor,
        ),
      );
    }

    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (previous, current) =>
          (current is CartItemUpdateSuccess &&
              current.itemId == widget.itemId) ||
          (current is CartItemUpdateError && current.itemId == widget.itemId),
      listener: (context, state) {
        if (state is CartItemUpdateSuccess && state.itemId == widget.itemId) {
          // Update local quantity from successful response
          setState(() {
            quantity = state.updatedItem.quantity ?? quantity;
            confirmedQuantity = quantity;
          });
        } else if (state is CartItemUpdateError &&
            state.itemId == widget.itemId) {
          // Show error and revert to previous quantity
          AppDialogs.showDialogError(context, state.message);
          setState(() => quantity = confirmedQuantity);
        }
      },
      buildWhen: (previous, current) =>
          current is CartItemUpdating && current.itemId == widget.itemId ||
          current is CartItemUpdateSuccess && current.itemId == widget.itemId ||
          current is CartItemUpdateError && current.itemId == widget.itemId,
      builder: (context, state) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.offWhiteColor,
                shape: BoxShape.circle,
              ),
              child: Material(
                color: Colors.transparent,
                shape: CircleBorder(),
                child: InkWell(
                  customBorder: CircleBorder(),
                  onTap: quantity > 0
                      ? () {
                          final newQuantity = quantity - 1;
                          if (newQuantity == 0) {
                            _updateDebounce?.cancel();
                            context.read<CartCubit>().removeCartItem(
                              itemId: widget.itemId,
                            );
                          } else {
                            _updateQuantity(newQuantity);
                          }
                        }
                      : null,
                  child: SizedBox(
                    width: 28.w,
                    height: 28.w,
                    child: Icon(
                      Icons.remove_rounded,
                      color: quantity > 0
                          ? AppColors.blackColor
                          : AppColors.greyBlueColor,
                      size: 18.sp,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Center(
                child: Text(
                  "$quantity",
                  style: TextStyles.cairo16DarkBlueMedium,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.offWhiteColor,
                shape: BoxShape.circle,
              ),
              child: Material(
                color: Colors.transparent,
                shape: CircleBorder(),
                child: InkWell(
                  customBorder: CircleBorder(),
                  onTap: quantity < widget.availableStock
                      ? () {
                          final newQuantity = quantity + 1;
                          _updateQuantity(newQuantity);
                        }
                      : null,
                  child: SizedBox(
                    width: 28.w,
                    height: 28.w,
                    child: Icon(
                      Icons.add_rounded,
                      color: quantity < widget.availableStock
                          ? AppColors.blackColor
                          : AppColors.greyBlueColor,
                      size: 18.sp,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
