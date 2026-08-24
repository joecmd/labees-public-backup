import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';
import 'package:labees/features/brands/presentation/widgets/brand_product.dart';

class BrandProductListView extends StatelessWidget {
  const BrandProductListView({super.key, required this.brand});
  final BrandModel brand;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrandsCubit, BrandsState>(
      buildWhen: (previous, current) =>
          (current is BrandProductsSuccess && current.brandId == brand.id) ||
          (current is BrandProductsError && current.brandId == brand.id) ||
          (current is BrandProductsLoading && current.brandId == brand.id),
      builder: (context, state) {
        return state.maybeWhen(
          brandProductsLoading: (brandId) {
            return SizedBox(
              height: 400.h,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            );
          },
          brandProductsSuccess: (brandId, data) {
            return SizedBox(
              height: 400.h,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) => BrandProduct(
                  product: data.data!.products![index].toEntity(),
                ),
                separatorBuilder: (context, index) => Gap(16.w),
                itemCount: data.data?.products?.length ?? 0,
              ),
            );
          },
          brandProductsError: (brandId, message) {
            return SizedBox(
              height: 400.h,
              child: Center(
                child: Text(message, style: TextStyles.cairo16DarkBlueMedium),
              ),
            );
          },
          orElse: () {
            return SizedBox.shrink();
          },
        );
      },
    );
  }
}
