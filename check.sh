#!/usr/bin/env bash
# Every gate. Needs only `ayize`; the parity gate also needs python3 and the Rust
# reference, built in a checkout of ngolacloud/seiva:
#   cargo build --release -p shop-api
#   RUST=<seiva>/target/release/shop-api ./check.sh
# and the PostgreSQL ones need `psql` and a database they may EMPTY:
#   TEST_DATABASE_URL=postgres://user@host/ondjango_test ./check.sh
# `versions.env` says which commit of Seiva and which Ayize.
set -euo pipefail
cd "$(dirname "$0")"
AYIZE=${AYIZE:-ayize}
[ -z "${RUST:-}" ] || RUST=$(cd "$(dirname "$RUST")" && pwd)/$(basename "$RUST")

. ./versions.env
echo "-- versions"; "$AYIZE" run versions.az
[ "$("$AYIZE" --version)" = "ayize $AYIZE_VERSION" ] || { echo "FAIL $("$AYIZE" --version) is installed; versions.env asks for $AYIZE_VERSION"; exit 1; }
# A build of Ayize's `main` gives the number of the last release: only the hash tells them apart.
case "$(shasum -a 256 < "$(command -v "$AYIZE")")" in
  "$AYIZE_SHA256 "* | "$AYIZE_SHA256_MACOS "*) ;;
  *) echo "WARNING: this ayize is not the published $AYIZE_VERSION, so do not record its measurements" ;;
esac

echo "-- check"
for p in pkgs/* shop/* examples/* apps/*; do
  # `ayize test` does not resolve transitive packages from the manifest, so each package
  # needs its own ayize_modules; `ayize check` reads one file, not its imports.
  (cd "$p" && "$AYIZE" update >/dev/null && for f in src/*.az; do "$AYIZE" check "$f"; done)
done
echo "-- layers"; "$AYIZE" run lint.az
echo "-- decisions"; "$AYIZE" run adr.az
echo "-- tests"; (cd apps/shop_api && env -u TEST_DATABASE_URL "$AYIZE" test src/shop_test.az)
echo "-- a module in one package, run and built"
(cd apps/bookmarks_demo && "$AYIZE" test src/bookmarks_test.az && "$AYIZE" build >/dev/null)
[ "$(cd "$(mktemp -d)" && "$OLDPWD/apps/bookmarks_demo/build/bookmarks_demo")" = '201 200 ["Ayize"]' ] || { echo "FAIL the built bookmarks_demo does not answer"; exit 1; }

echo "-- development token"; AYIZE="$AYIZE" python3 dev_e2e.py

# A fresh schema in the database of TEST_DATABASE_URL. It is EMPTIED, so its name must
# end in `_test`.
fresh_database() {
  psql "$TEST_DATABASE_URL" -v ON_ERROR_STOP=1 -q1 \
    -c 'SET client_min_messages = warning; DROP SCHEMA IF EXISTS ondjango CASCADE' \
    $(printf -- '-f %s ' pkgs/ondjango_postgres/migrations/*.sql)
}
if [ -n "${TEST_DATABASE_URL:-}" ]; then
  name=${TEST_DATABASE_URL%%\?*}
  [[ $name == *_test ]] || { echo "TEST_DATABASE_URL: the database name must end in _test"; exit 1; }
  echo "-- tests, over PostgreSQL"; fresh_database
  (cd apps/shop_api && TEST_DATABASE_URL="$TEST_DATABASE_URL" "$AYIZE" test src/shop_test.az)
  echo "-- two replicas over PostgreSQL"; fresh_database
  DATABASE_URL="$TEST_DATABASE_URL" python3 apps/shop_api/postgres_e2e.py "$AYIZE"
else
  echo "-- PostgreSQL: SKIPPED (set TEST_DATABASE_URL=<a database this may empty>)"
fi

if [ -z "${RUST:-}" ]; then echo "-- parity: SKIPPED (set RUST=<shop-api binary>)"; exit 0; fi
r=127.0.0.1:8191 a=127.0.0.1:8192 pids=
trap 'kill $pids 2>/dev/null || true' EXIT
parity() { # [DATABASE_URL=…]
  for addr in $r $a; do
    ! curl -s -o /dev/null "http://$addr/" || { echo "$addr is already in use"; exit 1; }
  done
  SHOP_API_ADDR=$r "$RUST" 2>/dev/null & pids="$!"
  (cd apps/shop_api && exec env "$@" ONDJANGO_TOKENS="$(cat test_tokens.json)" ONDJANGO_CHECK_ANSWERS=on ONDJANGO_SHUTDOWN_DRAIN_SECS=0 SHOP_API_RELAY=off SHOP_API_ADDR=$a "$AYIZE" run) & pids="$pids $!"
  for addr in $r $a; do
    for _ in $(seq 100); do curl -fs "http://$addr/health/live" >/dev/null && break; sleep 0.05; done
  done
  python3 parity/check.py "http://$r" "http://$a" "$SEIVA_VERSION" "$ONDJANGO_VERSION"
  kill $pids; wait $pids 2>/dev/null || true; pids=
}
echo "-- parity"; parity -u DATABASE_URL
if [ -n "${TEST_DATABASE_URL:-}" ]; then
  echo "-- parity, over PostgreSQL"; fresh_database; parity DATABASE_URL="$TEST_DATABASE_URL"
fi
