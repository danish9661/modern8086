# Tests

Top-level test suites that span multiple packages.

- `conformance/` — opcode-by-opcode 8086 ISA tests (`program.asm` + `expected.json`).
- `lab-corpus/` — lab-manual transcriptions with asserted behaviour
  (stdout / exit / ports / memory); see its README. Run via
  `m86 lab-corpus tests/lab-corpus`, gated by a CLI integration test.
- `dialects/` — corpus of programs in the `emu8086` and `nasm` dialects.
- `fixtures/` — shared inputs.

Per-package unit tests live next to their code under `packages/*/src/`.
