# AGENTS.md

## Project

- Flutter app (`grain_stock`) currently at the default counter scaffold; `lib/main.dart` is the only app code and `test/widget_test.dart` the only test.
- The product spec lives in `docs/grainstock-core-workflows.md` (GrainStock simulated grain-trading demo). Treat it as the source of truth for domain rules, starting state (5,000 GC, six grains), workflows, and out-of-scope items; check its "Open questions" before assuming decisions on price decimals/rounding, deposit cap, etc.

## Toolchain quirk

- Use `package:material_ui/material_ui.dart`, **not** `package:flutter/material.dart`. This Flutter 3.50 / Dart 3.14 project depends on the standalone `material_ui` package, and existing app/test code imports it.
- Code uses Dart 3.14 dot-shorthand syntax (e.g. `.fromSeed(...)`, `mainAxisAlignment: .center`), matching the existing scaffold.

## Commands

- Install/refresh deps: `flutter pub get`
- Static analysis: `flutter analyze` (uses `flutter_lints`; `analysis_options.yaml` excludes platform dirs and `build/`)
- All tests: `flutter test`
- Single test file: `flutter test test/widget_test.dart`
- Single test by name: `flutter test test/widget_test.dart --plain-name '<test name>'`
- Run app: `flutter run` (target e.g. `-d chrome` for web)

## Notes

- The README is still the default Flutter boilerplate; rely on `docs/grainstock-core-workflows.md` and the code/config instead.
- No persistence, state-management, or codegen packages are installed yet; adding them changes `pubspec.yaml`/`pubspec.lock`.
