#!/bin/bash
# Serve build/app e roda um script de teste headless. Uso: dev/headless/run.sh navtest.mjs
# Requer: npm run build ; (cd dev/headless && npm i @sparticuz/chromium playwright-core)
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$HERE/../.."
cd "$ROOT/build/app" && python3 -m http.server 8080 >/dev/null 2>&1 & SP=$!; sleep 0.7
cd "$HERE" && mkdir -p shots && timeout ${T:-280} node "$@"; RC=$?; kill $SP 2>/dev/null; exit $RC
