import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:labees_dashboard/core/helpers/app_dialogs.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:labees_dashboard/core/helpers/image_url_helper.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/store/data/models/brand_category_model.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_cubit.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_state.dart';
import 'package:labees_dashboard/features/store/presentation/widgets/brand_categories_tab_bar.dart';
import 'package:labees_dashboard/features/store/presentation/widgets/store_product_section.dart';
import 'package:labees_dashboard/features/store/presentation/widgets/store_profile_hero.dart';

class StoreProfileScreen extends StatelessWidget {
  const StoreProfileScreen({super.key});

  static const String routePath = '/vendor/store-profile';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StoreCubit>(
      create: (_) => GetIt.instance<StoreCubit>(),
      child: const _StoreProfileView(),
    );
  }
}

class _StoreProfileView extends StatefulWidget {
  const _StoreProfileView();

  @override
  State<_StoreProfileView> createState() => _StoreProfileViewState();
}

class _StoreProfileViewState extends State<_StoreProfileView> {
  List<BrandCategoryModel> _categories = [];
  String? _selectedCategoryId;
  bool _awaitingPlatformCategories = false;

  @override
  void initState() {
    super.initState();
    // Defer to after the first frame so every BlocBuilder has subscribed before
    // the cubit emits. When BrandService already holds the brand, loadStoreProfile
    // runs synchronously and would otherwise emit profileSuccess during initState —
    // before the hero's BlocBuilder is listening — leaving the brand name/image blank.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<StoreCubit>();
      cubit.loadStoreProfile();
      cubit.loadCategories();
    });
  }

  void _onTabSelected(String categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    context.read<StoreCubit>().loadSectionProducts(categoryId);
  }

  void _onAddSection(BuildContext ctx) {
    setState(() => _awaitingPlatformCategories = true);
    ctx.read<StoreCubit>().loadPlatformMainCategories();
  }

  void _showAddSectionDialog(
    BuildContext ctx,
    List<CategoryModel> platformCats,
  ) {
    final assignedIds = ctx.read<StoreCubit>().selectedCategoryIds.toSet();
    final available = platformCats
        .where((c) => !assignedIds.contains(c.id))
        .toList();

    // FR-046: route through the app-themed dialog and dismiss via the dialog's
    // own context so Cancel/selection never blanks the underlying screen.
    AppDialogs.showAppDialog<void>(
      ctx,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add Section', style: TextStyles.cairo22DarkBlueBold),
          Gap(16.h),
          if (available.isEmpty)
            Text(
              'All categories are already assigned.',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                color: AppColors.greyBlueColor,
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 320.h),
              child: SizedBox(
                width: 320.w,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: available.length,
                  itemBuilder: (_, i) {
                    final cat = available[i];
                    return ListTile(
                      title: Text(
                        cat.content ?? cat.slug,
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.changa,
                          fontSize: 18.sp,
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                      onTap: () {
                        AppDialogs.dismiss(dialogContext);
                        ctx.read<StoreCubit>().addSection(cat.id);
                      },
                    );
                  },
                ),
              ),
            ),
          Gap(16.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppTextButton(
              text: 'Cancel',
              onPressed: () => AppDialogs.dismiss(dialogContext),
              backgroundColor: Colors.transparent,
              borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
              textStyle: TextStyles.cairo14DarkBlueMedium,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              buttonMinSize: const Size(0, 0),
              borderRadius: 8,
            ),
          ),
        ],
      ),
    );
  }

  void _showRemoveSectionDialog(BuildContext ctx, BrandCategoryModel category) {
    final label = category.content ?? category.slug ?? '';
    final productCount = category.productCount ?? 0;
    AppDialogs.showAppDialog<void>(
      ctx,
      barrierDismissible: false,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'store.remove_section_title'.tr(namedArgs: {'section': label}),
            style: TextStyles.cairo22DarkBlueBold,
          ),
          Gap(12.h),
          Text(
            productCount > 0
                ? 'store.remove_section_has_products'.tr(
                    namedArgs: {'count': '$productCount'},
                  )
                : 'store.remove_section_body'.tr(),
            style: TextStyles.cairo15DarkBlueRegular,
          ),
          Gap(20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppTextButton(
                text: productCount > 0
                    ? 'common.ok'.tr()
                    : 'common.cancel'.tr(),
                onPressed: () => AppDialogs.dismiss(dialogContext),
                backgroundColor: Colors.transparent,
                borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                textStyle: TextStyles.cairo14DarkBlueMedium,
                buttonMinSize: const Size(0, 0),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              if (productCount == 0) ...[
                Gap(10.w),
                AppTextButton(
                  text: 'store.remove_section'.tr(),
                  onPressed: () {
                    AppDialogs.dismiss(dialogContext);
                    ctx.read<StoreCubit>().removeSection(category.id);
                  },
                  backgroundColor: AppColors.redColor,
                  textStyle: TextStyles.cairo14WhiteMedium,
                  buttonMinSize: const Size(0, 0),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Auto-select first category and load its products
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) => current is StoreCategoriesSuccess,
          listener: (ctx, state) {
            state.whenOrNull(
              categoriesSuccess: (cats) {
                setState(() => _categories = cats);
                if (cats.isNotEmpty && _selectedCategoryId == null) {
                  setState(() => _selectedCategoryId = cats.first.id);
                  ctx.read<StoreCubit>().loadSectionProducts(cats.first.id);
                }
              },
            );
          },
        ),
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) =>
              current is StoreRemoveSectionSuccess ||
              current is StoreRemoveSectionError,
          listener: (ctx, state) {
            state.whenOrNull(
              removeSectionSuccess: (categoryId) {
                if (_selectedCategoryId == categoryId) {
                  setState(() => _selectedCategoryId = null);
                }
                AppNotifications.showSuccess(
                  ctx,
                  'store.remove_section_success'.tr(),
                );
              },
              removeSectionError: (message) =>
                  AppNotifications.showError(ctx, message),
            );
          },
        ),
        // Show add-section dialog when platform categories load
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) =>
              current is StorePlatformCategoriesSuccess ||
              current is StorePlatformCategoriesError,
          listener: (ctx, state) {
            if (!_awaitingPlatformCategories) return;
            setState(() => _awaitingPlatformCategories = false);
            state.whenOrNull(
              platformCategoriesSuccess: (cats) =>
                  _showAddSectionDialog(ctx, cats),
              platformCategoriesError: (message) =>
                  AppNotifications.showError(ctx, message),
            );
          },
        ),
        // Add section feedback
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) =>
              current is StoreAddSectionSuccess ||
              current is StoreAddSectionError,
          listener: (ctx, state) {
            state.whenOrNull(
              addSectionSuccess: () => AppNotifications.showSuccess(
                ctx,
                'store.add_section_success'.tr(),
              ),
              addSectionError: (message) =>
                  AppNotifications.showError(ctx, message),
            );
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          slivers: [
            // ── Hero ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: BlocBuilder<StoreCubit, StoreState>(
                buildWhen: (_, current) =>
                    current is StoreProfileLoading ||
                    current is StoreProfileSuccess ||
                    current is StoreProfileError,
                builder: (context, state) {
                  if (state is StoreProfileLoading) {
                    return SizedBox(
                      height: 380.h,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    );
                  }
                  if (state is StoreProfileError) {
                    return SizedBox(
                      height: 380.h,
                      child: Center(
                        child: ErrorRetryWidget(
                          message: state.message,
                          onRetry: () =>
                              context.read<StoreCubit>().loadStoreProfile(),
                        ),
                      ),
                    );
                  }
                  final brand = state is StoreProfileSuccess
                      ? state.brand
                      : null;
                  return StoreProfileHero(
                    brandName: brand?.name.displayName(
                      context.locale.languageCode,
                    ),
                    imageUrl: ImageHelper.getNullableImageUrl(
                      brand?.effectiveImageUrl,
                    ),
                    coverUrl: ImageHelper.getNullableImageUrl(brand?.coverUrl),
                  );
                },
              ),
            ),

            // ── Category tab bar ─────────────────────────────────────
            SliverToBoxAdapter(
              child: BlocBuilder<StoreCubit, StoreState>(
                buildWhen: (_, current) =>
                    current is StoreCategoriesLoading ||
                    current is StoreCategoriesSuccess ||
                    current is StoreCategoriesError,
                builder: (context, state) {
                  if (state is StoreCategoriesLoading) {
                    return SizedBox(
                      height: 50.h,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    );
                  }
                  if (state is StoreCategoriesError) {
                    return SizedBox(
                      height: 50.h,
                      child: Center(
                        child: ErrorRetryWidget(
                          message: state.message,
                          onRetry: () =>
                              context.read<StoreCubit>().loadCategories(),
                          showRetryButton: false,
                        ),
                      ),
                    );
                  }
                  final categories = state is StoreCategoriesSuccess
                      ? state.categories
                      : _categories;
                  // Always render the bar even with no categories — the "Add
                  // Section" button lives inside it and is the only way to add a
                  // first section for a brand that has none.
                  return BrandCategoriesTabBar(
                    categories: categories,
                    selectedCategoryId: _selectedCategoryId,
                    onTabSelected: _onTabSelected,
                    onAddSection: () => _onAddSection(context),
                    onRemoveSection: (category) =>
                        _showRemoveSectionDialog(context, category),
                  );
                },
              ),
            ),

            SliverToBoxAdapter(child: Gap(32.h)),

            // ── Section Products ─────────────────────────────────────
            SliverToBoxAdapter(
              child: BlocBuilder<StoreCubit, StoreState>(
                buildWhen: (_, current) =>
                    current is StoreSectionProductsLoading ||
                    current is StoreSectionProductsSuccess ||
                    current is StoreSectionProductsError,
                builder: (context, state) {
                  if (state is StoreSectionProductsLoading) {
                    return SizedBox(
                      height: 200.h,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    );
                  }
                  if (state is StoreSectionProductsError) {
                    return SizedBox(
                      height: 200.h,
                      child: Center(
                        child: ErrorRetryWidget(
                          message: state.message,
                          onRetry: () {
                            if (_selectedCategoryId != null) {
                              context.read<StoreCubit>().loadSectionProducts(
                                _selectedCategoryId!,
                              );
                            }
                          },
                        ),
                      ),
                    );
                  }
                  final products = state is StoreSectionProductsSuccess
                      ? state.products
                      : <ProductListItem>[];
                  if (products.isEmpty &&
                      state is StoreSectionProductsSuccess) {
                    return SizedBox(
                      height: 200.h,
                      child: Center(
                        child: Text(
                          'store.section_products_empty'.tr(),
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 16.sp,
                            color: AppColors.greyBlueColor,
                          ),
                        ),
                      ),
                    );
                  }
                  if (products.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 24.w,
                        mainAxisSpacing: 32.h,
                        childAspectRatio: 0.6,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final p = products[index];
                        return StoreProductCard(
                          productId: p.id,
                          name: p.name ?? '',
                          price: p.price != null ? formatQar(p.price!) : '',
                          imageUrl: p.imageUrl,
                        );
                      },
                    ),
                  );
                },
              ),
            ),

            SliverToBoxAdapter(child: Gap(48.h)),
          ],
        ),
      ),
    );
  }
}
