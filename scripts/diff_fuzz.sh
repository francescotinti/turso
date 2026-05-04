#!/bin/bash
# diff_fuzz.sh - Bulk differential SQL testing of tursodb vs sqlite3.
#
# Reads SQL queries one-per-line from a corpus file (or stdin) and runs each
# against both engines in :memory: mode. Prints divergences and a final
# pass/fail summary suitable for CI. Built on top of scripts/diff.sh's
# normalization conventions but optimized for batch use:
#
#   - One subprocess per query per engine (no shared state across queries,
#     so failure of one query does not contaminate the next)
#   - Output is normalized via .mode list / --output-mode list
#   - Trailing newline differences are stripped before comparison
#   - Errors from the two engines are compared as opaque single-line strings
#     (their wording differs, so any error-vs-success divergence is real
#     even if both sides errored)
#
# Usage:
#   scripts/diff_fuzz.sh CORPUS_FILE [--quiet]
#   scripts/diff_fuzz.sh - < /path/to/queries.sql      # stdin
#   scripts/diff_fuzz.sh tools/diff_corpus/scalar.sql
#
# Exit code: 0 if all queries match, 1 if any diverge. The summary line is
# always written so this works in CI gating.
#
# Comments in the corpus file: lines starting with # are skipped, blank
# lines are skipped. Multi-line queries are not supported in this version
# (one query per line keeps the runner trivial).

set -u

if [ $# -lt 1 ]; then
    echo "usage: $0 CORPUS_FILE [--quiet]" >&2
    exit 2
fi

CORPUS="$1"
QUIET=0
if [ "${2:-}" = "--quiet" ]; then
    QUIET=1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TURSO="$ROOT/target/debug/tursodb"

if [ ! -x "$TURSO" ]; then
    echo "tursodb not built; run: PYO3_PYTHON=/usr/bin/python3 cargo build --bin tursodb" >&2
    exit 2
fi

if ! command -v sqlite3 > /dev/null; then
    echo "sqlite3 not on PATH" >&2
    exit 2
fi

run_query() {
    local q="$1"
    local s_out t_out
    s_out=$(printf '.mode list\n%s\n' "$q" | sqlite3 :memory: 2>&1)
    t_out=$("$TURSO" :memory: "$q" --output-mode list 2>&1)
    # Strip trailing newlines for fair comparison
    s_out="${s_out%$'\n'}"
    t_out="${t_out%$'\n'}"
    if [ "$s_out" = "$t_out" ]; then
        return 0
    fi
    if [ "$QUIET" -eq 0 ]; then
        echo "DIVERGE: $q"
        echo "  sqlite : $(echo "$s_out" | head -1)"
        echo "  turso  : $(echo "$t_out" | head -1)"
    fi
    return 1
}

if [ "$CORPUS" = "-" ]; then
    SRC=/dev/stdin
else
    if [ ! -f "$CORPUS" ]; then
        echo "corpus not found: $CORPUS" >&2
        exit 2
    fi
    SRC="$CORPUS"
fi

total=0
passed=0
failed=0
while IFS= read -r line; do
    case "$line" in
        ''|'#'*) continue ;;
    esac
    total=$((total + 1))
    if run_query "$line"; then
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
    fi
done < "$SRC"

printf 'Summary: %d/%d match (%d divergent)\n' "$passed" "$total" "$failed"
[ "$failed" -eq 0 ] || exit 1
