// Session 6 exercise (part B): golden test for history rows.
//
// Capture three TransactionTile rows (success, pending, failed) in all four
// variants (English/Arabic x light/dark). Wrap them in a Material + Column
// inside a SizedBox(width: 380), surface 420 x 320.
//
// Look closely at the Arabic images you generate. Is everything readable?
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'golden_harness.dart';

void main() {
  for (final variant in GoldenVariant.values) {
    testWidgets('TransactionTile ${variant.suffix}', (tester) async {
      // TODO
    }, skip: true);
  }
}
