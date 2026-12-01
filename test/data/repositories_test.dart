// @instructor-only
// SOLUTION - Session 3: testing repositories with Mocktail.
// The API is replaced by a MOCK so we can check exactly what the repository
// sends to it (verify) and control what it returns (when/thenAnswer).

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/repositories/account_repository.dart';
import 'package:banking_lab/data/repositories/auth_repository.dart';
import 'package:banking_lab/data/repositories/transfer_repository.dart';
import 'package:banking_lab/data/session_store.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/models/auth_models.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockApi api;
  late SessionStore store;

  const session = Session(token: 'token-1', customerName: 'Test');
  final challenge = OtpChallenge(id: 'otp-1', maskedPhone: '07•', expiresAt: DateTime(2026));

  setUpAll(registerFallbacks);

  setUp(() {
    api = MockApi();
    store = SessionStore();
  });

  group('ApiAuthRepository', () {
    late ApiAuthRepository repository;

    setUp(() => repository = ApiAuthRepository(api, store));

    test('login forwards credentials and returns the OTP challenge', () async {
      when(() => api.login('demo', 'demo123')).thenAnswer((_) async => challenge);

      final result = await repository.login(username: 'demo', password: 'demo123');

      expect(result, challenge);
      verify(() => api.login('demo', 'demo123')).called(1);
    });

    test('login propagates InvalidCredentialsException', () {
      when(() => api.login(any(), any())).thenThrow(const InvalidCredentialsException());

      // thenThrow throws synchronously when the method is called, so the call
      // goes inside a closure.
      expect(
        () => repository.login(username: 'demo', password: 'bad'),
        throwsA(isA<InvalidCredentialsException>()),
      );
    });

    test('verifyOtp stores the session', () async {
      when(() => api.verifyOtp('otp-1', '123456')).thenAnswer((_) async => session);

      await repository.verifyOtp(challengeId: 'otp-1', code: '123456');

      expect(store.session, session);
    });

    test('a failed OTP does not store a session', () async {
      when(() => api.verifyOtp(any(), any())).thenThrow(const OtpExpiredException());

      await expectLater(
        () => repository.verifyOtp(challengeId: 'otp-1', code: '123456'),
        throwsA(isA<OtpExpiredException>()),
      );
      expect(store.session, isNull);
    });

    test('logout clears the session and tells the server', () async {
      store.session = session;
      when(() => api.logout(any())).thenAnswer((_) async {});

      await repository.logout();

      expect(store.session, isNull);
      verify(() => api.logout('token-1')).called(1);
    });
  });

  group('ApiTransferRepository', () {
    late ApiTransferRepository repository;
    final request = TransferRequest(
      idempotencyKey: 'k1',
      type: TransferType.cliq,
      fromAccountId: 'acc-savings-jod',
      recipientId: 'AHMAD',
      amount: jod('10'),
    );

    setUp(() => repository = ApiTransferRepository(api, store));

    test('sends the session token with the transfer', () async {
      store.session = session;
      when(() => api.transfer(any(), any())).thenAnswer((_) async => testTransaction());

      await repository.submitTransfer(request);

      verify(() => api.transfer('token-1', request)).called(1);
    });

    test('without a session: throws Unauthorized and never calls the API', () async {
      expect(() => repository.submitTransfer(request), throwsA(isA<UnauthorizedException>()));
      verifyNever(() => api.transfer(any(), any()));
    });

    test('propagates a business rejection', () {
      store.session = session;
      when(() => api.transfer(any(), any()))
          .thenThrow(const TransferRejectedException(TransferFailure.insufficientFunds));
      expect(() => repository.submitTransfer(request), throwsA(isA<TransferRejectedException>()));
    });
  });

  group('ApiAccountRepository', () {
    test('openAccount forwards type and currency with the token', () async {
      store.session = session;
      final repository = ApiAccountRepository(api, store);
      final created = testAccount(id: 'new', currency: Currency.usd, type: AccountType.savings);
      when(() => api.openAccount(any(), type: any(named: 'type'), currency: any(named: 'currency')))
          .thenAnswer((_) async => created);

      final result = await repository.openAccount(type: AccountType.savings, currency: Currency.usd);

      expect(result, created);
      verify(() => api.openAccount('token-1', type: AccountType.savings, currency: Currency.usd))
          .called(1);
    });
  });
}
