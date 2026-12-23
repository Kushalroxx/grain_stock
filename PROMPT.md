Build a working demo of GrainStock, a simulated grain-trading app, in the existing Flutter project (`grain_stock`). Read `docs/grainstock-core-workflows.md` first. It is the source of truth for the domain, rules and workflows. Where this prompt settles one of its open questions or overrides it, follow this prompt.

## Project setup

- Flutter 3.50 / Dart 3.14 app, currently the default counter scaffold in `lib/main.dart` with a single smoke test in `test/widget_test.dart`.
- Use `package:material_ui/material_ui.dart`, **not** `package:flutter/material.dart`. The project depends on the standalone `material_ui` package.
- Follow the existing Dart 3.14 style, including dot-shorthand syntax (e.g. `.fromSeed(...)`, `mainAxisAlignment: .center`).
- The web target is the primary demo target (`flutter run -d chrome`, `flutter build web`), with layouts that work at phone and desktop widths.

## Stack

- Frontend only: no backend, accounts or external APIs. On web, save state in browser `localStorage`; keep persistence behind an interface so the domain stays platform-independent.
- Keep dependencies minimal and avoid adding state-management or codegen packages. A small chart package is fine if needed; a `CustomPainter` chart is also fine.
- Use `flutter analyze`, `flutter test` and `flutter build web` to verify the work.

## Decisions

- Prices are whole GC. Every 5 seconds each grain moves independently by up to 2% of its current price (at least 1 GC is possible), staying within 50% to 150% of its starting price.
- Keep cost figures unrounded internally and show up to 2 decimals.
- A trade quote is held for 10 seconds, replacing the spec's "ask again on any price change". On expiry, show the new price and require confirmation again. Still recheck balance and holdings at confirmation.
- Maximum deposit is 100,000 GC per transaction. Input is in rupees, previewed in GC.
- When another tab changes saved state, reload it, and always validate against the latest saved state before writing.
- Charts show the current session only, with no time-range buttons.

## Structure

- Keep business logic (wallet, trades, profit/loss, price simulation, persistence) in pure Dart modules that do not import Flutter UI code, separate from the widgets/screens.
- Make the clock and random source injectable so tests can script prices.
- Screens: Market (with grain detail), Portfolio, Wallet (deposit and history), and Reset. It must work on phone and desktop widths.
- Show a short "Demo only, no real money" notice.

## Order of work

1. Domain logic and its tests, including the worked example (final account value 6,020 GC).
2. Persistence, including recovery from a damaged save.
3. UI for each workflow and its edge cases.
4. Replace the boilerplate README with run and test commands.

## Done when

- Tests (`flutter test`), static analysis (`flutter analyze`) and production build (`flutter build web`) all pass.
- You have run the app and checked each of the seven workflows. If you can't check something in a browser, say so.
- Every edge case in the spec is handled.

Work through to the end without stopping for approval. Make reasonable choices on minor gaps and list them in your final summary, along with anything left unfinished. Don't add features listed as out of scope.
