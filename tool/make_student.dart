// @instructor-only
// Generates the STUDENT edition from this (instructor) repository.
//
//   dart run tool/make_student.dart            -> ../student
//   dart run tool/make_student.dart --out=PATH
//
// What it does:
//  1. Copies the project, skipping build output and instructor-only folders.
//  2. Deletes every file whose first line is `// @instructor-only`
//     (or `<!-- @instructor-only -->` for Markdown).
//  3. In Dart files, replaces each `// @defect Dn begin ... // @defect Dn end`
//     block by its student variant: lines starting with `//S ` are
//     uncommented, all other lines in the block are removed.
//  4. Removes Markdown sections between `<!-- @instructor begin -->` and
//     `<!-- @instructor end -->`.
//  5. Copies `student_overlay/` on top (starter test files).
//  6. Fails if any instructor marker survives in the output.
//
// The output folder's own `.git` directory is preserved, so the student
// repository keeps its own, solution-free history.

import 'dart:io';

const _skipDirs = {
  '.git',
  '.dart_tool',
  'build',
  '.idea',
  'coverage',
  'instructor_docs',
  'student_overlay',
  'ephemeral',
};

const _textExtensions = {'.dart', '.md', '.yaml', '.yml', '.arb', '.json', '.txt'};

final _defectBegin = RegExp(r'^\s*// @defect (D\d+) begin\s*$');
final _defectEnd = RegExp(r'^\s*// @defect (D\d+) end\s*$');
final _studentLine = RegExp(r'^(\s*)//S ?(.*)$');
final _leak = RegExp(r'@defect|@instructor|//S ');

void main(List<String> args) {
  final source = Directory.current;
  final outArg = args.firstWhere((a) => a.startsWith('--out='), orElse: () => '');
  final out = Directory(outArg.isEmpty
      ? '${source.parent.path}${Platform.pathSeparator}student'
      : outArg.substring('--out='.length));

  if (!File('${source.path}/pubspec.yaml').existsSync() ||
      !Directory('${source.path}/student_overlay').existsSync()) {
    stderr.writeln('Run from the instructor project root.');
    exit(2);
  }

  _cleanOutput(out);
  var copied = 0, removed = 0, defects = 0;

  for (final entity in source.listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final rel = _relative(entity.path, source.path);
    if (rel.split('/').any(_skipDirs.contains)) continue;
    if (rel.startsWith('.flutter-plugins')) continue;

    final target = File('${out.path}/$rel');
    if (_isText(rel)) {
      // Normalize Windows line endings so the marker regexes always match.
      final text = entity.readAsStringSync().replaceAll('\r\n', '\n');
      if (_isInstructorOnly(text)) {
        removed++;
        continue;
      }
      final result = rel.endsWith('.dart') ? _stripDefects(text, rel) : (text, 0);
      defects += result.$2;
      final content = rel.endsWith('.md') ? _stripMarkdown(result.$1) : result.$1;
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(content);
    } else {
      target.parent.createSync(recursive: true);
      entity.copySync(target.path);
    }
    copied++;
  }

  // Overlay: starter files for students.
  final overlay = Directory('${source.path}/student_overlay');
  for (final entity in overlay.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = _relative(entity.path, overlay.path);
    final target = File('${out.path}/$rel');
    target.parent.createSync(recursive: true);
    entity.copySync(target.path);
  }

  // Safety net: nothing instructor-related may leak.
  final leaks = <String>[];
  for (final entity in out.listSync(recursive: true)) {
    if (entity is! File || !_isText(entity.path)) continue;
    if (entity.path.contains('${Platform.pathSeparator}.git${Platform.pathSeparator}')) continue;
    if (_relative(entity.path, out.path).startsWith('.git/')) continue;
    if (_leak.hasMatch(entity.readAsStringSync())) leaks.add(_relative(entity.path, out.path));
  }
  if (leaks.isNotEmpty) {
    stderr.writeln('ERROR: instructor markers found in student output:\n  ${leaks.join('\n  ')}');
    exit(1);
  }

  stdout.writeln('Student edition written to ${out.absolute.path}');
  stdout.writeln('  files copied: $copied, instructor-only removed: $removed, '
      'defect blocks applied: $defects');
}

void _cleanOutput(Directory out) {
  if (!out.existsSync()) {
    out.createSync(recursive: true);
    return;
  }
  // Keep the student repo's own history and the (git-ignored) build output.
  // `build` can be locked by a running app on Windows, and deleting
  // `.dart_tool` only forces a slow `flutter pub get`.
  const keep = {'.git', 'build', '.dart_tool'};
  for (final entity in out.listSync()) {
    final name = entity.path.split(Platform.pathSeparator).last;
    if (keep.contains(name)) continue;
    entity.deleteSync(recursive: true);
  }
}

bool _isText(String path) => _textExtensions.any(path.endsWith);

bool _isInstructorOnly(String text) {
  final firstLine = text.split('\n').first.trim();
  return firstLine == '// @instructor-only' || firstLine == '<!-- @instructor-only -->';
}

(String, int) _stripDefects(String text, String file) {
  final output = StringBuffer();
  String? open;
  var count = 0;
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final begin = _defectBegin.firstMatch(line);
    final end = _defectEnd.firstMatch(line);
    if (begin != null) {
      if (open != null) throw StateError('$file:${i + 1} nested defect block');
      open = begin.group(1);
      count++;
      continue;
    }
    if (end != null) {
      if (open != end.group(1)) throw StateError('$file:${i + 1} mismatched defect end');
      open = null;
      continue;
    }
    if (open == null) {
      output.write(line);
      if (i < lines.length - 1) output.write('\n');
      continue;
    }
    final student = _studentLine.firstMatch(line);
    if (student != null) {
      output.write('${student.group(1)}${student.group(2)}\n');
    }
  }
  if (open != null) throw StateError('$file: unclosed defect block $open');
  return (output.toString(), count);
}

String _stripMarkdown(String text) => text.replaceAll(
      RegExp(r'<!-- @instructor begin -->[\s\S]*?<!-- @instructor end -->\n?'),
      '',
    );

String _relative(String path, String root) =>
    path.substring(root.length + 1).replaceAll(Platform.pathSeparator, '/');
