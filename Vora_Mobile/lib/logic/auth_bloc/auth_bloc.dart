import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_exception.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this._authRepository}) : super(const AuthState.unknown()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthModeSwitchRequested>(_onModeSwitchRequested);
    on<AuthUserRefreshRequested>(_onUserRefreshRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = await _authRepository.restoreSession();
    emit(
      user != null
          ? AuthState.authenticated(user)
          : const AuthState.unauthenticated(),
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthState.authenticating(user: state.user));
    try {
      final user = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthState.authenticated(user));
    } on ApiException catch (e) {
      emit(AuthState.unauthenticated(errorMessage: e.message));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthState.authenticating(user: state.user));
    try {
      final user = await _authRepository.register(
        name: event.name,
        email: event.email,
        phone: event.phone,
        password: event.password,
        role: event.role,
        driverType: event.driverType,
        vehicleType: event.vehicleType,
        referralCode: event.referralCode,
      );
      emit(AuthState.authenticated(user));
    } on ApiException catch (e) {
      emit(AuthState.unauthenticated(errorMessage: e.message));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onModeSwitchRequested(
    AuthModeSwitchRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state.user;
    if (currentUser == null) return;

    emit(AuthState.authenticating(user: currentUser));
    try {
      final updatedUser = await _authRepository.switchMode(
        userId: currentUser.id,
        mode: event.mode,
      );
      emit(AuthState.authenticated(updatedUser));
    } on ApiException catch (e) {
      // Roll back to the last known-good user rather than losing the
      // session over a failed mode switch.
      emit(AuthState(status: AuthStatus.authenticated, user: currentUser, errorMessage: e.message));
    }
  }

  Future<void> _onUserRefreshRequested(
    AuthUserRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state.user;
    if (currentUser == null) return;
    try {
      final refreshed = await _authRepository.getUserById(currentUser.id);
      emit(AuthState.authenticated(refreshed));
    } on ApiException {
      // Silently ignore: keep showing the last known-good user rather than
      // interrupting the UI for a background refresh failure.
    }
  }
}
