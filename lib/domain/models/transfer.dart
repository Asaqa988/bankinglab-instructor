import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum TransferType { own, cliq }

class TransferRequest extends Equatable {
  const TransferRequest({
    required this.idempotencyKey,
    required this.type,
    required this.fromAccountId,
    required this.amount,
    this.toAccountId,
    this.recipientId,
  });

  /// Unique per user intent. Sending the same key twice must not move
  /// money twice.
  final String idempotencyKey;
  final TransferType type;
  final String fromAccountId;
  final String? toAccountId;

  /// CliQ mobile number or alias.
  final String? recipientId;
  final Money amount;

  @override
  List<Object?> get props =>
      [idempotencyKey, type, fromAccountId, toAccountId, recipientId, amount];
}

class CliqRecipient extends Equatable {
  const CliqRecipient({required this.identifier, required this.name});

  final String identifier;
  final String name;

  @override
  List<Object?> get props => [identifier, name];
}
