// @instructor-only
// SOLUTION - Sessions 3-4: AuthCubit with a mocked AuthRepository.

import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/domain/models/auth_models.dart';
import 'package:banking_lab/features/auth/auth_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  final challenge = OtpChallenge(id: 'otp-1', maskedPhone: '07•', expiresAt: DateTime(2026));
  const session = Session(token: 't', customerName: 'Lina');

  setUp(() => repository = MockAuthRepository());

  blocTest<AuthCubit, AuthState>(
    'valid credentials: [submitting, otpRequired]',
    setUp: () => when(() => repository.login(username: 'demo', password: 'demo123'))
        .thenAnswer((_) async => challenge),
    build: () => AuthCubit(repository),
    act: (cubit) => cubit.login('demo', 'demo123'),
    expect: () => [
      const AuthState(status: AuthStatus.submitting),
      AuthState(status: AuthStatus.otpRequired, challenge: challenge),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'invalid credentials: [submitting, loggedOut(invalidCredentials)]',
    setUp: () => when(() => repository.login(username: any(named: 'username'), password: any(named: 'password')))
        .thenThrow(const InvalidCredentialsException()),
    build: () => AuthCubit(repository),
    act: (cubit) => cubit.login('demo', 'bad'),
    expect: () => const [
      AuthState(status: AuthStatus.submitting),
      AuthState(status: AuthStatus.loggedOut, error: ErrorKind.invalidCredentials),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'correct OTP: [verifying, authenticated]',
    setUp: () => when(() => repository.verifyOtp(challengeId: 'otp-1', code: '123456'))
        .thenAnswer((_) async => session),
    build: () => AuthCubit(repository),
    seed: () => AuthState(status: AuthStatus.otpRequired, challenge: challenge),
    act: (cubit) => cubit.verifyOtp('123456'),
    expect: () => [
      AuthState(status: AuthStatus.verifying, challenge: challenge),
      const AuthState(status: AuthStatus.authenticated, session: session),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'expired OTP: stays on OTP with otpExpired error',
    setUp: () => when(() => repository.verifyOtp(challengeId: any(named: 'challengeId'), code: any(named: 'code')))
        .thenThrow(const OtpExpiredException()),
    build: () => AuthCubit(repository),
    seed: () => AuthState(status: AuthStatus.otpRequired, challenge: challenge),
    act: (cubit) => cubit.verifyOtp('123456'),
    expect: () => [
      AuthState(status: AuthStatus.verifying, challenge: challenge),
      AuthState(status: AuthStatus.otpRequired, challenge: challenge, error: ErrorKind.otpExpired),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'sessionExpired logs out with the unauthorized error',
    setUp: () => when(() => repository.logout()).thenAnswer((_) async {}),
    build: () => AuthCubit(repository),
    seed: () => const AuthState(status: AuthStatus.authenticated, session: session),
    act: (cubit) => cubit.sessionExpired(),
    expect: () => const [AuthState(error: ErrorKind.unauthorized)],
    verify: (_) => verify(() => repository.logout()).called(1),
  );

  blocTest<AuthCubit, AuthState>(
    'cancelOtp returns to the logged-out state without an error',
    build: () => AuthCubit(repository),
    seed: () => AuthState(status: AuthStatus.otpRequired, challenge: challenge),
    act: (cubit) => cubit.cancelOtp(),
    expect: () => const [AuthState()],
  );

  blocTest<AuthCubit, AuthState>(
    'logout clears the session and shows no error',
    setUp: () => when(() => repository.logout()).thenAnswer((_) async {}),
    build: () => AuthCubit(repository),
    seed: () => const AuthState(status: AuthStatus.authenticated, session: session),
    act: (cubit) => cubit.logout(),
    expect: () => const [AuthState()],
    verify: (_) => verify(() => repository.logout()).called(1),
  );

  blocTest<AuthCubit, AuthState>(
    'verifyOtp without a challenge does nothing',
    build: () => AuthCubit(repository),
    act: (cubit) => cubit.verifyOtp('123456'),
    expect: () => const <AuthState>[],
    verify: (_) => verifyNever(
      () => repository.verifyOtp(challengeId: any(named: 'challengeId'), code: any(named: 'code')),
    ),
  );
}
