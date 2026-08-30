# StoryLite

Offline-first store management app for small retail businesses. One context: the shop's
catalogue, the stock it holds, the documents that move stock (receiving, sales,
adjustments), and the parties those documents touch (supplier, customer).

## Language

### Catalogue

**Item**:
Something the store buys and sells, with a cost price, a selling price, and a unit of
measure. Items can be made inactive.

**Category**:
An optional grouping of items.

**Unit of measure**:
The unit items are counted in (piece, kg, litre), which may allow decimals.
_Avoid_: unit (when meaning a quantity, or per-unit money)

**Selling price**:
The price an item is sold at. Zero is a legitimate state on newly created items and
drives a dashboard alert.

**Item description**:
Optional free text on an item — a note about the product, not a line on any document.
Shown on the item form and item list, and searchable. Never carried onto sale or
receiving line items, which snapshot only name, price, unit, and cost.
_Avoid_: note (when meaning the item's description)

**On-the-fly item creation**:
Creating an item during receiving when the received item doesn't exist yet. Its selling
price starts at 0 until the owner sets it.

**CSV item import**:
Bringing items into the catalogue from a spreadsheet in one atomic batch. Rows are matched
to existing items by normalized name (lowercase, whitespace stripped): a row with no match
creates an item, a matching row updates it. Categories and units the import references but
doesn't know are created. Prices are entered in Birr major units and stored in minor units;
an imported initial stock quantity books a stock batch. The whole batch commits or rolls
back as one transaction, and every created or updated item writes its own outbox event.
_Avoid_: bulk create, import (without the CSV qualifier)

### Money

**Birr (ETB)**:
The currency all money is stored and shown in.

**Cost price**:
The per-unit purchase cost kept on the item record, updated to the latest received cost.
A convenience copy — not used for COGS or inventory valuation.
_Avoid_: unit cost (when talking about the item record)

**Payment method**:
Whether a sale settles the drawer (`cash`) or defers it as a customer obligation
(`credit`). A cash sale books a cash receipt; a credit sale books no cash row and instead
adds to the customer's credit balance.

**Cash transaction**:
One append-only movement in the cash ledger — a direction (`in` or `out`), a positive
amount, a type, and the sale or party it touches. Written only through `CashService`.
_Avoid_: cash movement, entry (when meaning the ledger row)

**Credit balance**:
A customer's outstanding obligation, always derived as `Σ active credit sales − Σ customer
payments + Σ manual refunds`. Never stored.

**Expected cash**:
What the ledger says the drawer should hold: the net flow (`in − out`) over a count
window — from the previous cash count's date (or the store's first movement) up to the
current count.

**Cash count**:
An informative snapshot of the drawer: expected cash, physically counted cash, and their
difference. A count never writes a ledger row; reconciling a difference is a deliberate,
explanatory owner movement.

**Stock count**:
An informative reconciliation of on hand against a physical count: it captures each
item's system quantity, records what was physically counted, and applies every
difference as a signed stock adjustment in one transaction.

**Drawer balance**:
The derived net of the cash ledger (`Σ in − Σ out`). The authority on how much cash the
store holds.

### Cost accounting

**Stock batch**:
A received batch of inventory with an immutable unit cost, an original and a remaining
quantity, and an optional expiry date. COGS and inventory valuation come from batches,
never from an item's cost price.
_Avoid_: cost layer, lot

**Unit cost**:
The per-unit cost of a stock batch. The authority for COGS and inventory value.
_Avoid_: cost price (when talking about batches)

**COGS**:
Cost of goods sold — the per-line cost of a sale, derived from the batches a sale consumes.

### Stock

**Stock batch**:
see Cost accounting.

**On hand**:
The current on-shelf quantity of an item, derived as the sum of its open batches'
remaining quantities. Changes only through business operations — receiving, sale, sale
void, adjustment.
_Avoid_: inventory (when meaning a quantity)

**Quantity on hand**:
see On hand.

**Stock movement**:
One append-only per-item ledger row recording a signed quantity change and its type —
receiving, sale, sale void, or adjustment — written in the same transaction as the
operation that changed stock.
_Avoid_: movement row, stock entry

**Stock period**:
The time range a stock card's movement figures cover — since the last applied stock
count, today, this week, this month, or a custom range. The on-hand balance is always
current; only the movement figures are windowed.

**Expiry date**:
The date a batch's goods are no longer saleable, captured per batch during receiving when
the item tracks expiry. A sale consuming an expired batch completes but surfaces a
warning naming the item.

**hasExpiryDate**:
The item flag that turns the receiving expiry prompt on. When set, sales consume the
item FEFO (soonest expiry first, untracked batches last). Defaults to false.

### Documents

**Receiving**:
The inbound-stock transaction: goods arrive, stock increases, and a stock batch opens.
_Avoid_: receipt, purchase order

**Sale**:
A sales transaction with one or more line items; deducts stock and consumes stock batches.

**Cart**:
The in-progress collection of sale line items being assembled before a sale is posted.
Not a document: completing it posts the Sale and empties it.
_Avoid_: basket, checkout

**Receiving session**:
The in-progress collection of goods staged for a Receiving — quantities, unit costs, and
expiry dates not yet posted. Not a document: posting it creates the Receiving.
_Avoid_: cart (when staging inbound goods)

**Line item**:
A single item line on a document (sale or receiving), snapshotting the item's name,
price, unit, and cost at the time the document was made.
_Avoid_: item (when meaning a line on a document — use "line item")

**Price override**:
A line item's unit price set away from the item's selling price at sale time. Permitted
only when the item allows it, and it changes that line alone — never the selling price.
_Avoid_: price adjustment, adjust (when meaning a price change)

**Sale void**:
Rendering a sale inactive by compensation rather than deletion: stock is restored to
exactly the batches the sale consumed and the sale's COGS is returned. No new document
reference is consumed.

**Adjustment**:
A manual stock change, signed (up or down). An upward adjustment opens a stock batch; a
downward one consumes batches.
_Avoid_: stock-in, stock-out

**refNo**:
The human-readable identifier of a document, e.g. `SALE-1-42`, minted per device and per
document type.
_Avoid_: reference number, transaction id

**Reference number**:
An external number attached to a document by the counterparty; not part of the system's own
numbering.

### Parties

**Supplier**:
The party a receiving comes from. Identified by name only in V1.

**Customer**:
The party a sale is made to. Identified by name only in V1.

### Store

**Store type**:
The kind of business a store is — a fixed, closed list of codes (`shop`, `boutique`,
`construction_supply`, `hardware_store`, `stationery`, `grocery`, `pharmacy`,
`electronics`, `restaurant_cafe`, `other`), informational in V1 and localized for display.
Captured at onboarding; `null` for imported or restored stores.
_Avoid_: business type, category (when meaning a store kind)

### People and devices

**Owner**:
The store-owner role: full control, including settings and user management.

**Operator**:
A staff role: runs daily operations (sales, receiving, adjustments) but cannot manage
settings or users.

**Device**:
An installation of the app on a physical machine. Each device mints its own document
references from a per-device sequence, so references are unique across devices. A device
identity travels with its data set and can be renumbered on import.

**Owner phone**:
The owner's phone number, normalized to E.164 Ethiopian format and verified once at
onboarding. Only the owner has one; presence implies verification. Shown read-only in
settings.
_Avoid_: phone number, contact number

**Phone verification**:
Proving, once during onboarding, that the owner controls the given phone number — a
one-time code sent by the catch OTP service over SMS. A gate on the new-store path, not a
login credential: after onboarding, login is PIN-only and the phone is never contacted
again.
_Avoid_: OTP (when meaning the concept), two-factor verification

### Audit

**Audit log**:
The outbox in its record-keeping role: every business operation writes an in-transaction
event carrying who did it, on which device, and what changed. Events are never deleted by
any business operation; a future sync marks them processed. A Data Vault restore is the
one thing that can rewind the trail — it replaces the whole database.
_Avoid_: activity log (the owner screen), history

**createdBy**:
The creator stamp on a record — the user id and a name snapshot of the actor who created
it. Nullable: null means a seed or system row. Not carried on child rows, whose actor
derives from the parent document.

**Activity log**:
The owner-only screen that reads the outbox and lists audit events chronologically.
_Avoid_: audit log (the record itself)

### Data vault

**Data Vault**:
The owner-only feature that stores snapshots of the whole database and restores them —
rollback, disaster recovery, and device transfer without any cloud.
_Avoid_: backup (when naming the feature)

**Snapshot**:
A point-in-time copy of the entire database held in the vault — data, users, device
identity, and audit trail together. Created manually or automatically.
_Avoid_: backup (when meaning the stored copy)

**Manual snapshot**:
A snapshot the owner creates deliberately, with an optional note. Never deleted
automatically.

**Auto snapshot**:
A snapshot created automatically before a risky operation — database migration, restore,
import, CSV item import. Capped at 20; the oldest is evicted first.

**Safety snapshot**:
An auto snapshot of the current state taken immediately before a restore or import, so
every restore can itself be undone.

**Backup file**:
A snapshot exported from the vault as a self-describing `.storylite` file — a full SQLite
database — for sharing, transfer, or safekeeping.
_Avoid_: dump, snapshot (when meaning the file)

**Export**:
Writing a snapshot out of the vault as a backup file.

**Import**:
Bringing a backup file into the vault and making it the active database — the
device-transfer path. Opened at two doors: the vault screen (owner session required) and
the onboarding screen (no session yet — gated by a PIN challenge). The importer confirms
or renumbers the incoming device identity; a renumbered identity mints document
references afresh from 1, and history keeps the old identity. Distinct from restore:
import starts from a file outside the vault.
_Avoid_: restore, open (when meaning import)

**Restore**:
Replacing the active database with a selected snapshot, after taking a safety snapshot.
The app adopts the snapshot's store, users, device identity, refNo sequences, and audit
trail wholesale, and requires a fresh login. Distinct from import: the device identity
is adopted unchanged. Snapshots whose schema version differs from the running app's are
refused in either direction.
_Avoid_: rollback, undo

**PIN challenge**:
Proving the owner PIN of the incoming backup file before an onboarding-door import is
accepted — the credential when no session exists. A gate, not a login: after import the
app still requires a fresh login.
_Avoid_: login, password prompt
