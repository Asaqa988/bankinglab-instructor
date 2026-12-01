import '../../domain/models/bank_transaction.dart';
import '../../domain/models/transfer.dart';
import '../api/fake_banking_api.dart';
import '../session_store.dart';

abstract interface class TransferRepository {
  /// Resolves a CliQ mobile number or alias to the registered name.
  Future<CliqRecipient> lookupRecipient(String identifier);

  Future<BankTransaction> submitTransfer(TransferRequest request);
}

class ApiTransferRepository implements TransferRepository {
  ApiTransferRepository(this._api, this._sessionStore);

  final FakeBankingApi _api;
  final SessionStore _sessionStore;

  @override
  Future<CliqRecipient> lookupRecipient(String identifier) =>
      _api.lookupCliqRecipient(_sessionStore.requireToken(), identifier);

  @override
  Future<BankTransaction> submitTransfer(TransferRequest request) =>
      _api.transfer(_sessionStore.requireToken(), request);
}
