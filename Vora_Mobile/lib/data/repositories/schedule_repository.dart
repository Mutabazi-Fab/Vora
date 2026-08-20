import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/schedule_model.dart';

/// Wraps §6.5 driver schedule endpoints.
class ScheduleRepository {
  ScheduleRepository({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  Future<List<ScheduleModel>> getDriverSchedules(int driverId) async {
    try {
      final response = await _dio.get(ApiEndpoints.driverSchedules(driverId));
      final data = response.data as List<dynamic>;
      return data
          .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ScheduleModel> addScheduleBlock(ScheduleModel block) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.driverSchedules(block.driverId),
        data: block.toJson(),
      );
      return ScheduleModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
