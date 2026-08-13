# Batches are the cost authority

COGS and inventory valuation are computed from stock batches — received stock tracked per
batch with an immutable unit cost and a remaining quantity — never from a product's cost
price. The product keeps a `costPrice` convenience copy (updated to each latest received
cost) for display and defaults, but it is not used for accounting.

Consumption follows FIFO (oldest received batch first); products with `hasExpiryDate` are
consumed FEFO instead — soonest expiry first, batches without an expiry date last. On-hand
quantity is always derived from the sum of each product's batch `remainingQuantity`; it is
never stored.

Do not mutate batch state or read Product prices for cost purposes outside
`StockBatchService` (ADR-0010).
