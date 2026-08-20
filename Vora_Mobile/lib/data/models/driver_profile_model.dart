import 'enums.dart';

/// Mirrors `GET /drivers/{userId}/profile` (spec §6.2): the verification
/// checklist shown on the Driver Dashboard plus the doc URLs submitted via
/// `POST /drivers/{userId}/submit-docs`.
class DriverProfileModel {
  final int profileId;
  final int userId;
  final DriverType driverType;
  final VehicleType vehicleType;
  final bool isOnline;

  final VerificationStatus aiCheckStatus;
  final VerificationStatus ownerApprovalStatus;
  final VerificationStatus adminApprovalStatus;

  final String? nationalIdUrl;
  final String? licenseUrl;
  final String? insuranceUrl;
  final String? registrationUrl;
  final String? selfieUrl;
  final String? vehiclePhotosUrl;

  const DriverProfileModel({
    required this.profileId,
    required this.userId,
    required this.driverType,
    required this.vehicleType,
    required this.isOnline,
    required this.aiCheckStatus,
    required this.ownerApprovalStatus,
    required this.adminApprovalStatus,
    this.nationalIdUrl,
    this.licenseUrl,
    this.insuranceUrl,
    this.registrationUrl,
    this.selfieUrl,
    this.vehiclePhotosUrl,
  });

  factory DriverProfileModel.fromJson(Map<String, dynamic> json) {
    return DriverProfileModel(
      profileId: (json['profileId'] as num? ?? json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      driverType: DriverType.fromJson(json['driverType'] as String?),
      vehicleType: VehicleType.fromJson(json['vehicleType'] as String?),
      isOnline: json['isOnline'] as bool? ?? false,
      aiCheckStatus: VerificationStatus.fromJson(
        json['aiCheckStatus'] as String?,
      ),
      ownerApprovalStatus: VerificationStatus.fromJson(
        json['ownerApprovalStatus'] as String?,
      ),
      adminApprovalStatus: VerificationStatus.fromJson(
        json['adminApprovalStatus'] as String?,
      ),
      nationalIdUrl: json['nationalIdUrl'] as String?,
      licenseUrl: json['licenseUrl'] as String?,
      insuranceUrl: json['insuranceUrl'] as String?,
      registrationUrl: json['registrationUrl'] as String?,
      selfieUrl: json['selfieUrl'] as String?,
      vehiclePhotosUrl: json['vehiclePhotosUrl'] as String?,
    );
  }

  /// A driver may only go ONLINE once all three checks have passed (spec §3
  /// step 5: "Admin approves profile -> Driver gains permission to toggle
  /// ONLINE").
  bool get isFullyVerified =>
      aiCheckStatus == VerificationStatus.approved &&
      ownerApprovalStatus == VerificationStatus.approved &&
      adminApprovalStatus == VerificationStatus.approved;
}
