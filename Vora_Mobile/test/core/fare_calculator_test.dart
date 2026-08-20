import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:vora_mobile/core/utils/fare_calculator.dart';
import 'package:vora_mobile/data/models/enums.dart';

void main() {
  group('FareCalculator.estimate (spec §6.3 fare contract)', () {
    // Kimironko Market -> Downtown Nyarugenge is ~7.6km haversine (>5km tier).
    const pickup = LatLng(-1.9360, 30.1260);
    const farDestination = LatLng(-1.9506, 30.0588);
    // Kigali Heights -> a point ~0.7km away, well under the 5km tier boundary.
    const nearPickup = LatLng(-1.9441, 30.0889);
    const nearDestination = LatLng(-1.9500, 30.0900);

    test('long-distance MOTO trip returns 2,200 RWF', () {
      final result = FareCalculator.estimate(
        pickup: pickup,
        destination: farDestination,
        vehicleType: VehicleType.moto,
      );
      expect(result.distanceKm, greaterThan(5));
      expect(result.fareRwf, 2200);
    });

    test('long-distance CAR trip returns 4,500 RWF', () {
      final result = FareCalculator.estimate(
        pickup: pickup,
        destination: farDestination,
        vehicleType: VehicleType.car,
      );
      expect(result.fareRwf, 4500);
    });

    test('short-distance (<=5km) MOTO trip returns 1,400 RWF', () {
      final result = FareCalculator.estimate(
        pickup: nearPickup,
        destination: nearDestination,
        vehicleType: VehicleType.moto,
      );
      expect(result.distanceKm, lessThanOrEqualTo(5));
      expect(result.fareRwf, 1400);
    });

    test('short-distance (<=5km) CAR trip returns 2,800 RWF', () {
      final result = FareCalculator.estimate(
        pickup: nearPickup,
        destination: nearDestination,
        vehicleType: VehicleType.car,
      );
      expect(result.fareRwf, 2800);
    });
  });
}
