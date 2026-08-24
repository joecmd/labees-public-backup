import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/support/data/models/support_ticket_model.dart';
import 'package:labees_dashboard/features/users/data/models/admin_user_model.dart';

part 'support_state.freezed.dart';

@freezed
sealed class SupportState with _$SupportState {
  const factory SupportState.initial() = SupportInitial;
  const factory SupportState.loading() = SupportLoading;
  const factory SupportState.ready({
    required List<SupportTicketModel> tickets,
    SupportTicketModel? selected,
    @Default([]) List<AdminUserModel> agents,
    @Default(false) bool actionLoading,
  }) = SupportReady;
  const factory SupportState.error({required String message}) = SupportError;
  const factory SupportState.actionError({required String message}) =
      SupportActionError;
}
