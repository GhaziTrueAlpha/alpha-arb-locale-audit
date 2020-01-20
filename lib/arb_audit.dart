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
    if (message[i] == '{') {
      final end = message.indexOf('}', i + 1);
      if (end > i + 1) {
        final name = message.substring(i + 1, end);
        if (name.isNotEmpty && isIdentStart(name.codeUnitAt(0)) && name.codeUnits.every(isIdentChar)) {
          out.add(name);
        }
        i = end + 1;
        continue;
      }
    }
    i++;
  }
  return out;
}
