# Sales screen recap — what did we sell (per-day items)

**Status:** done
**Type:** feature

## Problem Statement

Store owners run their day by knowing what they actually sold — today, yesterday,
the day before. The sales screen today is a flat, chronological list of sale
*documents* grouped by day, going back forever. It answers "which receipts were
created," not "which items moved and for how much." An owner has to open each sale
to see its line items, and there is no way to see an item's sold quantity and
revenue aggregated for a day. There is also no sense of recency: the list never
settles to what happened in the last few days.

## Solution

Give the sales screen two views toggled by a segmented control:

1. **Items view (default)** — answers "what did we sell." Days are grouped newest
   first over a **rolling 7-day window** (today plus the previous six days). Every
   one of the 7 day headers is shown — even a day with zero sales (an empty,
   collapsed day signals the store was closed or quiet). Each day is an expandable
   that is **expanded by default**; expanding shows that day's **aggregated items**
   as `item name · quantity · revenue`, **merged by item** across all that day's
   sales, **sorted by revenue descending**. **Voided sales are excluded** from the
   item totals.
2. **Sales view (preserved)** — the existing per-sale document list grouped by day,
   with each sale row now **expandable to reveal its line items** inline. Voided
   sales still appear, struck through, as today.

Both views share the same day grouping and the same rolling 7-day window. At the
bottom, **"Show older days"** reveals the next 7-day window, collapsed, and can be
repeated until history is exhausted.

**Data note:** `SaleItem` already carries `itemId`, `itemName`, `quantity`,
`unitPrice`, `subtotal`, `cogs`, `unitSymbol`. Per-day aggregated quantity and
revenue (and profit, if ever needed) are derivable with no schema changes — no new
tables or columns, no migration, no `build_runner` regeneration.

## User Stories

1. As an owner, I want to open the sales screen and immediately see what items I
   sold today, yesterday, and earlier this week — aggregated, with quantity and
   revenue — without opening each sale.
2. As an owner, I want each day's items expanded by default so I do not have to tap
   to see the recap.
3. As an owner, I want to see a day with zero sales as a visible header, so I know
   nothing sold that day rather than silently skipping it.
4. As an owner, I want voided sales left out of my sold-item totals, since those
   sales were undone.
5. As an owner, I want to switch back to the familiar per-sale receipt list, and
   expand a sale to see its line items, all from the same screen.
6. As an owner, I want to reveal older days beyond the rolling week when I need to.

## Out of scope

- Editing the aggregate (no drilling into live editing from the recap).
- New schema or persistence — totals are computed on the fly and always current.
- Any cloud/backend behavior (offline-first V1).
