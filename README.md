# ARB Locale Parity Auditor

Flutter teams ship ARB translation files that drift from the template, causing missing labels, mismatched placeholder names, and broken ICU plurals at runtime. This pure Dart 3 CLI audits every locale against a template, understands ICU plural and select brace nesting, and validates metadata placeholder declarations.

**Stack:** Dart  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Detects missing keys, extra keys, empty translations, and placeholder mismatches
- ICU-aware placeholder scanner handles plural, select, and nested brace blocks
- Validates @key metadata placeholders and flags orphan metadata entries
- Emits text or JSON reports with strict mode and per-file parse errors

## Quick start
```bash
Run dart run bin/arb_audit.dart l10n/app_en.arb l10n/app_es.arb l10n/app_de.arb, adding --json or --strict as needed. Run tests with dart run test/arb_audit_test.dart.
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `bin/arb_audit.dart`
- `docs/DEVLOG.md`
- `l10n/app_de.arb`
- `l10n/app_en.arb`
- `l10n/app_es.arb`
- `lib/arb_audit.dart`
- `test/arb_audit_test.dart`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
