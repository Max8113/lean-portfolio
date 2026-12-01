import Lean

namespace Payment

-- Pure, deliberately tiny specification: natural-number balances; no IO.
def transfer (authorized : Bool) (balance amount : Nat) : Nat :=
  if authorized && decide (amount ≤ balance) then balance - amount else balance

theorem unauthorized_unchanged (balance amount : Nat) :
    transfer false balance amount = balance := by
  simp [transfer]

theorem sufficient_funds (balance amount : Nat) (h : amount ≤ balance) :
    transfer true balance amount + amount = balance := by
  simp [transfer, h, Nat.sub_add_cancel h]

theorem insufficient_unchanged (balance amount : Nat) (h : ¬ amount ≤ balance) :
    transfer true balance amount = balance := by
  simp [transfer, h]

#print axioms unauthorized_unchanged
#print axioms sufficient_funds
#print axioms insufficient_unchanged

example : transfer true 100 30 = 70 := by decide
example : transfer false 100 30 = 100 := by decide
example : transfer true 100 101 = 100 := by decide

end Payment
