import '../../core/clock.dart';
import '../../core/money/currency.dart';
import '../../core/money/money.dart';
import '../../domain/models/account.dart';
import '../../domain/models/auth_models.dart';
import '../../domain/models/bank_transaction.dart';
import '../../domain/models/transfer.dart';
import '../../domain/rules/cliq_recipient_rules.dart';
import '../../domain/rules/sub_account_rules.dart';
import '../../domain/rules/transfer_rules.dart';
import 'api_exceptions.dart';
import 'scenario_controller.dart';
import 'seed_data.dart';

class _OtpRecord {
  _OtpRecord(this.expiresAt);
  final DateTime expiresAt;
}

/// A simulated, in-memory banking backend.
///
/// This is a **fake**: a working, lightweight implementation (as opposed to
/// a *mock*, which only records calls and returns canned answers).
///
/// It behaves like a remote server: every call is asynchronous, may be
/// delayed or fail depending on [scenario], and it enforces all business
/// rules itself - it never trusts the UI.
class FakeBankingApi {
  FakeBankingApi({
    ScenarioController? scenario,
    Clock? clock,
    this.rules = const TransferRules(),
    this.accountRules = const SubAccountRules(),
  })  : scenario = scenario ?? ScenarioController(),
        _clock = clock ?? systemClock {
    reset();
  }

  static const validUsername = 'demo';
  static const validPassword = 'demo123';
  static const validOtp = '123456';
  static const otpValidity = Duration(seconds: 60);
  static const sessionTimeout = Duration(minutes: 5);

  final ScenarioController scenario;
  final TransferRules rules;
  final SubAccountRules accountRules;
  final Clock _clock;

  final Map<String, Account> _accounts = {};
  final List<BankTransaction> _transactions = [];
  final Map<String, _OtpRecord> _otpChallenges = {};
  final Map<String, DateTime> _sessions = {};
  final Map<String, BankTransaction> _processedRequests = {};
  int _sequence = 1000;

  /// Restores the seed accounts and transactions. Active sessions survive.
  void reset() {
    _accounts
      ..clear()
      ..addEntries(SeedData.accounts().map((a) => MapEntry(a.id, a)));
    _transactions
      ..clear()
      ..addAll(SeedData.transactions(_clock()));
    _processedRequests.clear();
    _otpChallenges.clear();
  }

  // ---------------------------------------------------------------- auth

  Future<OtpChallenge> login(String username, String password) async {
    await _network();
    if (username.trim() != validUsername || password != validPassword) {
      throw const InvalidCredentialsException();
    }
    final now = _clock();
    final expiresAt = scenario.scenario == ApiScenario.expiredOtp
        ? now.subtract(const Duration(seconds: 1))
        : now.add(otpValidity);
    final id = 'otp-${_sequence++}';
    _otpChallenges[id] = _OtpRecord(expiresAt);
    return OtpChallenge(id: id, maskedPhone: SeedData.maskedPhone, expiresAt: expiresAt);
  }

  /// BR-AU-04 / BR-AU-05: the OTP must be correct AND not expired.
  Future<Session> verifyOtp(String challengeId, String code) async {
    await _network();
    final challenge = _otpChallenges[challengeId];
    if (challenge == null) throw const OtpExpiredException();
    // @defect D5 begin
    //S if (code != validOtp) {
    //S   if (!_clock().isBefore(challenge.expiresAt)) throw const OtpExpiredException();
    //S   throw const InvalidOtpException();
    //S }
    if (!_clock().isBefore(challenge.expiresAt)) {
      _otpChallenges.remove(challengeId);
      throw const OtpExpiredException();
    }
    if (code != validOtp) throw const InvalidOtpException();
    // @defect D5 end

    _otpChallenges.remove(challengeId);
    final token = 'session-${_sequence++}';
    _sessions[token] = _clock().add(sessionTimeout);
    return Session(token: token, customerName: SeedData.customerName);
  }

  Future<void> logout(String token) async {
    _sessions.remove(token);
  }

  // ------------------------------------------------------------ accounts

  Future<List<Account>> getAccounts(String token) async {
    await _network();
    _requireSession(token);
    return List.unmodifiable(_visibleAccounts());
  }

  /// Opens a new sub-account with a zero balance (BR-SA-01..04).
  Future<Account> openAccount(
    String token, {
    required AccountType type,
    required Currency currency,
  }) async {
    await _network();
    _requireSession(token);
    final failure = accountRules.validate(
      existing: _visibleAccounts(),
      type: type,
      currency: currency,
    );
    if (failure != null) throw AccountRejectedException(failure);

    final number = _sequence++;
    final account = Account(
      id: 'acc-$number',
      number: 'JO71BLAB000000001001${(number % 10000).toString().padLeft(4, '0')}',
      type: type,
      currency: currency,
      balance: Money.zero(currency),
      availableBalance: Money.zero(currency),
    );
    _accounts[account.id] = account;
    return account;
  }

  List<Account> _visibleAccounts() =>
      scenario.scenario == ApiScenario.emptyAccounts ? const [] : _accounts.values.toList();

  // -------------------------------------------------------- transactions

