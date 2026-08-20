import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/zone_model.dart';

/// Wraps §6.5 `GET /zones/availability`.
class ZoneRepository {
  ZoneRepository({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  Future<List<ZoneModel>> getZonesAvailability() async {
    try {
      final response = await _dio.get(ApiEndpoints.zonesAvailability);
      final data = response.data as List<dynamic>;
      return data
          .map((e) => ZoneModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
