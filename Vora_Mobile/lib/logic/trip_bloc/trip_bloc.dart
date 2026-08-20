import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/api_config.dart';
import '../../core/network/api_exception.dart';
import '../../data/repositories/trip_repository.dart';
import 'trip_event.dart';
import 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  TripBloc({required this._tripRepository}) : super(const TripState.idle()) {
    on<TripRequested>(_onTripRequested);
    on<TripPolled>(_onTripPolled);
    on<TripCancelRequested>(_onTripCancelRequested);
    on<TripEmergencyTriggered>(_onTripEmergencyTriggered);
    on<TripRatingSubmitted>(_onTripRatingSubmitted);
    on<TripReset>(_onTripReset);
  }

  final TripRepository _tripRepository;
  Timer? _pollTimer;

  Future<void> _onTripRequested(
    TripRequested event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(phase: TripPhase.requesting));
    try {
      final trip = await _tripRepository.requestTrip(
        passengerId: event.passengerId,
        pickupLatitude: event.pickupLatitude,
        pickupLongitude: event.pickupLongitude,
        pickupAddress: event.pickupAddress,
        destinationLatitude: event.destinationLatitude,
        destinationLongitude: event.destinationLongitude,
        destinationAddress: event.destinationAddress,
        paymentMethod: event.paymentMethod,
        requestedVehicleType: event.requestedVehicleType,
      );
      emit(TripState(phase: TripPhase.active, trip: trip));
      _startPolling();
    } on ApiException catch (e) {
      emit(TripState.idle().copyWith(errorMessage: e.message));
    }
  }

  Future<void> _onTripPolled(TripPolled event, Emitter<TripState> emit) async {
    final currentTrip = state.trip;
    if (currentTrip == null) return;
    try {
      final updated = await _tripRepository.getTrip(currentTrip.id);
      emit(state.copyWith(phase: TripPhase.active, trip: updated));
      if (!updated.isActive) {
        // COMPLETED/CANCELLED: stop polling, but keep the trip visible so
        // the UI can show the rating module / cancellation notice.
        _stopPolling();
      }
    } on ApiException {
      // Transient poll failures shouldn't blow away the last known-good
      // trip state; just skip this tick and try again on the next one.
    }
  }

  Future<void> _onTripCancelRequested(
    TripCancelRequested event,
    Emitter<TripState> emit,
  ) async {
    final trip = state.trip;
    if (trip == null) return;
    emit(state.copyWith(phase: TripPhase.submittingAction));
    try {
      await _tripRepository.cancelTrip(trip.id);
      final updated = await _tripRepository.getTrip(trip.id);
      emit(TripState(phase: TripPhase.active, trip: updated));
      _stopPolling();
    } on ApiException catch (e) {
      emit(state.copyWith(phase: TripPhase.active, errorMessage: e.message));
    }
  }

  Future<void> _onTripEmergencyTriggered(
    TripEmergencyTriggered event,
    Emitter<TripState> emit,
  ) async {
    final trip = state.trip;
    if (trip == null) return;
    try {
      await _tripRepository.triggerEmergency(
        tripId: trip.id,
        latitude: event.latitude,
        longitude: event.longitude,
      );
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }

  Future<void> _onTripRatingSubmitted(
    TripRatingSubmitted event,
    Emitter<TripState> emit,
  ) async {
    final trip = state.trip;
    if (trip == null) return;
    emit(state.copyWith(phase: TripPhase.submittingAction));
    try {
      await _tripRepository.rateDriver(
        tripId: trip.id,
        rating: event.rating,
        review: event.review,
      );
      emit(const TripState.idle());
    } on ApiException catch (e) {
      emit(state.copyWith(phase: TripPhase.active, errorMessage: e.message));
    }
  }

  void _onTripReset(TripReset event, Emitter<TripState> emit) {
    _stopPolling();
    emit(const TripState.idle());
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(ApiConfig.tripPollInterval, (_) {
      if (!isClosed) add(const TripPolled());
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  Future<void> close() {
    _stopPolling();
    return super.close();
  }
}
