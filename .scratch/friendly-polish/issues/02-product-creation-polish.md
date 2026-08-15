# 02 — Product creation: add-on-the-fly category + initial stock

**What to build:** Two improvements to the new-product flow, both completed in one user action.

1. **Add-on-the-fly category.** The product form's Category dropdown gains an "Add new category…" option that prompts for a name, creates the category, and selects it — no need to leave the form and manage categories separately.

2. **Initial stock.** The create form gains an optional "Initial Stock (quantity)" field. When filled, creating the product also books a stock adjustment (which opens a stock batch at the product's cost price) so on-hand stock reflects the entered quantity immediately. The product creation and the initial-stock adjustment are part of the same operation so nothing half-completes.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] A category can be created inline from the product form and is selected immediately
- [ ] Creating a product with initial stock shows that quantity on-hand and an "Initial stock" adjustment appears in the stock movement/adjustment history with a batch opened at cost
- [ ] Initial stock of 0/empty behaves as today (no adjustment booked)
- [ ] Negative or non-numeric initial stock is rejected with a validation message
