import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/helpers/image_url_helper.dart';
import '../../../../core/localization/locale_keys.g.dart';
import '../../../../core/models/brand_model.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/styles.dart';
import '../../../../core/widgets/app_text_button.dart';
import '../../../../core/widgets/labees_app_bar.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../data/models/review_model.dart';
import '../../domain/repos/reviews_repo.dart';

@RoutePage()
class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  static const path = '/my-reviews';

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  bool _loading = true;
  String? _error;
  List<ReviewModel> _reviews = const [];

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<ReviewsRepo>().getMyReviews(page: 1, limit: 50);
    if (!mounted) return;
    result.fold(
      (error) => setState(() {
        _loading = false;
        _error = error.errorMessage;
      }),
      (response) => setState(() {
        _loading = false;
        _reviews = response.data.reviews;
      }),
    );
  }

  void _openProduct(ReviewModel review) {
    final product = review.product;
    if (product == null) return;
    context.router.push(
      ProductRoute(
        product: ProductEntity(
          id: product.id,
          name: product.name,
          description: '',
          originalPrice: 0,
          price: 0,
          discount: 0,
          discountType: '',
          brand: BrandModel(),
          imagePaths: [if (product.imageUrl != null) product.imageUrl!],
          variants: const [],
          indexes: ProductVariantsIndexes(colors: {}, sizes: {}),
        ),
      ),
    );
  }

  Widget _reviewCard(ReviewModel review) {
    final product = review.product;
    return Card(
      elevation: 0,
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: AppColors.offWhiteColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: product == null ? null : () => _openProduct(review),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: CachedNetworkImage(
                  imageUrl: ImageHelper.getFullImageUrl(
                    product?.imageUrl ?? '',
                  ),
                  width: 82.r,
                  height: 96.r,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    width: 82.r,
                    height: 96.r,
                    color: AppColors.offWhiteColor,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.name ??
                          context.tr(LocaleKeys.common_unknownProduct),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.cairo16DarkBlueRegular.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < review.rating
                              ? Icons.star
                              : Icons.star_border,
                          size: 17.r,
                          color: const Color(0xFFFFB300),
                        ),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    if (review.title?.trim().isNotEmpty == true)
                      Text(
                        review.title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.cairo14DarkBlueMedium,
                      ),
                    Text(
                      review.comment,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      DateFormat.yMMMd(
                        context.locale.languageCode,
                      ).format(review.createdAt),
                      style: TextStyles.cairo14greyBlueRegular.copyWith(
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr(LocaleKeys.reviews_failedToLoad),
              textAlign: TextAlign.center,
              style: TextStyles.cairo15DarkBlueRegular,
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: 140.w,
              child: AppTextButton(
                text: context.tr(LocaleKeys.common_retry),
                onPressed: _loadReviews,
              ),
            ),
          ],
        ),
      );
    }
    if (_reviews.isEmpty) {
      return Center(
        child: Text(
          context.tr(LocaleKeys.reviews_noPersonalReviews),
          style: TextStyles.cairo16DarkBlueRegular,
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      itemCount: _reviews.length,
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemBuilder: (_, index) => _reviewCard(_reviews[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.profile_myReviews)),
              Expanded(child: _content()),
            ],
          ),
        ),
      ),
    );
  }
}
