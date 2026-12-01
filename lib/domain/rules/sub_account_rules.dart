import '../../core/money/currency.dart';
import '../models/account.dart';

/// Why a new sub-account cannot be opened.
enum OpenAccountFailure { notEligible, duplicateAccount }

/// Business rules for opening a sub-account (BR-SA-03, BR-SA-04).
///
/// Pure Dart. Used by the UI for early feedback and by the backend.
class SubAccountRules {
  const SubAccountRules();

  OpenAccountFailure? validate({
    required List<Account> existing,
    required AccountType type,
    required Currency currency,
  }) {
    if (!isEligible(existing)) return OpenAccountFailure.notEligible;
    if (hasDuplicate(existing: existing, type: type, currency: currency)) {
      return OpenAccountFailure.duplicateAccount;
    }
    return null;
  }

  /// BR-SA-04: at least one account with a positive available balance.
  bool isEligible(List<Account> existing) =>
      existing.any((account) => account.availableBalance.isPositive);

  /// BR-SA-03: one account per type and currency.
  bool hasDuplicate({
    required List<Account> existing,
    required AccountType type,
    required Currency currency,
  }) {
    // @defect D6 begin
    //S return existing.any((a) => a.type == type && a.currency.code == currency.name);
    return existing.any((a) => a.type == type && a.currency == currency);
    // @defect D6 end
  }
}
