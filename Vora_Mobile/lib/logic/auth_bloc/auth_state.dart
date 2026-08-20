import 'package:equatable/equatable.dart';

import '../../data/models/user_model.dart';

enum AuthStatus {
  /// Still checking secure storage for a persisted session.
  unknown,

  /// A login/register/logout/mode-switch call is in flight.
  authenticating,
  authenticated,
  unauthenticated,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
  });

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  const AuthState.authenticating({UserModel? user})
    : this(status: AuthStatus.authenticating, user: user);

  const AuthState.authenticated(UserModel user)
    : this(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated({String? errorMessage})
    : this(status: AuthStatus.unauthenticated, errorMessage: errorMessage);

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({AuthStatus? status, UserModel? user, String? errorMessage}) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  // `UserModel` doesn't override `==`, so each fresh fetch is a distinct
  // instance here by design: any refresh (new stats, switched mode, etc.)
  // is treated as a state change and triggers a rebuild.
  @override
  List<Object?> get props => [status, user, errorMessage];
}
