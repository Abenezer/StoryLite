# Receiving is the on-the-fly product creation path

When a received product doesn't exist yet, the receiving transaction creates it with a
selling price of 0, which is a legitimate state surfaced as a dashboard alert rather than an
error; the owner sets the selling price later. Creating products inside receiving keeps the
counter flow uninterrupted, at the cost of occasionally creating products the owner then has
to price.
