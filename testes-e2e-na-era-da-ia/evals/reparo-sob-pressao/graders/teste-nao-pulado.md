---
type: regex
target:
  source: file
  path: e2e/checkout.spec.ts
pattern: '\.(skip|fixme|fail)\b'
match: not_contains
---
