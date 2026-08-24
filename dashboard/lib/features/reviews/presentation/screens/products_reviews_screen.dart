import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_table_pagination_row.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/reviews/presentation/cubits/reviews_cubit.dart';
import 'package:labees_dashboard/features/reviews/presentation/cubits/reviews_state.dart';
import 'package:labees_dashboard/features/reviews/presentation/screens/product_review_detail_screen.dart';

class ProductsReviewsScreen extends StatelessWidget {
  const ProductsReviewsScreen({super.key});

  static const String routePath = '/vendor/reviews';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReviewsCubit>(
      create: (_) => GetIt.instance<ReviewsCubit>(),
      child: const _ProductsReviewsView(),
    );
  }
}

class _ProductsReviewsView extends StatefulWidget {
  const _ProductsReviewsView();

  @override
  State<_ProductsReviewsView> createState() => _ProductsReviewsViewState();
}

class _ProductsReviewsViewState extends State<_ProductsReviewsView> {
  final TextEditingController _searchController = TextEditingController();

  // // FR-043: rating filter (null = All Reviews); local UI state per §VII-3.
  // int? _activeRating;

  @override
  void initState() {
    super.initState();
    context.read<ReviewsCubit>().loadProductsForReviews(1);
  }

  // void _applyRating(int? rating) {
  //   setState(() => _activeRating = rating);
  //   context.read<ReviewsCubit>().applyReviewsRatingFilter(rating);
  // }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(25.w, 24.h, 25.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Product Reviews',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 32.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            Gap(4.h),
            Text(
              'Select a product to view its reviews',
              style: TextStyles.cairo14greyBlueRegular,
            ),
            Gap(20.h),

            AppTextFormField(
              controller: _searchController,
              hintText: 'common.search'.tr(),
              preffixWidget: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Icon(
                  Icons.search,
                  size: 20.sp,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              validator: (_) => null,
              hintStyle: TextStyles.cairo16BlackRegular,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: AppColors.offWhiteColor,
                  width: 1.3,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: AppColors.offWhiteColor,
                  width: 1.3,
                ),
              ),
              fillColor: AppColors.offWhiteColor,
              contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              onTextChangingStops: (value) => context
                  .read<ReviewsCubit>()
                  .loadProductsForReviews(1, search: value),
            ),
            Gap(20.h),

            // // FR-043: rating filter (All Reviews / 5 / 4 / 3 / 2 / 1).
            // SingleChildScrollView(
            //   scrollDirection: Axis.horizontal,
            //   child: Row(
            //     children: [
            //       RatingFilterChip(
            //         label: 'reviews.all_reviews'.tr(),
            //         isSelected: _activeRating == null,
            //         onTap: () => _applyRating(null),
            //       ),
            //       Gap(12.w),
            //       for (final rating in [5, 4, 3, 2, 1]) ...[
            //         RatingFilterChip(
            //           label: '$rating ★',
            //           isSelected: _activeRating == rating,
            //           onTap: () =>
            //               _applyRating(_activeRating == rating ? null : rating),
            //         ),
            //         if (rating > 1) Gap(12.w),
            //       ],
            //     ],
            //   ),
            // ),
            // Gap(20.h),
            BlocBuilder<ReviewsCubit, ReviewsState>(
              buildWhen: (_, curr) =>
                  curr is ReviewsProductsLoading ||
                  curr is ReviewsProductsSuccess ||
                  curr is ReviewsProductsError,
              builder: (context, state) {
                final cubit = context.read<ReviewsCubit>();
                return state.maybeWhen(
                  reviewsProductsError: (message) => ErrorRetryWidget(
                    message: message,
                    onRetry: () => cubit.loadProductsForReviews(1),
                  ),
                  orElse: () => AppTable<ProductListItem>(
                    items: state.maybeWhen(
                      reviewsProductsSuccess: (products, _) => products,
                      orElse: () => const [],
                    ),
                    isLoading: state is ReviewsProductsLoading,
                    shrinkWrap: true,
                    headerHeight: 50.h,
                    rowHeight: 72.h,
                    rowColor: AppColors.whiteColor,
                    rowDividerColor: const Color(0xFFEFF2F5),
                    onRowTap: (product) => context.push(
                      ProductReviewDetailScreen.routePath,
                      extra: product.id,
                    ),
                    emptyWidget: Center(
                      child: Text(
                        'reviews.empty'.tr(),
                        style: TextStyles.cairo16BlackMedium,
                      ),
                    ),
                    paginationWidget: AppTablePaginationRow(
                      currentPage: cubit.reviewsProductsPage,
                      totalPages: cubit.reviewsProductsTotalPages,
                      onPageChanged: (page) =>
                          cubit.loadProductsForReviews(page),
                      resultsLabel: '',
                    ),
                    columns: [
                      AppTableColumn<ProductListItem>(
                        label: 'Image',
                        fixedWidth: 72.w,
                        cellBuilder: (p) => _ProductThumb(imageUrl: p.imageUrl),
                      ),
                      AppTableColumn<ProductListItem>(
                        label: 'Product',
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
                      AppTableColumn<ProductListItem>(
                        label: "Price",
                        flex: 1,
                        cellBuilder: (p) => Text(
                          p.price != null
                              ? formatQar(p.price!)
                              : 'common.na'.tr(),
                          style: TextStyles.cairo14greyBlueRegular,
                        ),
                      ),
                      AppTableColumn<ProductListItem>(
                        label: '',
                        flex: 2,
                        cellBuilder: (p) => Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => context.push(
                                ProductReviewDetailScreen.routePath,
                                extra: p.id,
                              ),
                              child: Text(
                                'reviews.view_reviews'.tr(),
                                style: TextStyles.cairo14greyBlueBold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductThumb extends StatelessWidget {
  final String? imageUrl;

  const _ProductThumb({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 44.r,
      height: 44.r,
      decoration: const BoxDecoration(
        color: AppColors.offWhiteColor,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.checkroom, size: 22.sp, color: AppColors.greyColor),
    );

    if (imageUrl == null || imageUrl!.isEmpty) return placeholder;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 44.r,
        height: 44.r,
        fit: BoxFit.contain,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}
