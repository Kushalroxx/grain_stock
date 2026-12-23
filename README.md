# Grain Stock

Grain Stock is a local-only, simulated grain-trading app built with Flutter.
It uses virtual GrainCoin (GC); deposits are pretend values and no real money
or live market data are involved.

## Run

```sh
flutter pub get
flutter run
```

Run analysis and tests with:

```sh
flutter analyze
flutter test
```

## Features

- Dashboard with wallet balance, account value, market value and realized and
  unrealized P/L shown separately.
- Six simulated grains with searchable, sortable prices and a recorded-price
  chart. Prices move independently about every five seconds while the app is
  active.
- Confirmed demo deposits, whole-unit purchases and sales. Trade quotes and
  available balance or holdings are checked again at confirmation.
- Portfolio holdings, weighted-average cost basis, allocation and P/L.
- Read-only transaction history, local progress restoration and confirmed reset.

New installs start with 5,000 GC and no holdings. Demo deposit entries are
capped at 100,000 GC. Prices are stored to cents and each market tick moves a
price by at most 1% in either direction.

## Project layout

- `lib/domain/`: grain and transaction entities.
- `lib/data/`: local SharedPreferences persistence.
- `lib/state/`: market simulation, portfolio calculations and transaction rules.
- `lib/presentation/`: dashboard, market, grain details, wallet, portfolio,
  history, settings and shared UI.
- `assets/images/`: shared logo used in the app and as mobile launcher art.
  Regenerate launcher icons with `dart run flutter_launcher_icons` and native
  splash screens with `dart run flutter_native_splash:create`.
- `test/`: widget, transaction, market and persistence tests.

Progress is local to this device or browser and does not synchronize elsewhere.
