import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Thin wrapper around `geolocator` for permission handling + current
/// position, plus a small distance helper shared by the fare calculator and
/// the live map.
abstract final class LocationHelper {
  static const Distance _distanceCalculator = Distance();

  /// Requests location permission if needed and returns the current
  /// position, or `null` if permission was denied / location is disabled.
  static Future<Position?> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition();
  }

  /// Great-circle distance between two points, in kilometers.
  static double distanceKm(LatLng from, LatLng to) =>
      _distanceCalculator.as(LengthUnit.Kilometer, from, to);

  /// Very rough straight-line ETA estimate for display purposes: assumes an
  /// average urban Kigali speed of ~25 km/h.
  static Duration estimateEta(double distanceKm) {
    const avgSpeedKmh = 25;
    final minutes = (distanceKm / avgSpeedKmh) * 60;
    return Duration(minutes: max(2, minutes.round()));
  }
}
