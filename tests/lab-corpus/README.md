# Lab-manual corpus

The audit's measurement backbone (PR 0 in `docs/lab-manual-audit.md`).
Every entry is a program transcribed from one of the four lab manuals,
with the manual's documented outputs asserted by a sibling
`*.expected.json`. Run them all with:

```bash
m86 lab-corpus tests/lab-corpus
```

A CLI integration test (`packages/cli/tests/lab_corpus.rs`) asserts the
whole tree passes, so CI flags any regression in the assembler,
encoder, INT 21h layer, or 8255 device model the moment it breaks a
manual program's behaviour.

## What an entry looks like

```
m1_hashemite/exp6_7seg.asm          program (manual provenance in the
m1_hashemite/exp6_7seg.expected.json  header; documented adaptations)
```

`expected.json` keys:

| Key | Meaning |
| --- | --- |
| `stdout` | exact stdout the program must emit (optional) |
| `exit_code` | exit code (`INT 21h fn 4Ch`) the program must return (optional) |
| `max_steps` | step cap for the run (default 1M) |
| `out` | map of port → expected write sequence; keys are the manual's hex port numbers (`0xff10`). Each value is `{ "values": [...] }`, `{ "pattern": [...], "repeats": n }`, or `{ "segments": [ { "bytes": [...], "repeats": n }, ... ] }` |
| `mem` | label → expected bytes, resolved through the assembler's symbol table and read from emulated memory after the run |

## Fidelity rules

* Programs are transcribed **as written** wherever the toolchain can
  run them. Each file header cites the manual, experiment, and page.
* Where a program cannot run as written, the header documents the
  deviation and the reason (full-segment form → `.com` layout, a
  hanging loop → exit, delay magnitude → shortened). Adaptations never
  change the asserted behaviour.
* The exit code is often the leftover `AL` register and is asserted as
  observed, with a header note (e.g. M1 Exp 6 exits with 10 because
  `.INC AL` leaves 10 at loop end). The manual programs don't reset a
  register before terminating.

## Coverage matrix

| Entry | Manual | What it exercises |
| --- | --- | --- |
| `m1_hashemite/exp6_7seg.asm` | M1 Exp 6 (p. 47) | 8255 control word 80h + 1..9 on PA, M1 `0FF10h..` chip, AL-leftover exit |
| `m1_hashemite/exp7_dotmatrix.asm` | M1 Exp 7 (p. 49) | port C row select + PA LED data, M1 chip |
| `m2_gopalan/2_5_d_gcd.asm` | M2 2.5.D | DIV/remainder loop, Euclidean gcd(5,15)=5 stored, mem oracle |
| `m2_gopalan/4_1_largest.asm` | M2 4.1 | LEA/cmp branch scan, array largest 76h → mem oracle |
| `m2_gopalan/8_2_sevenseg.asm` | M2 8.2 | 8255 M2 base `0D400h`, PC digit-select pattern, LODSB display, timing loop structure |
| `m3_sriindu/traffic_light.asm` | M3 traffic-light | 8255 M3 pitch-2 chip (FFC0h/FFC2h/FFC4h/FFC6h), full cycle port sequences |
| `m4_shankar/binary_search.asm` | M4 prog 1 | binary search on 16-bit array, int 21h 09h/02h output |
| `m4_shankar/ncr_recursive.asm` | M4 prog 4 | recursive PROC nCr (6C3=20), AAM, stdout "20" |