  Future<List<BankTransaction>> getTransactions(String token) async {
    await _network();
    _requireSession(token);
    final sorted = [..._transactions]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  // ----------------------------------------------------------- transfers

  Future<CliqRecipient> lookupCliqRecipient(String token, String identifier) async {
    await _network();
    _requireSession(token);
    return _resolveRecipient(identifier);
  }

  /// Total of today's successful and pending CliQ transfers.
  Money cliqUsedToday() {
    final now = _clock();
    return _transactions
        .where((t) =>
            t.type == TransactionType.cliq &&
            t.status != TransactionStatus.failed &&
            isSameDay(t.createdAt, now))
        .fold(const Money.zero(Currency.jod), (sum, t) => sum + t.amount);
  }

  /// Executes a transfer.
  ///
  /// In the [ApiScenario.timeout] scenario the server PROCESSES the transfer
  /// but the response is lost: the client receives [ApiTimeoutException]
  /// although the money has moved (BR-TR-11).
  Future<BankTransaction> transfer(String token, TransferRequest request) async {
    final responseLost = scenario.scenario == ApiScenario.timeout;
    if (responseLost) {
      await Future<void>.delayed(scenario.timeoutAfter);
    } else {
      await _network();
    }
    _requireSession(token);

    try {
      final transaction = _executeTransfer(request);
      if (responseLost) throw const ApiTimeoutException();
      return transaction;
    } on TransferRejectedException {
      if (responseLost) throw const ApiTimeoutException();
      rethrow;
    }
  }

  BankTransaction _executeTransfer(TransferRequest request) {
    // Idempotency: a repeated request returns the original result.
    final previous = _processedRequests[request.idempotencyKey];
    if (previous != null) return previous;

    final source = _accounts[request.fromAccountId];
    if (source == null) {
      throw const TransferRejectedException(TransferFailure.accountNotFound);
    }
    if (request.amount.currency != source.currency) {
      throw const TransferRejectedException(TransferFailure.currencyMismatch);
    }

    final transaction = switch (request.type) {
      TransferType.own => _ownTransfer(source, request),
      TransferType.cliq => _cliqTransfer(source, request),
    };
    _processedRequests[request.idempotencyKey] = transaction;
    _transactions.insert(0, transaction);
    return transaction;
  }

  BankTransaction _ownTransfer(Account source, TransferRequest request) {
    final destinationId = request.toAccountId;
    final destination = destinationId == null ? null : _accounts[destinationId];
    if (destinationId != null && destination == null) {
      throw const TransferRejectedException(TransferFailure.accountNotFound);
    }
    final failure = rules.validateOwnTransfer(
      source: source,
      destination: destination,
      amount: request.amount,
    );
    if (failure != null) throw TransferRejectedException(failure);

    _debit(source, request.amount);
    _accounts[destination!.id] = destination.copyWith(
      balance: destination.balance + request.amount,
      availableBalance: destination.availableBalance + request.amount,
    );
    return _record(
      request,
      status: TransactionStatus.success,
      toAccountId: destination.id,
    );
  }

  BankTransaction _cliqTransfer(Account source, TransferRequest request) {
    final recipient = _resolveRecipient(request.recipientId ?? '');
    final failure = rules.validateCliqTransfer(
      source: source,
      amount: request.amount,
      usedToday: cliqUsedToday(),
    );
    if (failure != null) throw TransferRejectedException(failure);

    _debit(source, request.amount);
    final status = scenario.scenario == ApiScenario.pendingTransfers
        ? TransactionStatus.pending
        : TransactionStatus.success;
    return _record(
      request,
      status: status,
      counterpartyName: recipient.name,
      counterpartyId: recipient.identifier,
    );
  }

  // ------------------------------------------------------------- helpers

  void _debit(Account account, Money amount) {
    _accounts[account.id] = account.copyWith(
      balance: account.balance - amount,
      availableBalance: account.availableBalance - amount,
    );
  }

  BankTransaction _record(
    TransferRequest request, {
    required TransactionStatus status,
    String? toAccountId,
    String? counterpartyName,
    String? counterpartyId,
  }) {
    final number = _sequence++;
    return BankTransaction(
      id: 'tx-$number',
      reference: 'BL${number.toString().padLeft(8, '0')}',
      type: request.type == TransferType.own ? TransactionType.ownTransfer : TransactionType.cliq,
      status: status,
      amount: request.amount,
      fromAccountId: request.fromAccountId,
      toAccountId: toAccountId,
      counterpartyName: counterpartyName,
      counterpartyId: counterpartyId,
      createdAt: _clock(),
    );
  }

  CliqRecipient _resolveRecipient(String identifier) {
    final normalized = CliqRecipientRules.normalize(identifier);
    final name = normalized == null ? null : SeedData.cliqDirectory[normalized];
    if (name == null) {
      throw const TransferRejectedException(TransferFailure.invalidRecipient);
    }
    return CliqRecipient(identifier: normalized!, name: name);
  }

  void _requireSession(String token) {
    if (scenario.scenario == ApiScenario.unauthorized) {
      throw const UnauthorizedException();
    }
    final expiresAt = _sessions[token];
    final now = _clock();
    if (expiresAt == null || !now.isBefore(expiresAt)) {
      _sessions.remove(token);
      throw const UnauthorizedException();
    }
    // Sliding expiry: every successful call extends the session.
    _sessions[token] = now.add(sessionTimeout);
  }

  Future<void> _network() async {
    switch (scenario.scenario) {
      case ApiScenario.networkError:
        await Future<void>.delayed(scenario.latency);
        throw const NetworkException();
      case ApiScenario.timeout:
        await Future<void>.delayed(scenario.timeoutAfter);
        throw const ApiTimeoutException();
      case ApiScenario.slowNetwork:
        await Future<void>.delayed(scenario.slowLatency);
      default:
        await Future<void>.delayed(scenario.latency);
    }
  }
}
