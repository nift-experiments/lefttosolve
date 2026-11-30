# Upstream baseline

Checkout `3edb0ca6cbccedacb2d75369a9ff1c2865b32340` from the [upstream repository](https://github.com/lefttosolve2/open-math-agents).
Both experiments use this revision. The lockfile SHA-256 is `6d54b248b4dcdae52984a37c012010567821c97a03299144beb25d4f6c944305`.

The upstream Vinext build is `npm ci` followed by `npm run build:vinext`.
The script builds Lean statement metadata, builds catalogue artifacts, then
runs Vite. The lockfile pins Vinext 1.4.5, Vite 8.3.8, React 19.3.1, KaTeX
0.16.22 and MiniSearch 7.2.0. The Cloudflare configuration declares a Worker,
static asset bindings, D1 for full detail and search, and KV for shared desk
reads. Live data also uses Supabase. Use local resources and no production keys.
The pinned `cf` package declares Node ^22.23.0, ^24.22.0 or ^26.12.0.

The tracked inputs contain 3,925 catalog problems, 760 extra problems,
22,648 extra2 rows and 35,608 extra3 rows. These are raw input counts.
Catalogue generation applies filtering and reclassification. Neither the raw
counts nor the 60 route source modules establish the number of generated pages.
The problem page returns an empty `generateStaticParams()` array at this pin.
Its details come from D1, so a Worker bundle and a full static catalogue
represent different workloads.

The source route patterns comprise 37 page modules and 23 handlers. Bracketed
segments are parameterized routes. See [route inventory](ROUTES.md).

## Verified catalogue artifacts

The unchanged statement and catalogue generation stages completed locally.
Generated `data/gen/cards.json` contains **62,636 distinct problem IDs**.

| Kind | Cards |
| --- | ---: |
| Open | 21,367 |
| Known | 6,720 |
| Warm-up | 82 |
| Unformalized | 34,467 |

The pipeline reports 24,245 formalized statements. It generates the compact
card index, two D1 SQL files and a map asset. These counts are catalogue
artifacts, rather than a static HTML file count.

The Node 22.22.1 build stops when Cloudflare loads `cloudflare.config.ts`.
Enabling experimental stripping on the system binary also fails because
that binary was built without TypeScript support. The full baseline needs
a supported Node build and an isolated local Worker with the generated D1
fixtures. The developer-machine attempts are diagnostic and excluded from
Linode benchmark results.

## Local Vinext build and seeded Worker smoke

The pinned production build passed under Node v24.22.0 with stock
`npm run build:vinext`. The build requires a loopback listener. Vinext
reported 23 handlers, 16 ISR routes, 5 dynamic routes and 16 routes it
could not classify. There were no HTML files under the build output directory
`dist`. These classifications describe route patterns rather than available IDs.

Local D1 was seeded from both generated SQL files. The homepage, a core
problem page, a MathOverflow problem page, the core agent text route and
the core problem API returned non-empty successful responses on loopback.
Supabase and contribution-signing credentials were absent. The smoke test
did not establish live desk, authentication or mutation parity.

Use `tools/verify-upstream.sh /path/to/disposable/pinned/checkout` to
reproduce the build and smoke checks. It runs the pinned environment
locally. Its output is not a published benchmark.

## Instrumented developer-machine build

GNU `time -v` measured a successful, unchanged production build at the pinned
upstream commit on Node v24.22.0. Dependencies were already installed.

| Command | Wall time | Peak RSS (KiB) |
| --- | ---: | ---: |
| `npm run build:vinext` | 13.21 s | 1,959,600 |
| `node scripts/build_statements.mjs` | 0.50 s | 245,736 |
| `node scripts/build_data.mjs` | 2.42 s | 1,226,000 |
| `vite build` | 8.92 s | 2,471,500 |

The stages were instrumented in a separate sequential run. They are independent
observations and are not summed to reproduce the full run. GNU time's peak RSS
is not simultaneous process-tree memory. See the raw [timing records](evidence/).
These figures are developer diagnostics. The Linode experiment will measure
dependency installation separately and use the same host for all three builds.
