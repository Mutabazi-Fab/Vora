import 'package:latlong2/latlong.dart';

/// A pre-configured Kigali landmark zone (spec §1: "Hyper-Local Kigali
/// Integration"). Used for pickup/destination autocomplete suggestions and
/// as fallback coordinates for the fare estimator.
class KigaliLandmark {
  final String name;
  final LatLng coordinates;

  const KigaliLandmark({required this.name, required this.coordinates});
}

abstract final class KigaliLandmarks {
  static const List<KigaliLandmark> all = [
    KigaliLandmark(
      name: 'Kimironko Market',
      coordinates: LatLng(-1.9360, 30.1260),
    ),
    KigaliLandmark(name: 'Remera', coordinates: LatLng(-1.9558, 30.1044)),
    KigaliLandmark(
      name: 'Kigali Heights',
      coordinates: LatLng(-1.9441, 30.0889),
    ),
    KigaliLandmark(
      name: 'Downtown Nyarugenge',
      coordinates: LatLng(-1.9506, 30.0588),
    ),
    KigaliLandmark(name: 'Kacyiru', coordinates: LatLng(-1.9439, 30.0919)),
  ];

  /// Default map camera center (roughly central Kigali).
  static const LatLng kigaliCenter = LatLng(-1.9441, 30.0619);
}
