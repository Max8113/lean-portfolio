import Ledger
open Ledger
-- Buggy variant WITHOUT the balance check (Nat subtraction truncates at 0).
-- Claim: it still conserves the total. FALSE: 10 is sent as 50, total grows to 50.
def stepBuggy (s : State) (t : Tx) : State :=
  if t.authorized then
    match t.dir with
    | .aToB => { a := s.a - t.amount, b := s.b + t.amount }
    | .bToA => { a := s.a + t.amount, b := s.b - t.amount }
  else s
example : total (stepBuggy ⟨10, 0⟩ ⟨true, .aToB, 50⟩) = total ⟨10, 0⟩ := by decide
