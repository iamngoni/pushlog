-- Accounts deleted in the last day, and when, in seconds like a token's `iat`.
-- A token is good for an hour. A phone that was still signed in can go on
-- sending that long, and must not bring back what someone had deleted.
CREATE TABLE deleted_accounts (
  uid TEXT PRIMARY KEY,
  deleted_at INTEGER NOT NULL
);
