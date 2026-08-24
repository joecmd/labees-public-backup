import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/product/presentation/widgets/add_to_cart_button.dart';
import 'package:labees/features/product/presentation/widgets/product_body.dart';

@RoutePage()
class ProductScreen extends StatefulWidget implements AutoRouteWrapper {
  const ProductScreen({super.key, required this.product});
  static const String path = '/product';
  final ProductEntity product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProductCubit>()
        ..loadProduct(product.id)
        ..loadReviews(product.id),
      child: this,
    );
  }
}

class _ProductScreenState extends State<ProductScreen> {
  int selectedQuantity = 1;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductCubit, ProductState>(
      listenWhen: (previous, current) =>
          current is ProductAddToCartSuccess ||
          current is ProductAddToCartError ||
          current is ProductChangeVariant,
      listener: (context, state) {
        final liveQuantity = context.read<ProductCubit>().currentCartQuantity;
        if (state is ProductChangeVariant || liveQuantity != null) {
          setState(() => selectedQuantity = liveQuantity ?? 1);
        }
      },
      child: Scaffold(
        persistentFooterAlignment: AlignmentDirectional.center,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ProductCubit, ProductState>(
                  buildWhen: (previous, current) =>
                      current is ProductLoading ||
                      current is ProductError ||
                      current is ProductLoaded,
                  builder: (context, state) {
                    return state.maybeWhen(
                      loaded: (product) {
                        return ProductBody(
                          product: product,
                          quantity: selectedQuantity,
                          onQuantityChanged: (quantity) {
                            setState(() {
                              selectedQuantity = quantity;
                            });
                            final cubit = context.read<ProductCubit>();
                            if (cubit.canUpdateCurrentCartLine) {
                              cubit.updateCartQuantity(quantity);
                            }
                          },
                        );
                      },
                      orElse: () {
                        if (widget.product.name.isEmpty) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: AppColors.mainDarkBlueColor,
                            ),
                          );
                        }
                        return ProductBody(
                          product: widget.product,
                          quantity: selectedQuantity,
                          onQuantityChanged: (quantity) {
                            setState(() {
                              selectedQuantity = quantity;
                            });
                            final cubit = context.read<ProductCubit>();
                            if (cubit.canUpdateCurrentCartLine) {
                              cubit.updateCartQuantity(quantity);
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w - 8,
                ), // 8 is the default padding of the button
                child: AddToCartButton(quantity: selectedQuantity),
              ),
              Gap(12.h),
            ],
          ),
        ),
      ),
    );
  }
}
