import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/vendor_invitations/data/vendor_invitation_model.dart';
import 'package:labees_dashboard/features/vendor_invitations/data/vendor_invitations_repo.dart';

class VendorInvitationsState {
  const VendorInvitationsState({
    this.loading = false,
    this.submitting = false,
    this.invitations = const [],
    this.applications = const [],
    this.created,
    this.error,
  });

  final bool loading;
  final bool submitting;
  final List<VendorInvitationModel> invitations;
  final List<VendorApplicationModel> applications;
  final CreatedVendorInvitation? created;
  final String? error;

  VendorInvitationsState copyWith({
    bool? loading,
    bool? submitting,
    List<VendorInvitationModel>? invitations,
    List<VendorApplicationModel>? applications,
    CreatedVendorInvitation? created,
    bool clearCreated = false,
    String? error,
    bool clearError = false,
  }) => VendorInvitationsState(
    loading: loading ?? this.loading,
    submitting: submitting ?? this.submitting,
    invitations: invitations ?? this.invitations,
    applications: applications ?? this.applications,
    created: clearCreated ? null : created ?? this.created,
    error: clearError ? null : error ?? this.error,
  );
}

class VendorInvitationsCubit extends Cubit<VendorInvitationsState> {
  VendorInvitationsCubit(this._repo) : super(const VendorInvitationsState());

  final VendorInvitationsRepo _repo;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final applications = await _repo.listApplications();
      emit(
        state.copyWith(
          loading: false,
          invitations: await _repo.list(),
          applications: applications,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(loading: false, error: _message(error)));
    }
  }

  Future<void> approveApplication(String applicationId) async {
    emit(state.copyWith(submitting: true, clearError: true));
    try {
      await _repo.approveApplication(applicationId);
      emit(state.copyWith(submitting: false));
      await load();
    } catch (error) {
      emit(state.copyWith(submitting: false, error: _message(error)));
    }
  }

  Future<void> rejectApplication(String applicationId, String reason) async {
    emit(state.copyWith(submitting: true, clearError: true));
    try {
      await _repo.rejectApplication(applicationId, reason);
      emit(state.copyWith(submitting: false));
      await load();
    } catch (error) {
      emit(state.copyWith(submitting: false, error: _message(error)));
    }
  }

  Future<bool> create({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    emit(
      state.copyWith(submitting: true, clearCreated: true, clearError: true),
    );
    try {
      final created = await _repo.create(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
      );
      emit(state.copyWith(submitting: false, created: created));
      await load();
      return true;
    } catch (error) {
      emit(state.copyWith(submitting: false, error: _message(error)));
      return false;
    }
  }

  Future<void> revoke(String invitationId) async {
    emit(state.copyWith(submitting: true, clearError: true));
    try {
      await _repo.revoke(invitationId);
      emit(state.copyWith(submitting: false));
      await load();
    } catch (error) {
      emit(state.copyWith(submitting: false, error: _message(error)));
    }
  }

  String _message(Object error) {
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map<String, dynamic>) {
        final message = body['message'];
        if (message is String && message.isNotEmpty) return message;
        final validation = body['error'];
        if (validation is Map<String, dynamic>) {
          final details = validation['details'];
          if (details is List && details.isNotEmpty) {
            final first = details.first;
            if (first is Map<String, dynamic> && first['message'] is String) {
              return first['message'] as String;
            }
          }
        }
      }
    }
    return 'Could not complete the invitation request. Please try again.';
  }
}
