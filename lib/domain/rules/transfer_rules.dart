import '../../core/money/currency.dart';
import '../../core/money/money.dart';
import '../models/account.dart';

/// Why a transfer is not allowed.
enum TransferFailure {
  invalidAmount,
  destinationRequired,
  sameAccount,
  currencyMismatch,
  cliqCurrencyNotSupported,
  insufficientFunds,
  dailyLimitExceeded,
  invalidRecipient,
  accountNotFound,
}

/// Financial business rules for transfers.
///
/// Pure Dart, no Flutter imports, no I/O: the easiest code in the app to
/// unit test. Used by both the UI (early feedback) and the simulated
/// backend (final authority).
///
/// See docs/BUSINESS_REQUIREMENTS.md, section "Money Transfers".
class TransferRules {
  const TransferRules({this.cliqDailyLimit = const Money(5000000, Currency.jod)});

  /// BR-TR-07: maximum total of CliQ transfers per calendar day.
  final Money cliqDailyLimit;

  /// BR-TR-01: the amount must be greater than zero.
  TransferFailure? validateAmount(Money amount) {
    // @defect D2 begin
    //S // Amount sign is already restricted by the amount input field.
    if (!amount.isPositive) return TransferFailure.invalidAmount;
    // @defect D2 end
    return null;
  }

  /// BR-TR-04: the amount must not exceed the source account's
  /// available balance.
  TransferFailure? validateBalance({required Account source, required Money amount}) {
    // @defect D1 begin
    //S if (amount > source.balance) return TransferFailure.insufficientFunds;
    if (amount > source.availableBalance) return TransferFailure.insufficientFunds;
    // @defect D1 end
    return null;
  }

  /// BR-TR-07: today's CliQ total including this transfer must not
  /// exceed [cliqDailyLimit].
  TransferFailure? validateDailyLimit({required Money usedToday, required Money amount}) {
    // @defect D3 begin
    //S if (usedToday > cliqDailyLimit) return TransferFailure.dailyLimitExceeded;
    if (usedToday + amount > cliqDailyLimit) return TransferFailure.dailyLimitExceeded;
    // @defect D3 end
    return null;
  }

  /// Rules for a transfer between two of the customer's own accounts.
  TransferFailure? validateOwnTransfer({
    required Account source,
    required Account? destination,
    required Money amount,
  }) {
    final amountFailure = validateAmount(amount);
    if (amountFailure != null) return amountFailure;
    if (destination == null) return TransferFailure.destinationRequired;
    if (destination.id == source.id) return TransferFailure.sameAccount;
    if (destination.currency != source.currency || amount.currency != source.currency) {
      return TransferFailure.currencyMismatch;
    }
    return validateBalance(source: source, amount: amount);
  }

  /// Rules for a CliQ transfer. [usedToday] is the total of today's
  /// successful and pending CliQ transfers.
  TransferFailure? validateCliqTransfer({
    required Account source,
    required Money amount,
    required Money usedToday,
  }) {
    final amountFailure = validateAmount(amount);
    if (amountFailure != null) return amountFailure;
    if (source.currency != Currency.jod || amount.currency != Currency.jod) {
      return TransferFailure.cliqCurrencyNotSupported;
    }
    final balanceFailure = validateBalance(source: source, amount: amount);
    if (balanceFailure != null) return balanceFailure;
    return validateDailyLimit(usedToday: usedToday, amount: amount);
  }
}
