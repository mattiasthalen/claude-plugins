#!/usr/bin/env bash
# The repository's shape: the marketplace, its upstream entries, and the evals' rules.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
failed=0
check() { local name="$1" out; shift
  if out=$("$@" 2>&1); then echo "ok   $name"; else echo "FAIL $name"; echo "$out" | sed 's/^/     /'; failed=1; fi; }
market=.claude-plugin/marketplace.json
listed_unpinned() { jq -e --arg n "$1" '[.plugins[] | select(.name == $n and (.source | type == "object") and (.source.sha == null))] | length == 1' "$market"; }

check "marketplace validates" claude plugin validate --strict .
for p in design implementation mattpocock-skills; do check "$p is listed unpinned" listed_unpinned "$p"; done
check "sdlc is gone" bash -c "test ! -e plugins/sdlc && test ! -e evals/sdlc && ! grep -rqi sdlc .claude-plugin README.md CLAUDE.md evals .github"
check "ablation starts with one run" grep -qE -- "--runs 1\b" evals/README.md
check "a judged line starts with two runs" grep -qE -- "--runs 2\b" evals/README.md
check "CLAUDE.md has no writing-for-agents line" bash -c 'test -f CLAUDE.md && ! grep -q writing-for-agents CLAUDE.md'
exit $failed
