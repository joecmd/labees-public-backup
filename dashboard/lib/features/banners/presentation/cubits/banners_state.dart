import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_model.dart';

part 'banners_state.freezed.dart';

@freezed
sealed class BannersState with _$BannersState {
  const factory BannersState.initial() = _Initial;

  // List
  const factory BannersState.loading() = BannersLoading;
  const factory BannersState.success(List<BannerModel> banners) =
      BannersSuccess;
  const factory BannersState.error({required String message}) = BannersError;

  // Mutations (create/update/delete/upload)
  const factory BannersState.saving() = BannersSaving;
  const factory BannersState.saved() = BannersSaved;
  const factory BannersState.saveError({required String message}) =
      BannersSaveError;
}
