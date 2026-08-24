import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/models/product_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';
import 'package:labees/features/brands/presentation/widgets/brand_category_product.dart';

class BrandMainCategoryListView extends StatefulWidget {
  const BrandMainCategoryListView({
    super.key,
    required this.category,
    required this.brandId,
  });
  final CategoryModel category;
  final String brandId;

  @override
  State<BrandMainCategoryListView> createState() =>
      _BrandMainCategoryListViewState();
}

class _BrandMainCategoryListViewState extends State<BrandMainCategoryListView> {
  @override
  void initState() {
    // Brand-scoped: only THIS brand's products in the category (previously the
    // category endpoint returned every brand's products).
    context.read<BrandsCubit>().getProductsForBrandCategory(
      widget.brandId,
      widget.category.id!,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrandsCubit, BrandsState>(
      buildWhen: (previous, current) =>
          (current is BrandCategoryProductsLoading &&
              current.categoryId == widget.category.id!) ||
          current is BrandCategoryProductsSuccess &&
              current.categoryId == widget.category.id! ||
          current is BrandCategoryProductsError &&
              current.categoryId == widget.category.id!,
      builder: (context, state) {
        return state.maybeWhen(
          brandCategoryProductsLoading: (categoryId) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            );
          },
          brandCategoryProductsSuccess: (categoryId, data) {
            return GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 12.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16.h,
                crossAxisSpacing: 10.w,
                childAspectRatio: 0.55,
              ),
              itemBuilder: (context, index) {
                return BrandCategoryProduct(
                  product: data.data?.products?[index] ?? ProductModel(),
                );
              },
              itemCount: data.data?.products?.length ?? 0,
            );
          },
          brandCategoryProductsError: (categoryId, message) {
            return Center(
              child: Text(message, style: TextStyles.cairo16DarkBlueMedium),
            );
          },
          orElse: () => const SizedBox.shrink(),
        );
      },
    );
  }
}
