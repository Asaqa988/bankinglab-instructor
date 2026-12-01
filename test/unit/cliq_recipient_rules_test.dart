import 'package:banking_lab/domain/rules/cliq_recipient_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CliqRecipientRules.classify', () {
    test('recognises Jordanian mobile numbers in all accepted formats', () {
      for (final input in ['0791234567', '+962791234567', '00962791234567', '079 123 4567']) {
        expect(CliqRecipientRules.classify(input), CliqIdentifierType.mobile, reason: input);
      }
    });

    test('rejects numbers that are not Jordanian mobiles', () {
      for (final input in ['0761234567', '079123456', '07912345678', '0612345678']) {
        expect(CliqRecipientRules.classify(input), isNull, reason: input);
      }
    });

    test('recognises aliases of 3 to 10 letters/digits starting with a letter', () {
      for (final input in ['abc', 'AHMAD', 'Sara22', 'ABCDEFGHIJ']) {
        expect(CliqRecipientRules.classify(input), CliqIdentifierType.alias, reason: input);
      }
    });

    test('rejects malformed aliases', () {
      for (final input in ['', 'ab', '22SARA', 'ABCDEFGHIJK', 'sara_22']) {
        expect(CliqRecipientRules.classify(input), isNull, reason: input);
      }
    });
  });

  group('CliqRecipientRules.normalize', () {
    test('normalizes mobile numbers to the local 07 format', () {
      expect(CliqRecipientRules.normalize('+962791234567'), '0791234567');
    });

    test('upper-cases aliases', () {
      expect(CliqRecipientRules.normalize('sara22'), 'SARA22');
    });
  });
}
