/// Mirrors `GET /zones/availability` (spec §6.5): landmark density counts
/// rendered as a heatmap overlay on the Live Map.
class ZoneModel {
  final String zoneName;
  final double latitude;
  final double longitude;
  final int driverCount;

  const ZoneModel({
    required this.zoneName,
    required this.latitude,
    required this.longitude,
    required this.driverCount,
  });

  factory ZoneModel.fromJson(Map<String, dynamic> json) {
    return ZoneModel(
      zoneName: json['zoneName'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      driverCount: (json['driverCount'] as num?)?.toInt() ?? 0,
    );
  }
}
