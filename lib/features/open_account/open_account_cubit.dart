import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/error_kind.dart';
import '../../core/money/currency.dart';
import '../../data/api/api_exceptions.dart';
import '../../data/repositories/account_repository.dart';
import '../../domain/models/account.dart';
import '../../domain/rules/sub_account_rules.dart';

/// form -> review (confirmation dialog) -> submitting -> success | failure
enum OpenAccountStep { form, review, submitting, success, failure }

class OpenAccountState extends Equatable {
  const OpenAccountState({
    required this.existing,
    this.type,
    this.currency,
    this.step = OpenAccountStep.form,
    this.selectionMissing = false,
    this.rejection,
    this.error,
    this.created,
  });

  final List<Account> existing;
  final AccountType? type;
  final Currency? currency;
  final OpenAccountStep step;

  /// Continue was pressed without choosing a type and a currency.
  final bool selectionMissing;

  /// Business-rule rejection (eligibility / duplicate).
  final OpenAccountFailure? rejection;

  /// Technical error (network, timeout, ...).
  final ErrorKind? error;
  final Account? created;

  OpenAccountState copyWith({
    AccountType? type,
    Currency? currency,
    OpenAccountStep? step,
    bool? selectionMissing,
    OpenAccountFailure? Function()? rejection,
    ErrorKind? Function()? error,
    Account? Function()? created,
  }) =>
      OpenAccountState(
        existing: existing,
        type: type ?? this.type,
        currency: currency ?? this.currency,
        step: step ?? this.step,
        selectionMissing: selectionMissing ?? this.selectionMissing,
        rejection: rejection != null ? rejection() : this.rejection,
        error: error != null ? error() : this.error,
        created: created != null ? created() : this.created,
      );

  @override
  List<Object?> get props =>
      [existing, type, currency, step, selectionMissing, rejection, error, created];
}

class OpenAccountCubit extends Cubit<OpenAccountState> {
  OpenAccountCubit({
    required AccountRepository repository,
    required List<Account> existing,
    SubAccountRules rules = const SubAccountRules(),
  })  : _repository = repository,
        _rules = rules,
        super(OpenAccountState(existing: existing));

  final AccountRepository _repository;
  final SubAccountRules _rules;

  void selectType(AccountType type) => emit(state.copyWith(
        type: type,
        selectionMissing: false,
        rejection: () => null,
      ));

  void selectCurrency(Currency currency) => emit(state.copyWith(
        currency: currency,
        selectionMissing: false,
        rejection: () => null,
      ));

  /// Validates the selection and asks for confirmation (BR-SA-02).
  void review() {
    final type = state.type;
    final currency = state.currency;
    if (type == null || currency == null) {
      emit(state.copyWith(selectionMissing: true));
      return;
    }
    final failure = _rules.validate(existing: state.existing, type: type, currency: currency);
    if (failure != null) {
      emit(state.copyWith(rejection: () => failure));
      return;
    }
    emit(state.copyWith(step: OpenAccountStep.review));
  }

  void cancelReview() => emit(state.copyWith(step: OpenAccountStep.form));

  Future<void> submit() async {
    final type = state.type;
    final currency = state.currency;
    if (state.step == OpenAccountStep.submitting || type == null || currency == null) return;

    emit(state.copyWith(step: OpenAccountStep.submitting, error: () => null));
    try {
      final account = await _repository.openAccount(type: type, currency: currency);
      emit(state.copyWith(step: OpenAccountStep.success, created: () => account));
    } on AccountRejectedException catch (e) {
      emit(state.copyWith(step: OpenAccountStep.form, rejection: () => e.failure));
    } catch (e) {
      emit(state.copyWith(step: OpenAccountStep.failure, error: () => errorKindOf(e)));
    }
  }
}
