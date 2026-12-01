# Lean 4 portfolio: verified ledger model + proof checker

Small, honest demo of formal verification in Lean 4 (v4.36.0, no Mathlib).

## What is proved (`Ledger.lean`)
A two-account ledger processes a list of transactions (authorized flag, direction, amount).
Invalid transactions (unauthorized or underfunded) are rejected.

| Theorem | Statement |
|---|---|
| `step_total` | one transaction never creates or destroys money |
| `run_total` | **any** sequence of transactions conserves the total (induction) |
| `step_unauthorized` | an unauthorized transaction never changes the state |
| `run_unauthorized` | a sequence of only unauthorized transactions changes nothing |
| `underfunded_rejected` | a transfer larger than the balance is rejected |

Plus 6 concrete kernel-checked examples. Axioms used: only Lean's standard `propext`, `Quot.sound`.
`Payment.lean` is a smaller single-transfer model (3 theorems).

## Negative tests (`negative/`), each must be rejected for the stated reason
| File | Why it must fail |
|---|---|
| N1 | false claim: unauthorized transfer moves money → `decide` refutes |
| N2 | buggy model without balance check does **not** conserve money → `decide` refutes (shows the check matters) |
| N3 | proof via `sorry`: Lean exits 0 with only a warning → checker rejects |
| N4 | proof via a self-declared axiom: compiles cleanly → checker rejects via `#print axioms` |

N3/N4 are the point: **a green Lean exit code is not proof**. `check.py` enforces that.

## Reproduce
```
lake build
python check.py      # writes logs/ and PROOF_REPORT.md; exit 1 on any mismatch (CI gate)
```

## Limits
- Proofs concern this Lean model only; correspondence to real code is not shown.
- Pure model: no concurrency, overflow or authorization logic.
- `check.py` inspects axioms only for declarations that have `#print axioms` in the file.
