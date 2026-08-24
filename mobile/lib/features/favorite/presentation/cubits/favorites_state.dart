import 'package:freezed_annotation/freezed_annotation.dart';

part 'favorites_state.freezed.dart';

// State class for FavoritesCubit
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T063)
// Extended in Phase 7 - User Story 4: View & Manage Followed Brands

@freezed
sealed class FavoritesState with _$FavoritesState {
  const factory FavoritesState.initial() = FavoritesInitial;

  /// Error state for products pagination (handled via PagingController)
  const factory FavoritesState.productsError(String message) =
      FavoritesProductsError;

  /// Error state for brands pagination (added in US4)
  const factory FavoritesState.brandsError(String message) =
      FavoritesBrandsError;
}
