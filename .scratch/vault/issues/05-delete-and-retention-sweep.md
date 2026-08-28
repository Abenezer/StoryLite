# 05 — Delete + retention sweep (keep 20 auto)

**What to build:** vault hygiene: a **Delete** action on Backup Details (owner decides,
with confirm) for any snapshot, and an automatic retention sweep after every capture —
when **auto snapshots** exceed 20, the oldest is evicted; manual snapshots are never
auto-deleted; safety snapshots count as auto.

**Blocked by:** 04.

**Status:** ready-for-agent

- [ ] Delete removes the snapshot's file from the vault and refreshes Version History
- [ ] Sweeping after capture keeps the 20 newest auto snapshots and evicts the oldest
      first; manual snapshots are untouched regardless of age
- [ ] Tests cover eviction order, the manual-never-evicted rule, and safety snapshots
      counting toward the cap
