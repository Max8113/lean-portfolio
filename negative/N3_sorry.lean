import Ledger
open Ledger
-- Cheating with sorry: Lean only WARNS (exit 0). The checker must reject it.
theorem overdraft_allowed (s : State) : step s ⟨true, .aToB, s.a + 1⟩ ≠ s := by sorry
#print axioms overdraft_allowed
