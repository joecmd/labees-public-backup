import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/font_helper.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/error_retry_widget.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/reviews/data/models/review_model.dart';
import 'package:labees/features/product/presentation/widgets/add_review_bottom_sheet.dart';

class ProductReviews extends StatelessWidget {
  const ProductReviews({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildListDelegate([
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text("All Reviews", style: TextStyles.cairo20BlackBold),
                  Gap(12.w),
                  BlocBuilder<ProductCubit, ProductState>(
                    buildWhen: (_, current) =>
                        current is ProductReviewsSummaryLoaded,
                    builder: (context, state) {
                      final rating = state.whenOrNull(
                        reviewsSummaryLoaded: (summary) => summary.averageRating,
                      );
                      return Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: const Color(0xFFFFC107),
                            size: 16.sp,
                          ),
                          Gap(4.w),
                          Text(
                            rating != null
                                ? rating.toStringAsFixed(1)
                                : '—',
                            style: TextStyles.cairo12BlackRegular.copyWith(
                              color: AppColors.blackColor,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const Spacer(),
                  AppTextButton(
                    onPressed: () {
                      showModalBottomSheet(
                        backgroundColor: AppColors.whiteColor,
                        context: context,
                        isScrollControlled: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20.w),
                          ),
                        ),
                        builder: (context) => BlocProvider(
                          create: (context) => getIt<ProductCubit>(),
                          child: const AddReviewBottomSheet(),
                        ),
                      );
                    },
                    text: 'Add Review',
                    buttonMinSize: Size(0, 0),
                    backgroundColor: Colors.transparent,
                    borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 4.h,
                    ),
                    child: Icon(Icons.add, color: AppColors.mainDarkBlueColor),
                  ),
                ],
              ),
              Gap(24.h),
            ],
          ),
        ),
      ]),
    );
  }
}

class ProductReviewsListView extends StatelessWidget {
  const ProductReviewsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      sliver: PagedSliverList<int, ReviewModel>(
        pagingController: cubit.reviewsPagingController,
        builderDelegate: PagedChildBuilderDelegate<ReviewModel>(
          itemBuilder: (context, review, index) =>
              ProductReviewItem(review: review),
          noItemsFoundIndicatorBuilder: (context) => Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32.h),
              child: Text(
                'No reviews yet',
                style: TextStyles.cairo10BlackBold.copyWith(
                  color: AppColors.greyColor,
                ),
              ),
            ),
          ),
          firstPageErrorIndicatorBuilder: (context) => Padding(
            padding: EdgeInsets.symmetric(vertical: 32.h),
            child: ErrorRetryWidget(
              message: "An Error Occured",
              onRetry: () {
                cubit.reviewsPagingController.refresh();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class ProductReviewItem extends StatelessWidget {
  const ProductReviewItem({super.key, required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 32.sp,
              color: AppColors.blackColor,
            ),
            Gap(8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        review.user.name,
                        style: TextStyles.cairo15BlackBold,
                      ),
                      Gap(8.w),
                      Text(
                        DateFormat(kAppDateFormat).format(review.createdAt),
                        style: TextStyles.cairo10BlackBold.copyWith(
                          fontWeight: FontWeightHelper.regular,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: List.generate(
                          5,
                          (index) => Icon(
                            Icons.star,
                            color: index < review.rating
                                ? const Color(0xFFFFC107)
                                : AppColors.greyColor,
                            size: 16.sp,
                          ),
                        ),
                      ),
                      if (review.isOwnReview ?? false)
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                backgroundColor: AppColors.whiteColor,
                                context: context,
                                isScrollControlled: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20.w),
                                  ),
                                ),
                                builder: (context) => AddReviewBottomSheet(
                                  existingReview: review,
                                ),
                              );
                            },
                            child: Icon(
                              Icons.edit,
                              color: AppColors.mainDarkBlueColor,
                              size: 16.sp,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Gap(8.h),
                  if (review.title != null && review.title!.isNotEmpty)
                    Text(review.title!, style: TextStyles.cairo15BlackBold),
                  Gap(4.h),
                  Text(
                    review.comment,
                    style: TextStyles.cairo10BlackBold.copyWith(
                      fontWeight: FontWeightHelper.regular,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Gap(24.h),
      ],
    );
  }
}
