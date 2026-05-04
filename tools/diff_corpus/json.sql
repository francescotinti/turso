# JSON differential corpus.
# Turso has a custom JSONB encoder; experiments 2 and 4 in the diary
# already turned up overflow / panic bugs there. These queries exercise
# common shapes plus a few edge cases around large numbers, escaped
# strings, and path syntax.

SELECT json('{}');
SELECT json('[]');
SELECT json('{"a":1}');
SELECT json('{"a":1.5}');
SELECT json('{"a":1.7e308}');
SELECT json('{"a":null}');
SELECT json('{"a":"\\u0041"}');
SELECT json_extract('{"a":1}', '$.a');
SELECT json_extract('{"a":[1,2,3]}', '$.a[1]');
SELECT json_extract('{"a":1}', '$.b');
SELECT json_extract('null', '$');
SELECT json_array(1, 2, 3, NULL);
SELECT json_array_length('[]');
SELECT json_array_length('[1,2,3]');
SELECT json_object('a', 1, 'b', 'two');
SELECT json_object();
SELECT json_type('1');
SELECT json_type('"x"');
SELECT json_type('null');
SELECT json_type('{}');
SELECT json_type('[]');
SELECT json_valid('{');
SELECT json_valid('{}');
SELECT json_quote('abc');
SELECT json_quote(42);
SELECT '{"a":1}' ->> '$.a';
SELECT '{"a":1}' -> '$.a';
