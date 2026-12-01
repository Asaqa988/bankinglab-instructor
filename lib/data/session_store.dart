import '../domain/models/auth_models.dart';
import 'api/api_exceptions.dart';

/// Holds the current session in memory.
class SessionStore {
  Session? session;

  /// Throws [UnauthorizedException] when nobody is signed in.
  String requireToken() {
    final session = this.session;
    if (session == null) throw const UnauthorizedException();
    return session.token;
  }

  void clear() => session = null;
}
