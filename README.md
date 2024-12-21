# ARB Locale Parity Auditor

> Flutter teams ship ARB translation files that drift from the template, causing missing labels, mismatched placeholder names, and broken ICU plurals at runtime. This pure Dart 3 CLI audits every locale against a template, understands ICU plural and select brace nesting, and validates metadata placeholder declarations.

**Stack:** Dart

**Status:** v0.12.0 development checkpoint (2024-12-21)

## Recent checkpoints
- v0.7.0 (2024-06-03): Add ARB message extraction and key parity checks to audit library
- v0.8.0 (2024-06-07): record Add placeholder parity checks and deterministic finding ordering implementation notes in DEVLOG
- v0.9.0 (2024-06-15): outline arb_audit.dart design notes ahead of v0.10.0
- v0.10.0 (2024-07-17): Add placeholder parity checks and deterministic finding ordering
- v0.11.0 (2024-12-12): Create basic ARB audit CLI printing findings for locale files
- v0.12.0 (2024-12-21): record Add starter ARB audit tests for Spanish and German sample locales implementation notes in DEVLOG

## Next milestone
- v0.13.0: Add starter ARB audit tests for Spanish and German sample locales
