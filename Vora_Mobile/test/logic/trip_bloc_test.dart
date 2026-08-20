import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vora_mobile/data/models/enums.dart';
import 'package:vora_mobile/data/models/trip_model.dart';
import 'package:vora_mobile/data/repositories/trip_repository.dart';
import 'package:vora_mobile/logic/trip_bloc/trip_bloc.dart';
import 'package:vora_mobile/logic/trip_bloc/trip_event.dart';
import 'package:vora_mobile/logic/trip_bloc/trip_state.dart';

class MockTripRepository extends Mock implements TripRepository {}

TripModel _trip({required TripStatus status, int id = 1}) => TripModel(
  id: id,
  passengerId: 1,
  pickupLatitude: -1.9360,
  pickupLongitude: 30.1260,
  pickupAddress: 'Kimironko Market',
  destinationLatitude: -1.9441,
  destinationLongitude: 30.0889,
  destinationAddress: 'Kigali Heights',
  paymentMethod: PaymentMethod.mtnMomo,
  requestedVehicleType: VehicleType.moto,
  status: status,
);

void main() {
  late MockTripRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(PaymentMethod.mtnMomo);
    registerFallbackValue(VehicleType.moto);
  });

  setUp(() {
    mockRepository = MockTripRepository();
  });

  const requestEvent = TripRequested(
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

  blocTest<TripBloc, TripState>(
    'emits [requesting, active] on a successful TripRequested',
    build: () {
      when(
        () => mockRepository.requestTrip(
          passengerId: any(named: 'passengerId'),
          pickupLatitude: any(named: 'pickupLatitude'),
          pickupLongitude: any(named: 'pickupLongitude'),
          pickupAddress: any(named: 'pickupAddress'),
          destinationLatitude: any(named: 'destinationLatitude'),
          destinationLongitude: any(named: 'destinationLongitude'),
          destinationAddress: any(named: 'destinationAddress'),
          paymentMethod: any(named: 'paymentMethod'),
          requestedVehicleType: any(named: 'requestedVehicleType'),
        ),
      ).thenAnswer((_) async => _trip(status: TripStatus.requested));
      return TripBloc(tripRepository: mockRepository);
    },
    act: (bloc) => bloc.add(requestEvent),
    expect: () => [
      predicate<TripState>((s) => s.phase == TripPhase.requesting),
      predicate<TripState>(
        (s) => s.phase == TripPhase.active && s.trip?.status == TripStatus.requested,
      ),
    ],
  );

  blocTest<TripBloc, TripState>(
    'TripPolled updates the trip and stops implying activity once completed',
    build: () {
      when(() => mockRepository.getTrip(1)).thenAnswer(
        (_) async => _trip(status: TripStatus.completed),
      );
      return TripBloc(tripRepository: mockRepository);
    },
    seed: () => TripState(
      phase: TripPhase.active,
      trip: _trip(status: TripStatus.inProgress),
    ),
    act: (bloc) => bloc.add(const TripPolled()),
    expect: () => [
      predicate<TripState>(
        (s) => s.phase == TripPhase.active && s.trip?.status == TripStatus.completed,
      ),
    ],
  );

  blocTest<TripBloc, TripState>(
    'TripReset clears back to idle',
    build: () => TripBloc(tripRepository: mockRepository),
    seed: () => TripState(
      phase: TripPhase.active,
      trip: _trip(status: TripStatus.completed),
    ),
    act: (bloc) => bloc.add(const TripReset()),
    expect: () => [const TripState.idle()],
  );
}
