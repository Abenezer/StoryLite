# FIFO cost layers are the cost authority

COGS and inventory valuation are computed from FIFO cost layers — batches of received stock
with an immutable unit cost — never from a product's cost price. The product keeps a
`costPrice` convenience copy (updated to each latest received cost) for display and defaults,
but it is not used for accounting. Layers were backfilled from stock × cost price in the v2
migration (`migration_v2` sentinel) so history is continuous. Do not mutate layer state or
read Product prices for cost purposes outside `CostLayerService`.
