import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/driver_profile_model.dart';

/// Wraps §6.2 Driver Document Upload & Verification APIs and the Driver
/// Approval Workflow steps from §3.
class DriverRepository {
  DriverRepository({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  /// Submits verification document URLs (spec §6.2 payload shape). Uploading
  /// the actual files and obtaining these URLs is handled separately by
  /// whatever file-hosting endpoint the backend exposes for raw uploads;
  /// this call submits the resulting URLs to register them on the profile.
  Future<void> submitDocs({
    required int userId,
    required String nationalIdUrl,
    required String licenseUrl,
    required String insuranceUrl,
    required String registrationUrl,
    required String selfieUrl,
    String? vehiclePhotosUrl,
    String? ownerPhoneNumber,
    String ownerApprovalType = 'OWNER_APP_CONFIRMATION',
    String? signedAuthorizationUrl,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.submitDocs(userId),
        data: {
          'nationalIdUrl': nationalIdUrl,
          'licenseUrl': licenseUrl,
          'insuranceUrl': insuranceUrl,
          'registrationUrl': registrationUrl,
          'selfieUrl': selfieUrl,
          'vehiclePhotosUrl': vehiclePhotosUrl ?? '',
          'ownerPhoneNumber': ownerPhoneNumber ?? '',
          'ownerApprovalType': ownerApprovalType,
          'signedAuthorizationUrl': signedAuthorizationUrl ?? '',
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> triggerAiCheck(int profileId) async {
    try {
      await _dio.post(ApiEndpoints.aiCheck(profileId));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> ownerApprove(int profileId) async {
    try {
      await _dio.post(ApiEndpoints.ownerApprove(profileId));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> adminApprove({
    required int profileId,
    required bool approve,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.adminApprove(profileId),
        queryParameters: {'approve': approve},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DriverProfileModel> getDriverProfile(int userId) async {
    try {
      final response = await _dio.get(ApiEndpoints.driverProfile(userId));
      return DriverProfileModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
