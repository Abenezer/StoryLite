# Sale void is compensation, not deletion

A voided sale stays in the database, marked voided, with compensating stock movements and
returned cost layers; no new refNo is consumed by the void. Deleting the sale row would
destroy the audit trail and misalign the per-device reference sequence, so compensation was
chosen over deletion. Voided sales remain visible (struck through) in the history.
