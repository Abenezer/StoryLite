# Import may renumber the device identity; Restore may not

A store's data can move to a new device while the old one keeps trading (desktop →
mobile). The data sets never sync (ADR-0001), but document references circulate in the
real world — paper receipts, quoted refNos — so they must stay unique across devices
(ADR-0003). We decided that Import, at both doors, offers confirm-or-renumber of the
incoming device identity: the owner either adopts the snapshot's identity or takes a new
one. A renumbered identity must be unused in the incoming data — checked against the
incoming database's per-device sequence table, the one authority on every device that
ever minted a reference (simplest sufficient check; the dialog suggests max + 1 and
refuses taken ids). The sequence restarts at 1 under the new id and history keeps the
old one. Restore adopts the identity wholesale and unchanged — it is rollback on the
same machine, not a transfer.
