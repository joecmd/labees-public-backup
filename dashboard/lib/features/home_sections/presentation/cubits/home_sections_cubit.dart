import 'package:dartz/dartz.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_model.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_request_model.dart';
import 'package:labees_dashboard/features/home_sections/data/repos/home_sections_repo.dart';
import 'package:labees_dashboard/features/home_sections/presentation/cubits/home_sections_state.dart';

class HomeSectionsCubit extends Cubit<HomeSectionsState> {
  HomeSectionsCubit(this._repo) : super(const HomeSectionsInitial());

  final HomeSectionsRepo _repo;

  Future<void> loadEntries() async {
    emit(const HomeSectionsLoading());
    final result = await _repo.fetchEntries();
    result.fold(
      (error) => emit(
        HomeSectionsError(
          error.apiErrorModel.errorMessage ??
              'Failed to load curated home sections',
        ),
      ),
      (entries) {
        entries.sort((a, b) {
          final sectionCompare = a.section.compareTo(b.section);
          return sectionCompare != 0
              ? sectionCompare
              : a.order.compareTo(b.order);
        });
        emit(HomeSectionsSuccess(List.unmodifiable(entries)));
      },
    );
  }

  Future<List<HomeSectionTargetOption>> fetchOptions(
    String section, {
    String? search,
  }) async {
    final result = await _repo.fetchOptions(section, search: search);
    return result.fold((_) => const [], (options) => options);
  }

  Future<String?> uploadImage(XFile image) async {
    final result = await _repo.uploadImage(image);
    return result.fold((_) => null, (url) => url);
  }

  Future<void> createEntry(HomeSectionRequestModel request) async {
    emit(const HomeSectionsSaving());
    await _afterMutation(await _repo.createEntry(request));
  }

  Future<void> updateEntry(String id, HomeSectionRequestModel request) async {
    emit(const HomeSectionsSaving());
    await _afterMutation(await _repo.updateEntry(id, request));
  }

  Future<void> deleteEntry(String id) async {
    emit(const HomeSectionsSaving());
    await _afterMutation(await _repo.deleteEntry(id));
  }

  Future<void> toggleEntry(String id, bool isActive) async {
    emit(const HomeSectionsSaving());
    await _afterMutation(await _repo.toggleEntry(id, isActive));
  }

  Future<void> reorderEntries(List<HomeSectionModel> entries) async {
    emit(const HomeSectionsSaving());
    await _afterMutation(await _repo.reorderEntries(entries));
  }

  Future<void> _afterMutation(Either<ApiErrorHandler, Unit> result) async {
    await result.fold(
      (error) async => emit(
        HomeSectionsSaveError(
          error.apiErrorModel.errorMessage ?? 'Failed to save home section',
        ),
      ),
      (_) async {
        emit(const HomeSectionsSaved());
        await loadEntries();
      },
    );
  }
}
