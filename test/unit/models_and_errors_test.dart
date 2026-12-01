// @instructor-only
// Reference tests for value objects, exceptions, error mapping,
// translations of every enum value, and the simulated backend's
// remaining scenarios.

import 'package:banking_lab/core/di/app_dependencies.dart';
import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/core/keys.dart';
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
import 'package:banking_lab/l10n/generated/app_localizations.dart';
import 'package:banking_lab/shared/messages.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  group('Money', () {
    test('parse throws FormatException for invalid input', () {
      expect(() => Money.parse('abc', Currency.jod), throwsFormatException);
    });

    test('isZero', () {
      expect(const Money.zero(Currency.usd).isZero, isTrue);
      expect(jod('0.001').isZero, isFalse);
    });

    test('comparison operators', () {
      expect(jod('2') >= jod('2'), isTrue);
      expect(jod('1') >= jod('2'), isFalse);
      expect(jod('1') < jod('2'), isTrue);
      expect(jod('2') < jod('2'), isFalse);
      expect(jod('2') <= jod('2'), isTrue);
    });

    test('toString is the formatted amount', () {
      expect(jod('1.5').toString(), 'JOD 1.500');
    });
  });

  group('Account', () {
    final account = testAccount(id: 'acc-1234', balance: '100', available: '90');

    test('copyWith keeps unchanged fields', () {
      expect(account.copyWith(), account);
    });

    test('copyWith replaces balances', () {
      final updated = account.copyWith(balance: jod('50'), availableBalance: jod('40'));
      expect(updated.balance, jod('50'));
      expect(updated.availableBalance, jod('40'));
      expect(updated.id, account.id);
    });

    test('maskedNumber shows only the last four digits', () {
      expect(account.maskedNumber, startsWith('•••• '));
      expect(account.maskedNumber.length, 9);
    });
  });

  group('value equality', () {
    test('TransferRequest compares by value', () {
      TransferRequest make(String key) => TransferRequest(
            idempotencyKey: key,
            type: TransferType.cliq,
            fromAccountId: 'a',
            recipientId: 'AHMAD',
            amount: jod('1'),
          );
      expect(make('k'), make('k'));
      expect(make('k'), isNot(make('other')));
    });

    test('CliqRecipient compares by value', () {
      const a = CliqRecipient(identifier: 'AHMAD', name: 'Ahmad Saleh');
      expect(a, const CliqRecipient(identifier: 'AHMAD', name: 'Ahmad Saleh'));
      expect(a, isNot(const CliqRecipient(identifier: 'AHMAD', name: 'Other')));
    });
  });

  group('API exceptions', () {
    test('toString names the exception', () {
      expect(const NetworkException().toString(), 'NetworkException');
      expect(const ApiTimeoutException().toString(), 'ApiTimeoutException');
      expect(const UnauthorizedException().toString(), 'UnauthorizedException');
      expect(const InvalidCredentialsException().toString(), 'InvalidCredentialsException');
      expect(const InvalidOtpException().toString(), 'InvalidOtpException');
      expect(const OtpExpiredException().toString(), 'OtpExpiredException');
      expect(
        const TransferRejectedException(TransferFailure.sameAccount).toString(),
        'TransferRejectedException(sameAccount)',
      );
      expect(
        const AccountRejectedException(OpenAccountFailure.notEligible).toString(),
        'AccountRejectedException(notEligible)',
      );
    });

    test('errorKindOf maps every exception', () {
      expect(errorKindOf(const NetworkException()), ErrorKind.network);
      expect(errorKindOf(const ApiTimeoutException()), ErrorKind.timeout);
      expect(errorKindOf(const UnauthorizedException()), ErrorKind.unauthorized);
      expect(errorKindOf(const InvalidCredentialsException()), ErrorKind.invalidCredentials);
      expect(errorKindOf(const InvalidOtpException()), ErrorKind.invalidOtp);
      expect(errorKindOf(const OtpExpiredException()), ErrorKind.otpExpired);
      expect(errorKindOf(const TransferRejectedException(TransferFailure.invalidAmount)), ErrorKind.rejected);
      expect(errorKindOf(const AccountRejectedException(OpenAccountFailure.duplicateAccount)), ErrorKind.rejected);
      expect(errorKindOf(StateError('boom')), ErrorKind.unknown);
    });
  });

  group('translations', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);

      test('every value has a non-empty ${locale.languageCode} text', () {
        final texts = [
          for (final k in ErrorKind.values) l10n.errorMessage(k),
          for (final f in TransferFailure.values) l10n.transferFailureMessage(f),
          for (final f in OpenAccountFailure.values) l10n.openAccountFailureMessage(f),
          for (final t in AccountType.values) l10n.accountTypeName(t),
          for (final s in TransactionStatus.values) l10n.statusName(s),
          for (final t in TransactionType.values) l10n.transactionTypeName(t),
          for (final s in ApiScenario.values) l10n.scenarioName(s),
        ];
        expect(texts, everyElement(isNotEmpty));
      });
    }

    test('distinct errors have distinct English messages', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(l10n.errorMessage(ErrorKind.invalidOtp), isNot(l10n.errorMessage(ErrorKind.otpExpired)));
      expect(l10n.transferFailureMessage(TransferFailure.accountNotFound), 'Account not found.');
    });
  });

  group('wiring and keys', () {
    test('AppDependencies.create works with default settings', () {
      final deps = AppDependencies.create();
      expect(deps.scenario.scenario, ApiScenario.normal);
      expect(deps.scenario.latency, const Duration(milliseconds: 600));
    });

    test('FakeBankingApi has a default scenario controller', () {
      expect(FakeBankingApi().scenario.scenario, ApiScenario.normal);
    });

    test('scenario tile keys are stable', () {
      expect(AppKeys.scenarioTile('timeout'), const Key('scenario.timeout'));
    });

    test('ScenarioController notifies only on real changes', () {
      final controller = ScenarioController.instant();
      var notified = 0;
      controller.addListener(() => notified++);
      controller.scenario = ApiScenario.normal; // same value
      controller.scenario = ApiScenario.timeout;
      expect(notified, 1);
    });
  });

  group('FakeBankingApi remaining scenarios', () {
    late ScenarioController scenario;
    late FakeBankingApi api;

    setUp(() {
      scenario = ScenarioController.instant();
      api = FakeBankingApi(scenario: scenario);
    });

    Future<String> signIn() async {
      final challenge = await api.login('demo', 'demo123');
      return (await api.verifyOtp(challenge.id, '123456')).token;
    }

    test('timeout scenario fails non-transfer calls with ApiTimeoutException', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.timeout;
      expect(api.getAccounts(token), throwsA(isA<ApiTimeoutException>()));
    });

    test('slow network scenario still answers', () async {
      final token = await signIn();
      scenario.scenario = ApiScenario.slowNetwork;
      expect(await api.getAccounts(token), hasLength(3));
    });

    test('backend rejects an own transfer above the available balance', () async {
      final token = await signIn();
      expect(
        api.transfer(
          token,
          TransferRequest(
            idempotencyKey: 'big',
            type: TransferType.own,
            fromAccountId: 'acc-current-jod',
            toAccountId: 'acc-savings-jod',
            amount: jod('2450.001'),
          ),
        ),
        throwsA(isA<TransferRejectedException>()
            .having((e) => e.failure, 'failure', TransferFailure.insufficientFunds)),
      );
    });

    test('backend rejects an unknown source account', () async {
      final token = await signIn();
      expect(
        api.transfer(
          token,
          TransferRequest(
            idempotencyKey: 'x',
            type: TransferType.own,
            fromAccountId: 'nope',
            toAccountId: 'acc-savings-jod',
            amount: jod('1'),
          ),
        ),
        throwsA(isA<TransferRejectedException>()
            .having((e) => e.failure, 'failure', TransferFailure.accountNotFound)),
      );
    });

    test('backend rejects a request whose currency differs from the source', () async {
      final token = await signIn();
      expect(
        api.transfer(
          token,
          TransferRequest(
            idempotencyKey: 'y',
            type: TransferType.own,
            fromAccountId: 'acc-current-jod',
            toAccountId: 'acc-savings-jod',
            amount: usd('1'),
          ),
        ),
        throwsA(isA<TransferRejectedException>()
            .having((e) => e.failure, 'failure', TransferFailure.currencyMismatch)),
      );
    });

    test('logout ends the session', () async {
      final token = await signIn();
      await api.logout(token);
      expect(api.getAccounts(token), throwsA(isA<UnauthorizedException>()));
    });
  });
}
