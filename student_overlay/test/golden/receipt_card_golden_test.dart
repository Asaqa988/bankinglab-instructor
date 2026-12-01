// Session 6 exercise (part A): golden test for the digital receipt.
//
// Follow test/golden/account_card_golden_test.dart (the live-coding example).
//
// Rules for stable goldens:
//   * fixed data only: no DateTime.now(), no random ids
//   * a fixed surface size (pumpGolden's `surface:`)
//   * capture find.byKey(goldenKey), not the whole screen
//
// Create the images:   flutter test --update-goldens test/golden
// Then compare:        flutter test test/golden
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'golden_harness.dart';

void main() {
  for (final variant in GoldenVariant.values) {
    testWidgets('ReceiptCard ${variant.suffix}', (tester) async {
      // TODO 1: build a BankTransaction with fixed values (status success,
      //         JOD 25.000, reference 'BL00001234', createdAt 2026-12-01 10:30).
      // TODO 2: pumpGolden(tester, SizedBox(width: 360, child: ReceiptCard(...)),
      //         variant: variant, surface: const Size(400, 560));
      // TODO 3: expectLater(find.byKey(goldenKey),
      //         matchesGoldenFile('goldens/receipt_card_${variant.suffix}.png'));
    }, skip: true);
  }
}
