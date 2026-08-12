# UUIDv7 ids and per-device refNos

Every record's primary key is a UUIDv7 text id. Human-facing documents additionally carry a
refNo (`SALE-{deviceId}-{sequence}`) minted from a per-device sequence counter, so references
are readable and unique across devices with no central authority. Two identifiers per
document is the accepted price for combining offline-first uniqueness with human
readability.
