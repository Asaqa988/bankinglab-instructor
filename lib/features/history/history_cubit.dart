import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/error_kind.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../domain/models/bank_transaction.dart';

class HistoryState extends Equatable {
  const HistoryState({
    this.isLoading = false,
    this.transactions = const [],
    this.filter,
    this.error,
  });

  final bool isLoading;
  final List<BankTransaction> transactions;

  /// `null` means "All".
  final TransactionStatus? filter;
  final ErrorKind? error;

  /// Transactions matching [filter] (BR-TH-03).
  List<BankTransaction> get visible =>
      filter == null ? transactions : transactions.where((t) => t.status == filter).toList();

  HistoryState copyWith({
    bool? isLoading,
    List<BankTransaction>? transactions,
    TransactionStatus? Function()? filter,
    ErrorKind? Function()? error,
  }) =>
      HistoryState(
        isLoading: isLoading ?? this.isLoading,
        transactions: transactions ?? this.transactions,
        filter: filter != null ? filter() : this.filter,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [isLoading, transactions, filter, error];
}

/// Loads and filters the transaction history.
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState());

  final TransactionRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, error: () => null));
    try {
      final transactions = await _repository.fetchTransactions();
      emit(state.copyWith(isLoading: false, transactions: transactions));
    } catch (error) {
      // @defect D7 begin
      //S emit(state.copyWith(error: () => errorKindOf(error)));
      emit(state.copyWith(isLoading: false, error: () => errorKindOf(error)));
      // @defect D7 end
    }
  }

  void setFilter(TransactionStatus? status) => emit(state.copyWith(filter: () => status));
}
