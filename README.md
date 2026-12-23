# Grain Stock

A simulated grain-trading demo built with Flutter. **Demo only, no real money.**
There is no backend, no signup, and no payment: ₹1 of simulated deposit previews as 1 GC
(GrainCoin), and progress is saved locally in your browser.

The app opens with a branded loading screen and uses the Grain Stock harvest-and-growth
mark for its launcher, home-screen and web app icons.

Regenerate the raster brand assets with `python3 tool/generate_brand_assets.py` (requires
Pillow).

## Run

Prerequisites: Flutter 3.50+ / Dart 3.14+ (the project uses the standalone `material_ui`
package and Dart dot-shorthand syntax).

```bash
flutter pub get
flutter run -d chrome
```

Build and serve the production web app locally:

```bash
flutter build web
python3 -m http.server 8080 --directory build/web
```

Then open http://localhost:8080. Progress lives in browser `localStorage` under
`grainstock.state.v1`, so it follows the browser/profile you use. Opening another tab
syncs saved changes. Use the Reset screen to return to the starting state.

## Test and verify

```bash
flutter analyze                 # static analysis
flutter test                    # all domain, persistence, and widget tests
flutter test test/domain_test.dart
flutter test test/widget_test.dart --plain-name 'buy: validation, review quote and confirmation'
flutter build web               # production web build
```

## What is included

- **Market**: six grains (RICE, WHEAT, MAIZE, BARLEY, SOYA, MILLET), search by name or
  symbol, sort by name/price/% change, and grain detail with a session-only chart and
  holding summary.
- **Buy / Sell**: whole-unit trades with a 10-second held quote. When a quote expires the
  new price is shown and you must review and confirm again. Balance and holdings are
  rechecked against the latest saved state at confirmation.
- **Portfolio**: total account value, wallet balance, holdings market value, allocation,
  realized P/L and unrealized P/L shown separately.
- **Wallet**: rupee deposit input previewed 1:1 in GC (maximum 100,000 GC per
  transaction) and read-only history, newest first.
- **Reset**: confirmation dialog before restoring the starting state (5,000 GC, no
  holdings or history, starting prices and charts).

Prices are whole GC and move independently about every 5 seconds by up to 2% of their
current price (with at least a 1 GC step possible), clamped to 50%-150% of each grain's
starting price. Cost figures are kept unrounded internally and displayed with up to two
decimals.

## Structure

- `lib/domain/` — pure Dart domain logic and serialization (wallet, trading, portfolio,
  price simulation, validation, formatting). No Flutter imports.
- `lib/data/` — persistence behind `KeyValueStore`: browser `localStorage` on web with
  cross-tab `storage` events, plus an in-memory store for tests. `StateRepository` reads
  the latest saved state before every write and repairs damaged saves.
- `lib/ui/` — Material screens, trade dialog and custom-painted session chart.
- `lib/app_controller.dart` — shared state notifier, price ticker, and storage listener.
- `docs/grainstock-core-workflows.md` — product spec and workflows.
- `PROMPT.md` — build brief and settled product decisions.

Tests use injectable clocks and random sources (`test/support/fakes.dart`) so price
movement, quote expiry and persistence recovery are deterministic.
