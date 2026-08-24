import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/labels/data/models/label_model.dart';

part 'labels_state.freezed.dart';

@freezed
sealed class LabelsState with _$LabelsState {
  const factory LabelsState.initial() = _Initial;
  const factory LabelsState.loading() = LabelsLoading;
  const factory LabelsState.success(List<LabelModel> labels) = LabelsSuccess;
  const factory LabelsState.error({required String message}) = LabelsError;
  const factory LabelsState.saving() = LabelsSaving;
  const factory LabelsState.saved() = LabelsSaved;
  const factory LabelsState.saveError({required String message}) =
      LabelsSaveError;
}
