import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_cubit.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_state.dart';
import 'package:labees_dashboard/features/products/presentation/screens/add_edit_product_screen.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/manage_products_filter_chip.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/manage_products_search_bar.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/product_listing_table.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/product_summary_card.dart';

class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});

  static const String routePath = '/vendor/products';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) => GetIt.instance<ProductsCubit>(),
      child: const _ManageProductsView(),
    );
  }
}

class _ManageProductsView extends StatefulWidget {
  const _ManageProductsView();

  @override
  State<_ManageProductsView> createState() => _ManageProductsViewState();
}

class _ManageProductsViewState extends State<_ManageProductsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductsCubit>();
    cubit.loadProductStats();
    cubit.loadProductsTable(1);
    // FR-038: populate the category dropdown options.
    cubit.loadCollections();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductsCubit, ProductsState>(
      listenWhen: (_, curr) =>
          curr is ProductsSaveSuccess || curr is ProductsSaveError,
      listener: (context, state) {
        state.whenOrNull(
          saveSuccess: () => AppNotifications.showSuccess(
            context,
            'manage_products.save_success'.tr(),
          ),
          saveError: (message) => AppNotifications.showError(context, message),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(25.w, 24.h, 25.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manage Products',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 28.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(4.h),
              Text(
                'Manage your product inventory and details',
                style: TextStyles.cairo14greyBlueRegular,
              ),
              Gap(20.h),

              ManageProductsSearchBar(
                controller: _searchController,
                onTextChangingStops: (value) =>
                    context.read<ProductsCubit>().applySearch(value),
              ),
              Gap(24.h),

              AppTextButton(
                text: 'Add New Product',
                prefixIcon: Icon(
                  Icons.add,
                  size: 20.sp,
                  color: Colors.white,
                ),
                onPressed: () => context.go(AddEditProductScreen.routePath),
                textStyle: TextStyles.cairo16WhiteSemiBold,
                buttonMinSize: const Size(0, 0),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
              ),
              Gap(20.h),

              Text(
                'Product Summary',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 18.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(12.h),

              BlocBuilder<ProductsCubit, ProductsState>(
                buildWhen: (_, curr) =>
                    curr is ProductsStatsLoading ||
                    curr is ProductsStatsSuccess ||
                    curr is ProductsStatsError,
                builder: (context, state) {
                  return state.maybeWhen(
                    statsLoading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    statsError: (_) => ErrorRetryWidget(
                      onRetry: () =>
                          context.read<ProductsCubit>().loadProductStats(),
                    ),
                    statsSuccess: (stats) => Row(
                      children: [
                        ProductSummaryCard(
                          label: 'Total Products',
                          value: '${stats.totalProducts ?? 0}',
                        ),
                        SizedBox(width: 16.w),
                        ProductSummaryCard(
                          label: 'Out of Stock',
                          value: '${stats.outOfStockProducts ?? 0}',
                        ),
                      ],
                    ),
                    orElse: () => Row(
                      children: [
                        const ProductSummaryCard(
                          label: 'Total Products',
                          value: '-',
                        ),
                        SizedBox(width: 16.w),
                        const ProductSummaryCard(
                          label: 'Out of Stock',
                          value: '-',
                        ),
                      ],
                    ),
                  );
                },
              ),
              Gap(20.h),

              Text(
                'Product Listing',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 18.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(12.h),

              // FR-039: filter row under the Product Listing title (matches the
              // static UI). Category is functional (FR-038/FR-041); the static
              // "Stock" filter is deferred — no stock field on getProducts.
              Row(
                children: [
                  BlocBuilder<ProductsCubit, ProductsState>(
                    buildWhen: (_, curr) =>
                        curr is ProductsCollectionsLoading ||
                        curr is ProductsCollectionsSuccess ||
                        curr is ProductsCollectionsError,
                    builder: (context, state) {
                      final cubit = context.read<ProductsCubit>();
                      return ManageProductsFilterChip(
                        label: 'Category',
                        value: cubit.activeCategoryId,
                        items: cubit.collections
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c.id,
                                child: Text(c.content ?? c.slug),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => context
                            .read<ProductsCubit>()
                            .applyCategoryFilter(value),
                      );
                    },
                  ),
                  // SizedBox(width: 10.w),
                  // TODO(#038): "Stock" filter omitted — getProducts has no
                  // stock-status parameter / model field (Principle VII).
                  // const ManageProductsFilterChip(label: 'Stock'),
                ],
              ),
              Gap(12.h),

              BlocBuilder<ProductsCubit, ProductsState>(
                buildWhen: (_, curr) =>
                    curr is ProductsListLoading ||
                    curr is ProductsListSuccess ||
                    curr is ProductsListError,
                builder: (context, state) {
                  final cubit = context.read<ProductsCubit>();
                  return state.maybeWhen(
                    listError: (message) => ErrorRetryWidget(
                      onRetry: () => cubit.loadProductsTable(cubit.tablePage),
                    ),
                    orElse: () => ProductListingTable(
                      items: state.maybeWhen(
                        listSuccess: (products, _) => products,
                        orElse: () => const [],
                      ),
                      isLoading: state is ProductsListLoading,
                      onEdit: (product) => context.go(
                        '${AddEditProductScreen.editRoutePath}/${product.id}',
                      ),
                      currentPage: cubit.tablePage,
                      totalPages: cubit.tableTotalPages,
                      onPageChanged: (page) => cubit.loadProductsTable(page),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
