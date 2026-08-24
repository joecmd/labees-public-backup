import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_table_pagination_row.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';

class ProductListingTable extends StatelessWidget {
  final List<ProductListItem> items;
  final bool isLoading;
  final void Function(ProductListItem) onEdit;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const ProductListingTable({
    super.key,
    required this.items,
    required this.isLoading,
    required this.onEdit,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final total = items.length;
    final start = total == 0 ? 0 : (currentPage - 1) * 20 + 1;
    final end = start + total - 1;
    final resultsLabel = 'manage_products.results_count'.tr(
      namedArgs: {'start': '$start', 'end': '$end'},
    );

    return AppTable<ProductListItem>(
      items: items,
      isLoading: isLoading,
      shrinkWrap: true,
      headerHeight: 50.h,
      rowHeight: 80.h,
      headerBackgroundColor: AppColors.whiteColor,
      rowColor: AppColors.whiteColor,
      rowDividerColor: const Color(0xFFEFF2F5),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
      emptyWidget: Center(
        child: Text(
          'manage_products.empty'.tr(),
          style: TextStyles.cairo16BlackMedium,
        ),
      ),
      paginationWidget: AppTablePaginationRow(
        currentPage: currentPage,
        totalPages: totalPages,
        onPageChanged: onPageChanged,
        resultsLabel: resultsLabel,
      ),
      columns: [
        AppTableColumn<ProductListItem>(
          label: 'manage_products.col_image'.tr(),
          fixedWidth: 80.w,
          cellBuilder: (p) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: _ProductImage(imageUrl: p.imageUrl),
          ),
        ),
        AppTableColumn<ProductListItem>(
          label: 'manage_products.col_name'.tr(),
          flex: 3,
          cellBuilder: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                p.name ?? 'common.na'.tr(),
                style: TextStyles.cairo14DarkBlueRegular,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (p.category?.name != null)
                Text(
                  p.category!.name!,
                  style: TextStyles.cairo13GreySemiBold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        // TODO(#040): static UI "SKU" column omitted — ProductListItem has no
        // sku field (Principle VII). Restore when the model exposes it.
        // AppTableColumn<ProductListItem>(
        //   label: 'SKU',
        //   flex: 1,
        //   cellBuilder: (p) => Text(p.sku, style: TextStyles.cairo14greyBlueRegular),
        // ),
        AppTableColumn<ProductListItem>(
          label: 'manage_products.col_price'.tr(),
          flex: 1,
          cellBuilder: (p) => Text(
            p.price != null ? formatQar(p.price!) : 'common.na'.tr(),
            style: TextStyles.cairo14greyBlueRegular,
          ),
        ),
        AppTableColumn<ProductListItem>(
          label: 'manage_products.col_stock'.tr(),
          fixedWidth: 140.w,
          cellBuilder: (p) {
            final isTracked = p.totalStock != null;
            final statusKey = !isTracked
                ? 'manage_products.stock_not_tracked'
                : p.inStock != true
                    ? 'manage_products.stock_out'
                    : p.lowStock == true
                    ? 'manage_products.stock_low'
                    : 'manage_products.stock_in';
            final statusColor = !isTracked
                ? TextStyles.cairo12greyBlueRegular.color
                : p.inStock != true
                ? AppColors.redColor
                : p.lowStock == true
                ? const Color(0xFFB7791F)
                : const Color(0xFF2E7D32);
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTracked ? '${p.totalStock ?? 0}' : '—',
                  style: TextStyles.cairo14DarkBlueRegular,
                ),
                Text(
                  statusKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo12greyBlueRegular.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          },
        ),
        AppTableColumn<ProductListItem>(
          label: 'manage_products.col_more'.tr(),
          fixedWidth: 70.w,
          cellBuilder: (p) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onEdit(p),
                borderRadius: BorderRadius.circular(6.r),
                child: Container(
                  width: 30.w,
                  height: 30.h,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.mainDarkBlueColor,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 14.sp,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;

  const _ProductImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 48.r,
      height: 48.r,
      decoration: const BoxDecoration(
        color: AppColors.offWhiteColor,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.checkroom, size: 24.sp, color: AppColors.greyColor),
    );

    if (imageUrl == null || imageUrl!.isEmpty) return placeholder;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 48.r,
        height: 48.r,
        fit: BoxFit.cover,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}
