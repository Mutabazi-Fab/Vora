import 'enums.dart';

/// Passenger-facing analytics shown on the Home Dashboard (spec §5B.1).
/// Not explicitly schema'd in §6 — fields default to 0 if the backend omits
/// them so the dashboard degrades gracefully instead of crashing.
class PassengerStats {
  final int ridesTaken;
  final num weeklySpentRwf;
  final num monthlySpentRwf;

  const PassengerStats({
    this.ridesTaken = 0,
    this.weeklySpentRwf = 0,
    this.monthlySpentRwf = 0,
  });

  factory PassengerStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PassengerStats();
    return PassengerStats(
      ridesTaken: (json['ridesTaken'] as num?)?.toInt() ?? 0,
      weeklySpentRwf: json['weeklySpentRwf'] as num? ?? 0,
      monthlySpentRwf: json['monthlySpentRwf'] as num? ?? 0,
    );
  }
}

/// Driver-facing earnings analytics (spec §5C.1). Same "defaults to 0"
/// tolerance as [PassengerStats].
class DriverStats {
  final int tripsCompleted;
  final num weeklyEarningsRwf;
  final num monthlyEarningsRwf;

  const DriverStats({
    this.tripsCompleted = 0,
    this.weeklyEarningsRwf = 0,
    this.monthlyEarningsRwf = 0,
  });

  factory DriverStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DriverStats();
    return DriverStats(
      tripsCompleted: (json['tripsCompleted'] as num?)?.toInt() ?? 0,
      weeklyEarningsRwf: json['weeklyEarningsRwf'] as num? ?? 0,
      monthlyEarningsRwf: json['monthlyEarningsRwf'] as num? ?? 0,
    );
  }
}

class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final UserMode activeMode;
  final String? referralCode;
  final num creditBalanceRwf;
  final PassengerStats passengerStats;
  final DriverStats driverStats;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.activeMode,
    this.referralCode,
    this.creditBalanceRwf = 0,
    this.passengerStats = const PassengerStats(),
    this.driverStats = const DriverStats(),
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      activeMode: UserMode.fromJson(json['activeMode'] as String?),
      referralCode: json['referralCode'] as String?,
      creditBalanceRwf: json['creditBalanceRwf'] as num? ?? 0,
      passengerStats: PassengerStats.fromJson(
        json['passengerStats'] as Map<String, dynamic>?,
      ),
      driverStats: DriverStats.fromJson(
        json['driverStats'] as Map<String, dynamic>?,
      ),
    );
  }

  UserModel copyWith({UserMode? activeMode}) => UserModel(
    id: id,
    name: name,
    email: email,
    phone: phone,
    activeMode: activeMode ?? this.activeMode,
    referralCode: referralCode,
    creditBalanceRwf: creditBalanceRwf,
    passengerStats: passengerStats,
    driverStats: driverStats,
  );
}
