#!/bin/bash
# Effectful stdlib tests: fs (bundle + --fs-root), crypto HMAC (keygen/key_destroy),
# and sched typed-channel timeout.
cd "$(dirname "$0")/.." || exit 1
pass=0; fail=0
ok() { pass=$((pass+1)); }
bad() { fail=$((fail+1)); echo "FAIL $1"; shift; for l in "$@"; do echo "  $l"; done; }
expect_has() { # expect_has <name> <needle> <haystack>
  if echo "$3" | grep -qF -- "$2"; then ok; else bad "$1" "missing: $2" "got: $3"; fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# --- std/fs ---
mkdir -p "$tmp/fs"
binaric store export write_file_all -o "$tmp/w.bnr" --store .binaric >/dev/null
binaric store export read_file_all  -o "$tmp/r.bnr" --store .binaric >/dev/null

out=$(binaric run "$tmp/w.bnr" --fs-root "$tmp/fs" out.bin 0x68656c6c6f 2>&1 || true)
expect_has "fs write hello tag0" "tag: 0" "$out"
if [ "$(xxd -p "$tmp/fs/out.bin")" = "68656c6c6f" ]; then ok; else bad "fs write hello bytes" "$(xxd -p "$tmp/fs/out.bin")"; fi

out=$(binaric run "$tmp/r.bnr" --fs-root "$tmp/fs" out.bin 2>&1 || true)
expect_has "fs read hello" '#x"68656c6c6f"' "$out"

out=$(binaric run "$tmp/r.bnr" --fs-root "$tmp/fs" missing.bin 2>&1 || true)
expect_has "fs read missing errno" "(sum 1 2)" "$out"

out=$(binaric run "$tmp/w.bnr" --fs-root "$tmp/fs" empty.bin 0x 2>&1 || true)
expect_has "fs write empty tag0" "tag: 0" "$out"
out=$(binaric run "$tmp/r.bnr" --fs-root "$tmp/fs" empty.bin 2>&1 || true)
expect_has "fs read empty" '#x""' "$out"

# chunked read/write (>4096)
python3 - "$tmp" <<'PY'
import sys
p=sys.argv[1]
data=bytes((i*37)%256 for i in range(9000))
open(p+'/expected.bin','wb').write(data)
open(p+'/data.hex','w').write('0x'+data.hex())
PY
out=$(binaric run "$tmp/w.bnr" --fs-root "$tmp/fs" big.bin "$(cat "$tmp/data.hex")" 2>&1 || true)
expect_has "fs write big tag0" "tag: 0" "$out"
if cmp -s "$tmp/expected.bin" "$tmp/fs/big.bin"; then ok; else bad "fs write big bytes" "mismatch"; fi
out=$(binaric run "$tmp/r.bnr" --fs-root "$tmp/fs" big.bin 2>&1 || true)
if python3 - "$tmp" "$out" <<'PY'
import re,sys
exp=open(sys.argv[1]+'/expected.bin','rb').read().hex()
m=re.search(r'#x"([0-9a-f]*)"', sys.argv[2])
sys.exit(0 if m and m.group(1)==exp else 1)
PY
then ok; else bad "fs read big bytes" "mismatch"; fi

# --- std/crypto hmac (keygen from key_rng, sign, verify, tamper, destroy) ---
cat > "$tmp/hmac_wrap.sexpr" <<'SEXPR'
(program [crypto] ((%rng (cap key_rng)) (%msg bytes)) -> ((cap key_rng) bool bool bool (sum () ((cap key:hmac_sha256) i64)))
  (%false (const bool false))
  ((%r0 %kg) (bedrock keygen_hmac_sha256 %rng))
  ((%rf %good %badmsg %badhex %csum)
    (match %kg
      (arm 0 (%key)
        ((%k2 %sg) (call @hmac_sign_hex %key %msg))
        ((%ra %g %bm %bh %cs)
          (match %sg
            (arm 0 (%h)
              ((%k3 %og) (call @hmac_verify_hex %k2 %msg %h))
              (%other (const bytes #x"00"))
              ((%k4 %obm) (call @hmac_verify_hex %k3 %other %h))
              (%bhx (const str "not-hex"))
              ((%k5 %obh) (call @hmac_verify_hex %k4 %msg %bhx))
              (%ds (bedrock key_destroy_hmac_sha256 %k5))
              (results %r0 %og %obm %obh %ds))
            (arm 1 (%err)
              (%ds (bedrock key_destroy_hmac_sha256 %k2))
              (results %r0 %false %false %false %ds))))
        (results %ra %g %bm %bh %cs))
      (arm 1 (%err)
        (%dc0 (inject (sum () ((cap key:hmac_sha256) i64)) 0))
        (results %r0 %false %false %false %dc0))))
  (results %rf %good %badmsg %badhex %csum))
SEXPR
out=$(binaric run "$tmp/hmac_wrap.sexpr" --store .binaric 0x68656c6c6f 2>&1 || true)
if echo "$out" | grep -qF "Bool(true), Bool(false), Bool(false)"; then ok; else bad "hmac verify/tamper" "$out"; fi
if echo "$out" | grep -qF "Sum { variants: [[], [Cap(Key(HmacSha256)), I64]], tag: 0"; then ok; else bad "hmac key destroy tag0" "$out"; fi

# --- std/sched timeout via chan_send_after_t + typed channel ---
out=$(binaric run lib/sched_timeout_recv.sexpr 5 --store .binaric 2>&1 || true)
expect_has "sched timeout recv ok" "Bool(true), Bool(true), I64(0)" "$out"
expect_has "sched timeout handoff tag0" "tag: 0" "$out"
expect_has "sched timeout rx close ok" "Bool(true), I64(0)]" "$out"

echo "EFFECTFUL PASS: $pass  FAIL: $fail"
[ "$fail" -eq 0 ]
