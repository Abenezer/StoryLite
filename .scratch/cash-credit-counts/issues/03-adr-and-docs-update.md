# 03 — ADR + docs update

**What to build:** The vocabulary and decisions of the cash/credit/counts feature are
recorded in the project's documented memory. A new ADR records the offline-first cash
ledger (`CashTransaction` as the single cash authority, written only through
`CashService`), the always-derived credit balance (never stored), counts as informative
snapshots (a count never fabricates a ledger row or adjustment — the owner books
explanatory movements deliberately), and sale-void cash compensation (the `(out, refund)`
reversal that self-cancels in the expected-cash window, never a delete). `CONTEXT.md`
gains the terms **cash transaction** (the ledger row), **payment method** (cash | credit),
**credit balance** (derived), **cash count**, **stock count**, and **expected cash**
(the ledger sum bounding a count window).

**Blocked by:** 02 — Stock counting (feature complete before the docs land)

**Status:** ready-for-agent

- [x] New ADR written covering the offline-first cash ledger, derived credit balance, informative counts, and sale-void cash compensation
- [x] `CONTEXT.md` updated with `cash transaction`, `payment method`, `credit balance`, `cash count`, `stock count`, `expected cash`
