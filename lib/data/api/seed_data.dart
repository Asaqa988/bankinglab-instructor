import '../../core/money/currency.dart';
import '../../core/money/money.dart';
import '../../domain/models/account.dart';
import '../../domain/models/bank_transaction.dart';

/// Fictional test data. No real customers, accounts or phone numbers.
abstract final class SeedData {
  static const customerName = 'Lina Haddad';
  static const maskedPhone = '07•• ••• 123';

  /// acc-current-jod has a 50.000 JOD hold: ledger 2,500.000, available 2,450.000.
  static List<Account> accounts() => const [
        Account(
          id: 'acc-current-jod',
          number: 'JO71BLAB0000000010012001',
          type: AccountType.current,
          currency: Currency.jod,
          balance: Money(2500000, Currency.jod),
          availableBalance: Money(2450000, Currency.jod),
        ),
        Account(
          id: 'acc-savings-jod',
          number: 'JO71BLAB0000000010012002',
          type: AccountType.savings,
          currency: Currency.jod,
          balance: Money(10000000, Currency.jod),
          availableBalance: Money(10000000, Currency.jod),
        ),
        Account(
          id: 'acc-current-usd',
          number: 'JO71BLAB0000000010012003',
          type: AccountType.current,
          currency: Currency.usd,
          balance: Money(120000, Currency.usd),
          availableBalance: Money(120000, Currency.usd),
        ),
      ];

  /// History. Includes a 3,500.000 JOD CliQ transfer made TODAY, so only
  /// 1,500.000 JOD of the 5,000.000 daily CliQ limit remains.
  static List<BankTransaction> transactions(DateTime now) => [
        BankTransaction(
          id: 'tx-seed-1',
          reference: 'BL00000901',
          type: TransactionType.cliq,
          status: TransactionStatus.success,
          amount: const Money(3500000, Currency.jod),
          fromAccountId: 'acc-savings-jod',
          counterpartyName: 'Sara Khalil',
          counterpartyId: 'SARA22',
          createdAt: DateTime(now.year, now.month, now.day, 0, 5),
        ),
        BankTransaction(
          id: 'tx-seed-2',
          reference: 'BL00000902',
          type: TransactionType.ownTransfer,
          status: TransactionStatus.success,
          amount: const Money(200000, Currency.jod),
          fromAccountId: 'acc-savings-jod',
          toAccountId: 'acc-current-jod',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        BankTransaction(
          id: 'tx-seed-3',
          reference: 'BL00000903',
          type: TransactionType.cliq,
          status: TransactionStatus.failed,
          amount: const Money(75500, Currency.jod),
          fromAccountId: 'acc-current-jod',
          counterpartyName: 'Omar Nasser',
          counterpartyId: '0791234567',
          createdAt: now.subtract(const Duration(days: 3)),
        ),
      ];

  /// Simulated CliQ directory: normalized identifier -> registered name.
  static const Map<String, String> cliqDirectory = {
    'AHMAD': 'Ahmad Saleh',
    'SARA22': 'Sara Khalil',
    '0791234567': 'Omar Nasser',
    '0777000111': 'Rania Odeh',
  };
}
