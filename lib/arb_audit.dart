class ArbFinding {
  final String file;
  final String key;
  final String level;
  final String code;
  final String message;
  const ArbFinding(this.file, this.key, this.level, this.code, this.message);

  Map<String, dynamic> toJson() => {
        'file': file,
        'key': key,
        'level': level,
        'code': code,
        'message': message,
      };

  @override
  String toString() => level.toUpperCase() + ' ' + code + ' [' + key + '] ' + file + ': ' + message;
}

bool isIdentStart(int c) => (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95;
bool isIdentChar(int c) => isIdentStart(c) || (c >= 48 && c <= 57);

Set<String> extractPlaceholders(String message) {
  final out = <String>{};
  var i = 0;
  while (i < message.length) {
    if (message.codeUnitAt(i) == 123) {
      var j = i + 1;
      while (j < message.length && isIdentChar(message.codeUnitAt(j))) {
        j++;
      }
      if (j > i + 1 && isIdentStart(message.codeUnitAt(i + 1))) {
        final name = message.substring(i + 1, j);
        final next = j < message.length ? message.codeUnitAt(j) : 125;
        if ((next == 125 || next == 44 || next == 32) && name != 'plural' && name != 'select' && name != 'selectordinal') {
          out.add(name);
        }
      }
      var depth = 1;
      var k = i + 1;
      while (k < message.length && depth > 0) {
        final c = message.codeUnitAt(k);
        if (c == 123) depth++;
        if (c == 125) depth--;
        k++;
      }
      i = k;
    } else {
      i++;
    }
  }
  return out;
}

Map<String, String> messagesFrom(Map<String, dynamic> raw, String file, List<ArbFinding> findings) {
  final out = <String, String>{};
  raw.forEach((key, value) {
    if (key.startsWith('@')) return;
    if (value is String) {
      out[key] = value;
    } else {
      findings.add(ArbFinding(file, key, 'error', 'non_string_message', 'message value must be a string'));
    }
  });
  return out;
}

List<ArbFinding> metadataIssues(Map<String, dynamic> raw, Map<String, String> messages, String file) {
  final out = <ArbFinding>[];
  raw.forEach((key, value) {
    if (!key.startsWith('@') || key.startsWith('@@')) return;
    final msgKey = key.substring(1);
    final message = messages[msgKey];
    if (message == null) {
      out.add(ArbFinding(file, msgKey, 'warning', 'orphan_metadata', 'metadata entry has no matching message'));
      return;
    }
    if (value is! Map) return;
    final placeholders = value['placeholders'];
    if (placeholders is! Map) return;
    final declared = placeholders.keys.map((e) => e.toString()).toSet();
    final used = extractPlaceholders(message);
    final missing = used.difference(declared).toList()..sort();
    final unused = declared.difference(used).toList()..sort();
    if (missing.isNotEmpty || unused.isNotEmpty) {
      out.add(ArbFinding(file, msgKey, 'warning', 'metadata_mismatch', 'metadata placeholders differ from message (missing: ' + missing.join(',') + '; unused: ' + unused.join(',') + ')'));
    }
  });
  return out;
}

List<ArbFinding> auditLocale(
  Map<String, dynamic> templateRaw,
  Map<String, dynamic> localeRaw,
  String localeFile,
) {
  final findings = <ArbFinding>[];
  final ignored = <ArbFinding>[];
  final templateMsgs = messagesFrom(templateRaw, 'template', ignored);
  final locale = messagesFrom(localeRaw, localeFile, findings);
  final templateKeys = templateMsgs.keys.toSet();
  final localeKeys = locale.keys.toSet();
  for (final key in templateKeys.difference(localeKeys).toList()..sort()) {
    findings.add(ArbFinding(localeFile, key, 'error', 'missing_key', 'missing translation for template key'));
  }
  for (final key in localeKeys.difference(templateKeys).toList()..sort()) {
    findings.add(ArbFinding(localeFile, key, 'warning', 'extra_key', 'key not present in template'));
  }
  for (final key in templateKeys.intersection(localeKeys).toList()..sort()) {
    final expected = extractPlaceholders(templateMsgs[key]!);
    final actual = extractPlaceholders(locale[key]!);
    final missing = expected.difference(actual).toList()..sort();
    final extra = actual.difference(expected).toList()..sort();
    if (missing.isNotEmpty || extra.isNotEmpty) {
      findings.add(ArbFinding(localeFile, key, 'error', 'placeholder_mismatch', 'placeholders differ from template (missing: ' + missing.join(',') + '; extra: ' + extra.join(',') + ')'));
    }
    if (locale[key]!.trim().isEmpty) {
      findings.add(ArbFinding(localeFile, key, 'warning', 'empty_translation', 'translation is empty'));
    }
  }
  findings.addAll(metadataIssues(localeRaw, locale, localeFile));
  findings.sort((a, b) {
    final c = a.key.compareTo(b.key);
    if (c != 0) return c;
    final l = a.level == 'error' ? 0 : 1;
    final r = b.level == 'error' ? 0 : 1;
    if (l != r) return l - r;
    return a.code.compareTo(b.code);
  });
  return findings;
}
