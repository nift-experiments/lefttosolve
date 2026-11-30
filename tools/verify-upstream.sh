#!/usr/bin/env bash
# Run the pinned Vinext build and a local-only D1 smoke test.
set -euo pipefail
if [[ $# != 1 ]]; then
  echo "Usage: $0 /path/to/pinned/upstream" >&2
  exit 2
fi
cd "$1"
expected=3edb0ca6cbccedacb2d75369a9ff1c2865b32340
if [[ $(git rev-parse HEAD) != "$expected" ]]; then
  echo "Expected upstream commit $expected" >&2
  exit 2
fi
if [[ $(node --version) != v24.22.0 ]]; then
  echo "This baseline uses Node v24.22.0" >&2
  exit 2
fi
port=${LEFTTOSOLVE_PORT:-3123}
if [[ ! $port =~ ^[0-9]+$ ]] || (( 10#$port < 1024 || 10#$port > 65535 )); then
  echo "Set LEFTTOSOLVE_PORT to an unprivileged TCP port" >&2
  exit 2
fi
base="http://127.0.0.1:$port"
scratch=$(mktemp -d)
pid=
cleanup() {
  if [[ -n $pid ]]; then kill "$pid" 2>/dev/null || true; fi
  rm -rf -- "$scratch"
}
trap cleanup EXIT
mkdir "$scratch/home"
local_env=(env -i "PATH=$PATH" "HOME=$scratch/home")
"${local_env[@]}" npm ci --no-audit --no-fund
"${local_env[@]}" npm run build:vinext
node - <<'JS'
const { rows } = require('./data/gen/cards.json');
const distinct = new Set(rows.map(row => row[0])).size;
if (rows.length !== 62636 || distinct !== rows.length) {
  throw new Error(`Unexpected catalogue: ${rows.length} rows, ${distinct} distinct IDs`);
}
console.log(`Verified catalogue: ${distinct} distinct IDs`);
JS
"${local_env[@]}" node_modules/.bin/vite preview --host 127.0.0.1 --port "$port" --strictPort &
pid=$!
ready=false
for ((i=0; i<30; i++)); do
  kill -0 "$pid"
  if curl --max-time 2 -fsS "$base/cdn-cgi/local/explorer/api/d1/database" >/dev/null 2>&1; then
    ready=true
    break
  fi
  sleep 1
done
if [[ $ready != true ]]; then
  echo "Local Worker never exposed its D1 explorer" >&2
  exit 1
fi
"${local_env[@]}" node scripts/seed_d1.mjs --local "$base"
"${local_env[@]}" node scripts/seed_d1.mjs --local "$base" --part mo
for route in / /p/ComplexityTheory.NP_ne_coNP /p/mo-64146 /p/ComplexityTheory.NP_ne_coNP/agent.txt /api/problems/ComplexityTheory.NP_ne_coNP; do
  curl --max-time 30 -fsS "$base$route" -o "$scratch/response"
  test -s "$scratch/response"
  printf 'PASS %s (%s bytes)\n' "$route" "$(wc -c <"$scratch/response")"
done
