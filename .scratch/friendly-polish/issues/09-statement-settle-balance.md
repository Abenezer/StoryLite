# 09 — Customer statement: settle balance action

**What to build:** Add a **Settle balance** action on the statement's top balance header. Tapping it opens a pull-up (bottom-sheet) screen pre-filled with the customer's total outstanding balance but editable to a partial amount. Confirming books a money-in `customer_payment` cash transaction for that amount with an automatic note (e.g. "Settle balance — {customer}"), which reduces the customer's balance. The statement reloads on return so the balance and entries reflect the payment.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] A "Settle balance" action appears on the top balance header
- [ ] The sheet opens pre-filled with the total balance and the amount can be changed (partial settlement)
- [ ] Confirming books a money-in customer-payment cash transaction with an automatic note
- [ ] The statement and balance refresh after settlement, and the payment shows as an entry
- [ ] Validation: zero/negative/over-amount handling is defined and enforced
