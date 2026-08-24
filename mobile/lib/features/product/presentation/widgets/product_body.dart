import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/domain/product_gallery_images.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/product/presentation/widgets/product_color.dart';
import 'package:labees/features/product/presentation/widgets/product_name_and_description.dart';
import 'package:labees/features/product/presentation/widgets/product_price.dart';
import 'package:labees/features/product/presentation/widgets/product_reviews.dart';
import 'package:labees/features/product/presentation/widgets/product_size.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/widgets/app_image_carousel.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/core/widgets/app_quantity_selector.dart';
import 'package:flutter_svg/svg.dart';

class ProductBody extends StatelessWidget {
  const ProductBody({
    super.key,
    required this.product,
    required this.onQuantityChanged,
    this.quantity = 1,
  });
  final ProductEntity product;
  final Function(int) onQuantityChanged;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              // Show the selected color's images (Pronto image-per-color); fall
              // back to the product-level images when a variant has none.
              BlocBuilder<ProductCubit, ProductState>(
                buildWhen: (previous, current) =>
                    current is ProductChangeVariant,
                builder: (context, state) {
                  final variant = context.read<ProductCubit>().selectedVariant;
                  // A variant often stores only its color-specific/fallback
                  // first image. Keep the remaining product photos available
                  // so swiping does not suddenly collapse to one page after a
                  // size/color is selected.
                  final images = productGalleryImages(
                    productImages: product.imagePaths,
                    variantImages: variant?.imagePaths,
                  );
                  return AppImageCarousel(
                    imageUrls: images,
                    fallbackAssetPaths: CatalogAssets.productImages(
                      product.name,
                      brandName: product.brand.name,
                    ),
                    onPageChanged: (index) => unawaited(
                      FashionInteractionService.instance.track(
                        'image_swipe',
                        productId: product.id,
                        brandId: product.brand.id,
                        resultPosition: index,
                        sourceSurface: 'product_detail',
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: GestureDetector(
                  onTap: () {
                    context.router.pop();
                  },
                  child: Transform.rotate(
                    angle:
                        (Directionality.of(context) == ui.TextDirection.rtl
                            ? 180
                            : 0) *
                        pi /
                        180,
                    child: SvgPicture.asset(AppImages.backArrow, width: 30.w),
                  ),
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: Gap(12.h)),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ProductNameAndDescription(product: product),
              Gap(16.h),
              BlocBuilder<ProductCubit, ProductState>(
                buildWhen: (previous, current) =>
                    current is ProductChangeVariant,
                builder: (context, state) {
                  final variant = context.read<ProductCubit>().selectedVariant;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (variant != null) ...[
                        ProductSize(
                          selectedSize: variant.size,
                          indexes: product.indexes,
                          onSizeSelected: (size) {
                            final intersectionSet = product
                                .indexes
                                .colors[variant.color]!
                                .intersection(product.indexes.sizes[size]!);
                            if (intersectionSet.isEmpty) {
                              context
                                  .read<ProductCubit>()
                                  .changeSelectedVariant(
                                    product.variants[product
                                        .indexes
                                        .sizes[size]!
                                        .first],
                                  );
                            } else {
                              context
                                  .read<ProductCubit>()
                                  .changeSelectedVariant(
                                    product.variants[intersectionSet.first],
                                  );
                            }
                          },
                        ),
                        Gap(16.h),
                        ProductColor(
                          selectedColor: variant.color,
                          selectedColorName: variant.colorName,
                          colorNames: {
                            for (final item in product.variants)
                              if (item.colorName != null)
                                item.color: item.colorName!,
                          },
                          indexes: product.indexes,
                          onColorSelected: (color) {
                            final intersectionSet = product
                                .indexes
                                .sizes[variant.size]!
                                .intersection(product.indexes.colors[color]!);
                            if (intersectionSet.isEmpty) {
                              context
                                  .read<ProductCubit>()
                                  .changeSelectedVariant(
                                    product.variants[product
                                        .indexes
                                        .colors[color]!
                                        .first],
                                  );
                            } else {
                              context
                                  .read<ProductCubit>()
                                  .changeSelectedVariant(
                                    product.variants[intersectionSet.first],
                                  );
                            }
                          },
                        ),
                        Gap(16.h),
                      ],
                      ProductPrice(product: product),
                      Gap(16.h),
                      AppQuantitySelector(
                        initialQuantity: quantity,
                        availableQuantity: variant?.stock ?? 99,
                        onQuantityChanged: onQuantityChanged,
                      ),
                      Gap(24.h),
                    ],
                  );
                },
              ),
            ]),
          ),
        ),
        const ProductReviews(),
        const ProductReviewsListView(),
      ],
    );
  }
}
