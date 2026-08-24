import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_detail_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_stats_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_model.dart';

part 'products_state.freezed.dart';

@freezed
sealed class ProductsState with _$ProductsState {
  const factory ProductsState.initial() = _Initial;

  // — Product Stats —
  const factory ProductsState.statsLoading() = ProductsStatsLoading;
  const factory ProductsState.statsSuccess(ProductStatsModel stats) =
      ProductsStatsSuccess;
  const factory ProductsState.statsError({required String message}) =
      ProductsStatsError;

  // — Product List (pagination handled by PagingController) —
  const factory ProductsState.listLoading() = ProductsListLoading;
  const factory ProductsState.listSuccess(
    List<ProductListItem> products,
    ProductsListData data,
  ) = ProductsListSuccess;
  const factory ProductsState.listError({required String message}) =
      ProductsListError;

  // — Product Detail —
  const factory ProductsState.detailLoading() = ProductsDetailLoading;
  const factory ProductsState.detailSuccess(ProductDetailModel product) =
      ProductsDetailSuccess;
  const factory ProductsState.detailError({required String message}) =
      ProductsDetailError;

  // — Save (create/update) —
  const factory ProductsState.saveLoading() = ProductsSaveLoading;
  const factory ProductsState.saveSuccess() = ProductsSaveSuccess;
  const factory ProductsState.saveError({required String message}) =
      ProductsSaveError;

  // — AI description generation (on-demand "Generate with AI") —
  const factory ProductsState.aiDescriptionLoading() =
      ProductsAiDescriptionLoading;
  const factory ProductsState.aiDescriptionSuccess(String description) =
      ProductsAiDescriptionSuccess;
  const factory ProductsState.aiDescriptionError({required String message}) =
      ProductsAiDescriptionError;

  // — AI one-tap autofill (fills name/desc/colors/sizes/category from photos) —
  const factory ProductsState.aiAutofillLoading() = ProductsAiAutofillLoading;
  const factory ProductsState.aiAutofillSuccess() = ProductsAiAutofillSuccess;
  const factory ProductsState.aiAutofillError({required String message}) =
      ProductsAiAutofillError;

  // — Uploaded images changed (removal) — rebuilds the upload card. Revision
  // bumps so consecutive removals each emit a distinct state.
  const factory ProductsState.uploadedImagesChanged(int revision) =
      ProductsUploadedImagesChanged;

  // — Delete —
  const factory ProductsState.deleteLoading() = ProductsDeleteLoading;
  const factory ProductsState.deleteSuccess() = ProductsDeleteSuccess;
  const factory ProductsState.deleteError({required String message}) =
      ProductsDeleteError;

  // — Variants working list / selection changed (staged locally; persisted on
  // Save). [revision] increments each emit so a size/color toggle that leaves
  // the variants list unchanged still produces a distinct (non-deduped) state.
  const factory ProductsState.variantsChanged(
    List<ProductVariantModel> variants,
    int revision,
  ) = ProductsVariantsChanged;

  // — Collections (main categories for the Collection selector) —
  const factory ProductsState.collectionsLoading() = ProductsCollectionsLoading;
  const factory ProductsState.collectionsSuccess(
    List<CategoryModel> collections,
  ) = ProductsCollectionsSuccess;
  const factory ProductsState.collectionsError({required String message}) =
      ProductsCollectionsError;

  // — Subcategories (children of selected collection) —
  const factory ProductsState.subcategoriesLoading() =
      ProductsSubcategoriesLoading;
  const factory ProductsState.subcategoriesSuccess(
    List<CategoryModel> subcategories,
  ) = ProductsSubcategoriesSuccess;
  const factory ProductsState.subcategoriesError({required String message}) =
      ProductsSubcategoriesError;
}
