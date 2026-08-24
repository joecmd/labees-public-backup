import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/widgets/brand_widget.dart';
import 'package:labees/features/brands/presentation/widgets/lists/brand_product_list_view.dart';

class BrandAndProducts extends StatefulWidget {
  const BrandAndProducts({super.key, required this.brand});
  final BrandModel brand;

  @override
  State<BrandAndProducts> createState() => _BrandAndProductsState();
}

class _BrandAndProductsState extends State<BrandAndProducts> {
  @override
  void initState() {
    context.read<BrandsCubit>().getShownBrandsProducts(widget.brand.id ?? "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BrandWidget(brand: widget.brand),
        Gap(40.h),
        BrandProductListView(brand: widget.brand),
      ],
    );
  }
}
