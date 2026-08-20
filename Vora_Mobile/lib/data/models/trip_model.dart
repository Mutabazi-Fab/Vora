import 'enums.dart';

/// Mirrors the trip resource returned by `POST /trips/request` and polled
/// via `GET /trips/{tripId}` (spec §6.3-6.4). Driver identity/plate fields
/// are nullable since they only populate once a driver accepts.
class TripModel {
  final int id;
  final int passengerId;
  final int? driverId;

  final double pickupLatitude;
  final double pickupLongitude;
  final String pickupAddress;

  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationAddress;

  final PaymentMethod paymentMethod;
  final VehicleType requestedVehicleType;
  final TripStatus status;

  final double? driverLatitude;
  final double? driverLongitude;
  final String? etaMessage;

  final String? driverName;
  final String? driverPhone;
  final String? vehiclePlate;
  final double? driverRating;

  final num? estimatedFareRwf;
  final num? finalFareRwf;

  const TripModel({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.pickupAddress,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationAddress,
    required this.paymentMethod,
    required this.requestedVehicleType,
    required this.status,
    this.driverLatitude,
    this.driverLongitude,
    this.etaMessage,
    this.driverName,
    this.driverPhone,
    this.vehiclePlate,
    this.driverRating,
    this.estimatedFareRwf,
    this.finalFareRwf,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: (json['id'] as num).toInt(),
      passengerId: (json['passengerId'] as num).toInt(),
      driverId: (json['driverId'] as num?)?.toInt(),
      pickupLatitude: (json['pickupLatitude'] as num).toDouble(),
      pickupLongitude: (json['pickupLongitude'] as num).toDouble(),
      pickupAddress: json['pickupAddress'] as String? ?? '',
      destinationLatitude: (json['destinationLatitude'] as num).toDouble(),
      destinationLongitude: (json['destinationLongitude'] as num).toDouble(),
      destinationAddress: json['destinationAddress'] as String? ?? '',
      paymentMethod: PaymentMethod.fromJson(json['paymentMethod'] as String?),
      requestedVehicleType: VehicleType.fromJson(
        json['requestedVehicleType'] as String?,
      ),
      status: TripStatus.fromJson(json['status'] as String?),
      driverLatitude: (json['driverLatitude'] as num?)?.toDouble(),
      driverLongitude: (json['driverLongitude'] as num?)?.toDouble(),
      etaMessage: json['etaMessage'] as String?,
      driverName: json['driverName'] as String?,
      driverPhone: json['driverPhone'] as String?,
      vehiclePlate: json['vehiclePlate'] as String?,
      driverRating: (json['driverRating'] as num?)?.toDouble(),
      estimatedFareRwf: json['estimatedFareRwf'] as num?,
      finalFareRwf: json['finalFareRwf'] as num?,
    );
  }

  bool get isActive =>
      status == TripStatus.requested ||
      status == TripStatus.accepted ||
      status == TripStatus.arrived ||
      status == TripStatus.inProgress;
}
