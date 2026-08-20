import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/token_storage.dart';
import '../models/enums.dart';
import '../models/user_model.dart';

/// Wraps §6.1 Auth & User Management endpoints.
///
/// NOTE: the spec documents the *routes* but not the exact login/register
/// response envelope. This repository assumes the common shape
/// `{ "token": "...", "user": {...} }` and falls back to treating the whole
/// body as the user object (with the JWT under `token`/`accessToken`) if
/// `user` isn't present. If the real backend differs, this is the only place
/// that needs to change.
class AuthRepository {
  AuthRepository({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserMode role,
    DriverType? driverType,
    VehicleType? vehicleType,
    String? referralCode,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'role': role.toJson(),
          if (driverType != null) 'driverType': driverType.toJson(),
          if (vehicleType != null) 'vehicleType': vehicleType.toJson(),
          if (referralCode != null && referralCode.isNotEmpty)
            'referralCode': referralCode,
        },
      );
      return await _persistSessionAndParseUser(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      return await _persistSessionAndParseUser(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> getUserById(int id) async {
    try {
      final response = await _dio.get(ApiEndpoints.userById(id));
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Toggles `activeMode` (spec §6.1) then re-fetches the user so the UI
  /// always reflects the server's confirmed state rather than assuming the
  /// switch succeeded.
  Future<UserModel> switchMode({
    required int userId,
    required UserMode mode,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.switchMode(userId),
        queryParameters: {'mode': mode.toJson()},
      );
      return await getUserById(userId);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> setDriverOnline({
    required int driverId,
    required bool isOnline,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.driverOnline(driverId),
        queryParameters: {'isOnline': isOnline},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> logout() => TokenStorage.instance.clear();

  /// Restores a session on app launch by reading the persisted token/userId
  /// and re-fetching the current user. Returns `null` if there's no stored
  /// session or it's no longer valid.
  Future<UserModel?> restoreSession() async {
    final token = await TokenStorage.instance.readToken();
    final userId = await TokenStorage.instance.readUserId();
    if (token == null || userId == null) return null;
    try {
      return await getUserById(userId);
    } on ApiException {
      await TokenStorage.instance.clear();
      return null;
    }
  }

  Future<UserModel> _persistSessionAndParseUser(dynamic data) async {
    final body = data as Map<String, dynamic>;
    final token = body['token'] as String? ?? body['accessToken'] as String?;
    final userJson = (body['user'] as Map<String, dynamic>?) ?? body;
    final user = UserModel.fromJson(userJson);

    if (token != null) {
      await TokenStorage.instance.saveSession(token: token, userId: user.id);
    }
    return user;
  }
}
