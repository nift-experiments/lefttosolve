# EXTERNAL-INPUTS.md

A pinned Git SHA does not necessarily define the complete production input
set. Inventory inputs that can move independently of Git or the toolchain.

Only fill in rows that apply; this is a checklist, not bureaucracy.

## Inventory

For each relevant input record: source URL/system; version/revision; captured
body/hash; capture date; deterministic (yes/no/unknown); can move independently
of Git SHA (yes/no); credentials required; cache boundary; must be frozen for
parity (yes/no).

| Input | Source | Version/revision | Captured hash | Date | Deterministic | Moves w/o Git | Creds | Cache boundary | Freeze |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | | | | | | | |

## Categories to consider

- network-fetched inputs;
- registry-derived inputs;
- generated API/reference data;
- environment-derived inputs;
- tool-version-derived inputs;
- search/index inputs;
- other generated publication inputs.

## Left to Solve input boundaries

- Build Lean statement metadata and catalogue artifacts from the pinned Git checkout.
- Populate only local D1 with the generated SQL. Leave production D1 and KV untouched.
- Separate public snapshot parity from Supabase-backed live desk, auth, events
  and mutation parity. Use read-only fixtures for the latter until verified.
- Preserve the source and licence carried by each problem. The NOTICE reserves
  rights for quoted third-party descriptions and sponsor marks. Verify the
  publication basis by source before shipping a mirrored corpus.
- Record the Node distribution, npm version, lockfile, Nift release checksum,
  and local service configuration used for the reproducible baseline.
