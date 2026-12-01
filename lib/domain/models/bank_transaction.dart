import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum TransactionType { ownTransfer, cliq }

enum TransactionStatus { success, pending, failed }

class BankTransaction extends Equatable {
  const BankTransaction({
    required this.id,
    required this.reference,
    required this.type,
    required this.status,
    required this.amount,
    required this.fromAccountId,
    required this.createdAt,
    this.toAccountId,
    this.counterpartyName,
    this.counterpartyId,
  });

  final String id;
  final String reference;
  final TransactionType type;
  final TransactionStatus status;
  final Money amount;
  final String fromAccountId;
  final String? toAccountId;
  final String? counterpartyName;
  final String? counterpartyId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        reference,
        type,
        status,
        amount,
        fromAccountId,
        toAccountId,
        counterpartyName,
        counterpartyId,
        createdAt,
      ];
}
