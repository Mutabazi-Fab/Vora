import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/enums.dart';
import '../models/trip_model.dart';

/// Wraps §6.3 Trip Operations + §6.4 polling.
class TripRepository {
  TripRepository({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  Future<TripModel> requestTrip({
    required int passengerId,
    required double pickupLatitude,
    required double pickupLongitude,
    required String pickupAddress,
    required double destinationLatitude,
    required double destinationLongitude,
    required String destinationAddress,
    required PaymentMethod paymentMethod,
    required VehicleType requestedVehicleType,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.requestTrip,
        data: {
          'passengerId': passengerId,
          'pickupLatitude': pickupLatitude,
          'pickupLongitude': pickupLongitude,
          'pickupAddress': pickupAddress,
          'destinationLatitude': destinationLatitude,
          'destinationLongitude': destinationLongitude,
          'destinationAddress': destinationAddress,
          'paymentMethod': paymentMethod.toJson(),
          'requestedVehicleType': requestedVehicleType.toJson(),
        },
      );
      return TripModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Single poll of trip state. Callers (TripBloc) drive the 2.5s cadence
  /// from spec §6.4 via a `Timer.periodic`.
  Future<TripModel> getTrip(int tripId) async {
    try {
      final response = await _dio.get(ApiEndpoints.tripById(tripId));
      return TripModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<TripModel> acceptTrip({
    required int tripId,
    required int driverId,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.acceptTrip(tripId),
        queryParameters: {'driverId': driverId},
      );
      return TripModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> arriveTrip(int tripId) => _post(ApiEndpoints.arriveTrip(tripId));

  Future<void> startTrip(int tripId) => _post(ApiEndpoints.startTrip(tripId));

  Future<void> completeTrip(int tripId) =>
      _post(ApiEndpoints.completeTrip(tripId));

  Future<void> cancelTrip(int tripId) => _post(ApiEndpoints.cancelTrip(tripId));

  Future<void> updateTracking({
    required int tripId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.trackingTrip(tripId),
        data: {'latitude': latitude, 'longitude': longitude},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Fires the SOS Emergency Beacon (spec §1, §5B.2).
  Future<void> triggerEmergency({
    required int tripId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.emergencyTrip(tripId),
        data: {'latitude': ?latitude, 'longitude': ?longitude},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> rateDriver({
    required int tripId,
    required int rating,
    String? review,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.rateDriver(tripId),
        data: {'rating': rating, 'review': ?review},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> ratePassenger({
    required int tripId,
    required int rating,
    String? review,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.ratePassenger(tripId),
        data: {'rating': rating, 'review': ?review},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> _post(String path) async {
    try {
      await _dio.post(path);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
