# ARB Locale Parity Auditor

> Flutter teams ship ARB translation files that drift from the template, causing missing labels, mismatched placeholder names, and broken ICU plurals at runtime. This pure Dart 3 CLI audits every locale against a template, understands ICU plural and select brace nesting, and validates metadata placeholder declarations.

**Stack:** Dart

**Status:** v0.15.0 development checkpoint (2025-07-02)

## Recent checkpoints
- v0.10.0 (2024-07-17): Add placeholder parity checks and deterministic finding ordering
- v0.11.0 (2024-12-12): Create basic ARB audit CLI printing findings for locale files
- v0.12.0 (2024-12-21): record Add starter ARB audit tests for Spanish and German sample locales implementation notes in DEVLOG
- v0.13.0 (2025-06-18): Add starter ARB audit tests for Spanish and German sample locales
- v0.14.0 (2025-06-20): expand Replace naive brace scan with ICU-aware placeholder extraction implementation notes in DEVLOG
- v0.15.0 (2025-07-02): document Replace naive brace scan with ICU-aware placeholder extraction implementation notes in DEVLOG

## Next milestone
- v0.16.0: Replace naive brace scan with ICU-aware placeholder extraction
