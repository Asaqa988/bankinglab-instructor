import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/error_kind.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/auth_models.dart';

enum AuthStatus { loggedOut, submitting, otpRequired, verifying, authenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.loggedOut,
    this.challenge,
    this.session,
    this.error,
  });

  final AuthStatus status;
  final OtpChallenge? challenge;
  final Session? session;
  final ErrorKind? error;

  @override
  List<Object?> get props => [status, challenge, session, error];
}

/// Login -> OTP -> authenticated. Also handles logout and session expiry.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  Future<void> login(String username, String password) async {
    if (state.status == AuthStatus.submitting) return;
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      final challenge = await _repository.login(username: username, password: password);
      emit(AuthState(status: AuthStatus.otpRequired, challenge: challenge));
    } catch (error) {
      emit(AuthState(status: AuthStatus.loggedOut, error: errorKindOf(error)));
    }
  }

  Future<void> verifyOtp(String code) async {
    final challenge = state.challenge;
    if (challenge == null || state.status == AuthStatus.verifying) return;
    emit(AuthState(status: AuthStatus.verifying, challenge: challenge));
    try {
      final session = await _repository.verifyOtp(challengeId: challenge.id, code: code);
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } catch (error) {
      emit(AuthState(
        status: AuthStatus.otpRequired,
        challenge: challenge,
        error: errorKindOf(error),
      ));
    }
  }

  void cancelOtp() => emit(const AuthState());

  /// Called when any screen receives a 401 from the API.
  Future<void> sessionExpired() async {
    await _repository.logout();
    emit(const AuthState(error: ErrorKind.unauthorized));
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(const AuthState());
  }
}
