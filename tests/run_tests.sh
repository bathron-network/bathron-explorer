#!/bin/bash
# BATHRON explorer — configuration & anti-secret test suite.
# Requires: php-cli. Run from anywhere: tests/run_tests.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FAIL=0
ok()   { echo "  ok  - $1"; }
bad()  { echo "  FAIL- $1"; FAIL=1; }

command -v php >/dev/null || { echo "php-cli required"; exit 2; }

echo "== lint =="
for f in "$ROOT"/public/index.php "$ROOT"/src/*.php "$ROOT"/tracker/*.php; do
  php -l "$f" >/dev/null 2>&1 && ok "php -l $(basename "$f")" || bad "php -l $(basename "$f")"
done

echo "== fail-closed (no credentials) =="
OUT=$(BATHRON_RPC_CONFIG_FILE=/nonexistent-bathron-test php "$ROOT/public/index.php" 2>/dev/null)
echo "$OUT" | grep -q "temporarily unavailable" && ok "maintenance page served" || bad "maintenance page missing"
echo "$OUT" | grep -qiE "rpc_user|rpc_pass|password|27175|stack trace" && bad "leak in error output" || ok "no connection detail leaked"

echo "== config parsing (fixture) =="
FIX="$(mktemp)"; trap 'rm -f "$FIX"' EXIT
printf 'BATHRON_RPC_USER=u1\nBATHRON_RPC_PASS=legacy-alias-pw\nBATHRON_RPC_PORT=12345\n# comment\n' > "$FIX"
R=$(BATHRON_RPC_CONFIG_FILE="$FIX" php -r "require '$ROOT/src/config.php'; \$c=bathron_rpc_config(); echo \$c===false?'FALSE':\$c['user'].'|'.\$c['pass'].'|'.\$c['port'];")
[ "$R" = "u1|legacy-alias-pw|12345" ] && ok "env-file parse + PASS alias" || bad "config parse ($R)"
R2=$(BATHRON_RPC_CONFIG_FILE=/nonexistent php -r "require '$ROOT/src/config.php'; var_export(bathron_rpc_config());")
[ "$R2" = "false" ] && ok "missing config -> false (fail-closed)" || bad "missing config returned $R2"

echo "== anti-secret / anti-server-path guards =="
G() { # pattern, label
  if grep -rInE "$1" "$ROOT" --include='*.php' --include='*.md' --include='*.example' --include='*.service' \
        | grep -v "tests/run_tests.sh" | grep -vE "REPLACE_WITH|BATHRON_RPC_(USER|PASSWORD|PASS|HOST|PORT)=$|example" ; then
    bad "$2"
  else
    ok "$2"
  fi
}
G "rpcpassword=[A-Za-z0-9]" "no literal rpcpassword"
G "RPC_PASS(WORD)? *= *'[^']" "no literal RPC password constant"
G "/home/[a-z]" "no /home/... server paths"
G "testnet5" "no hardcoded testnet5 datadir"
G "(^|[^0-9.])([0-9]{1,2}|1[013-9][0-9]|12[0-689]|2[0-9]{2})(\.[0-9]{1,3}){3}" "no non-loopback IPv4 address"

echo "== no generated data tracked =="
if [ -d "$ROOT/.git" ]; then
  T=$(git -C "$ROOT" ls-files | grep -E "explorer-state/|genesis_burns.json|\.log$|backups/|\.env$" || true)
  [ -z "$T" ] && ok "git tracks no generated/secret files" || { echo "$T"; bad "generated/secret files tracked"; }
else
  ok "(no .git yet — skipped)"
fi

echo
[ "$FAIL" = 0 ] && echo "ALL TESTS PASS" || echo "TESTS FAILED"
exit $FAIL
