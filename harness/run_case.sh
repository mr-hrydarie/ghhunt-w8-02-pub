#!/usr/bin/env bash
# Synthetic canary only.
# usage: run_case.sh <label> <port> <status> <token-kind> <token> [extra npm args...]
set -u
LABEL="$1"; PORT="$2"; STATUS="$3"; KIND="$4"; TOKEN="$5"; shift 5
NODE="${NODE_BIN:-$(command -v node)}"
NPM="${NPM_BIN:-$(command -v npm)}"
echo "node=$NODE ($($NODE --version))"
echo "npm=$NPM ($($NODE "$NPM" --version 2>/dev/null | tail -1))"
ROOT="${RUNNER_TEMP:-/tmp}/w8-02"
D="$ROOT/$LABEL"
rm -rf "$D"; mkdir -p "$D/home" "$D/work" "$ROOT/outlogs"
printf 'registry=http://127.0.0.1:%s/\n//127.0.0.1:%s/:_authToken=%s\nfund=false\nupdate-notifier=false\naudit=false\n' "$PORT" "$PORT" "$TOKEN" > "$D/home/.npmrc"
chmod 600 "$D/home/.npmrc"
python3 "$(dirname "$0")/server.py" "$PORT" "$STATUS" "$D/server.log" &
SRV=$!
sleep 0.3
echo "=== CASE $LABEL (token_kind=$KIND status=$STATUS port=$PORT) ==="
echo "CMD: HOME=$D/home $NPM logout --cache=$D/cache $*"
echo "--- .npmrc perms:"
stat -c '%a %A %n' "$D/home/.npmrc"
( umask 022; cd "$D/work"; HOME="$D/home" "$NODE" "$NPM" logout --cache="$D/cache" "$@" >"$D/stdout.txt" 2>"$D/stderr.txt"; echo $? > "$D/exit.txt" )
kill $SRV 2>/dev/null; wait $SRV 2>/dev/null
echo "EXIT_CODE=$(cat "$D/exit.txt")"
echo "--- stdout:"
cat "$D/stdout.txt"
echo "--- stderr:"
cat "$D/stderr.txt"
echo "--- server log:"
cat "$D/server.log" 2>/dev/null
echo "--- debug logs (stat):"
find "$D" -name '*debug-*.log' -print0 2>/dev/null | xargs -0 -r stat -c '%a %A %n'
echo "--- debug log token match count (grep -c -F):"
find "$D" -name '*debug-*.log' -print0 2>/dev/null | xargs -0 -r grep -c -F "$TOKEN" || echo "NO_DEBUG_LOG_OR_NO_MATCH"
if [ "$KIND" = "literal" ]; then
  echo "--- debug log lines containing token (literal only):"
  find "$D" -name '*debug-*.log' -print0 2>/dev/null | xargs -0 -r grep -n -F "$TOKEN" || echo "NO_MATCH_EXIT=$?"
fi
find "$D" -name '*debug-*.log' -print0 2>/dev/null | while IFS= read -r -d '' f; do cp "$f" "$ROOT/outlogs/${LABEL}__$(basename "$f")"; done
echo "--- artifact log files copied:"
ls -l "$ROOT/outlogs" 2>/dev/null
echo "=== END CASE $LABEL ==="
