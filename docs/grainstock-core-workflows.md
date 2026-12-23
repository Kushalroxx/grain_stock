# GrainStock: Core Workflows

GrainStock is a simulated grain-trading demo. A visitor adds pretend money, buys and sells grain as prices move, and tracks profit or loss. **Nothing has real value.**

**Core loop:** add coins → buy → price moves → sell → review.

## Domain

| Term | Meaning |
| --- | --- |
| GrainCoin (GC) | Virtual currency. ₹1 of simulated deposit = 1 GC. |
| Wallet balance | GC available to spend. |
| Holding | Units of one grain the visitor owns. |
| Average buy price | Weighted average paid per unit currently held. |
| Market value | Units held × current price. |
| Cost basis | Units held × average buy price. |
| Unrealized P/L | Market value − cost basis. |
| Realized P/L | (Sale price − average buy price) × units sold, added up over all sales. |
| Total account value | Wallet balance + market value of all holdings. This is not profit. |

**Starting state:** 5,000 GC and no holdings.

| Grain | Rice | Wheat | Maize | Barley | Soybean | Millet |
| --- | --- | --- | --- | --- | --- | --- |
| Symbol | RICE | WHEAT | MAIZE | BARLEY | SOYA | MILLET |
| Starting price (GC) | 120 | 95 | 75 | 65 | 140 | 85 |

## Rules that always apply

- Wallet and holdings never go negative.
- Whole units only. No short selling, borrowing or fees.
- A deposit or trade succeeds completely or changes nothing. Each success creates exactly one history record.
- Deposits are never profit.
- A grain has the same current price on every screen.

## Workflows

### 1. Start or resume
The visitor opens the app with no signup. Saved progress is restored, otherwise the starting state is used.

- **Damaged or unreadable save:** recover to the starting state without blocking the app.
- **Different browser or device:** progress does not carry over.

### 2. Add coins
Enter an amount → preview the GC → confirm → balance increases.

- Reject empty, non-numeric, zero, negative and decimal amounts.
- Reject amounts above the demo maximum.
- Never say or imply that a payment happened.

### 3. Follow the market
Browse, search (name or symbol) and sort (name, price, % change). Open a grain to see its chart and the visitor's holding.

- Prices move independently about every 5 seconds, by small bounded amounts, and stay above zero.
- Charts show only prices recorded during the demo. Never invent history.
- Updates may pause or slow while the app is inactive.
- Moving between screens must not duplicate or speed up price updates.

### 4. Buy
Choose a grain and quantity → see price, total cost and balance → confirm.

New average = (old units × old average + new units × price) ÷ total units

- **Invalid quantity:** zero, negative, decimal or non-numeric is rejected.
- **Not enough balance:** block the purchase.
- **Price changes before confirmation:** show the new total and ask again.
- At confirmation, recheck price and balance.

### 5. Sell
Choose a holding and quantity → see price and estimated proceeds → confirm.

- The average buy price of remaining units does not change.
- **More than owned, or nothing owned:** block the sale.
- **All units sold:** close the holding but keep its history and realized P/L.
- **Price changes before confirmation:** show the new proceeds and ask again.
- At confirmation, recheck price and owned quantity.

### 6. Review
The portfolio shows holdings, allocation, market value, account value, and realized and unrealized P/L separately. History shows deposits, buys and sells, newest first, and cannot be edited.

- Empty portfolios and histories explain what to do next.

### 7. Reset
Choose Reset → confirm → wallet, holdings, history and prices return to the starting state.

- Cancel changes nothing. Refreshing or navigating never resets.

## Worked example

| Step | Wallet | Rice held | Realized | Unrealized |
| --- | --- | --- | --- | --- |
| Start | 5,000 | 0 | 0 | 0 |
| Add 1,000 | 6,000 | 0 | 0 | 0 |
| Buy 2 at 120 | 5,760 | 2 | 0 | 0 |
| Price rises to 130 | 5,760 | 2 | 0 | +20 |
| Sell 1 at 130 | 5,890 | 1 | +10 | +10 |

Final account value: 5,890 + 130 = **6,020 GC**.

## Out of scope

Real payments or withdrawals, real investing, live market data, accounts or a server, identity checks, admin tools, social features and investment advice. Adding any of these needs product owner approval.

## Open questions

1. Can prices have decimals, and how are prices and averages rounded?
2. How far can a price move per update, and does it have a floor or ceiling?
3. Should a quoted price be held for a few seconds? With 5-second updates, confirming may be frustrating.
4. What is the maximum deposit? ₹100,000 was only an example.
5. What happens if the demo is open in two tabs?
