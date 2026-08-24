import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/features/reviews/presentation/screens/product_review_detail_screen.dart';

typedef ProductReviewData = ({
  String productName,
  double rating,
  String? productImageUrl,
});

const List<ProductReviewData> kMockProductReviews = [
  (productName: 'Elegant Evening Gown', rating: 4.8, productImageUrl: null),
  (productName: 'Chic Leather Handbag', rating: 4.5, productImageUrl: null),
  (productName: 'Casual Walking Shoes', rating: 4.2, productImageUrl: null),
  (productName: 'Designer Sunglasses', rating: 4.7, productImageUrl: null),
  (productName: 'Warm Winter Sweater', rating: 4.6, productImageUrl: null),
];

class ProductReviewTable extends StatelessWidget {
  /// Drives the unified [AppTable] loading presentation (FR-002).
  final bool isLoading;

  const ProductReviewTable({super.key, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return AppTable<ProductReviewData>(
      items: kMockProductReviews,
      isLoading: isLoading,
      shrinkWrap: true,
      headerHeight: 46.h,
      rowDividerColor: AppColors.greyBlueColor.withValues(alpha: 0.2),
      columns: [
        AppTableColumn(
          label: 'Product',
          fixedWidth: 85.w,
          headerStyle: TextStyles.cairo14BlackRegular,
          cellBuilder: (item) => Align(
            alignment: AlignmentGeometry.centerLeft,
            child: _ProductAvatar(imageUrl: item.productImageUrl),
          ),
        ),
        AppTableColumn(
          label: 'Name',
          fixedWidth: 305.w,
          headerStyle: TextStyles.cairo14BlackRegular,
          cellBuilder: (item) =>
              Text(item.productName, style: TextStyles.cairo14BlackRegular),
        ),
        AppTableColumn(
          label: 'Rating',
          fixedWidth: 294.w,
          headerStyle: TextStyles.cairo14BlackRegular,
          cellBuilder: (item) => _RatingCell(rating: item.rating),
        ),
        AppTableColumn(
          label: '',
          flex: 1,
          cellBuilder: (item) => Builder(
            builder: (context) => InkWell(
              onTap: () => context.go(ProductReviewDetailScreen.routePath),
              child: Text(
                'View Reviews',
                style: TextStyle(
                  color: AppColors.greyBlueColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductAvatar extends StatelessWidget {
  final String? imageUrl;
  const _ProductAvatar({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null) {
      return CircleAvatar(radius: 20.r, backgroundImage: NetworkImage(imageUrl!));
    }
    return CircleAvatar(
      radius: 20.r,
      backgroundColor: AppColors.offWhiteColor,
      child: Icon(Icons.image, color: AppColors.greyBlueColor, size: 24.sp),
    );
  }
}

class _RatingCell extends StatelessWidget {
  final double rating;
  const _RatingCell({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text("$rating ", style: TextStyles.cairo14greyBlueMedium),
        Icon(Icons.star, color: const Color(0xFFEAB308), size: 20.sp),
      ],
    );
  }
}
