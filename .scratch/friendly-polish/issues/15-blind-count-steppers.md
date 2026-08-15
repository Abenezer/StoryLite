# 15 — Blind count: +/- steppers

**What to build:** On the blind-count screen each row currently only has a text field. Add − and + stepper buttons beside the input so counters can tap to increment/decrement the counted quantity without typing. Manual text entry still works and both paths update the same value.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] Each blind-count row has working − and + buttons beside the text field
- [ ] Stepping updates the field's value and the saved counted quantity; typing still works
- [ ] Values can't go below zero; fractional stepping follows the unit's precision (whole steps)
