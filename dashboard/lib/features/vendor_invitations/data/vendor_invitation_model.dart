class VendorInvitationModel {
  const VendorInvitationModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
    this.claimedAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String status;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime? claimedAt;

  factory VendorInvitationModel.fromJson(Map<String, dynamic> json) =>
      VendorInvitationModel(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String,
        status: json['status'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        claimedAt: json['claimedAt'] == null
            ? null
            : DateTime.parse(json['claimedAt'] as String),
      );
}

class CreatedVendorInvitation {
  const CreatedVendorInvitation({
    required this.activationUrl,
    required this.expiresAt,
  });

  final String activationUrl;
  final DateTime expiresAt;
}

class VendorApplicationModel {
  const VendorApplicationModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.verificationMethod,
    required this.status,
    required this.createdAt,
    this.phoneNumber,
    this.licenseNumber,
    this.rejectionReason,
    this.reviewedAt,
  });

  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? licenseNumber;
  final String verificationMethod;
  final String status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  factory VendorApplicationModel.fromJson(Map<String, dynamic> json) =>
      VendorApplicationModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String?,
        licenseNumber: json['licenseNumber'] as String?,
        verificationMethod: json['verificationMethod'] as String,
        status: json['status'] as String,
        rejectionReason: json['rejectionReason'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        reviewedAt: json['reviewedAt'] == null
            ? null
            : DateTime.parse(json['reviewedAt'] as String),
      );
}
