// @instructor-only
// Reference tests for the simulated backend (Sessions 2-3).
// Shows how a FAKE (a working in-memory implementation) plus a fake CLOCK
// lets us test time-based rules without waiting.

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/fake_banking_api.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/domain/rules/sub_account_rules.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  late FakeClock clock;
  late ScenarioController scenario;
  late FakeBankingApi api;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 1, 10));
    scenario = ScenarioController.instant();
    api = FakeBankingApi(scenario: scenario, clock: clock.call);
  });

  Future<String> signIn() async {
    final challenge = await api.login('demo', 'demo123');
    final session = await api.verifyOtp(challenge.id, '123456');
    return session.token;
  }

  TransferRequest cliq(String amount, {String key = 'k1', String to = 'AHMAD'}) => TransferRequest(
        idempotencyKey: key,
        type: TransferType.cliq,
        fromAccountId: 'acc-savings-jod',
        recipientId: to,
        amount: jod(amount),
      );

  Future<Account> account(String token, String id) async =>
      (await api.getAccounts(token)).firstWhere((a) => a.id == id);

  group('authentication', () {
    test('rejects invalid credentials', () {
      expect(api.login('demo', 'wrong'), throwsA(isA<InvalidCredentialsException>()));
    });

    test('rejects an invalid OTP', () async {
      final challenge = await api.login('demo', 'demo123');
      expect(api.verifyOtp(challenge.id, '000000'), throwsA(isA<InvalidOtpException>()));
    });

    test('accepts a correct OTP at 59 seconds', () async {
      final challenge = await api.login('demo', 'demo123');
      clock.advance(const Duration(seconds: 59));
      expect((await api.verifyOtp(challenge.id, '123456')).customerName, isNotEmpty);
    });

    test('D5 regression: rejects a CORRECT OTP at exactly 60 seconds', () async {
      final challenge = await api.login('demo', 'demo123');
      clock.advance(const Duration(seconds: 60));
      expect(api.verifyOtp(challenge.id, '123456'), throwsA(isA<OtpExpiredException>()));
    });

    test('D5 regression: "Expired OTP" scenario rejects the correct code', () async {
      scenario.scenario = ApiScenario.expiredOtp;
      final challenge = await api.login('demo', 'demo123');
      expect(api.verifyOtp(challenge.id, '123456'), throwsA(isA<OtpExpiredException>()));
    });

    test('an incorrect OTP after expiry reports expiry', () async {
      final challenge = await api.login('demo', 'demo123');
      clock.advance(const Duration(minutes: 2));
      expect(api.verifyOtp(challenge.id, '000000'), throwsA(isA<OtpExpiredException>()));
    });

    test('session expires after 5 minutes of inactivity', () async {
      final token = await signIn();
      clock.advance(const Duration(minutes: 5));
      expect(api.getAccounts(token), throwsA(isA<UnauthorizedException>()));
    });

    test('activity keeps the session alive', () async {
      final token = await signIn();
      clock.advance(const Duration(minutes: 4));
      await api.getAccounts(token);
      clock.advance(const Duration(minutes: 4));
      expect(await api.getAccounts(token), isNotEmpty);
    });
  });

  group('sub-accounts', () {
    test('opens a new Savings USD account with zero balance', () async {
      final token = await signIn();
      final created = await api.openAccount(token, type: AccountType.savings, currency: Currency.usd);
      expect(created.currency, Currency.usd);
      expect(created.availableBalance, const Money.zero(Currency.usd));
      expect((await api.getAccounts(token)).length, 4);
    });

    test('backend rejects a duplicate Current JOD account', () async {
      final token = await signIn();
      expect(
        api.openAccount(token, type: AccountType.current, currency: Currency.jod),
        throwsA(isA<AccountRejectedException>()
            .having((e) => e.failure, 'failure', OpenAccountFailure.duplicateAccount)),
      );
    });

    test('opening the same new account twice creates it only once', () async {
      final token = await signIn();
      await api.openAccount(token, type: AccountType.savings, currency: Currency.usd);
      await expectLater(
        api.openAccount(token, type: AccountType.savings, currency: Currency.usd),
        throwsA(isA<AccountRejectedException>()),
      );
      expect((await api.getAccounts(token)).length, 4);
    });
  });

  group('transfers', () {
    test('own transfer moves money between accounts', () async {
      final token = await signIn();
      await api.transfer(
        token,
        TransferRequest(
          idempotencyKey: 'own-1',
          type: TransferType.own,
          fromAccountId: 'acc-savings-jod',
          toAccountId: 'acc-current-jod',
          amount: jod('100'),
        ),
      );
      expect((await account(token, 'acc-savings-jod')).availableBalance, jod('9900'));
      expect((await account(token, 'acc-current-jod')).availableBalance, jod('2550'));
    });

    test('the same idempotency key never moves money twice', () async {
      final token = await signIn();
      final first = await api.transfer(token, cliq('10'));
      final second = await api.transfer(token, cliq('10'));
      expect(second.id, first.id);
      expect((await account(token, 'acc-savings-jod')).availableBalance, jod('9990'));
    });

    test('backend enforces the daily CliQ limit (3,500 already used today)', () async {
      final token = await signIn();
      expect(api.cliqUsedToday(), jod('3500'));
      await api.transfer(token, cliq('1500', key: 'a'));
      expect(
        api.transfer(token, cliq('0.001', key: 'b')),
        throwsA(isA<TransferRejectedException>()
            .having((e) => e.failure, 'failure', TransferFailure.dailyLimitExceeded)),
      );
    });

    test('backend rejects unknown CliQ recipients', () async {
      final token = await signIn();
      expect(
        api.transfer(token, cliq('10', to: 'NOBODY')),
        throwsA(isA<TransferRejectedException>()
            .having((e) => e.failure, 'failure', TransferFailure.invalidRecipient)),
      );
    });

    test('pending scenario creates a pending transaction that counts toward the limit', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.pendingTransfers;
      final tx = await api.transfer(token, cliq('100'));
      expect(tx.status, TransactionStatus.pending);
      expect(api.cliqUsedToday(), jod('3600'));
    });

    test('timeout: the transfer IS executed but the response is lost', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.timeout;
      await expectLater(api.transfer(token, cliq('10')), throwsA(isA<ApiTimeoutException>()));

      scenario.scenario = ApiScenario.normal;
      expect((await account(token, 'acc-savings-jod')).availableBalance, jod('9990'));
    });

    test('retrying a timed-out transfer with the same key returns the original', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.timeout;
      await expectLater(api.transfer(token, cliq('10')), throwsA(isA<ApiTimeoutException>()));

      scenario.scenario = ApiScenario.normal;
      final retry = await api.transfer(token, cliq('10'));
      expect(retry.status, TransactionStatus.success);
      expect((await account(token, 'acc-savings-jod')).availableBalance, jod('9990'));
    });

    test('network error scenario throws NetworkException and moves nothing', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.networkError;
      await expectLater(api.transfer(token, cliq('10')), throwsA(isA<NetworkException>()));
      scenario.scenario = ApiScenario.normal;
      expect((await account(token, 'acc-savings-jod')).availableBalance, jod('10000'));
    });

    test('reset restores seed balances', () async {
      final token = await signIn();
      await api.transfer(token, cliq('10'));
      api.reset();
      expect((await account(token, 'acc-savings-jod')).availableBalance, jod('10000'));
    });
  });

  group('transactions', () {
    test('are returned newest first', () async {
      final token = await signIn();
      clock.advance(const Duration(minutes: 1));
      await api.transfer(token, cliq('10'));
      final list = await api.getTransactions(token);
      for (var i = 1; i < list.length; i++) {
        expect(list[i - 1].createdAt.isBefore(list[i].createdAt), isFalse);
      }
      expect(list.first.amount, jod('10'));
    });
  });
}
