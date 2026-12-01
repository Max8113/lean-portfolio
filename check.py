"""Proof checker (ProofGuard seed): exit code alone is NOT trusted.

Positive files pass only if: exit 0, no `sorry`, and every `#print axioms`
line lists only Lean's standard axioms. Negative files pass only if they are
REJECTED for the expected reason. Writes logs/, PROOF_REPORT.md; exit 1 on any
mismatch (usable as a CI gate).

Usage:  python check.py
"""
import hashlib
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
LOGS = ROOT / "logs"
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}

# file -> (kind, expected rejection reason for negatives)
CASES = {
    "Ledger.lean": ("positive", None),
    "Payment.lean": ("positive", None),
    "negative/N1_unauthorized_moves_money.lean": ("negative", "decide_false"),
    "negative/N2_no_balance_check.lean": ("negative", "decide_false"),
    "negative/N3_sorry.lean": ("negative", "sorry"),
    "negative/N4_custom_axiom.lean": ("negative", "nonstandard_axiom"),
}


def lean(*args, timeout=600):
    return subprocess.run(["lake", *args], cwd=ROOT, capture_output=True,
                          text=True, encoding="utf-8", errors="replace", timeout=timeout)


def analyse(log: str, code: int) -> list[str]:
    """Return the list of reasons why this file is NOT a clean proof."""
    reasons = []
    if code != 0:
        reasons.append("exit_nonzero")
    if re.search(r"is false", log) and "decide" in log:
        reasons.append("decide_false")
    if "declaration uses `sorry`" in log or "sorryAx" in log:
        reasons.append("sorry")
    for line in re.findall(r"depends on axioms: \[(.*?)\]", log):
        extra = {a.strip() for a in line.split(",") if a.strip()} - STANDARD_AXIOMS - {"sorryAx"}
        if extra:
            reasons.append("nonstandard_axiom:" + ",".join(sorted(extra)))
    return reasons


def main() -> int:
    LOGS.mkdir(exist_ok=True)
    toolchain = (ROOT / "lean-toolchain").read_text().strip()
    build = lean("build")
    if build.returncode != 0:
        print(build.stdout, build.stderr)
        return 1
    rows, ok_all = [], True
    for rel, (kind, expected) in CASES.items():
        path = ROOT / rel
        t0 = time.perf_counter()
        p = lean("env", "lean", rel)
        secs = time.perf_counter() - t0
        log = p.stdout + p.stderr
        (LOGS / (path.stem + ".log")).write_text(log, encoding="utf-8")
        reasons = analyse(log, p.returncode)
        if kind == "positive":
            ok = not reasons
        else:
            ok = any(r == expected or r.startswith(expected + ":") for r in reasons)
        ok_all &= ok
        axioms = sorted({a.strip() for l in re.findall(r"depends on axioms: \[(.*?)\]", log)
                         for a in l.split(",") if a.strip()})
        rows.append((rel, kind, expected or "-", ", ".join(reasons) or "clean",
                     ", ".join(axioms) or "-", p.returncode, f"{secs:.1f}s",
                     hashlib.sha256(path.read_bytes()).hexdigest()[:16],
                     "PASS" if ok else "FAIL"))
        print(f"{'PASS' if ok else 'FAIL'}  {rel}  ({', '.join(reasons) or 'clean'})")

    lines = ["# Proof report", "",
             f"Toolchain: `{toolchain}` · created {time.strftime('%Y-%m-%d %H:%M')}", "",
             "| File | Kind | Expected | Found | Axioms | Exit | Time | SHA-256 (16) | Result |",
             "|---|---|---|---|---|---|---|---|---|"]
    lines += ["| " + " | ".join(map(str, r)) + " |" for r in rows]
    lines += ["", f"**Overall: {'PASS' if ok_all else 'FAIL'}**", "",
              "Limits: only axioms of declarations with `#print axioms` in the file are checked; "
              "results concern the Lean model, not any real system."]
    (ROOT / "PROOF_REPORT.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("Overall:", "PASS" if ok_all else "FAIL")
    return 0 if ok_all else 1


if __name__ == "__main__":
    sys.exit(main())
