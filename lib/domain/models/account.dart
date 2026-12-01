import 'package:equatable/equatable.dart';

import '../../core/money/currency.dart';
import '../../core/money/money.dart';

enum AccountType { current, savings }

class Account extends Equatable {
  const Account({
    required this.id,
    required this.number,
    required this.type,
    required this.currency,
    required this.balance,
    required this.availableBalance,
  });

  final String id;
  final String number;
  final AccountType type;
  final Currency currency;

  /// Ledger (current) balance, including amounts that are on hold.
  final Money balance;

  /// What the customer can actually spend: ledger balance minus holds.
  final Money availableBalance;

  String get maskedNumber => '•••• ${number.substring(number.length - 4)}';

  Account copyWith({Money? balance, Money? availableBalance}) => Account(
        id: id,
        number: number,
        type: type,
        currency: currency,
        balance: balance ?? this.balance,
        availableBalance: availableBalance ?? this.availableBalance,
      );

  @override
  List<Object?> get props => [id, number, type, currency, balance, availableBalance];
}
