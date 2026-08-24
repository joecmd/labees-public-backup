import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';
import 'package:labees/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:labees/features/cart/presentation/cubits/cart_state.dart';
import 'package:labees/features/cart/presentation/widgets/cart_quantity_selector.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';

class CartItemWidget extends StatelessWidget {
  const CartItemWidget({super.key, required this.item});

  final CartItemModel item;

  @override
  Widget build(BuildContext context) {
    final productName =
        item.product?.name ?? context.tr(LocaleKeys.common_unknownProduct);
    final productImage = item.product?.imagePath ?? '';
    final unitPrice = item.unitPrice ?? 0.0;
    final variantDetails = item.variantDetails;
    final size = variantDetails?.size ?? '';
    final color = variantDetails?.color ?? '';
    final itemId = item.id ?? '';
    final quantity = item.quantity ?? 1;
    final inStock = item.inStock ?? true;
    final availableStock = item.availableStock ?? 0;
    final measurements = item.measurements;
    final measurementSummary = measurements?.values.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join(' · ');
    final measurementNotes = measurements?.notes?.trim();

    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) =>
          current is CartItemRemoving && current.itemId == itemId ||
          current is CartItemRemoveError && current.itemId == itemId,
      builder: (context, state) {
        final isRemoving = state is CartItemRemoving && state.itemId == itemId;

        return AbsorbPointer(
          absorbing: isRemoving,
          child: Opacity(
            opacity: isRemoving ? 0.5 : 1.0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Container(
                  width: 70.w,
                  height: 70.w,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.offWhiteColor,
                  ),
                  child: CatalogAssetImage(
                    imageUrl: productImage,
                    fallbackAsset:
                        CatalogAssets.productImages(productName).first,
                    fit: BoxFit.cover,
                  ),
                ),
                Gap(16.w),
                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: TextStyles.cairo16BlackBold,
                        overflow: TextOverflow.ellipsis,
                      ),
                      BlocBuilder<CartCubit, CartState>(
                        buildWhen: (previous, current) =>
                            current is CartItemUpdateSuccess &&
                            current.itemId == itemId,
                        builder: (context, state) {
                          final updatedPrice =
                              state is CartItemUpdateSuccess &&
                                  state.itemId == itemId
                              ? state.updatedItem.unitPrice ?? unitPrice
                              : unitPrice;
                          return Text(
                            'QAR ${updatedPrice.toStringAsFixed(2)}',
                            style: TextStyles.cairo16GreyBlueRegular,
                          );
                        },
                      ),
                      if (size.isNotEmpty || color.isNotEmpty)
                        Text(
                          size.isNotEmpty && color.isNotEmpty
                              ? 'Size $size • $color'
                              : size.isNotEmpty
                              ? 'Size $size'
                              : color,
                          style: TextStyles.cairo14greyBlueRegular,
                        ),
                      if (measurementSummary?.isNotEmpty ?? false) ...[
                        Gap(4.h),
                        Text(
                          context.tr(LocaleKeys.measurements_title),
                          style: TextStyles.cairo14DarkBlueMedium,
                        ),
                        Text(
                          measurementSummary!,
                          style: TextStyles.cairo12DarkBlueRegular,
                        ),
                      ],
                      if (measurementNotes?.isNotEmpty ?? false)
                        Text(
                          '${context.tr(LocaleKeys.measurements_notes)}: '
                          '$measurementNotes',
                          style: TextStyles.cairo12DarkBlueRegular,
                        ),
                    ],
                  ),
                ),
                Gap(16.w),
                // Quantity Selector or Out of Stock
                CartQuantitySelector(
                  itemId: itemId,
                  initialQuantity: quantity,
                  availableStock: availableStock,
                  inStock: inStock,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
