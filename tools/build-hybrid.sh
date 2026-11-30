#!/usr/bin/env bash
set -euo pipefail

# Use a disposable upstream checkout with Node dependencies already installed.
project=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
upstream=$(cd "${1:?provide a disposable upstream checkout}" && pwd)
expected=3edb0ca6cbccedacb2d75369a9ff1c2865b32340
[[ $(git -C "$upstream" rev-parse HEAD) == "$expected" ]]
git -C "$upstream" diff --quiet HEAD -- app/robots.ts cloudflare.config.ts
: "${NIFT:=nift}"
"$NIFT" version | grep -Eq '(^|[^0-9])4\.13\.0([^0-9]|$)'
site=${NEXT_PUBLIC_SITE_URL:-https://lefttosolve.com}
node -e '
  const input = process.argv[1];
  const url = new URL(input);
  if (!["http:", "https:"].includes(url.protocol) || input !== url.origin) {
    throw new Error("NEXT_PUBLIC_SITE_URL must be an HTTP(S) origin without a trailing slash");
  }
' "$site"

stage=$(mktemp -d)
restore=0
cleanup() {
  local failed=0
  if (( restore )); then
    cp "$stage/robots.ts" "$upstream/app/robots.ts" || failed=1
    cp "$stage/cloudflare.config.ts" "$upstream/cloudflare.config.ts" || failed=1
    rm -f -- "$upstream/public/robots.txt" || failed=1
    if (( failed )); then
      printf 'Upstream restoration failed. Copies retained in %s\n' "$stage" >&2
      return 1
    fi
  fi
  rm -rf -- "$stage"
}
trap cleanup EXIT
cp -R "$project/migration/robots/." "$stage/"
sed "s|https://lefttosolve.com|$site|" "$project/migration/robots/content/robots.txt" > "$stage/content/robots.txt"
(cd "$stage" && "$NIFT" build --all)
test -s "$stage/public/robots.txt"

# Move ownership of the route to the static asset layer during the hybrid build.
test ! -e "$upstream/public/robots.txt"
test ! -L "$upstream/public/robots.txt"
cp "$upstream/app/robots.ts" "$stage/robots.ts"
cp "$upstream/cloudflare.config.ts" "$stage/cloudflare.config.ts"
sed 's|runWorkerFirst: \["/\*",|runWorkerFirst: ["/*", "!/robots.txt",|' "$stage/cloudflare.config.ts" > "$stage/hybrid.config.ts"
grep -Fq '"!/robots.txt"' "$stage/hybrid.config.ts"
restore=1
rm -- "$upstream/app/robots.ts"
cp "$stage/hybrid.config.ts" "$upstream/cloudflare.config.ts"
cp "$stage/public/robots.txt" "$upstream/public/robots.txt"
(cd "$upstream" && npm run build:vinext)
