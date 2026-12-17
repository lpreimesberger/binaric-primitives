#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
pass=0; fail=0
t() { # t <name> <expected> <args...>
  local name="$1"; shift
  local expected="$1"; shift
  local out
  out=$(binaric store run "$name" "$@" --store .binaric 2>&1)
  local results
  results=$(echo "$out" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(json.dumps(d["results"]))' 2>/dev/null)
  ok=$(python3 -c "
import json,sys
try:
    g=json.loads(sys.argv[1]); w=json.loads(sys.argv[2])
    print('OK' if g==w else 'BAD')
except Exception:
    print('ERR')
" "$results" "$expected" 2>/dev/null)
  if [ "$ok" == "OK" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $name $* : got $results want $expected"; fi
}
# index
t index '["I64(2)"]' 'hello' 'll'
t index '["I64(-1)"]' 'hello' 'x'
t index '["I64(0)"]' '' ''
t index '["I64(0)"]' 'aaa' 'aa'
t index '["I64(1)"]' 'aab' 'ab'
t index '["I64(0)"]' 'hello' ''
t index '["I64(-1)"]' '' 'x'
t index '["I64(3)"]' 'hellow' 'lo'
t index '["I64(2)"]' 'banana' 'na'
# last_index
t last_index '["I64(1)"]' 'aaa' 'aa'
t last_index '["I64(3)"]' 'hello' 'l'
t last_index '["I64(3)"]' 'abc' ''
t last_index '["I64(-1)"]' '' 'x'
t last_index '["I64(0)"]' '' ''
t last_index '["I64(-1)"]' 'hello' 'x'
t last_index '["I64(3)"]' 'abcabc' 'abc'
# count
t count '["I64(1)"]' 'aaa' 'aa'
t count '["I64(2)"]' 'aaabaa' 'aa'
t count '["I64(4)"]' 'abc' ''
t count '["I64(1)"]' '' ''
t count '["I64(0)"]' 'aaa' 'b'
t count '["I64(2)"]' 'aaaa' 'aa'
t count '["I64(3)"]' 'aXaXaX' 'aX'
# contains
t contains '["Bool(true)"]' 'hello' 'll'
t contains '["Bool(false)"]' 'hello' 'x'
t contains '["Bool(true)"]' 'abc' ''
t contains '["Bool(true)"]' '' ''
t contains '["Bool(false)"]' '' 'x'
# has_prefix
t has_prefix '["Bool(true)"]' 'hello' 'he'
t has_prefix '["Bool(false)"]' 'hello' 'ello'
t has_prefix '["Bool(true)"]' 'hello' ''
t has_prefix '["Bool(true)"]' '' ''
t has_prefix '["Bool(false)"]' '' 'x'
t has_prefix '["Bool(false)"]' 'hi' 'hello'
# has_suffix
t has_suffix '["Bool(true)"]' 'hello' 'lo'
t has_suffix '["Bool(false)"]' 'hello' 'xx'
t has_suffix '["Bool(true)"]' 'hello' ''
t has_suffix '["Bool(true)"]' '' ''
t has_suffix '["Bool(false)"]' '' 'x'
t has_suffix '["Bool(false)"]' 'hi' 'hello'
# trim_prefix
t trim_prefix '["Str(\"llo\")"]' 'hello' 'he'
t trim_prefix '["Str(\"hello\")"]' 'hello' 'xx'
t trim_prefix '["Str(\"\")"]' '' ''
t trim_prefix '["Str(\"\")"]' 'hello' 'hello'
# trim_suffix
t trim_suffix '["Str(\"hel\")"]' 'hello' 'lo'
t trim_suffix '["Str(\"hello\")"]' 'hello' 'xx'
t trim_suffix '["Str(\"\")"]' '' ''
# cut
t cut '["Str(\"he\")","Str(\"o\")","Bool(true)"]' 'hello' 'll'
t cut '["Str(\"hello\")","Str(\"\")","Bool(false)"]' 'hello' 'x'
t cut '["Str(\"\")","Str(\"abc\")","Bool(true)"]' 'abc' ''
# repeat
t repeat '["Str(\"ababab\")"]' 'ab' 3
t repeat '["Str(\"\")"]' 'ab' 0
t repeat '["Str(\"\")"]' 'ab' -2
t repeat '["Str(\"\")"]' '' 5
t repeat '["Str(\"x\")"]' 'x' 1
# to_lower_ascii / to_upper_ascii
t to_lower_ascii '["Str(\"hello world 123\")"]' 'Hello World 123'
t to_lower_ascii '["Str(\"ÉÀ\")"]' 'ÉÀ'
t to_lower_ascii '["Str(\"\")"]' ''
t to_upper_ascii '["Str(\"HELLO\")"]' 'Hello'
t to_upper_ascii '["Str(\"H\u00e9LLO\")"]' 'héllo'
# replace_all
t replace_all '["Str(\"bbbbbb\")"]' 'aaa' 'a' 'bb'
t replace_all '["Str(\"hell0 w0rld\")"]' 'hello world' 'o' '0'
t replace_all '["Str(\"xaxbxcx\")"]' 'abc' '' 'x'
t replace_all '["Str(\"aaa\")"]' 'aaa' '' ''
t replace_all '["Str(\"abc\")"]' 'abc' 'x' 'y'
t replace_all '["Str(\"xx\")"]' 'aaaa' 'aa' 'x'
# equal_fold_ascii
t equal_fold_ascii '["Bool(true)"]' 'Hello' 'hELLO'
t equal_fold_ascii '["Bool(false)"]' 'Hello' 'World'
t equal_fold_ascii '["Bool(true)"]' '' ''
t equal_fold_ascii '["Bool(false)"]' 'É' 'é'
# --- Rust-named set (batch 2) ---
# has_prefix
t has_prefix '["Bool(true)"]' 'hello' 'he'
t has_prefix '["Bool(false)"]' 'hello' 'ello'
t has_prefix '["Bool(true)"]' 'hello' ''
t has_prefix '["Bool(true)"]' '' ''
t has_prefix '["Bool(false)"]' '' 'x'
t has_prefix '["Bool(false)"]' 'hi' 'hello'
# has_suffix
t has_suffix '["Bool(true)"]' 'hello' 'lo'
t has_suffix '["Bool(false)"]' 'hello' 'xx'
t has_suffix '["Bool(true)"]' 'hello' ''
t has_suffix '["Bool(true)"]' '' ''
t has_suffix '["Bool(false)"]' '' 'x'
t has_suffix '["Bool(false)"]' 'hi' 'hello'
# find
t index '["I64(2)"]' 'hello' 'll'
t index '["I64(-1)"]' 'hello' 'x'
t index '["I64(0)"]' '' ''
t index '["I64(0)"]' 'aaa' 'aa'
t index '["I64(1)"]' 'aab' 'ab'
t index '["I64(0)"]' 'hello' ''
t index '["I64(-1)"]' '' 'x'
# find_from
t find_from '["I64(4)"]' 'hello world' 'o' 0
t find_from '["I64(7)"]' 'hello world' 'o' 5
t find_from '["I64(3)"]' 'hello' 'l' 3
t find_from '["I64(3)"]' 'abc' '' 10
t find_from '["I64(2)"]' 'abc' 'c' -5
t find_from '["I64(-1)"]' 'hello world' 'o' 99
t find_from '["I64(1)"]' 'aaa' 'aa' 1
t find_from '["I64(-1)"]' 'aaa' 'aa' 2
t find_from '["I64(2)"]' 'abc' 'c' 2
t find_from '["I64(-1)"]' '' 'x' 0
t find_from '["I64(0)"]' '' '' 0
t find_from '["I64(0)"]' 'hello' 'h' 0
# split_once
t split_once '["Str(\"he\")","Str(\"o\")","Bool(true)"]' 'hello' 'll'
t split_once '["Str(\"hello\")","Str(\"\")","Bool(false)"]' 'hello' 'x'
t split_once '["Str(\"\")","Str(\"abc\")","Bool(true)"]' 'abc' ''
# to_lower_ascii / to_upper_ascii
t to_lower_ascii '["Str(\"hello world 123\")"]' 'Hello World 123'
t to_lower_ascii '["Str(\"ÉÀ\")"]' 'ÉÀ'
t to_upper_ascii '["Str(\"HELLO\")"]' 'Hello'
t to_upper_ascii '["Str(\"H\u00e9LLO\")"]' 'héllo'
# replace
t replace '["Str(\"bbbbbb\")"]' 'aaa' 'a' 'bb'
t replace '["Str(\"hell0 w0rld\")"]' 'hello world' 'o' '0'
t replace '["Str(\"xaxbxcx\")"]' 'abc' '' 'x'
t replace '["Str(\"abc\")"]' 'abc' 'x' 'y'
# strip_prefix
t strip_prefix '["Str(\"llo\")","Bool(true)"]' 'hello' 'he'
t strip_prefix '["Str(\"hello\")","Bool(false)"]' 'hello' 'xx'
t strip_prefix '["Str(\"\")","Bool(true)"]' '' ''
t strip_prefix '["Str(\"abc\")","Bool(true)"]' 'abc' ''
t strip_prefix '["Str(\"\")","Bool(true)"]' 'aa' 'aa'
# strip_suffix
t strip_suffix '["Str(\"hel\")","Bool(true)"]' 'hello' 'lo'
t strip_suffix '["Str(\"hello\")","Bool(false)"]' 'hello' 'xx'
t strip_suffix '["Str(\"\")","Bool(true)"]' '' ''
t strip_suffix '["Str(\"abc\")","Bool(true)"]' 'abc' ''
# trim / trim_start / trim_end
t trim '["Str(\"hi\")"]' $'\t hi \n'
t trim '["Str(\"a b\")"]' ' a b '
t trim '["Str(\"\")"]' $' \t\n'
t trim_start '["Str(\"hi\")"]' $'\t hi'
t trim_start '["Str(\"hi \\n\")"]' $'\t hi \n'
t trim_start '["Str(\"hi\\u{b}\\u{c}\")"]' $'\v\fhi\v\f'
t trim_start '["Str(\"\")"]' '   '
t trim_end '["Str(\"hi\")"]' $'hi \t'
t trim_end '["Str(\" \\thi\")"]' $' \thi'
t trim_end '["Str(\"\\u{b}\\u{c}hi\")"]' $'\v\fhi\v\f'
t trim_end '["Str(\"\")"]' '   '
# abs_i64 / clamp_i64 / max_i64 / min_i64
t abs_i64 '["I64(5)"]' -5
t abs_i64 '["I64(5)"]' 5
t abs_i64 '["I64(0)"]' 0
t abs_i64 '["I64(-9223372036854775808)"]' -9223372036854775808
t clamp_i64 '["I64(5)"]' 5 1 10
t clamp_i64 '["I64(1)"]' 0 1 10
t clamp_i64 '["I64(10)"]' 20 1 10
t clamp_i64 '["I64(10)"]' 5 10 1
t max_i64 '["I64(9)"]' 3 9
t max_i64 '["I64(3)"]' 3 -9
t max_i64 '["I64(9223372036854775807)"]' -9223372036854775808 9223372036854775807
t min_i64 '["I64(3)"]' 3 9
t min_i64 '["I64(-9)"]' 3 -9
t min_i64 '["I64(-9223372036854775808)"]' -9223372036854775808 9223372036854775807
# i64_to_hex
t i64_to_hex '["Str(\"0\")"]' 0
t i64_to_hex '["Str(\"1\")"]' 1
t i64_to_hex '["Str(\"f\")"]' 15
t i64_to_hex '["Str(\"10\")"]' 16
t i64_to_hex '["Str(\"ff\")"]' 255
t i64_to_hex '["Str(\"7fffffffffffffff\")"]' 9223372036854775807
t i64_to_hex '["Str(\"8000000000000000\")"]' -9223372036854775808
t i64_to_hex '["Str(\"ffffffffffffffff\")"]' -1
t i64_to_hex '["Str(\"fffffffffffffff0\")"]' -16
t i64_to_hex '["Str(\"7ffffffffffffffe\")"]' 9223372036854775806
# parse_i64
t parse_i64 '["Sum(0, [I64(0)])"]' 0
t parse_i64 '["Sum(0, [I64(42)])"]' 42
t parse_i64 '["Sum(0, [I64(-7)])"]' -7
t parse_i64 '["Sum(0, [I64(42)])"]' +42
t parse_i64 '["Sum(0, [I64(-9223372036854775808)])"]' -9223372036854775808
t parse_i64 '["Sum(0, [I64(9223372036854775807)])"]' 9223372036854775807
t parse_i64 '["Sum(0, [I64(42)])"]' 00042
t parse_i64 '["Sum(1, [I64(2)])"]' 9223372036854775808
t parse_i64 '["Sum(1, [I64(2)])"]' +9223372036854775808
t parse_i64 '["Sum(1, [I64(2)])"]' -9223372036854775809
t parse_i64 '["Sum(0, [I64(0)])"]' -0
t parse_i64 '["Sum(1, [I64(2)])"]' 92233720368547758080
t parse_i64 '["Sum(1, [I64(1)])"]' 1a
t parse_i64 '["Sum(1, [I64(1)])"]' +
t parse_i64 '["Sum(1, [I64(1)])"]' -
# parse_i64_or_zero (match consumer)
t parse_i64_or_zero '["I64(42)"]' 42
t parse_i64_or_zero '["I64(-7)"]' -7
t parse_i64_or_zero '["I64(9223372036854775807)"]' +9223372036854775807
t parse_i64_or_zero '["I64(-9223372036854775808)"]' -9223372036854775808
t parse_i64_or_zero '["I64(0)"]' ''
t parse_i64_or_zero '["I64(0)"]' abc
t parse_i64_or_zero '["I64(0)"]' 9223372036854775808
t parse_i64_or_zero '["I64(0)"]' -9223372036854775809
t parse_i64 '["Sum(1, [I64(1)])"]' ''
t parse_i64 '["Sum(1, [I64(1)])"]' abc
t parse_i64 '["Sum(1, [I64(1)])"]' + 
t parse_i64 '["Sum(1, [I64(1)])"]' ' 42'
t parse_i64 '["Sum(1, [I64(1)])"]' '42 '
# std/bytes
t write_u16_be '["Bytes(#x\"1234\")"]' 4660
t write_u16_be '["Bytes(#x\"2345\")"]' 74565
t write_u16_le '["Bytes(#x\"3412\")"]' 4660
t write_u32_be '["Bytes(#x\"12345678\")"]' 305419896
t write_u32_be '["Bytes(#x\"ffffffff\")"]' -1
t write_u32_le '["Bytes(#x\"78563412\")"]' 305419896
t write_u64_be '["Bytes(#x\"0102030405060708\")"]' 72623859790382856
t write_u64_be '["Bytes(#x\"ffffffffffffffff\")"]' -1
t write_u64_le '["Bytes(#x\"0807060504030201\")"]' 72623859790382856
t read_u16_be '["Bool(true)", "I64(4660)"]' 0x1234 0
t read_u16_be '["Bool(true)", "I64(4660)"]' 0x001234 1
t read_u16_be '["Bool(false)", "I64(0)"]' 0x12 0
t read_u16_be '["Bool(false)", "I64(0)"]' 0x1234 -1
t read_u16_be '["Bool(false)", "I64(0)"]' 0x1234 1
t read_u16_le '["Bool(true)", "I64(4660)"]' 0x3412 0
t read_u32_be '["Bool(true)", "I64(305419896)"]' 0x12345678 0
t read_u32_be '["Bool(true)", "I64(305419896)"]' 0x0012345678 1
t read_u32_be '["Bool(false)", "I64(0)"]' 0x1234 0
t read_u32_le '["Bool(true)", "I64(305419896)"]' 0x78563412 0
t read_u64_be '["Bool(true)", "I64(72623859790382856)"]' 0x0102030405060708 0
t read_u64_be '["Bool(true)", "I64(-1)"]' 0xffffffffffffffff 0
t read_u64_be '["Bool(false)", "I64(0)"]' 0x01 0
t read_u64_le '["Bool(true)", "I64(72623859790382856)"]' 0x0807060504030201 0
t varint_encode '["Bytes(#x\"00\")"]' 0
t varint_encode '["Bytes(#x\"01\")"]' 1
t varint_encode '["Bytes(#x\"7f\")"]' 127
t varint_encode '["Bytes(#x\"8001\")"]' 128
t varint_encode '["Bytes(#x\"ac02\")"]' 300
t varint_encode '["Bytes(#x\"ffffffffffffffffff01\")"]' -1
t varint_encode '["Bytes(#x\"80808080808080808001\")"]' -9223372036854775808
t varint_encode '["Bytes(#x\"ffffffffffffffff7f\")"]' 9223372036854775807
t varint_decode '["Sum(0, [I64(0), I64(1)])"]' 0x00 0
t varint_decode '["Sum(0, [I64(127), I64(1)])"]' 0x7f 0
t varint_decode '["Sum(0, [I64(128), I64(2)])"]' 0x8001 0
t varint_decode '["Sum(0, [I64(300), I64(2)])"]' 0xac02 0
t varint_decode '["Sum(0, [I64(-1), I64(10)])"]' 0xffffffffffffffffff01 0
t varint_decode '["Sum(0, [I64(9223372036854775807), I64(9)])"]' 0xffffffffffffffff7f 0
t varint_decode '["Sum(1, [I64(2)])"]' 0xffffffffffffffffff02 0
t varint_decode '["Sum(1, [I64(2)])"]' 0x80808080808080808002 0
t varint_decode '["Sum(1, [I64(1)])"]' 0x80 0
t varint_decode '["Sum(0, [I64(300), I64(3)])"]' 0xaaac02bb 1
t varint_decode '["Sum(1, [I64(1)])"]' 0x00 -1
t json_escape '["Str(\"hello\")"]' hello
t json_escape '["Str(\"a\\\\\\\"b\")"]' 'a"b'
t json_escape '["Str(\"a\\\\\\\\b\")"]' 'a\b'
t json_escape '["Str(\"h\u00e9llo\")"]' 'héllo'
t json_escape '["Str(\"line1\\\\nline2\\\\t\")"]' 'line1
line2	'
t json_escape '["Str(\"\\\\u0001\\\\u001f\")"]' ''
t json_kv_str '["Str(\"\\\"name\\\":\\\"Bob\\\"\")"]' name Bob
t json_kv_str '["Str(\"\\\"a\\\\\\\"b\\\":\\\"x\\\\\\\\y\\\\n\\\"\")"]' 'a"b' 'x\y
'
t json_kv_i64 '["Str(\"\\\"n\\\":-42\")"]' n -42
t json_kv_i64 '["Str(\"\\\"count\\\":9223372036854775807\")"]' count 9223372036854775807
t json_obj '["Str(\"{}\")"]' ''
t json_obj '["Str(\"{\\\"name\\\":\\\"Bob\\\",\\\"n\\\":42}\")"]' '"name":"Bob","n":42'
t utf8_codepoint_count '["I64(0)"]' ''
t utf8_codepoint_count '["I64(5)"]' hello
t utf8_codepoint_count '["I64(5)"]' 'héllo'
t utf8_codepoint_count '["I64(4)"]' 'aé€😀'
t utf8_codepoint_count '["I64(2)"]' '中文'
t utf8_decode_at '["Sum(0, [I64(97), I64(1)])"]' 0x61 0
t utf8_decode_at '["Sum(0, [I64(233), I64(2)])"]' 0xc3a9 0
t utf8_decode_at '["Sum(0, [I64(8364), I64(3)])"]' 0xe282ac 0
t utf8_decode_at '["Sum(0, [I64(128512), I64(4)])"]' 0xf09f9880 0
t utf8_decode_at '["Sum(0, [I64(233), I64(4)])"]' 0x7878c3a9 2
t utf8_decode_at '["Sum(1, [I64(1)])"]' 0xc3 0
t utf8_decode_at '["Sum(1, [I64(1)])"]' 0xe282 0
t utf8_decode_at '["Sum(1, [I64(1)])"]' 0xf09f98 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0x80 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xc0af 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xc1bf 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xe08080 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xeda080 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xf0808080 0
t utf8_decode_at '["Sum(0, [I64(1114111), I64(4)])"]' 0xf48fbfbf 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xf4908080 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xc328 0
t utf8_decode_at '["Sum(1, [I64(2)])"]' 0xff 0
t utf8_decode_at '["Sum(1, [I64(1)])"]' 0x61 1
# std/crypto (pure/effectful helpers)
t bytes_to_hex '["Str(\"\")"]' 0x
t bytes_to_hex '["Str(\"00ff10\")"]' 0x00ff10
t bytes_to_hex '["Str(\"deadbeef\")"]' 0xdeadbeef
t hex_to_bytes '["Bool(true)", "Bytes(#x\"\")"]' ''
t hex_to_bytes '["Bool(true)", "Bytes(#x\"00\")"]' 00
t hex_to_bytes '["Bool(true)", "Bytes(#x\"deadbeef\")"]' DEADbeef
t hex_to_bytes '["Bool(true)", "Bytes(#x\"0a0b0c\")"]' 0a0b0c
t hex_to_bytes '["Bool(false)", "Bytes(#x\"\")"]' 0
t hex_to_bytes '["Bool(false)", "Bytes(#x\"\")"]' abc
t hex_to_bytes '["Bool(false)", "Bytes(#x\"\")"]' 0g
t hex_to_bytes '["Bool(false)", "Bytes(#x\"\")"]' ' 00'
t hex_to_bytes '["Bool(false)", "Bytes(#x\"\")"]' '00 '
t sha256_hex '["Str(\"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855\")"]' 0x
t sha256_hex '["Str(\"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad\")"]' 0x616263
t sha256_hex '["Str(\"2da45f2cd1f9c8e69a67abf7a6b26c282533d0a7686787a9533265418680d4d2\")"]' 0x00ff10
echo "TOTAL PASS: $pass  FAIL: $fail"
