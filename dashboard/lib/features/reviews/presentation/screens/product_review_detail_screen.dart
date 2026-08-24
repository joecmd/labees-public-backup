import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_list_item_model.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_summary_model.dart';
import 'package:labees_dashboard/features/reviews/presentation/cubits/reviews_cubit.dart';
import 'package:labees_dashboard/features/reviews/presentation/cubits/reviews_state.dart';
import 'package:labees_dashboard/features/reviews/presentation/widgets/rating_breakdown_bar.dart';
import 'package:labees_dashboard/features/reviews/presentation/widgets/review_card.dart';

class ProductReviewDetailScreen extends StatelessWidget {
  final String? productId;

  const ProductReviewDetailScreen({super.key, this.productId});

  static const String routePath = '/vendor/reviews/detail';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReviewsCubit>(
      create: (_) => GetIt.instance<ReviewsCubit>(),
      child: _ProductReviewDetailView(productId: productId),
    );
  }
}

class _ProductReviewDetailView extends StatefulWidget {
  final String? productId;

  const _ProductReviewDetailView({this.productId});

  @override
  State<_ProductReviewDetailView> createState() =>
      _ProductReviewDetailViewState();
}

class _ProductReviewDetailViewState extends State<_ProductReviewDetailView> {
  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      context.read<ReviewsCubit>().loadProductReviews(widget.productId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 30.h),
        child: CustomScrollView(
          slivers: [
            // — Per-product summary / rating distribution —
            SliverToBoxAdapter(
              child: BlocBuilder<ReviewsCubit, ReviewsState>(
                buildWhen: (_, current) =>
                    current is ProductReviewsSummaryLoading ||
                    current is ProductReviewsSummarySuccess ||
                    current is ProductReviewsSummaryError,
                builder: (ctx, state) {
                  return state.maybeWhen(
                    productReviewsSummaryLoading: () => Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    productReviewsSummarySuccess: (summary) =>
                        _ProductSummaryHeader(summary: summary),
                    productReviewsSummaryError: (message) => ErrorRetryWidget(
                      message: message,
                      onRetry: () {
                        if (widget.productId != null) {
                          ctx
                              .read<ReviewsCubit>()
                              .loadProductReviews(widget.productId!);
                        }
                      },
                    ),
                    orElse: () => const SizedBox.shrink(),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(child: Gap(24.h)),
            // FR-043: rating filter moved to the products list (Product Reviews)
            // screen; this detail screen shows all reviews for the product.
            SliverToBoxAdapter(
              child: Text(
                'Reviews',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 18.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ),
            SliverToBoxAdapter(child: Gap(16.h)),
            // — Paginated product review list —
            PagedSliverList<int, ReviewListItemModel>(
              pagingController: context
                  .read<ReviewsCubit>()
                  .productReviewsPagingController,
              builderDelegate: PagedChildBuilderDelegate<ReviewListItemModel>(
                itemBuilder: (ctx, review, index) => Padding(
                  padding: EdgeInsets.only(bottom: 32.h),
                  child: ReviewCard(
                    reviewerName: review.user?.fullName ?? '',
                    reviewDate: _formatDate(review.createdAt),
                    starRating: review.rating ?? 0,
                    reviewText: review.comment ?? '',
                  ),
                ),
                newPageProgressIndicatorBuilder: (_) => Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.h),
                    child: CircularProgressIndicator(
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
                newPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
                  onRetry: () => context
                      .read<ReviewsCubit>()
                      .productReviewsPagingController
                      .retryLastFailedRequest(),
                ),
                noItemsFoundIndicatorBuilder: (_) => Center(
                  child: Text(
                    'reviews.product_reviews_empty'.tr(),
                    style: TextStyles.cairo16BlackMedium,
                  ),
                ),
                firstPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
                  onRetry: () => context
                      .read<ReviewsCubit>()
                      .productReviewsPagingController
                      .refresh(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? iso) {
    if (iso == null) return '';
    try {
      final dt = DateTime.parse(iso);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}

class _ProductSummaryHeader extends StatelessWidget {
  final ReviewSummaryModel summary;

  const _ProductSummaryHeader({required this.summary});

  @override
  Widget build(BuildContext context) {
    final distribution = summary.ratingDistribution ?? {};
    final total = summary.totalReviews ?? 0;
    final avg = summary.averageRating ?? 0.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 36.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: Icon(
                      i < avg.floor()
                          ? Icons.star
                          : (i < avg ? Icons.star_half : Icons.star_border),
                      color: const Color(0xFFeab308),
                      size: 18.sp,
                    ),
                  ),
                ),
              ),
              Gap(8.h),
              Text(
                '$total reviews',
                style: TextStyles.cairo16GreyBlueRegular,
              ),
            ],
          ),
        ),
        Gap(32.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final star in [5, 4, 3, 2, 1]) ...[
                RatingBreakdownBar(
                  starCount: star,
                  percentage: total > 0
                      ? (distribution['$star'] ?? 0) / total
                      : 0.0,
                ),
                if (star > 1) Gap(12.h),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
