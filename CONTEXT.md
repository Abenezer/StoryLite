# StoryLite

Offline-first store management app for small retail businesses. One context: the shop's
catalogue, the stock it holds, the documents that move stock (receiving, sales,
adjustments), and the parties those documents touch (supplier, customer).

## Language

### Catalogue

**Product**:
Something the store buys and sells, with a cost price, a selling price, and a unit of
measure. Products can be made inactive.

**Category**:
An optional grouping of products.

**Unit of measure**:
The unit products are counted in (piece, kg, litre), which may allow decimals.
_Avoid_: unit (when meaning a quantity, or per-unit money)

**Selling price**:
The price a product is sold at. Zero is a legitimate state on newly created products and
drives a dashboard alert.

**On-the-fly product creation**:
Creating a product during receiving when the received product doesn't exist yet. Its selling
price starts at 0 until the owner sets it.

### Money

**Birr (ETB)**:
The currency all money is stored and shown in.

**Cost price**:
The per-unit purchase cost kept on the product record, updated to the latest received cost.
A convenience copy — not used for COGS or inventory valuation.
_Avoid_: unit cost (when talking about the product record)

### Cost accounting

**Stock batch**:
A received batch of inventory with an immutable unit cost, an original and a remaining
quantity, and an optional expiry date. COGS and inventory valuation come from batches,
never from a product's cost price.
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
The current on-shelf quantity of a product, derived as the sum of its open batches'
remaining quantities. Changes only through business operations — receiving, sale, sale
void, adjustment.
_Avoid_: inventory (when meaning a quantity)

**Quantity on hand**:
see On hand.

**Expiry date**:
The date a batch's goods are no longer saleable, captured per batch during receiving when
the product tracks expiry. A sale consuming an expired batch completes but surfaces a
warning naming the product.

**hasExpiryDate**:
The product flag that turns the receiving expiry prompt on. When set, sales consume the
product FEFO (soonest expiry first, untracked batches last). Defaults to false.

### Documents

**Receiving**:
The inbound-stock transaction: goods arrive, stock increases, and a stock batch opens.
_Avoid_: receipt, purchase order

**Sale**:
A sales transaction with one or more line items; deducts stock and consumes stock batches.

**Line item**:
A single product line on a document (sale or receiving), snapshotting the product's name,
price, unit, and cost at the time the document was made.
_Avoid_: item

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

### People and devices

**Owner**:
The store-owner role: full control, including settings and user management.

**Operator**:
A staff role: runs daily operations (sales, receiving, adjustments) but cannot manage
settings or users.

**Device**:
An installation of the app on a physical machine. Each device mints its own document
references from a per-device sequence, so references are unique across devices.

### Audit

**Audit log**:
The outbox in its record-keeping role: every business operation writes an in-transaction
event carrying who did it, on which device, and what changed. Events are never deleted; a
future sync marks them processed.
_Avoid_: activity log (the owner screen), history

**createdBy**:
The creator stamp on a record — the user id and a name snapshot of the actor who created
it. Nullable: null means a seed or system row. Not carried on child rows, whose actor
derives from the parent document.

**Activity log**:
The owner-only screen that reads the outbox and lists audit events chronologically.
_Avoid_: audit log (the record itself)
