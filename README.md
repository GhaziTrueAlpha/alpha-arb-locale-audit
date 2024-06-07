# ARB Locale Parity Auditor

> Flutter teams ship ARB translation files that drift from the template, causing missing labels, mismatched placeholder names, and broken ICU plurals at runtime. This pure Dart 3 CLI audits every locale against a template, understands ICU plural and select brace nesting, and validates metadata placeholder declarations.

**Stack:** Dart

**Status:** v0.8.0 development checkpoint (2024-06-07)

## Recent checkpoints
- v0.3.0 (2021-09-16): Add English ARB template with plural and metadata examples
- v0.4.0 (2023-07-24): Add Spanish locale sample with missing, extra, and renamed placeholders
- v0.5.0 (2023-07-29): refine Add German locale sample with an empty translation value implementation notes in DEVLOG
- v0.6.0 (2024-03-24): Add German locale sample with an empty translation value
- v0.7.0 (2024-06-03): Add ARB message extraction and key parity checks to audit library
- v0.8.0 (2024-06-07): record Add placeholder parity checks and deterministic finding ordering implementation notes in DEVLOG

## Next milestone
- v0.10.0: Add placeholder parity checks and deterministic finding ordering
