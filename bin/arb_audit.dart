import 'dart:convert';
import 'dart:io';

import '../lib/arb_audit.dart';

Map<String, dynamic> loadArb(String path) {
  final decoded = jsonDecode(File(path).readAsStringSync());
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('root must be a JSON object');
  }
  return decoded;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('usage: dart run bin/arb_audit.dart TEMPLATE.arb LOCALE.arb ...');
    exitCode = 2;
    return;
  }
  try {
    final template = loadArb(args.first);
    var errors = 0;
    var warnings = 0;
    for (final path in args.skip(1)) {
      final findings = auditLocale(template, loadArb(path), path);
      for (final f in findings) {
        stdout.writeln(f.toString());
        if (f.level == 'error') {
          errors++;
        } else {
          warnings++;
        }
      }
    }
    stdout.writeln('summary: ' + errors.toString() + ' errors, ' + warnings.toString() + ' warnings');
    if (errors > 0) exitCode = 1;
  } on FormatException catch (e) {
    stderr.writeln('error: ' + e.message);
    exitCode = 2;
  } on FileSystemException catch (e) {
    stderr.writeln('error: ' + e.message);
    exitCode = 2;
  }
}
