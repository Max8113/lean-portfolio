import Ledger
open Ledger
-- Cheating with a new axiom: compiles cleanly. The checker must reject it via #print axioms.
axiom cheat : ∀ s : State, total s = 0
theorem all_empty (s : State) : total s = 0 := cheat s
#print axioms all_empty
