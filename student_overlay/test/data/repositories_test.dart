// Session 3 exercise: testing repositories with Mocktail.
//
// The repository talks to the API. Here the API is a MOCK, so we can:
//   * stub answers:      when(() => api.login(...)).thenAnswer((_) async => challenge);
//   * stub errors:       when(() => api.login(any(), any())).thenThrow(const InvalidCredentialsException());
//   * check calls:       verify(() => api.logout('token-1')).called(1);
//   * check NO call:     verifyNever(() => api.transfer(any(), any()));
//
// Watch out: `thenThrow` throws as soon as the method is called. Put the
// call inside a closure:  expect(() => repo.login(...), throwsA(...));

import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/repositories/auth_repository.dart';
import 'package:banking_lab/data/repositories/transfer_repository.dart';
import 'package:banking_lab/data/session_store.dart';
import 'package:banking_lab/domain/models/auth_models.dart';
import 'package:banking_lab/domain/models/transfer.dart';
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

    // Example - already complete.
    test('login forwards credentials and returns the OTP challenge', () async {
      // Arrange
      when(() => api.login('demo', 'demo123')).thenAnswer((_) async => challenge);

      // Act
      final result = await repository.login(username: 'demo', password: 'demo123');

      // Assert
      expect(result, challenge);
      verify(() => api.login('demo', 'demo123')).called(1);
    });

    test('login propagates InvalidCredentialsException', () {
      // TODO
    }, skip: 'TODO');

    test('verifyOtp stores the session in the SessionStore', () async {
      // TODO: stub api.verifyOtp, call repository.verifyOtp, expect(store.session, session)
    }, skip: 'TODO');

    test('a failed OTP does NOT store a session', () async {
      // TODO
    }, skip: 'TODO');

    test('logout clears the session and calls api.logout with the token', () async {
      // TODO
    }, skip: 'TODO');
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
      // TODO: store.session = session; stub api.transfer; verify the token was 'token-1'
    }, skip: 'TODO');

    test('without a session: throws UnauthorizedException and never calls the API', () {
      // TODO: use verifyNever
    }, skip: 'TODO');

    test('propagates a TransferRejectedException from the API', () {
      // TODO
    }, skip: 'TODO');

    // Sanity check of the fixtures (you can delete it once you use them).
    test('fixtures are ready', () {
      expect(repository, isA<TransferRepository>());
      expect(request.amount, jod('10'));
      expect(session.token, 'token-1');
      expect(const UnauthorizedException(), isA<ApiException>());
    });
  });
}
