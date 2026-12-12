import 'dart:convert';
import 'dart:io';

import '../lib/arb_audit.dart';

Map<String, dynamic>? readArb(String path, List<ArbFinding> findings) {
  final file = File(path);
  if (!file.existsSync()) {
    findings.add(ArbFinding(path, '-', 'error', 'read_error', 'file not found'));
    return null;
  }
  try {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is Map<String, dynamic>) return decoded;
    findings.add(ArbFinding(path, '-', 'error', 'invalid_arb', 'root must be a JSON object'));
    return null;
  } on FormatException catch (e) {
    findings.add(ArbFinding(path, '-', 'error', 'invalid_json', 'invalid JSON: ' + e.message));
    return null;
  } on FileSystemException catch (e) {
    findings.add(ArbFinding(path, '-', 'error', 'read_error', e.message));
    return null;
  }
}

String localeLabel(String path, Map<String, dynamic> raw) {
  final declared = raw['@@locale'];
  if (declared is String && declared.isNotEmpty) return declared;
  final name = path.split('/').last;
  return name.endsWith('.arb') ? name.substring(0, name.length - 4) : name;
}

void main(List<String> args) {
  var jsonOutput = false;
  var strict = false;
  final files = <String>[];
  for (final arg in args) {
    if (arg == '--json') {
      jsonOutput = true;
    } else if (arg == '--strict') {
      strict = true;
    } else if (arg.startsWith('--')) {
      stderr.writeln('unknown option: ' + arg);
      exitCode = 2;
      return;
    } else {
      files.add(arg);
    }
  }
  if (files.length < 2) {
    stderr.writeln('usage: dart run bin/arb_audit.dart [--json] [--strict] TEMPLATE.arb LOCALE.arb ...');
    exitCode = 2;
    return;
  }
  final loadFindings = <ArbFinding>[];
  final template = readArb(files.first, loadFindings);
  final results = <Map<String, dynamic>>[];
  final all = <ArbFinding>[];
  if (template != null) {
    for (final path in files.skip(1)) {
      final raw = readArb(path, loadFindings);
      if (raw == null) continue;
      final findings = auditLocale(template, raw, path);
      all.addAll(findings);
      results.add({
        'file': path,
        'locale': localeLabel(path, raw),
        'findings': findings.map((f) => f.toJson()).toList(),
      });
    }
  }
  all.addAll(loadFindings);
  final errors = all.where((f) => f.level == 'error').length;
  final warnings = all.length - errors;
  if (jsonOutput) {
    final payload = {
      'template': files.first,
      'locales': results,
      'summary': {'errors': errors, 'warnings': warnings, 'total': all.length},
    };
    stdout.writeln(JsonEncoder.withIndent('  ').convert(payload));
  } else {
    for (final f in all) {
      stdout.writeln(f.toString());
    }
    stdout.writeln('summary: ' + all.length.toString() + ' findings, ' + errors.toString() + ' errors, ' + warnings.toString() + ' warnings');
  }
  if (errors > 0 || (strict && warnings > 0)) exitCode = 1;
}
