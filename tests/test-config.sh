#!/bin/bash
# fzfw 설정 읽기 시험: FZFW_MAX_DEPTH·FZFW_EXCLUDES·excludes 파일.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

out=$(FZFW_PRINT_CONFIG=1 XDG_CONFIG_HOME="$TMP/none" "$ROOT/fzfw")
grep -qx "max_depth=4" <<<"$out" || fail "default depth"
grep -qx "exclude=node_modules" <<<"$out" || fail "default excludes"

printf '# comment\nref-oss   \n\n  big/data # trailing\n' > "$TMP/excludes"
out=$(FZFW_PRINT_CONFIG=1 FZFW_EXCLUDES_FILE="$TMP/excludes" FZFW_EXCLUDES="a b" FZFW_MAX_DEPTH=2 "$ROOT/fzfw" -d 3 -e c)
grep -qx "max_depth=3" <<<"$out" || fail "-d beats FZFW_MAX_DEPTH"
for p in ref-oss big/data a b c; do grep -qx "exclude=$p" <<<"$out" || fail "missing $p"; done
grep -q "comment" <<<"$out" && fail "comment line read"

out=$(FZFW_PRINT_CONFIG=1 FZFW_MAX_DEPTH=6 XDG_CONFIG_HOME="$TMP/none" "$ROOT/fzfw")
grep -qx "max_depth=6" <<<"$out" || fail "FZFW_MAX_DEPTH"
echo "ok"
