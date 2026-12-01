import '../../domain/models/bank_transaction.dart';
import '../api/fake_banking_api.dart';
import '../session_store.dart';

abstract interface class TransactionRepository {
  /// All transactions, newest first.
  Future<List<BankTransaction>> fetchTransactions();
}

class ApiTransactionRepository implements TransactionRepository {
  ApiTransactionRepository(this._api, this._sessionStore);

  final FakeBankingApi _api;
  final SessionStore _sessionStore;

  @override
  Future<List<BankTransaction>> fetchTransactions() =>
      _api.getTransactions(_sessionStore.requireToken());
}
