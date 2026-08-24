import 'package:freezed_annotation/freezed_annotation.dart';

part 'categories_state.freezed.dart';

@freezed
sealed class CategoriesState with _$CategoriesState {
  const factory CategoriesState.initial() = _Initial;

  // — Create —
  const factory CategoriesState.createLoading() = CreateCategoryLoading;
  const factory CategoriesState.createSuccess() = CreateCategorySuccess;
  const factory CategoriesState.createError({required String message}) =
      CreateCategoryError;

  // — Update —
  const factory CategoriesState.updateLoading() = UpdateCategoryLoading;
  const factory CategoriesState.updateSuccess() = UpdateCategorySuccess;
  const factory CategoriesState.updateError({required String message}) =
      UpdateCategoryError;

  // — Delete —
  const factory CategoriesState.deleteLoading() = DeleteCategoryLoading;
  const factory CategoriesState.deleteSuccess() = DeleteCategorySuccess;
  const factory CategoriesState.deleteError({required String message}) =
      DeleteCategoryError;
}
