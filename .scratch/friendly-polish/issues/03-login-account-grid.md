# 03 — Login: account grid instead of dropdown

**What to build:** When more than one account exists, replace the single-user dropdown on the login screen with a Netflix-style grid of account tiles — each tile shows an initial-based avatar and the user's name. Tapping a tile selects that account and reveals the PIN field. The single-user case keeps today's plain-name layout.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] Multiple accounts render as a tappable grid of tiles (avatar + name), not a dropdown
- [ ] Tapping a tile selects the account, clears any PIN, and lets the user type their PIN and unlock
- [ ] The grid fits mobile and desktop widths (responsive wrap, not a fixed-size overflow)
- [ ] The single-account layout is unchanged
