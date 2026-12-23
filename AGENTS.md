# AGENTS.md

## Project

- GrainStock is a simulated grain-trading Flutter demo: frontend-only, web primary, no real money, backend, accounts or external APIs. Do not add features listed as out of scope in `docs/grainstock-core-workflows.md`.
- Read `docs/grainstock-core-workflows.md` for domain/workflows/edge cases, then `PROMPT.md` for settled decisions that override it: whole-GC prices; independent 5s moves up to 2% (minimum 1 GC) clamped to 50–150% of start; unrounded internal costs with up to 2-decimal display; 10s held quotes with re-review at new price on expiry; 100,000 GC deposit cap with 1:1 rupee input preview; latest-save recheck before writes; session-only charts with no range buttons.
- Entry point: `lib/main.dart` wires `SystemClock`, `MathRandomSource`, platform store, `StateRepository`, `GrainStockController` into `GrainStockApp(controller:)`. `AppShell` calls `controller.start()` and forwards lifecycle changes.
- Boundaries: `lib/domain/` is pure Dart with no Flutter imports and injectable `Clock`/`RandomSource`; `lib/data/` contains persistence (`KeyValueStore`, `StateRepository`); `lib/app_controller.dart` is the shared `ChangeNotifier`, ticker and storage listener; `lib/ui/` holds screens, trade dialog and custom-painted chart.
- Persistence uses key `grainstock.state.v1`. `lib/domain/serialization.dart` strictly validates the schema; schema changes require updating encode/decode validation and persistence tests. `StateRepository` methods are synchronous and must read the latest saved state before every write. Price ticks are gated by persisted `lastPriceTickAt` so tabs cannot speed up updates.

## Toolchain quirks

- Import `package:material_ui/material_ui.dart`, **not** `package:flutter/material.dart`, in all app/test UI code (standalone `material_ui` package). `package:flutter/foundation.dart` is only for the controller's `ChangeNotifier`; tests use `package:flutter_test/flutter_test.dart`.
- Code uses Dart 3.14 dot-shorthand syntax (e.g. `.fromSeed(...)`, `.center`, `.buy`); match it.
- `lib/data/key_value_store.dart` uses conditional imports: web build uses `key_value_store_web.dart` (`package:web` + browser `storage` events), VM/tests use the stub. Keep `package:web` confined to the web adapter.
- Keep dependencies minimal: no state-management or codegen packages; the chart is a `CustomPainter` with no chart dependency.

## Tests

- `flutter test` runs all suites: `domain_test.dart` (rules + worked example), `pricing_test.dart`, `persistence_test.dart`, and `widget_test.dart` (all seven workflows, edge cases, cross-tab reload, phone/desktop widths).
- Widget tests build `GrainStockApp(controller: ...)` with `MemoryKeyValueStore`, `FakeClock`, `ScriptedRandom` from `test/support/fakes.dart`, and `enableTicker: false`; drive price changes with `controller.tick()` so periodic timers do not make `pumpAndSettle` time out.
- Simulate other-tab storage changes in tests with `MemoryKeyValueStore.emitExternalChange(storageKey)`.
- Browser-only behavior (real `localStorage`, `storage` events, phone viewport) requires serving `build/web`; widget tests use the injected memory store instead.

## Commands

- Dependencies: `flutter pub get`
- Format: `dart format lib test` (default Dart style, no extra config)
- Static analysis: `flutter analyze` (`flutter_lints`; platform dirs and `build/` excluded)
- Verify order: `dart format lib test` -> `flutter analyze` -> `flutter test` -> `flutter build web`
- All tests: `flutter test`
- Single file: `flutter test test/widget_test.dart`
- Single test: `flutter test test/widget_test.dart --plain-name '<test name>'`
- Run web app: `flutter run -d chrome`
- Production web build: `flutter build web`
