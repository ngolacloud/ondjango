#!/usr/bin/env bash
# The shop_api on your machine, with a token of your own (ADR 0059).
#   ./dev.sh start    runs the service, which lets that token in
#   ./dev.sh token    prints the token, and nothing else:
#     curl -H "Authorization: Bearer $(./dev.sh token)" http://127.0.0.1:8090/v1/orders
# The token is random, made on first use and kept in `.dev/token`, outside git. Delete the
# file for another. The service gets its SHA-256 only, in the variable any deployment
# uses: it has no development mode.
set -euo pipefail
cd "$(dirname "$0")"
AYIZE=${AYIZE:-ayize}
dir=${ONDJANGO_DEV_DIR:-$PWD/.dev}; file=$dir/token
fail() { echo "dev.sh: $*" >&2; exit 1; }

token() {
  umask 077
  mkdir -p "$dir"
  if [ ! -e "$file" ]; then
    local new; new=$(mktemp "$dir/new.XXXXXX")
    od -An -v -tx1 -N32 /dev/urandom | tr -d ' \n' > "$new"
    # Whoever comes second takes the token of the first.
    ln "$new" "$file" 2>/dev/null || [ -e "$file" ] || fail "cannot write $file"
    rm -f "$new"
  fi
  [ "$(ls -ld "$file" | cut -c5-10)" = "------" ] || fail "others can read $file; delete it for a new one"
  grep -Eqx '[0-9a-f]{64}' "$file" || fail "$file does not hold a token; delete it for a new one"
  cat "$file"
}

case "${1:-}" in
  token)
    [ -z "${ONDJANGO_TOKENS:-}" ] || fail "ONDJANGO_TOKENS is set: the service uses those, not this one"
    token; echo ;;
  start)
    (cd apps/shop_api && "$AYIZE" update >/dev/null)
    if [ -z "${ONDJANGO_TOKENS:-}" ]; then
      mine=$(token)
      sha=$(printf %s "$mine" | shasum -a 256 | cut -c1-64)
      ONDJANGO_TOKENS=$(cd apps/shop_api && DEV_SHA256=$sha "$AYIZE" run src/dev_credentials.az)
      export ONDJANGO_TOKENS
    fi
    export ONDJANGO_CHECK_ANSWERS=${ONDJANGO_CHECK_ANSWERS-on}
    cd apps/shop_api && exec "$AYIZE" run ;;
  *) fail "use: ./dev.sh start | token" ;;
esac
