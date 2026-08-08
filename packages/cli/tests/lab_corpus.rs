//! Integration test: every entry in `tests/lab-corpus/` must assemble,
//! run, and match its sibling `*.expected.json`.
//!
//! Where `tests/conformance/` is the ISA assembler net, `lab-corpus/`
//! is the machine-behaviour net: each entry is a program transcribed
//! from one of the four audited lab manuals, and the `expected.json`
//! asserts the stdout, exit code, port-write sequence, or memory the
//! manual documents. Adding an entry to the directory automatically
//! widens the assertion.

use std::process::Command;

fn cli_path() -> std::path::PathBuf {
    let mut p = std::env::current_exe().expect("current_exe");
    p.pop();
    p.pop();
    p.push(if cfg!(windows) { "m86.exe" } else { "m86" });
    p
}

fn corpus_dir() -> std::path::PathBuf {
    let manifest = std::env::var("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR");
    let mut p = std::path::PathBuf::from(manifest);
    p.pop(); // packages
    p.pop(); // workspace root
    p.push("tests");
    p.push("lab-corpus");
    p
}

#[test]
fn lab_corpus_all_pass() {
    let out = Command::new(cli_path())
        .arg("lab-corpus")
        .arg("--max-steps")
        .arg("100000000")
        .arg(corpus_dir())
        .output()
        .expect("spawn cli");

    let stdout = String::from_utf8_lossy(&out.stdout);
    assert!(
        out.status.success(),
        "lab-corpus failed: stdout={stdout}\nstderr={}",
        String::from_utf8_lossy(&out.stderr),
    );

    // The tally line reads "lab-corpus: n/m pass". We require every
    // entry to pass and at least 8 to guard against an empty corpus
    // silently passing (the runner bails on an empty dir, but keep
    // the guard so a partial checkout is still flagged loudly).
    let last = stdout
        .lines()
        .rfind(|l| l.contains("lab-corpus:"))
        .unwrap_or("");
    let head = last
        .split_once(':')
        .map(|(_, rest)| rest.split_whitespace().next().unwrap_or(""))
        .unwrap_or("");
    let parts: Vec<&str> = head.split('/').collect();
    assert_eq!(parts.len(), 2, "expected n/m header, got {head:?}");
    let pass: u32 = parts[0].parse().expect("pass count");
    let total: u32 = parts[1].parse().expect("total count");
    assert_eq!(pass, total, "lab-corpus: {pass}/{total} pass\n{stdout}");
    assert!(total >= 8, "expected ≥8 lab-corpus entries, found {total}",);
}
