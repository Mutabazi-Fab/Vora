import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/kigali_landmarks.dart';
import '../../../core/utils/location_helper.dart';
import '../../../data/models/zone_model.dart';
import '../../../data/repositories/zone_repository.dart';
import '../../../logic/trip_bloc/trip_bloc.dart';
import '../../../logic/trip_bloc/trip_state.dart';

/// spec §5B.3 "Interactive Kigali Live Map View".
///
/// NOTE: the spec's dependency list assumes Google Maps + a Directions API
/// for route polylines. Per the agreed deviation to `flutter_map` (OSM, no
/// API key), there's no routing backend here — the "route" drawn between
/// pickup/driver/destination is a straight connecting line, not a real
/// routed path.
class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  List<ZoneModel> _zones = [];
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _loadZones();
    _loadCurrentPosition();
  }

  Future<void> _loadZones() async {
    try {
      final zones = await context.read<ZoneRepository>().getZonesAvailability();
      if (mounted) setState(() => _zones = zones);
    } catch (_) {
      // Zone overlay is a nice-to-have; silently skip if unavailable.
    }
  }

  Future<void> _loadCurrentPosition() async {
    final position = await LocationHelper.getCurrentPosition();
    if (mounted) setState(() => _currentPosition = position);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kigali Live Map')),
      body: BlocBuilder<TripBloc, TripState>(
        builder: (context, tripState) {
          final trip = tripState.trip;

          return FlutterMap(
            options: const MapOptions(
              initialCenter: KigaliLandmarks.kigaliCenter,
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vora.vora_mobile',
              ),
              // Zone density "heatmap" (spec: driver counts per landmark).
              CircleLayer(
                circles: [
                  for (final zone in _zones)
                    CircleMarker(
                      point: LatLng(zone.latitude, zone.longitude),
                      radius: 20 + (zone.driverCount * 4).toDouble(),
                      useRadiusInMeter: true,
                      color: AppColors.emerald.withValues(alpha: 0.18),
                      borderColor: AppColors.emerald.withValues(alpha: 0.4),
                      borderStrokeWidth: 1,
                    ),
                ],
              ),
              if (trip != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [
                        LatLng(trip.pickupLatitude, trip.pickupLongitude),
                        if (trip.driverLatitude != null &&
                            trip.driverLongitude != null)
                          LatLng(trip.driverLatitude!, trip.driverLongitude!),
                        LatLng(
                          trip.destinationLatitude,
                          trip.destinationLongitude,
                        ),
                      ],
                      strokeWidth: 3,
                      color: AppColors.forestTeal,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final landmark in KigaliLandmarks.all)
                    Marker(
                      point: landmark.coordinates,
                      width: 28,
                      height: 28,
                      child: Tooltip(
                        message: landmark.name,
                        child: const Icon(
                          Icons.place,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                  if (_currentPosition != null)
                    Marker(
                      point: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      width: 20,
                      height: 20,
                      child: const Icon(
                        Icons.my_location,
                        color: AppColors.emerald,
                      ),
                    ),
                  if (trip != null) ...[
                    Marker(
                      point: LatLng(trip.pickupLatitude, trip.pickupLongitude),
                      width: 32,
                      height: 32,
                      child: const Icon(
                        Icons.trip_origin,
                        color: AppColors.forestTeal,
                      ),
                    ),
                    Marker(
                      point: LatLng(
                        trip.destinationLatitude,
                        trip.destinationLongitude,
                      ),
                      width: 32,
                      height: 32,
                      child: const Icon(Icons.flag, color: AppColors.danger),
                    ),
                    if (trip.driverLatitude != null &&
                        trip.driverLongitude != null)
                      Marker(
                        point: LatLng(
                          trip.driverLatitude!,
                          trip.driverLongitude!,
                        ),
                        width: 32,
                        height: 32,
                        child: const Icon(
                          Icons.two_wheeler,
                          color: AppColors.emerald,
                        ),
                      ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
