# Proof report

Toolchain: `leanprover/lean4:v4.36.0` · created 2026-12-02 00:00

| File | Kind | Expected | Found | Axioms | Exit | Time | SHA-256 (16) | Result |
|---|---|---|---|---|---|---|---|---|
| Ledger.lean | positive | - | clean | Quot.sound, propext | 0 | 0.9s | 1ca547391cb90304 | PASS |
| Payment.lean | positive | - | clean | propext | 0 | 2.0s | e37f8fd26554de36 | PASS |
| negative/N1_unauthorized_moves_money.lean | negative | decide_false | exit_nonzero, decide_false | - | 1 | 0.7s | a0e674e009f4d773 | PASS |
| negative/N2_no_balance_check.lean | negative | decide_false | exit_nonzero, decide_false | - | 1 | 0.7s | 09f0c80887f44090 | PASS |
| negative/N3_sorry.lean | negative | sorry | sorry | sorryAx | 0 | 0.8s | 7c7b7a27fa65ff38 | PASS |
| negative/N4_custom_axiom.lean | negative | nonstandard_axiom | nonstandard_axiom:cheat | cheat | 0 | 0.7s | e1c7ce73969ccbce | PASS |

**Overall: PASS**

Limits: only axioms of declarations with `#print axioms` in the file are checked; results concern the Lean model, not any real system.
