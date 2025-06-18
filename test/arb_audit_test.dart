import 'dart:convert';
import 'dart:io';

import '../lib/arb_audit.dart';

void check(bool cond, String label) {
  if (!cond) throw StateError('FAIL: ' + label);
}

Map<String, dynamic> load(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  var passed = 0;
  final simple = extractPlaceholders('Hello {name}, you have {count} messages');
  check(simple.contains('name') && simple.contains('count'), 'simple placeholders extracted');
  passed++;
  final en = load('l10n/app_en.arb');
  final es = load('l10n/app_es.arb');
  final esFindings = auditLocale(en, es, 'l10n/app_es.arb');
  final codes = esFindings.map((f) => f.code).toList();
  check(codes.contains('placeholder_mismatch'), 'es greeting placeholder mismatch');
  check(codes.contains('missing_key'), 'es missing key');
  check(codes.contains('extra_key'), 'es extra key');
  check(esFindings.where((f) => f.level == 'error').length == 2, 'es error count');
  passed += 4;
  final de = load('l10n/app_de.arb');
  final deFindings = auditLocale(en, de, 'l10n/app_de.arb');
  check(deFindings.length == 1 && deFindings.first.code == 'empty_translation', 'de empty translation');
  passed++;
  print('ok: ' + passed.toString() + ' starter arb checks');
}
