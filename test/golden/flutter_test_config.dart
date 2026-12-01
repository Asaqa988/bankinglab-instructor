// Runs before every test file in test/golden/.
//
// 1. Loads real fonts (Roboto + Material Icons) shipped with the Flutter SDK,
//    so golden images show readable Latin text and icons instead of boxes.
//    Arabic glyphs are not in Roboto and still render as boxes. The golden
//    still verifies the right-to-left LAYOUT (mirroring, alignment).
// 2. Allows a tiny pixel difference (anti-aliasing varies slightly between
//    machines), so goldens are not flaky.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Maximum share of different pixels accepted (0.5%).
const double goldenTolerance = 0.005;

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadSdkFonts();

  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = _TolerantComparator(current.basedir.resolve('golden_test.dart'));
  }
  await testMain();
}

Future<void> _loadSdkFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return; // Fall back to the default test font.
  final dir = '$flutterRoot/bin/cache/artifacts/material_fonts';

  Future<ByteData> read(String file) async =>
      ByteData.sublistView(await File('$dir/$file').readAsBytes());

  final roboto = FontLoader('Roboto')
    ..addFont(read('roboto-regular.ttf'))
    ..addFont(read('roboto-medium.ttf'))
    ..addFont(read('roboto-bold.ttf'));
  final icons = FontLoader('MaterialIcons')..addFont(read('materialicons-regular.otf'));
  await Future.wait([roboto.load(), icons.load()]);
}

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(imageBytes, await getGoldenBytes(golden));
    if (result.passed || result.diffPercent <= goldenTolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
