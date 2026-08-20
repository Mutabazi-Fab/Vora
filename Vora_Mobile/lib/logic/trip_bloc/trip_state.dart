import 'package:equatable/equatable.dart';

import '../../data/models/trip_model.dart';

enum TripPhase {
  /// No active trip — the Book Ride form should be shown.
  idle,

  /// `POST /trips/request` in flight.
  requesting,

  /// Trip exists and is being polled (spec §6.4).
  active,

  /// A rating/emergency/cancel action is in flight against an active trip.
  submittingAction,
}

class TripState extends Equatable {
  final TripPhase phase;
  final TripModel? trip;
  final String? errorMessage;

  const TripState({this.phase = TripPhase.idle, this.trip, this.errorMessage});

  const TripState.idle() : this(phase: TripPhase.idle);

  TripState copyWith({TripPhase? phase, TripModel? trip, String? errorMessage}) {
    return TripState(
      phase: phase ?? this.phase,
      trip: trip ?? this.trip,
      errorMessage: errorMessage,
    );
  }

  // `TripModel` doesn't override `==`; each poll produces a fresh instance
  // by design so every tick is treated as a change and rebuilds the UI.
  @override
  List<Object?> get props => [phase, trip, errorMessage];
}
