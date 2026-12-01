import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/domain/models/account.dart';

/// Shorthand for JOD amounts in tests: `jod('10.500')`.
Money jod(String amount) => Money.parse(amount, Currency.jod);

/// Shorthand for USD amounts in tests: `usd('10.50')`.
Money usd(String amount) => Money.parse(amount, Currency.usd);

/// Builds an account for tests. Only pass the fields your test cares about.
Account testAccount({
  String id = 'acc-test',
  Currency currency = Currency.jod,
  AccountType type = AccountType.current,
  String balance = '1000',
  String? available,
}) {
  return Account(
    id: id,
    number: 'JO00TEST000000000000$id'.padRight(24, '0'),
    type: type,
    currency: currency,
    balance: Money.parse(balance, currency),
    availableBalance: Money.parse(available ?? balance, currency),
  );
}

/// A clock you can move forward in tests.
class FakeClock {
  FakeClock(this.now);

  DateTime now;

  DateTime call() => now;

  void advance(Duration duration) => now = now.add(duration);
}
