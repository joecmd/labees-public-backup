import 'package:dio/dio.dart';
import 'package:labees_dashboard/features/vendor_invitations/data/vendor_invitation_model.dart';

class VendorInvitationsRepo {
  const VendorInvitationsRepo(this._dio);

  final Dio _dio;

  Future<List<VendorInvitationModel>> list() async {
    final response = await _dio.get('/admin/vendor-invitations');
    final data = response.data['data'] as Map<String, dynamic>;
    final items = data['invitations'] as List<dynamic>? ?? const [];
    return items
        .map(
          (item) =>
              VendorInvitationModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<CreatedVendorInvitation> create({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    final response = await _dio.post(
      '/admin/vendor-invitations',
      data: {'fullName': fullName, 'email': email, 'phoneNumber': phoneNumber},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return CreatedVendorInvitation(
      activationUrl: data['activationUrl'] as String,
      expiresAt: DateTime.parse(data['expiresAt'] as String),
    );
  }

  Future<void> revoke(String invitationId) =>
      _dio.delete('/admin/vendor-invitations/$invitationId');

  Future<List<VendorApplicationModel>> listApplications() async {
    final response = await _dio.get('/admin/vendor-applications');
    final data = response.data['data'] as Map<String, dynamic>;
    final items = data['applications'] as List<dynamic>? ?? const [];
    return items
        .map(
          (item) =>
              VendorApplicationModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> approveApplication(String applicationId) =>
      _dio.post('/admin/vendor-applications/$applicationId/approve');

  Future<void> rejectApplication(String applicationId, String reason) =>
      _dio.post(
        '/admin/vendor-applications/$applicationId/reject',
        data: {'reason': reason},
      );
}
