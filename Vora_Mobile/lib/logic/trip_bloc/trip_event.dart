import 'package:equatable/equatable.dart';

import '../../data/models/enums.dart';

sealed class TripEvent extends Equatable {
  const TripEvent();

  @override
  List<Object?> get props => [];
}

class TripRequested extends TripEvent {
  final int passengerId;
  final double pickupLatitude;
  final double pickupLongitude;
  final String pickupAddress;
  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationAddress;
  final PaymentMethod paymentMethod;
  final VehicleType requestedVehicleType;

  const TripRequested({
    required this.passengerId,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.pickupAddress,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationAddress,
    required this.paymentMethod,
    required this.requestedVehicleType,
  });

  @override
  List<Object?> get props => [
    passengerId,
    pickupLatitude,
    pickupLongitude,
    pickupAddress,
    destinationLatitude,
    destinationLongitude,
    destinationAddress,
    paymentMethod,
    requestedVehicleType,
  ];
}

/// Internal tick from the bloc's own `Timer.periodic` (spec §6.4: 2.5s
/// polling). Not dispatched by the UI directly.
class TripPolled extends TripEvent {
  const TripPolled();
}

class TripCancelRequested extends TripEvent {
  const TripCancelRequested();
}

/// SOS Emergency Beacon (spec §1, §5B.2).
class TripEmergencyTriggered extends TripEvent {
  final double? latitude;
  final double? longitude;

  const TripEmergencyTriggered({this.latitude, this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}

class TripRatingSubmitted extends TripEvent {
  final int rating;
  final String? review;

  const TripRatingSubmitted({required this.rating, this.review});

  @override
  List<Object?> get props => [rating, review];
}

/// Clears the current trip so the Book Ride screen shows the request form
/// again (e.g. after rating a completed trip, or dismissing a cancelled one).
class TripReset extends TripEvent {
  const TripReset();
}
