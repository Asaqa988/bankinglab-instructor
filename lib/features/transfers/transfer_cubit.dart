import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/error_kind.dart';
import '../../core/money/money.dart';
import '../../data/api/api_exceptions.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../domain/models/account.dart';
import '../../domain/models/bank_transaction.dart';
import '../../domain/models/transfer.dart';
import '../../domain/rules/cliq_recipient_rules.dart';
import '../../domain/rules/transfer_rules.dart';

/// form -> lookingUp (CliQ only) -> review -> submitting ->
///   success | failure | unknown (timeout: outcome not confirmed)
enum TransferStep { form, lookingUp, review, submitting, success, failure, unknown }

class TransferState extends Equatable {
  const TransferState({
    required this.accounts,
    required this.source,
    this.type = TransferType.own,
    this.step = TransferStep.form,
    this.destination,
    this.recipientInput = '',
    this.amountText = '',
    this.recipient,
    this.amount,
    this.amountError,
    this.destinationError,
    this.recipientError,
    this.rejection,
    this.error,
    this.receipt,
    this.idempotencyKey,
  });

  final List<Account> accounts;
  final Account source;
  final TransferType type;
  final TransferStep step;
  final Account? destination;
  final String recipientInput;
  final String amountText;

  /// Set after a successful CliQ lookup.
  final CliqRecipient? recipient;

  /// Parsed amount, set when the form is valid.
  final Money? amount;

  // Field-level validation errors shown under the inputs.
  final TransferFailure? amountError;
  final TransferFailure? destinationError;
  final TransferFailure? recipientError;

  /// Business-rule rejection from the backend.
  final TransferFailure? rejection;

  /// Technical error (network, timeout, ...).
  final ErrorKind? error;
  final BankTransaction? receipt;
  final String? idempotencyKey;

  bool get isBusy => step == TransferStep.lookingUp || step == TransferStep.submitting;

  TransferState copyWith({
    TransferType? type,
    TransferStep? step,
    Account? source,
    Account? Function()? destination,
    String? recipientInput,
    String? amountText,
    CliqRecipient? Function()? recipient,
    Money? Function()? amount,
    TransferFailure? Function()? amountError,
    TransferFailure? Function()? destinationError,
    TransferFailure? Function()? recipientError,
    TransferFailure? Function()? rejection,
    ErrorKind? Function()? error,
    BankTransaction? Function()? receipt,
    String? Function()? idempotencyKey,
  }) {
    return TransferState(
      accounts: accounts,
      source: source ?? this.source,
      type: type ?? this.type,
      step: step ?? this.step,
      destination: destination != null ? destination() : this.destination,
      recipientInput: recipientInput ?? this.recipientInput,
      amountText: amountText ?? this.amountText,
      recipient: recipient != null ? recipient() : this.recipient,
      amount: amount != null ? amount() : this.amount,
      amountError: amountError != null ? amountError() : this.amountError,
      destinationError: destinationError != null ? destinationError() : this.destinationError,
      recipientError: recipientError != null ? recipientError() : this.recipientError,
      rejection: rejection != null ? rejection() : this.rejection,
      error: error != null ? error() : this.error,
      receipt: receipt != null ? receipt() : this.receipt,
      idempotencyKey: idempotencyKey != null ? idempotencyKey() : this.idempotencyKey,
    );
  }

  @override
  List<Object?> get props => [
        accounts,
        source,
        type,
        step,
        destination,
        recipientInput,
        amountText,
        recipient,
        amount,
        amountError,
        destinationError,
        recipientError,
        rejection,
        error,
        receipt,
        idempotencyKey,
      ];
}

typedef IdGenerator = String Function();

/// Drives the transfer screen: form validation, review, submission.
class TransferCubit extends Cubit<TransferState> {
  TransferCubit({
    required TransferRepository repository,
    required List<Account> accounts,
    TransferRules rules = const TransferRules(),
    IdGenerator? idGenerator,
  })  : _repository = repository,
        _rules = rules,
        _newId = idGenerator ?? _defaultIdGenerator,
        super(TransferState(accounts: accounts, source: accounts.first));

  final TransferRepository _repository;
  final TransferRules _rules;
  final IdGenerator _newId;

  static int _counter = 0;
  static String _defaultIdGenerator() =>
      'req-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

  void changeType(TransferType type) => emit(state.copyWith(
        type: type,
        destination: () => null,
        destinationError: () => null,
        recipientError: () => null,
        amountError: () => null,
      ));

