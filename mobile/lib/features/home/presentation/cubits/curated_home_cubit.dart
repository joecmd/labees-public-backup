import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/features/home/data/models/home_sections_response_model.dart';
import 'package:labees/features/home/data/repos/home_repository.dart';

sealed class CuratedHomeState {
  const CuratedHomeState();
}

final class CuratedHomeInitial extends CuratedHomeState {
  const CuratedHomeInitial();
}

final class CuratedHomeLoading extends CuratedHomeState {
  const CuratedHomeLoading();
}

final class CuratedHomeLoaded extends CuratedHomeState {
  const CuratedHomeLoaded(this.data);

  final HomeSectionsDataModel data;
}

final class CuratedHomeError extends CuratedHomeState {
  const CuratedHomeError(this.message);

  final String message;
}

class CuratedHomeCubit extends SafeCubit<CuratedHomeState> {
  CuratedHomeCubit(this._homeRepo) : super(const CuratedHomeInitial());

  final HomeRepo _homeRepo;

  Future<void> loadSections() async {
    emit(const CuratedHomeLoading());
    final result = await _homeRepo.getHomeSections();
    result.fold(
      (error) => emit(
        CuratedHomeError(
          error.apiErrorModel.errorMessage ??
              'Failed to load curated home sections',
        ),
      ),
      (response) => emit(
        CuratedHomeLoaded(response.data ?? const HomeSectionsDataModel()),
      ),
    );
  }
}
