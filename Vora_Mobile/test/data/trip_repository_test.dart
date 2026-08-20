import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vora_mobile/core/network/api_exception.dart';
import 'package:vora_mobile/data/models/enums.dart';
import 'package:vora_mobile/data/repositories/trip_repository.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late TripRepository repository;

  setUp(() {
    mockDio = MockDio();
    repository = TripRepository(dio: mockDio);
  });

  group('TripRepository.requestTrip', () {
    test('POSTs the exact payload shape from spec §6.3', () async {
      when(
        () => mockDio.post(
          '/trips/request',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/trips/request'),
          statusCode: 200,
          data: {
            'id': 1,
            'passengerId': 1,
            'pickupLatitude': -1.9360,
            'pickupLongitude': 30.1260,
            'pickupAddress': 'Kimironko Market',
            'destinationLatitude': -1.9441,
            'destinationLongitude': 30.0889,
            'destinationAddress': 'Kigali Heights',
            'paymentMethod': 'MTN_MOMO',
            'requestedVehicleType': 'MOTO',
            'status': 'REQUESTED',
          },
        ),
      );

      final trip = await repository.requestTrip(
        passengerId: 1,
        pickupLatitude: -1.9360,
        pickupLongitude: 30.1260,
        pickupAddress: 'Kimironko Market',
        destinationLatitude: -1.9441,
        destinationLongitude: 30.0889,
        destinationAddress: 'Kigali Heights',
        paymentMethod: PaymentMethod.mtnMomo,
        requestedVehicleType: VehicleType.moto,
      );

      expect(trip.id, 1);
      expect(trip.status, TripStatus.requested);

      final captured = verify(
        () => mockDio.post('/trips/request', data: captureAny(named: 'data')),
      ).captured.single as Map<String, dynamic>;
      expect(captured['passengerId'], 1);
      expect(captured['paymentMethod'], 'MTN_MOMO');
      expect(captured['requestedVehicleType'], 'MOTO');
      expect(captured['pickupAddress'], 'Kimironko Market');
    });

    test('wraps a failed request in an ApiException', () async {
      when(
        () => mockDio.post('/trips/request', data: any(named: 'data')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/trips/request'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => repository.requestTrip(
          passengerId: 1,
          pickupLatitude: -1.9360,
          pickupLongitude: 30.1260,
          pickupAddress: 'Kimironko Market',
          destinationLatitude: -1.9441,
          destinationLongitude: 30.0889,
          destinationAddress: 'Kigali Heights',
          paymentMethod: PaymentMethod.mtnMomo,
          requestedVehicleType: VehicleType.moto,
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
