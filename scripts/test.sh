#!/usr/bin/env bash
# The checks of roc-postgres-wire that need no server: format, the package
# and its expects (messages, MD5, SCRAM-SHA-256 with the RFC 7677 vectors),
# the shared session (adapters/postgres, PgSession), the basic-cli adapter
# (PgCli), the basic-webserver adapter (PgServer) and the apps that engines.sh runs.
# Usage: ROC=/path/to/roc postgres-wire/scripts/test.sh
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$HERE/../scripts/env.sh"
cd "$HERE"
find src tests -name '*.roc' -print0 | xargs -0 "$ROC" fmt --check
roc_capped check src/main.roc
roc_capped test src/main.roc
roc_capped check ../adapters/postgres/main.roc
roc_capped test ../adapters/postgres/main.roc
roc_capped check ../adapters/basic-cli/main.roc
roc_capped test ../adapters/basic-cli/main.roc
roc_capped check ../adapters/basic-webserver/main.roc
roc_capped check tests/driver.roc
roc_capped check tests/differential.roc
echo "postgres-wire tests passed"