  void selectSource(Account account) => emit(state.copyWith(
        source: account,
        amountError: () => null,
        destinationError: () => null,
      ));

  void selectDestination(Account account) =>
      emit(state.copyWith(destination: () => account, destinationError: () => null));

  void recipientChanged(String value) =>
      emit(state.copyWith(recipientInput: value, recipientError: () => null));

  void amountChanged(String value) =>
      emit(state.copyWith(amountText: value, amountError: () => null));

  /// Validates the form and moves to the review step.
  Future<void> review() async {
    if (state.isBusy) return;
    final amount = Money.tryParse(state.amountText, state.source.currency);
    if (amount == null) {
      emit(state.copyWith(amountError: () => TransferFailure.invalidAmount));
      return;
    }

    if (state.type == TransferType.own) {
      final failure = _rules.validateOwnTransfer(
        source: state.source,
        destination: state.destination,
        amount: amount,
      );
      if (failure != null) {
        _emitFieldError(failure);
        return;
      }
      emit(state.copyWith(
        step: TransferStep.review,
        amount: () => amount,
        idempotencyKey: () => _newId(),
      ));
      return;
    }

    // CliQ: check format, amount and balance locally; the backend checks the
    // daily limit and that the recipient exists.
    if (CliqRecipientRules.classify(state.recipientInput) == null) {
      emit(state.copyWith(recipientError: () => TransferFailure.invalidRecipient));
      return;
    }
    final amountFailure = _rules.validateAmount(amount) ??
        _rules.validateBalance(source: state.source, amount: amount);
    if (amountFailure != null) {
      emit(state.copyWith(amountError: () => amountFailure));
      return;
    }

    emit(state.copyWith(step: TransferStep.lookingUp, error: () => null));
    try {
      final recipient = await _repository.lookupRecipient(state.recipientInput);
      emit(state.copyWith(
        step: TransferStep.review,
        recipient: () => recipient,
        amount: () => amount,
        idempotencyKey: () => _newId(),
      ));
    } on TransferRejectedException catch (e) {
      emit(state.copyWith(step: TransferStep.form, recipientError: () => e.failure));
    } catch (e) {
      emit(state.copyWith(step: TransferStep.form, error: () => errorKindOf(e)));
    }
  }

  void edit() => emit(state.copyWith(
        step: TransferStep.form,
        rejection: () => null,
        error: () => null,
      ));

  /// Submits the reviewed transfer (BR-TR-10, BR-TR-11).
  ///
  /// * A second call while submitting is ignored (double tap).
  /// * The idempotency key created at review time is reused for every
  ///   attempt, so a retry can never move money twice.
  /// * A timeout means the outcome is UNKNOWN, not failed.
  Future<void> confirm() async {
    final amount = state.amount;
    // @defect D4 begin
    //S final key = _newId();
    //S if (amount == null) return;
    final key = state.idempotencyKey;
    if (state.step == TransferStep.submitting || amount == null || key == null) return;
    // @defect D4 end

    emit(state.copyWith(step: TransferStep.submitting, rejection: () => null, error: () => null));
    final request = TransferRequest(
      idempotencyKey: key,
      type: state.type,
      fromAccountId: state.source.id,
      toAccountId: state.type == TransferType.own ? state.destination?.id : null,
      recipientId: state.type == TransferType.cliq ? state.recipient?.identifier : null,
      amount: amount,
    );
    try {
      final receipt = await _repository.submitTransfer(request);
      emit(state.copyWith(step: TransferStep.success, receipt: () => receipt));
    } on TransferRejectedException catch (e) {
      emit(state.copyWith(
        step: TransferStep.failure,
        rejection: () => e.failure,
        error: () => ErrorKind.rejected,
      ));
      // @defect D8 begin
    } on ApiTimeoutException {
      emit(state.copyWith(step: TransferStep.unknown, error: () => ErrorKind.timeout));
      // @defect D8 end
    } catch (e) {
      emit(state.copyWith(step: TransferStep.failure, error: () => errorKindOf(e)));
    }
  }

  void _emitFieldError(TransferFailure failure) {
    switch (failure) {
      case TransferFailure.destinationRequired:
      case TransferFailure.sameAccount:
      case TransferFailure.currencyMismatch:
      case TransferFailure.accountNotFound:
        emit(state.copyWith(destinationError: () => failure));
      case TransferFailure.invalidRecipient:
        emit(state.copyWith(recipientError: () => failure));
      default:
        emit(state.copyWith(amountError: () => failure));
    }
  }
}
