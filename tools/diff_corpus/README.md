# diff_corpus — Curated SQL queries for differential fuzzing

Each `*.sql` file is a one-query-per-line corpus consumed by
[`scripts/diff_fuzz.sh`](../../scripts/diff_fuzz.sh). The runner executes
every line against `tursodb` and `sqlite3` (both in `:memory:` mode with
list output) and prints divergences plus a summary line.

## Why a curated corpus, not pure random fuzzing

Random SQL generation against a SQLite-compatible engine produces a long
tail of "trivially divergent" cases (different error wording, locale,
`ORDER BY` non-determinism without `ORDER BY`) that drown out real bugs.
Curating the corpus lets us:

- Probe areas with known reimplementation risk (printf, NULL semantics,
  JSON, decimal rounding) without rewriting a SQL grammar generator.
- Pin known-OK behavior so future regressions surface as a corpus break.
- Onboard a new contributor: each file is readable as documentation of
  "what tursodb is expected to match SQLite on."

For exhaustive randomized fuzzing, see `testing/differential-oracle/`
which has the heavy machinery (printf grammar, custom-types fuzzer,
oracle harness).

## Corpus files

| File | Focus |
|---|---|
| `scalar.sql` | Scalar functions, edge inputs (NULL, large numbers, negative) |
| `aggregate.sql` | Aggregates, GROUP BY, FILTER clause, window aggregates |
| `null_semantics.sql` | Three-valued logic, NULL propagation |
| `json.sql` | json/jsonb roundtrips, path syntax, edge cases |

## How a divergence becomes a fix

The methodology, codified after experiments 1, 6, and 8 of the diary:

1. Diff_fuzz prints `DIVERGE: <query>` with both outputs.
2. Reduce: shrink the query manually until it is the smallest
   reproducer.
3. Decide: is this a SQLite-compat bug (bug, fix it), an intentional
   difference (document in `COMPAT.md`), or environmental (locale,
   wall-clock)?
4. Add the smallest reproducer as an `expect_error` or `expect` sqltest
   in `testing/sqltests/`.
5. Fix the root cause; re-run the corpus to confirm no regressions
   elsewhere.

## Adding cases

Append the line, run locally, push. There is no "fixture" — each query
is self-contained (uses VALUES / generate_series / inline JSON instead
of CREATE TABLE). This keeps the runner's per-query subprocess fork
trivial and avoids cross-query contamination.

Lines starting with `#` are comments; blank lines are skipped.
