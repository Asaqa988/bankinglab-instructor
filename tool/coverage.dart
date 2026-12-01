// Line-coverage report and quality gate for BankingLab.
//
//   flutter test --coverage
//   dart run tool/coverage.dart              # report, gate at 80%
//   dart run tool/coverage.dart --min=85     # custom threshold
//   dart run tool/coverage.dart --files      # also list every file
//   dart run tool/coverage.dart --scope=app  # whole app instead of logic
//
// Scopes (docs/TRAINING_PLAN.md):
//   logic (default, used by the quality gate) - the client business logic:
//         lib/core/money, lib/core/errors, lib/domain, lib/data/repositories,
//         lib/data/session_store.dart and every *_cubit.dart.
//         The simulated server (lib/data/api) is NOT in scope: in a real bank
//         it is a separate system with its own tests.
//   app   - all of lib/ except generated translations, main.dart and the
//         debug-only scenario selector.
// Exits with code 1 when coverage is below the threshold, so CI can block
// the merge.

import 'dart:io';

const excluded = [
  'lib/l10n/generated/',
  'lib/main.dart',
  'lib/features/debug/',
];

const logicFolders = [
  'lib/core/money/',
  'lib/core/errors/',
  'lib/domain/',
  'lib/data/repositories/',
  'lib/data/session_store.dart',
];

bool inScope(String file, String scope) {
  if (excluded.any(file.startsWith)) return false;
  if (scope == 'app') return true;
  return logicFolders.any(file.startsWith) || file.endsWith('_cubit.dart');
}

void main(List<String> args) {
  final minArg = args.firstWhere((a) => a.startsWith('--min='), orElse: () => '--min=80');
  final minimum = double.parse(minArg.substring('--min='.length));
  final listFiles = args.contains('--files');
  final scopeArg = args.firstWhere((a) => a.startsWith('--scope='), orElse: () => '--scope=logic');
  final scope = scopeArg.substring('--scope='.length);
  if (scope != 'logic' && scope != 'app') {
    stderr.writeln('Unknown scope "$scope". Use --scope=logic or --scope=app.');
    exit(2);
  }

  final lcov = File('coverage/lcov.info');
  if (!lcov.existsSync()) {
    stderr.writeln('coverage/lcov.info not found. Run: flutter test --coverage');
    exit(2);
  }

  final files = <String, (int hit, int found)>{};
  String? current;
  var hit = 0, found = 0;
  for (final line in lcov.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3).replaceAll(r'\', '/');
      final libIndex = current.indexOf('lib/');
      if (libIndex > 0) current = current.substring(libIndex);
      hit = 0;
      found = 0;
    } else if (line.startsWith('DA:')) {
      found++;
      final count = int.parse(line.substring(3).split(',')[1]);
      if (count > 0) hit++;
    } else if (line == 'end_of_record' && current != null) {
      if (inScope(current, scope)) files[current] = (hit, found);
      current = null;
    }
  }

  final totalHit = files.values.fold(0, (s, f) => s + f.$1);
  final totalFound = files.values.fold(0, (s, f) => s + f.$2);
  final total = totalFound == 0 ? 0.0 : totalHit * 100 / totalFound;

  final rows = files.entries.toList()
    ..sort((a, b) => _pct(a.value).compareTo(_pct(b.value)));
  final shown = listFiles ? rows : rows.where((e) => _pct(e.value) < minimum).toList();

  if (shown.isNotEmpty) {
    stdout.writeln(listFiles ? 'Coverage per file:' : 'Files below ${minimum.toStringAsFixed(0)}%:');
    for (final e in shown) {
      final (h, f) = e.value;
      stdout.writeln('  ${_pct(e.value).toStringAsFixed(1).padLeft(5)}%  ${'$h/$f'.padLeft(9)}  ${e.key}');
    }
    stdout.writeln('');
  }
  stdout.writeln(scope == 'logic'
      ? 'Scope: logic = ${logicFolders.join(', ')}, *_cubit.dart'
      : 'Scope: app = lib/ excluding ${excluded.join(', ')}');
  stdout.writeln('Total line coverage: ${total.toStringAsFixed(1)}% '
      '($totalHit/$totalFound lines in ${files.length} files)');

  if (total < minimum) {
    stderr.writeln('FAILED: coverage ${total.toStringAsFixed(1)}% is below ${minimum.toStringAsFixed(0)}%');
    exit(1);
  }
  stdout.writeln('PASSED: minimum ${minimum.toStringAsFixed(0)}%');
}

double _pct((int, int) v) => v.$2 == 0 ? 100 : v.$1 * 100 / v.$2;
