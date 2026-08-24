import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/settlements/data/models/settlement_model.dart';

part 'settlements_state.freezed.dart';

@freezed
sealed class SettlementsState with _$SettlementsState {
  const factory SettlementsState.initial() = SettlementsInitial;
  const factory SettlementsState.loading() = SettlementsLoading;
  const factory SettlementsState.ready({
    required SettlementsDataModel data,
    SettlementRowModel? selected,
    @Default(false) bool actionLoading,
  }) = SettlementsReady;
  const factory SettlementsState.error({required String message}) =
      SettlementsError;
  const factory SettlementsState.actionError({required String message}) =
      SettlementsActionError;
  const factory SettlementsState.actionSuccess({required String message}) =
      SettlementsActionSuccess;
}
