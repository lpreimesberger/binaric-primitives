# binaric-primitives

Small string, byte, integer, and I/O helper functions for Binaric, written entirely in Binaric `.sexpr` source. Maintained by Creative Artistic Technology Camp. Licensed under MIT (see [LICENSE](LICENSE)).

The library ships as two signed packages in one catalog, split by effect so a consumer can take only pure code:

| package | effects | roots | bundle id |
| --- | --- | --- | --- |
| `binaric-primitives-pure` | none (pure) | 51 | `acf8ce4dc15d243d7ae7738d0fd8ed6906c4648baea90c968c7ef2d18dc384dd` |
| `binaric-primitives-effectful` | `clock`, `fs`, `crypto`, `sched` | 6 | `2679ed20d4614394c76699558b9f6e6d2f49840bfbe01acb73709220ae787dc4` (seq 2) |

Common fields: license `MIT`, copyright `Copyright (c) 2026 Creative Artistic Technology Camp`, record format `binaric-pkg-record/1`, `seq` 1 for pure and 2 for effectful (the effectful seq 1 record is superseded), hash version 3, author fingerprint `d330227ca04ca3303d74d0ba31b67f207725f0b8c671b6077db85fb6a218e023` (ML-DSA-87). Both bundles are verified with `binaric bundle verify --require-signed`.

## Install

The catalog is published on GitHub Pages at `https://lpreimesberger.github.io/binaric-primitives`. The trust keys are committed in [`keys/`](keys/).

```sh
# search the catalog (verified against the catalog key)
binaric pkg search --index https://lpreimesberger.github.io/binaric-primitives \
  --trust keys/catalog.bpub.json

# pure package
binaric pkg get d330227ca04ca3303d74d0ba31b67f207725f0b8c671b6077db85fb6a218e023/binaric-primitives-pure \
  --index https://lpreimesberger.github.io/binaric-primitives \
  --trust keys/author.bpub.json --catalog-trust keys/catalog.bpub.json

# effectful package
binaric pkg get d330227ca04ca3303d74d0ba31b67f207725f0b8c671b6077db85fb6a218e023/binaric-primitives-effectful \
  --index https://lpreimesberger.github.io/binaric-primitives \
  --trust keys/author.bpub.json --catalog-trust keys/catalog.bpub.json
```

To pull only pure code, filter the search: `binaric pkg search --index <url> --trust keys/catalog.bpub.json --effect pure`.

To consume from a local checkout instead, use `--index ./docs` in place of the URL.

## Pure package: `binaric-primitives-pure`

Every function is a root in `binaric.json`. Signatures are Binaric types: `i64`, `bool`, `str`, `bytes`.

| group | roots |
| --- | --- |
| string search and edit | `index`, `last_index`, `find_from`, `contains`, `count`, `cut`, `split_once`, `replace`, `replace_all`, `has_prefix`, `has_suffix`, `strip_prefix`, `strip_suffix`, `trim_prefix`, `trim_suffix`, `trim`, `trim_start`, `trim_end`, `repeat`, `equal_fold_ascii` |
| case | `to_lower_ascii`, `to_upper_ascii` (ASCII only; non-ASCII bytes pass through) |
| hex and text | `bytes_to_hex`, `hex_to_bytes`, `i64_to_hex`, `json_escape`, `json_obj`, `json_kv_str`, `json_kv_i64` |
| numbers | `parse_i64`, `parse_i64_or_zero`, `abs_i64`, `min_i64`, `max_i64`, `clamp_i64` |
| bytes | `read_u16_be`, `read_u16_le`, `read_u32_be`, `read_u32_le`, `read_u64_be`, `read_u64_le`, `write_u16_be`, `write_u16_le`, `write_u32_be`, `write_u32_le`, `write_u64_be`, `write_u64_le` |
| varint and UTF-8 | `varint_encode`, `varint_decode`, `utf8_codepoint_count`, `utf8_decode_at` |

Notes:
- `strip_prefix` and `strip_suffix` return `(str, bool)`: the remainder and a found flag. On a miss they return the original string and `false`. `trim_prefix` and `trim_suffix` return only the string.
- `index` returns the byte index of the first match, or `-1` on a miss. `last_index` is the reverse search.

## Effectful package: `binaric-primitives-effectful`

| root | effects | what it does |
| --- | --- | --- |
| `read_file_all` | `fs` | reads a whole file under `(cap fs_root)` in 4096-byte chunks and closes it with `fs_close/2`; result `(sum (bytes) (i64))` |
| `write_file_all` | `fs` | creates or truncates a file under `(cap fs_root)` and writes all bytes; result `(sum () (i64))` |
| `sha256_hex` | `crypto` | SHA-256 of bytes, as lowercase hex |
| `hmac_sign_hex` | `crypto` | HMAC-SHA-256 of a message with a `(cap key:hmac_sha256)`, returned as a lowercase hex tag; the key cap is handed back |
| `hmac_verify_hex` | `crypto` | constant-time check of a hex HMAC-SHA-256 tag against a `(cap key:hmac_sha256)`; invalid hex fails closed; the key cap is handed back |
| `sched_timeout_recv` | `clock`, `sched` | creates a typed channel, schedules one message to arrive after a delay, receives it, and closes the receiver; returns the caps and close results |

Both file helpers use the total close (`fs_close/2`), so no `(cap file)` appears in their results. A read or write error takes precedence over a close error. On a missing file `read_file_all` returns tag 1 with errno 2.

## Build and test

```sh
binaric project import-dir lib     # store every lib/*.sexpr
binaric project test               # run the manifest tests
binaric project build --all       # writes dist/binaric-primitives-{pure,effectful}.bnr
```

Sign and package (author and catalog keys are kept outside the repo):

```sh
binaric bundle sign dist/binaric-primitives-pure.bnr --key ~/.config/binaric/keys/author.bkey.json
binaric pkg record dist/binaric-primitives-pure.bnr --key ~/.config/binaric/keys/author.bkey.json \
  --name binaric-primitives-pure --seq 1 --license MIT \
  --copyright "Copyright (c) 2026 Creative Artistic Technology Camp" --manifest binaric.json \
  -o dist/binaric-primitives-pure.pkg.json
binaric pkg catalog-add ./catalog-src --record dist/binaric-primitives-pure.pkg.json \
  --bundle dist/binaric-primitives-pure.bnr --catalog-key ~/.config/binaric/keys/catalog.bkey.json \
  --author-trust keys/author.bpub.json
binaric pkg catalog-export ./catalog-src -o ./docs && touch docs/.nojekyll
```

Repeat the record and catalog-add steps for the effectful bundle (`--name binaric-primitives-effectful`).

## Layout

```text
binaric.json      manifest: roots, two bundle targets, tests
lib/              library sources (57 .sexpr files)
keys/             public keys only: author.bpub.json, catalog.bpub.json
catalog-src/      catalog source (records and countersigned head)
docs/             static catalog mirror served by GitHub Pages
dist/             build output (gitignored)
```
