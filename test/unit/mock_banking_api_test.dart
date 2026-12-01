// @instructor-only
// Reference tests for the simulated backend (preview of Sessions 2-3).

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/mock_banking_api.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  late FakeClock clock;
  late ScenarioController scenario;
  late MockBankingApi api;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 1, 10));
    scenario = ScenarioController.instant();
    api = MockBankingApi(scenario: scenario, clock: clock.call);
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

  group('authentication', () {
    test('rejects invalid credentials', () {
      expect(api.login('demo', 'wrong'), throwsA(isA<InvalidCredentialsException>()));
    });

    test('rejects an invalid OTP', () async {
      final challenge = await api.login('demo', 'demo123');
      expect(api.verifyOtp(challenge.id, '000000'), throwsA(isA<InvalidOtpException>()));
    });

    test('rejects an OTP used after 60 seconds', () async {
      final challenge = await api.login('demo', 'demo123');
      clock.advance(const Duration(seconds: 60));
      expect(api.verifyOtp(challenge.id, '123456'), throwsA(isA<OtpExpiredException>()));
    });

    test('accepts an OTP at 59 seconds', () async {
      final challenge = await api.login('demo', 'demo123');
      clock.advance(const Duration(seconds: 59));
      expect((await api.verifyOtp(challenge.id, '123456')).customerName, isNotEmpty);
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
      final accounts = {for (final a in await api.getAccounts(token)) a.id: a};
      expect(accounts['acc-savings-jod']!.availableBalance, jod('9900'));
      expect(accounts['acc-current-jod']!.availableBalance, jod('2550'));
    });

    test('the same idempotency key never moves money twice', () async {
      final token = await signIn();
      final first = await api.transfer(token, cliq('10'));
      final second = await api.transfer(token, cliq('10'));
      expect(second.id, first.id);
      final savings = (await api.getAccounts(token)).firstWhere((a) => a.id == 'acc-savings-jod');
      expect(savings.availableBalance, jod('9990'));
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

    test('network error scenario throws NetworkException', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.networkError;
      expect(api.transfer(token, cliq('10')), throwsA(isA<NetworkException>()));
    });

    test('reset restores seed balances', () async {
      final token = await signIn();
      await api.transfer(token, cliq('10'));
      api.reset();
      final savings = (await api.getAccounts(token)).firstWhere((a) => a.id == 'acc-savings-jod');
      expect(savings.availableBalance, const Money(10000000, Currency.jod));
    });
  });
}
