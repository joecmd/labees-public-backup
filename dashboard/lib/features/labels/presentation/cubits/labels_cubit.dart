import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/labels/data/models/label_request_model.dart';
import 'package:labees_dashboard/features/labels/data/repos/labels_repo_impl.dart';
import 'package:labees_dashboard/features/labels/presentation/cubits/labels_state.dart';

class LabelsCubit extends Cubit<LabelsState> {
  final LabelsRepoImpl _repo;

  LabelsCubit(this._repo) : super(const LabelsState.initial());

  Future<void> loadLabels() async {
    emit(const LabelsState.loading());
    final result = await _repo.fetchLabels();
    result.fold(
      (error) => emit(
        LabelsState.error(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load labels',
        ),
      ),
      (labels) => emit(LabelsState.success(labels)),
    );
  }

  Future<void> createLabel(String name) async {
    emit(const LabelsState.saving());
    await _after(await _repo.createLabel(LabelRequestModel(name: name)));
  }

  Future<void> updateLabel(String id, String name) async {
    emit(const LabelsState.saving());
    await _after(await _repo.updateLabel(id, LabelRequestModel(name: name)));
  }

  Future<void> deleteLabel(String id) async {
    emit(const LabelsState.saving());
    await _after(await _repo.deleteLabel(id));
  }

  Future<void> _after(dynamic result) async {
    await result.fold(
      (error) async => emit(
        LabelsState.saveError(
          message: error.apiErrorModel.errorMessage ?? 'Save failed',
        ),
      ),
      (_) async {
        emit(const LabelsState.saved());
        await loadLabels();
      },
    );
  }
}
