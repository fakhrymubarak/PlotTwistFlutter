# ADR: Static Analysis Implementation

- Status: Accepted
- Date: 09/01/2026
- Deciders: Fakhry Mubarak with Codex Agent
- Drivers: code quality, early bug detection, consistency, fast feedback

## Table of contents
- [Context](#context)
- [Decision](#decision)
- [Options considered](#options-considered)
- [Pros and cons](#pros-and-cons)
- [Consequences and guidelines](#consequences-and-guidelines)
- [References](#references)

## Context
PlotTwist needs a consistent static analysis setup for Dart and Flutter to catch
issues early, keep code style aligned across features, and reduce review churn.
The solution should be lightweight, familiar to Flutter developers, and easy to
run locally and in CI.

## Decision
Use the Flutter analyzer via `flutter analyze` with the existing
`analysis_options.yaml` that includes `package:flutter_lints/flutter.yaml`.
Keep custom lint overrides minimal and documented. Analyzer errors are treated as
blocking in CI and before merging.

## Options considered
1) `flutter_lints` (default recommended Flutter rules)
2) `very_good_analysis` (stricter community ruleset)
3) `pedantic` / `lints` (lighter baseline rules)

## Pros and cons

### `flutter_lints`
- Pros:
  - Official Flutter-recommended lint set.
  - Low setup cost and minimal friction for contributors.
  - Works well with existing Flutter tooling and IDEs.
- Cons:
  - Less strict than some community rule sets.

### `very_good_analysis`
- Pros:
  - Stricter rules that can catch more issues early.
  - Stronger consistency enforcement.
- Cons:
  - Higher noise and migration cost for the current codebase.
  - Increased onboarding friction for contributors.

### `pedantic` / `lints`
- Pros:
  - Lightweight baseline ruleset.
  - Easy to adopt with minimal changes.
- Cons:
  - Too permissive for long-term quality goals.
  - Misses some Flutter-specific best practices.

## Consequences and guidelines
- Keep `analysis_options.yaml` in source control as the single source of truth.
- Prefer fixing analyzer findings over suppressing them.
- Use `// ignore:` or `// ignore_for_file:` only with a brief justification.
- Run `flutter analyze` during development and in CI; analyzer errors block merges.

## References
- https://dart.dev/tools/analysis
- https://dart.dev/lints
- https://pub.dev/packages/flutter_lints
