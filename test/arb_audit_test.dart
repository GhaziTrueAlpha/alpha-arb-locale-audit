import 'dart:convert';
import 'dart:io';

import '../lib/arb_audit.dart';

void check(bool cond, String label) {
  if (!cond) throw StateError('FAIL: ' + label);
}

Map<String, dynamic> load(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  var passed = 0;
  final ph = extractPlaceholders('{count, plural, =0{No {thing} yet} one{1 item} other{{count} items}} by {name}');
  check(ph.contains('count') && ph.contains('name') && !ph.contains('one') && !ph.contains('thing'), 'ICU plural scanner');
  passed++;
  check(extractPlaceholders('Hello {name}, you have {count} messages').length == 2, 'two simple placeholders');
  passed++;
  final en = load('l10n/app_en.arb');
  final es = load('l10n/app_es.arb');
  final de = load('l10n/app_de.arb');
  final esFindings = auditLocale(en, es, 'l10n/app_es.arb');
  final esCodes = esFindings.map((f) => f.code).toList();
  check(esCodes.where((c) => c == 'placeholder_mismatch').length == 1, 'es placeholder mismatch');
  check(esCodes.contains('missing_key'), 'es missing deleteConfirm');
  check(esCodes.contains('extra_key'), 'es extra oldBanner');
  check(esFindings.where((f) => f.level == 'error').length == 2 && esFindings.where((f) => f.level == 'warning').length == 1, 'es severity totals');
  check(esFindings.first.key == 'deleteConfirm' && esFindings.last.key == 'oldBanner', 'findings sorted by key');
  passed += 5;
  final deFindings = auditLocale(en, de, 'l10n/app_de.arb');
  check(deFindings.length == 1 && deFindings.first.code == 'empty_translation' && deFindings.first.key == 'saveButton', 'de empty translation warning');
  passed++;
  final raw = <String, dynamic>{
    '@@locale': 'fr',
    'greeting': 'Bonjour {name}',
    'broken': 42,
    '@greeting': {'placeholders': {'nom': {'type': 'String'}}},
    '@ghost': {'placeholders': <String, dynamic>{}},
  };
  final fs = auditLocale(en, raw, 'fr.arb');
  final codes = fs.map((f) => f.code).toList();
  check(codes.contains('non_string_message'), 'non-string value flagged');
  check(codes.contains('metadata_mismatch'), 'metadata placeholder mismatch warned');
  check(codes.contains('orphan_metadata'), 'orphan metadata warned');
  passed += 3;
  final tpl = <String, dynamic>{'title': 'Hello {name}', '@title': {'placeholders': {'name': {'type': 'String'}}}};
  final good = <String, dynamic>{'@@locale': 'it', 'title': 'Ciao {name}', '@title': {'placeholders': {'name': {'type': 'String'}}}};
  check(auditLocale(tpl, good, 'it.arb').isEmpty, 'matching locale with metadata passes');
  passed++;
  final mismatch = esFindings.firstWhere((f) => f.code == 'placeholder_mismatch');
  final jsonMap = mismatch.toJson();
  check(jsonMap['code'] == 'placeholder_mismatch' && jsonMap['level'] == 'error', 'finding json shape');
  passed++;
  check(mismatch.toString().contains('PLACEHOLDER_MISMATCH'), 'finding text format');
  passed++;
  print('ok: ' + passed.toString() + ' arb audit checks');
}
