import '../../core/money/currency.dart';
import '../../domain/models/account.dart';
import '../api/fake_banking_api.dart';
import '../session_store.dart';

abstract interface class AccountRepository {
  Future<List<Account>> fetchAccounts();

  /// Opens a new sub-account. Throws `AccountRejectedException` when a
  /// business rule (eligibility, duplicate) rejects it.
  Future<Account> openAccount({required AccountType type, required Currency currency});
}

class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._api, this._sessionStore);

  final FakeBankingApi _api;
  final SessionStore _sessionStore;

  @override
  Future<List<Account>> fetchAccounts() => _api.getAccounts(_sessionStore.requireToken());

  @override
  Future<Account> openAccount({required AccountType type, required Currency currency}) =>
      _api.openAccount(_sessionStore.requireToken(), type: type, currency: currency);
}
