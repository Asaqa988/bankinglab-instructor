import '../../domain/models/auth_models.dart';
import '../api/mock_banking_api.dart';
import '../session_store.dart';

/// Authentication operations used by the UI layer.
///
/// Cubits depend on this interface, so tests can replace it with a mock.
abstract interface class AuthRepository {
  Future<OtpChallenge> login({required String username, required String password});
  Future<Session> verifyOtp({required String challengeId, required String code});
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, this._sessionStore);

  final MockBankingApi _api;
  final SessionStore _sessionStore;

  @override
  Future<OtpChallenge> login({required String username, required String password}) =>
      _api.login(username, password);

  @override
  Future<Session> verifyOtp({required String challengeId, required String code}) async {
    final session = await _api.verifyOtp(challengeId, code);
    _sessionStore.session = session;
    return session;
  }

  @override
  Future<void> logout() async {
    final session = _sessionStore.session;
    _sessionStore.clear();
    if (session != null) await _api.logout(session.token);
  }
}
