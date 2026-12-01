// Session 2 exercise (part B): asynchronous tests against the simulated
// backend, using a FakeClock to control time.
//
// Requirements: BR-AU-02, BR-AU-04, BR-AU-05, BR-AU-06, BR-TR-10
//
// Tips:
//   * Mark the test body `async` and `await` the call.
//   * For an expected exception from an async call use:
//       expect(api.login('demo', 'x'), throwsA(isA<InvalidCredentialsException>()));
//   * clock.advance(const Duration(seconds: 60)) moves time forward instantly.

import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/fake_banking_api.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  late FakeClock clock;
  late FakeBankingApi api;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 1, 10));
    api = FakeBankingApi(scenario: ScenarioController.instant(), clock: clock.call);
  });

  group('login (BR-AU-02)', () {
    // Example - already complete.
    test('rejects an incorrect password', () {
      expect(api.login('demo', 'wrong'), throwsA(isA<InvalidCredentialsException>()));
    });

    test('returns an OTP challenge for valid credentials', () async {
      // TODO: await api.login('demo', 'demo123') and check the challenge id is not empty
    }, skip: 'TODO');
  });

  group('OTP (BR-AU-04, BR-AU-05)', () {
    test('accepts the correct code immediately', () async {
      // TODO
    }, skip: 'TODO');

    test('rejects an incorrect code with InvalidOtpException', () async {
      // TODO
    }, skip: 'TODO');

    test('accepts the correct code at 59 seconds', () async {
      // TODO: use clock.advance(...)
    }, skip: 'TODO');

    test('rejects the correct code at 60 seconds (expired)', () async {
      // TODO: which exception does BR-AU-04 imply?
    }, skip: 'TODO');
  });

  group('session (BR-AU-06)', () {
    test('expires after 5 minutes without activity', () async {
      // TODO: sign in, advance 5 minutes, call api.getAccounts(token)
    }, skip: 'TODO');
  });
}
