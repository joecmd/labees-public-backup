import 'package:cross_file/cross_file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_request_model.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_target_option_model.dart';
import 'package:labees_dashboard/features/banners/data/repos/banners_repo_impl.dart';
import 'package:labees_dashboard/features/banners/presentation/cubits/banners_state.dart';

class BannersCubit extends Cubit<BannersState> {
  final BannersRepoImpl _repo;

  BannersCubit(this._repo) : super(const BannersState.initial());

  Future<void> loadBanners() async {
    emit(const BannersState.loading());
    final result = await _repo.fetchBanners();
    result.fold(
      (error) => emit(
        BannersState.error(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load banners',
        ),
      ),
      (banners) => emit(BannersState.success(banners)),
    );
  }

  /// Upload an image and return its URL (null on failure — a save error is
  /// emitted so the UI can react).
  Future<String?> uploadImage(XFile image) async {
    final result = await _repo.uploadImage(image);
    return result.fold((error) {
      emit(
        BannersState.saveError(
          message: error.apiErrorModel.errorMessage ?? 'Image upload failed',
        ),
      );
      return null;
    }, (url) => url);
  }

  /// Target-picker lookups — return the option list directly (empty on error)
  /// so the dialog can populate its dropdown without extra cubit states.
  Future<List<BannerTargetOption>> fetchTargetOptions(
    String entityType, {
    String? search,
  }) async {
    final result = switch (entityType) {
      'brand' => await _repo.fetchBrandOptions(search: search),
      'product' => await _repo.fetchProductOptions(search: search),
      'category' => await _repo.fetchCategoryOptions(),
      _ => null,
    };
    if (result == null) return const [];
    return result.fold((_) => const [], (options) => options);
  }

  Future<void> createBanner(BannerRequestModel body) async {
    emit(const BannersState.saving());
    final result = await _repo.createBanner(body);
    await _afterMutation(result);
  }

  Future<void> updateBanner(String id, BannerRequestModel body) async {
    emit(const BannersState.saving());
    final result = await _repo.updateBanner(id, body);
    await _afterMutation(result);
  }

  Future<void> deleteBanner(String id) async {
    emit(const BannersState.saving());
    final result = await _repo.deleteBanner(id);
    await _afterMutation(result);
  }

  Future<void> _afterMutation(dynamic result) async {
    await result.fold(
      (error) async => emit(
        BannersState.saveError(
          message: error.apiErrorModel.errorMessage ?? 'Save failed',
        ),
      ),
      (_) async {
        emit(const BannersState.saved());
        await loadBanners();
      },
    );
  }
}
