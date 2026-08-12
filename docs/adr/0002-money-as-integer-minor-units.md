# Money as integer minor units

All money is stored as an `int` in Birr × 100 (santim) and converted to display form only at
the UI boundary. Quantities are stored as doubles, because products can be sold by weight
(e.g. 1.5 kg). Mixing integer money with fractional quantity avoids float rounding errors in
monetary arithmetic, at the price of explicit conversion whenever money crosses the UI edge.
