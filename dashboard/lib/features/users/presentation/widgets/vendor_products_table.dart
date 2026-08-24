import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/app_table_pagination_row.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_product_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';

/// Products table shown inside Vendor Details screen.
class VendorProductsTable extends StatefulWidget {
  final List<VendorProductModel> products;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final String? brandId;

  /// Drives the unified [AppTable] loading presentation (FR-002, FR-019).
  final bool isLoading;

  const VendorProductsTable({
    super.key,
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.brandId,
    this.isLoading = false,
  });

  @override
  State<VendorProductsTable> createState() => _VendorProductsTableState();
}

class _VendorProductsTableState extends State<VendorProductsTable> {
  final TextEditingController _searchController = TextEditingController();

  List<AppTableColumn<VendorProductModel>> get _columns => [
    AppTableColumn<VendorProductModel>(
      label: 'PRODUCT NAME',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 4,
      cellBuilder: (item) => Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: item.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: item.imageUrl!,
                    width: 36.r,
                    height: 36.r,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _imagePlaceholder(),
                    errorWidget: (_, _, _) => _imagePlaceholder(),
                  )
                : _imagePlaceholder(),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              item.name,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 13.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
    AppTableColumn<VendorProductModel>(
      label: 'PRICE',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Text(
        '${item.price.toStringAsFixed(2)} QAR',
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 12.sp,
          fontWeight: FontWeightHelper.medium,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
    AppTableColumn<VendorProductModel>(
      label: 'ADDED',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (item) => Text(
        item.createdAt != null
            ? '${item.createdAt!.day}/${item.createdAt!.month}/${item.createdAt!.year}'
            : '-',
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 12.sp,
          fontWeight: FontWeightHelper.medium,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
  ];

  Widget _imagePlaceholder() =>
      Container(width: 36.r, height: 36.r, color: const Color(0xFFD9D9D9));

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.offWhiteColor),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.2),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Row(
              children: [
                Text(
                  'Vendor Products',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 18.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 240.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.mainDarkBlueColor),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: AppTextFormField(
                    hintText: 'Search Products...',
                    controller: _searchController,
                    validator: (_) => null,
                    inputStyle: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 12.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    hintStyle: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 11.sp,
                      color: AppColors.greyBlueColor,
                    ),
                    preffixIcon: Icons.search,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8.h,
                      horizontal: 2.w,
                    ),
                    onTextChangingStops: (q) =>
                        context.read<UsersCubit>().searchVendorProducts(q),
                  ),
                ),
              ],
            ),
          ),
          AppTable<VendorProductModel>(
            columns: _columns,
            items: widget.products,
            isLoading: widget.isLoading,
            onRowTap: widget.brandId == null
                ? null
                : (item) => context.push(
                    adminEditProductPath,
                    extra: {'productId': item.id, 'brandId': widget.brandId},
                  ),
            shrinkWrap: true,
            showOuterBorder: false,
            headerBackgroundColor: AppColors.whiteColor,
            rowDividerColor: AppColors.greyColor.withValues(alpha: 0.25),
            paginationWidget: AppTablePaginationRow(
              currentPage: widget.currentPage,
              totalPages: widget.totalPages,
              onPageChanged: widget.onPageChanged,
              resultsLabel: 'Showing ${widget.products.length} results',
            ),
          ),
        ],
      ),
    );
  }
}
