# lefttosolve

Keep Vinext, React, TypeScript and the Worker for dynamic pages and APIs. Prove a Nift-owned static publication surface before broader migration.

See [upstream provenance](UPSTREAM.md), [migration instructions](MIGRATION.md) and [current status](investigation/STATUS.md).

## Hybrid production-build experiment

After installing the upstream dependencies in a disposable checkout of the
recorded commit, run `NIFT=/path/to/nift tools/build-hybrid.sh /path/to/upstream`.
Use Nift 4.13.0 and a supported Node 24 runtime. The build moves
`/robots.txt` from the framework metadata route to a Nift-generated
Cloudflare static asset. Vinext still builds the Worker, application routes
and React client bundles. The script restores the two modified upstream
source files on exit and leaves the generated build artifacts in the checkout.
