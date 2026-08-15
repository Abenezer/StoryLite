# 01 — PDF generation + save/share foundation

**What to build:** Research and add the efficient Flutter approach for generating and sharing PDFs (the `pdf` and `printing` packages are the standard — `printing` triggers the system share sheet on mobile and the native print/save dialog on desktop and web). Provide a reusable utility that builds a PDF document from a simple data model (header lines, a table of line items, totals/footer) and hands it to the platform — share on mobile, save dialog on desktop/web. The utility must be generic enough for both customer statements and sale receipts.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] `pdf` and `printing` (or an equivalent researched choice) are added to `pubspec.yaml` via `flutter pub add`
- [ ] A shared utility exists that renders a document (title, table, footer) to a PDF and triggers share on mobile / save dialog on desktop and web
- [ ] A throwaway entry point proves the document renders and shares/saves on the target platforms
- [ ] The utility's API is reused by the customer-statement Share PDF and sale-receipt Share Receipt tickets without duplication
