import 'package:latlong2/latlong.dart';

import '../../data/models/enums.dart';
import 'location_helper.dart';

/// Client-side fare estimate shown live in the Book Ride screen, before a
/// trip is submitted. Implements the exact contract from spec §6.3:
///
///   Distance <= 5 km : Moto = 1,400 RWF, Car = 2,800 RWF
///   Distance >  5 km : Moto = 2,200 RWF, Car = 4,500 RWF
///
/// The backend remains authoritative — this is a flat-tier estimate for UX
/// only; `TripModel.estimatedFareRwf`/`finalFareRwf` reflect what the server
/// actually charges.
abstract final class FareCalculator {
  static const int _shortMotoFare = 1400;
  static const int _shortCarFare = 2800;
  static const int _longMotoFare = 2200;
  static const int _longCarFare = 4500;
  static const double _shortDistanceThresholdKm = 5;

  static ({int fareRwf, double distanceKm, Duration eta}) estimate({
    required LatLng pickup,
    required LatLng destination,
    required VehicleType vehicleType,
  }) {
    final distanceKm = LocationHelper.distanceKm(pickup, destination);
    final isShort = distanceKm <= _shortDistanceThresholdKm;

    final fare = switch (vehicleType) {
      VehicleType.moto => isShort ? _shortMotoFare : _longMotoFare,
      VehicleType.car => isShort ? _shortCarFare : _longCarFare,
    };

    return (
      fareRwf: fare,
      distanceKm: distanceKm,
      eta: LocationHelper.estimateEta(distanceKm),
    );
  }
}
