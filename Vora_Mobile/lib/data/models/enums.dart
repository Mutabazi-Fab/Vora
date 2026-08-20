/// Shared enums mirroring the string values used by the REST API (spec §6).
/// Each enum round-trips through `.name` for `toJson` and a tolerant
/// `fromJson` so an unrecognized value from the backend doesn't crash the UI.
library;

enum UserMode {
  passenger,
  driver;

  String toJson() => name.toUpperCase();

  static UserMode fromJson(String? value) => switch (value?.toUpperCase()) {
    'DRIVER' => UserMode.driver,
    _ => UserMode.passenger,
  };
}

enum DriverType {
  casual,
  commercial;

  String toJson() => name.toUpperCase();

  static DriverType fromJson(String? value) => switch (value?.toUpperCase()) {
    'COMMERCIAL' => DriverType.commercial,
    _ => DriverType.casual,
  };
}

enum VehicleType {
  moto,
  car;

  String toJson() => name.toUpperCase();

  static VehicleType fromJson(String? value) =>
      switch (value?.toUpperCase()) {
        'CAR' => VehicleType.car,
        _ => VehicleType.moto,
      };
}

enum PaymentMethod {
  mtnMomo,
  airtelMoney,
  cash;

  String toJson() => switch (this) {
    PaymentMethod.mtnMomo => 'MTN_MOMO',
    PaymentMethod.airtelMoney => 'AIRTEL_MONEY',
    PaymentMethod.cash => 'CASH',
  };

  static PaymentMethod fromJson(String? value) =>
      switch (value?.toUpperCase()) {
        'AIRTEL_MONEY' => PaymentMethod.airtelMoney,
        'CASH' => PaymentMethod.cash,
        _ => PaymentMethod.mtnMomo,
      };
}

enum TripStatus {
  requested,
  accepted,
  arrived,
  inProgress,
  completed,
  cancelled;

  String toJson() => switch (this) {
    TripStatus.inProgress => 'IN_PROGRESS',
    _ => name.toUpperCase(),
  };

  static TripStatus fromJson(String? value) => switch (value?.toUpperCase()) {
    'ACCEPTED' => TripStatus.accepted,
    'ARRIVED' => TripStatus.arrived,
    'IN_PROGRESS' => TripStatus.inProgress,
    'COMPLETED' => TripStatus.completed,
    'CANCELLED' => TripStatus.cancelled,
    _ => TripStatus.requested,
  };
}

/// Tri-state verification step used across the Driver Approval Workflow
/// (spec §3): AI check, owner approval, admin approval.
enum VerificationStatus {
  pending,
  approved,
  rejected;

  static VerificationStatus fromJson(String? value) =>
      switch (value?.toUpperCase()) {
        'APPROVED' || 'PASSED' || 'TRUE' => VerificationStatus.approved,
        'REJECTED' || 'FAILED' || 'FALSE' => VerificationStatus.rejected,
        _ => VerificationStatus.pending,
      };
}
