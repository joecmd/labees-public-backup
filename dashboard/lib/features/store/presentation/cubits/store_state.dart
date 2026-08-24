import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/store/data/models/brand_category_model.dart';
import 'package:labees_dashboard/features/store/data/models/brand_detail_model.dart';
import 'package:labees_dashboard/features/store/data/models/brand_payout_details_model.dart';

part 'store_state.freezed.dart';

@freezed
sealed class StoreState with _$StoreState {
  const factory StoreState.initial() = _Initial;

  // — Profile —
  const factory StoreState.profileLoading() = StoreProfileLoading;
  const factory StoreState.profileSuccess(BrandDetailModel brand) =
      StoreProfileSuccess;
  const factory StoreState.profileError({required String message}) =
      StoreProfileError;

  // — Brand Categories (assigned) —
  const factory StoreState.categoriesLoading() = StoreCategoriesLoading;
  const factory StoreState.categoriesSuccess(
    List<BrandCategoryModel> categories,
  ) = StoreCategoriesSuccess;
  const factory StoreState.categoriesError({required String message}) =
      StoreCategoriesError;

  // — Section Products —
  const factory StoreState.sectionProductsLoading() =
      StoreSectionProductsLoading;
  const factory StoreState.sectionProductsSuccess(
    List<ProductListItem> products,
  ) = StoreSectionProductsSuccess;
  const factory StoreState.sectionProductsError({required String message}) =
      StoreSectionProductsError;

  // — Platform Main Categories (for add section picker) —
  const factory StoreState.platformCategoriesLoading() =
      StorePlatformCategoriesLoading;
  const factory StoreState.platformCategoriesSuccess(
    List<CategoryModel> categories,
  ) = StorePlatformCategoriesSuccess;
  const factory StoreState.platformCategoriesError({required String message}) =
      StorePlatformCategoriesError;

  // — Add Section —
  const factory StoreState.addSectionLoading() = StoreAddSectionLoading;
  const factory StoreState.addSectionSuccess() = StoreAddSectionSuccess;
  const factory StoreState.addSectionError({required String message}) =
      StoreAddSectionError;

  // — Remove Section —
  const factory StoreState.removeSectionLoading() = StoreRemoveSectionLoading;
  const factory StoreState.removeSectionSuccess(String categoryId) =
      StoreRemoveSectionSuccess;
  const factory StoreState.removeSectionError({required String message}) =
      StoreRemoveSectionError;

  // — Update Brand —
  const factory StoreState.updateLoading() = StoreUpdateLoading;
  const factory StoreState.updateSuccess() = StoreUpdateSuccess;
  const factory StoreState.updateError({
    required String message,
    int? statusCode,
  }) = StoreUpdateError;

  // — Vendor payout destination —
  const factory StoreState.payoutLoading() = StorePayoutLoading;
  const factory StoreState.payoutSuccess(BrandPayoutDetailsModel? details) =
      StorePayoutSuccess;
  const factory StoreState.payoutError({required String message}) =
      StorePayoutError;
  const factory StoreState.payoutSaveLoading() = StorePayoutSaveLoading;
  const factory StoreState.payoutSaveSuccess(BrandPayoutDetailsModel details) =
      StorePayoutSaveSuccess;
  const factory StoreState.payoutSaveError({required String message}) =
      StorePayoutSaveError;
}
