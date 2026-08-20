import 'package:equatable/equatable.dart';

import '../../data/models/enums.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once on app launch to restore a persisted session.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final String password;
  final UserMode role;
  final DriverType? driverType;
  final VehicleType? vehicleType;
  final String? referralCode;

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.driverType,
    this.vehicleType,
    this.referralCode,
  });

  @override
  List<Object?> get props => [
    name,
    email,
    phone,
    password,
    role,
    driverType,
    vehicleType,
    referralCode,
  ];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Role Mode Switcher (spec §5B.5): toggles `activeMode` without
/// re-authenticating.
class AuthModeSwitchRequested extends AuthEvent {
  final UserMode mode;

  const AuthModeSwitchRequested(this.mode);

  @override
  List<Object?> get props => [mode];
}

/// Re-fetches the current user (credit balance, stats, etc.) without
/// touching auth/session status.
class AuthUserRefreshRequested extends AuthEvent {
  const AuthUserRefreshRequested();
}
