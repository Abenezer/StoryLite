# 08 — Customer statement: Share PDF

**What to build:** Replace the "Export as text" action on the customer statement with a **Share PDF** action. It renders the full statement (customer name, entries with dates/references/amounts, running balance) as a PDF using the foundation ticket, then shares it via the system share sheet on mobile and opens the save/print dialog on desktop and web. The copy-as-text dialog is removed.

**Blocked by:** 01 — PDF foundation

**Status:** ready-for-agent

- [ ] "Share PDF" replaces "Export as text" and the copy-to-clipboard dialog
- [ ] The generated PDF contains the statement header, every entry, and the closing balance
- [ ] Tapping it shares on mobile and opens the save dialog on desktop/web
