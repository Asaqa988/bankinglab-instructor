import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/error_kind.dart';
import '../../data/repositories/account_repository.dart';
import '../../domain/models/account.dart';

enum AccountsStatus { initial, loading, success, empty, failure }

class AccountsState extends Equatable {
  const AccountsState({
    this.status = AccountsStatus.initial,
    this.accounts = const [],
    this.error,
  });

  final AccountsStatus status;
  final List<Account> accounts;
  final ErrorKind? error;

  @override
  List<Object?> get props => [status, accounts, error];
}

class AccountsCubit extends Cubit<AccountsState> {
  AccountsCubit(this._repository) : super(const AccountsState());

  final AccountRepository _repository;

  Future<void> load() async {
    emit(AccountsState(status: AccountsStatus.loading, accounts: state.accounts));
    try {
      final accounts = await _repository.fetchAccounts();
      emit(AccountsState(
        status: accounts.isEmpty ? AccountsStatus.empty : AccountsStatus.success,
        accounts: accounts,
      ));
    } catch (error) {
      emit(AccountsState(status: AccountsStatus.failure, error: errorKindOf(error)));
    }
  }
}
