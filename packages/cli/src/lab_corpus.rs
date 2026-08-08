//! `m86 lab-corpus` — assert every entry in the lab-manual regression
//! corpus against its sibling `*.expected.json`.
//!
//! The corpus is the audit's measurement backbone (docs/lab-manual-audit.md,
//! PR 0): each entry is a faithful transcription of a program from one of
//! the four lab manuals, run as written (or with a documented adaptation).
//! A future PR that widens the toolchain moves the `n/m` tally; a
//! regression in the assembler, encoder, INT 21h layer, or 8255 device
//! model makes an entry stop passing, and CI flags it.
//!
//! Entry format: `program.asm` + `program.expected.json`
//!
//! ```json
//! {
//!   "stdout": "Element found at position : 2",
//!   "exit_code": 50,
//!   "max_steps": 100000,
//!   "out": {
//!     "0xffc6": { "values": [128] },
//!     "0xd400": { "pattern": [1, 2, 3, 4, 5, 6], "repeats": 100 }
//!   },
//!   "mem": { "gcd": [5, 0] }
//! }
//! ```
//!
//! `out` keys are the manual's hexadecimal port numbers; each value is an
//! ordered list (`values`) or a repeating list (`pattern` x `repeats`) of
//! bytes the program must write to that port. `mem` keys are labels
//! resolved through the assembler's symbol table, asserted as the bytes
//! present after the program halts.

use std::collections::HashMap;
use std::fs;
use std::io::Write as _;
use std::path::{Path, PathBuf};

use anyhow::{bail, Context};
use serde::Deserialize;

use crate::include;
use modern8086_assembler::{assemble, Dialect};
use modern8086_core::{seg_off, Cpu};

#[derive(Deserialize)]
struct Seg {
    bytes: Vec<i64>,
    #[serde(default)]
    repeats: Option<usize>,
}

#[derive(Deserialize)]
struct ExpectedPort {
    #[serde(default)]
    values: Option<Vec<i64>>,
    #[serde(default)]
    pattern: Option<Vec<i64>>,
    #[serde(default)]
    repeats: Option<usize>,
    #[serde(default)]
    segments: Option<Vec<Seg>>,
}

impl ExpectedPort {
    fn to_list(&self) -> Vec<u8> {
        fn as_u8(x: i64) -> u8 {
            u8::try_from(x).expect("port value must be in 0..=255")
        }
        let mut out: Vec<u8> = Vec::new();
        if let Some(v) = &self.values {
            out.extend(v.iter().copied().map(as_u8));
        }
        if let Some(p) = &self.pattern {
            let reps = self.repeats.unwrap_or(1);
            for _ in 0..reps {
                out.extend(p.iter().copied().map(as_u8));
            }
        }
        if let Some(segs) = &self.segments {
            for seg in segs {
                let reps = seg.repeats.unwrap_or(1);
                for _ in 0..reps {
                    out.extend(seg.bytes.iter().copied().map(as_u8));
                }
            }
        }
        out
    }
}

#[derive(Deserialize)]
struct Expected {
    #[serde(default)]
    stdout: Option<String>,
    #[serde(default)]
    exit_code: Option<u8>,
    #[serde(default)]
    max_steps: Option<usize>,
    #[serde(default)]
    out: HashMap<String, ExpectedPort>,
    #[serde(default)]
    mem: HashMap<String, Vec<i64>>,
}

fn expected_path(asm: &Path) -> PathBuf {
    let mut p = asm.to_path_buf();
    p.set_extension("expected.json");
    p
}

fn check_entry(asm: &Path, max_steps_default: usize) -> anyhow::Result<()> {
    let raw = fs::read_to_string(asm)?;
    let source = include::resolve(&raw, asm)?;
    let img = match assemble(&source, Dialect::default()) {
        Ok(img) => img,
        Err(e) => {
            return Err(anyhow::anyhow!("assemble failed: {e}"));
        }
    };

    let exp: Expected = {
        let text = fs::read_to_string(expected_path(asm))
            .with_context(|| format!("missing {}", expected_path(asm).display()))?;
        serde_json::from_str(&text).context("expected.json parse")?
    };

    let mut cpu = Cpu::new();
    cpu.load_com(&img.bytes);
    let cap = exp.max_steps.unwrap_or(max_steps_default);
    cpu.run_until_halt(cap);

    if let Some(ec) = exp.exit_code {
        if cpu.exit_code != Some(ec) {
            bail!("exit: expected {ec}, got {:?}", cpu.exit_code.unwrap_or(0));
        }
    }
    if let Some(expected) = &exp.stdout {
        let got = String::from_utf8_lossy(&cpu.stdout);
        if got != expected.as_str() {
            bail!("stdout: expected {expected:?}, got {got:?}");
        }
    }
    for (key, expect) in &exp.out {
        let port = parse_port_key(key)?;
        let want = expect.to_list();
        let got: Vec<u8> = cpu
            .out_log
            .iter()
            .filter(|w| w.port == port)
            .map(|w| w.value as u8)
            .collect();
        if got != want {
            bail!(
                "port {key}: expected {} writes {:?}, got {} {:?}",
                want.len(),
                want,
                got.len(),
                got,
            );
        }
    }
    for (label, expect) in &exp.mem {
        let Some(&off) = img.labels.get(label) else {
            bail!("memory label {label:?} not in symbol table");
        };
        for (i, &byte) in expect.iter().enumerate() {
            let lin = seg_off(cpu.regs.cs, off.wrapping_add(i as u16));
            let got = cpu.mem.read_u8(lin);
            let want = u8::try_from(byte).expect("memory byte must be in 0..=255");
            if got != want {
                bail!("mem[{label}+{i}]: expected {want:#04x}, got {got:#04x}");
            }
        }
    }
    Ok(())
}

fn parse_port_key(key: &str) -> anyhow::Result<u16> {
    if let Some(hex) = key.strip_prefix("0x").or_else(|| key.strip_prefix("0X")) {
        return u16::from_str_radix(hex, 16).with_context(|| format!("port key {key:?}"));
    }
    key.parse().with_context(|| format!("port key {key:?}"))
}

fn walk(dir: &Path, excludes: &[String]) -> anyhow::Result<Vec<PathBuf>> {
    let mut files: Vec<PathBuf> = Vec::new();
    if dir.is_file() {
        if dir.extension().is_some_and(|e| e == "asm") {
            files.push(dir.to_path_buf());
        }
        return Ok(files);
    }
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let path = entry.path();
        if path.is_dir() {
            files.extend(walk(&path, excludes)?);
        } else if path.extension().is_some_and(|e| e == "asm")
            && excludes.iter().all(|x| !path.to_string_lossy().contains(x))
        {
            files.push(path);
        }
    }
    files.sort();
    Ok(files)
}

pub fn run(path: &Path, max_steps_default: usize) -> anyhow::Result<u8> {
    let files = walk(path, &[])?;
    if files.is_empty() {
        bail!("no .asm entries found under {}", path.display());
    }
    let mut pass = 0usize;
    let mut out = std::io::stdout().lock();
    for asm in &files {
        let rel = asm.to_string_lossy();
        match check_entry(asm, max_steps_default) {
            Ok(()) => {
                pass += 1;
                writeln!(out, "pass  {rel}")?;
            }
            Err(e) => {
                writeln!(out, "FAIL  {rel}: {e:#}")?;
            }
        }
    }
    writeln!(out, "----")?;
    writeln!(out, "lab-corpus: {pass}/{} pass", files.len())?;
    Ok(u8::from(pass != files.len()))
}
