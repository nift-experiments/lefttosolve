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
