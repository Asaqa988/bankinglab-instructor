import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/data/api/fake_banking_api.dart';
import 'package:banking_lab/data/repositories/account_repository.dart';
import 'package:banking_lab/data/repositories/auth_repository.dart';
import 'package:banking_lab/data/repositories/transaction_repository.dart';
import 'package:banking_lab/data/repositories/transfer_repository.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:mocktail/mocktail.dart';

// Mocktail mocks: they implement the interface but do nothing until you
// stub them with `when(...)`.

class MockAuthRepository extends Mock implements AuthRepository {}

class MockAccountRepository extends Mock implements AccountRepository {}

class MockTransferRepository extends Mock implements TransferRepository {}

class MockTransactionRepository extends Mock implements TransactionRepository {}

/// A mock of the fake backend, used to test repositories in isolation.
class MockApi extends Mock implements FakeBankingApi {}

/// `any()` needs a fallback value for custom types. Call once per test file:
///
/// ```dart
/// setUpAll(registerFallbacks);
/// ```
void registerFallbacks() {
  registerFallbackValue(const TransferRequest(
    idempotencyKey: 'fallback',
    type: TransferType.own,
    fromAccountId: 'fallback',
    amount: Money(1, Currency.jod),
  ));
  registerFallbackValue(AccountType.current);
  registerFallbackValue(Currency.jod);
}
