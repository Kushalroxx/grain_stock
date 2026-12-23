Redesign the existing GrainStock app and add the screens below. It already works, so keep the current stack, business rules (`grainstock-core-workflows.md`) and saved data. All existing tests must still pass.

## Design language

Follow the attached dark trading-app reference for mood, spacing and hierarchy. Don't copy its logos, brands, stock content or features.

- Colors: background #1C1A18, surface #27241F, amber #F5A00C, text #F5F3EF, muted #9A948C, gain #4CB944, loss #E5484D.
- Amber is only for primary actions, selection and the chart line. Show gain and loss with a sign or arrow as well as color.
- One clean sans-serif. Very large figures for prices and amounts, small muted supporting text.
- Flat rows with thin dividers instead of a card around every item. Pill-shaped chips and primary buttons.
- Give each grain a simple original icon.
- Keep text readable and tap targets at least 48 dp.

## Screens

Bottom navigation: Home, Market, Portfolio, Wallet, Settings.

- **Home (new):** total account value, wallet balance, total profit/loss, top 3 movers by size of % change, your holdings, last 3 transactions, and an Add coins button. With no holdings, point to Market.
- **Market:** compact rows with icon, name, symbol, price, % change and a small session sparkline. Keep search and sort.
- **Grain detail:** large price, area chart, your holding, fixed Buy and Sell buttons.
- **Trade entry (new layout):** large quantity with a number keypad, whole units only, live total and available balance.
- **Review:** price, quantity, total and balance afterwards, with the 10-second quote countdown.
- **Success (new):** amber check with faint concentric rings, a plain summary, and Done.
- **Portfolio:** account value, allocation, holdings, realized and unrealized profit/loss.
- **Wallet:** balance, Add coins, and transaction history.
- **Settings (new):** move Reset here, with its confirmation. Add switches, saved on the device, to hide balances (show ••••), sparklines, helper text and the large demo banner. When the banner is hidden, keep a small "Demo" label in the header. Reset restores these switches too.

## Don't add

Price alerts, recurring orders, fees, fractional units, market hours, or other asset types.

## Done when

Every screen works on a small and a large phone with no overflow, every switch takes effect everywhere and survives a restart, and tests and the build pass. Run the app, review each screen against the reference, and list anything you couldn't verify.
