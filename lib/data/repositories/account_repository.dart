import '../../domain/models/account.dart';
import '../api/mock_banking_api.dart';
import '../session_store.dart';

abstract interface class AccountRepository {
  Future<List<Account>> fetchAccounts();
}

class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._api, this._sessionStore);

  final MockBankingApi _api;
  final SessionStore _sessionStore;

  @override
  Future<List<Account>> fetchAccounts() => _api.getAccounts(_sessionStore.requireToken());
}
