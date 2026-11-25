#!/usr/bin/env bash
# roc-postgres-wire on a PostgreSQL server (05 §15 Phase 10): the driver's
# own checks (tests/driver.roc: authentication, values, errors, the busy
# guard) and the package's differential suite through the driver
# (tests/differential.py, engine `pgwire`, over tests/expected/differential.jsonl).
# Usage: ROC=/path/to/roc postgres-wire/scripts/engines.sh
#   PGHOST, PGPORT, PGUSER, PGPASSWORD: the server; PG_AUTH=0 skips the
#   authentication checks (they need the pg_hba.conf lines of
#   scripts/pg15_local.sh auth).
# Each build and run is capped (scripts/capped.sh).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$HERE/../scripts/env.sh"
out="$REPO/.tmp/pgwire"
mkdir -p "$out"
cd "$HERE"
for app in driver differential; do
	roc_capped build "tests/$app.roc" --output="$out/$app" >"$out/$app.build.log" 2>&1 || {
		cat "$out/$app.build.log"
		exit 1
	}
done
"$CAPPED" 4G 300 "$out/driver"
cd "$REPO"
"$CAPPED" 4G 600 python3 -I tests/differential.py tests/expected/differential.jsonl pgwire "$out/differential"
