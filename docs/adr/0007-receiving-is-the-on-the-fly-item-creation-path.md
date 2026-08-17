# Receiving is the on-the-fly item creation path

When a received item doesn't exist yet, the receiving transaction creates it with a
selling price of 0, which is a legitimate state surfaced as a dashboard alert rather than an
error; the owner sets the selling price later. Creating items inside receiving keeps the
counter flow uninterrupted, at the cost of occasionally creating items the owner then has
to price.
