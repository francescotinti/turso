# Scalar function differential corpus.
# One SELECT per line, no trailing semicolon required (sqlite3 + tursodb
# both accept either form). Designed to exercise edge cases — large
# numbers, negatives, NULL, empty strings, type coercion, format strings —
# rather than the happy paths already covered by sqltest.

# arithmetic edge cases
SELECT abs(-9223372036854775807);
SELECT abs('-1.5e2');
SELECT abs('hello');
SELECT abs(NULL);
SELECT abs(0);
SELECT abs(0/0.0);

# round / banker's vs half-away
SELECT round(0.5);
SELECT round(-0.5);
SELECT round(2.5);
SELECT round(-2.5);
SELECT round(1.005, 2);
SELECT round(2.345, 2);
SELECT round(0.0);
SELECT round(NULL);
SELECT round(1.7976931348623157e308, 1);

# cast coercion
SELECT cast('  123  ' AS INTEGER);
SELECT cast('1.5e' AS REAL);
SELECT cast('1e1000' AS REAL);
SELECT cast(9.9e308 AS INTEGER);
SELECT cast(NULL AS TEXT);

# substr / length
SELECT substr('hello', 0);
SELECT substr('hello', -100);
SELECT substr('hello', 1, -1);
SELECT substr('hello', 1, -3);
SELECT substr('', 1, 5);
SELECT length('hello' || NULL);

# trim / instr / replace
SELECT trim('  hello  ', NULL);
SELECT instr('abc', '');
SELECT instr('', 'x');
SELECT replace('hello', '', 'x');
SELECT replace('hello', NULL, 'x');

# printf — one of the spots most prone to silent divergence
SELECT printf('%d', 42);
SELECT printf('%i', 42);
SELECT printf('%05.2d', 42);
SELECT printf('%-5d|', 42);
SELECT printf('%-*d|', 5, 42);
SELECT printf('%c', 65);
SELECT printf('%.20f', 1.0);
SELECT printf('%lld', 9223372036854775807);

# typeof / coalesce / iif
SELECT typeof(1);
SELECT typeof(1.0);
SELECT typeof('x');
SELECT typeof(NULL);
SELECT typeof(x'00');
SELECT coalesce(NULL, NULL, 'a');
SELECT iif(1, 'a', 'b');
SELECT iif(NULL, 'a', 'b');

# sqlite_compileoption_used / get cross-checks live on the
# feat/sqlite-compileoption-fns-chain branch (esp. 7); not exercised on
# main because the functions are not registered there. To run the cross
# branch corpus, switch branch and re-run this script.

# hex / unhex
SELECT hex('hello');
SELECT hex(NULL);
SELECT unhex('48656c6c6f');
SELECT unhex('xy');
SELECT unhex(NULL);

# date / time — these are time-dependent so skip volatile clocks; static inputs only
SELECT date('2025-12-31', '+1 day');
SELECT date('2025-12-31', '+1 month');
SELECT julianday('2000-01-01');
SELECT strftime('%Y', '2025-12-31');
SELECT strftime('%w', '2025-12-31');

# IN / NULL semantics
SELECT 1 IN (1, 2, 3);
SELECT 1 IN (NULL);
SELECT NULL IN (1, 2, 3);
SELECT NULL IN (NULL);
SELECT 1 NOT IN (1, 2, 3);
