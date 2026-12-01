/-
Ledger: two accounts, a list of transactions, and a conservation invariant.

Model limits (read before trusting anything here):
* Balances are natural numbers; the model is pure (no IO, no concurrency).
* "authorized" is a plain flag; *how* authorization is decided is out of scope.
* These proofs are about this Lean model only. Any link to real code must be
  shown separately.
-/
namespace Ledger

structure State where
  a : Nat
  b : Nat
deriving DecidableEq, Repr

inductive Dir where
  | aToB
  | bToA
deriving DecidableEq, Repr

structure Tx where
  authorized : Bool
  dir : Dir
  amount : Nat
deriving DecidableEq, Repr

def total (s : State) : Nat := s.a + s.b

/-- One transaction. Rejected (state unchanged) if unauthorized or underfunded. -/
def step (s : State) (t : Tx) : State :=
  if t.authorized then
    match t.dir with
    | .aToB => if t.amount ≤ s.a then { a := s.a - t.amount, b := s.b + t.amount } else s
    | .bToA => if t.amount ≤ s.b then { a := s.a + t.amount, b := s.b - t.amount } else s
  else s

/-- Run a whole list of transactions from left to right. -/
def run (s : State) (ts : List Tx) : State := ts.foldl step s

/-! ## Specification (theorem statements fixed before proving) -/

/-- Invariant 1: a single step never creates or destroys money. -/
theorem step_total (s : State) (t : Tx) : total (step s t) = total s := by
  obtain ⟨auth, dir, amt⟩ := t
  cases auth
  · simp [step]
  · cases dir
    · by_cases hc : amt ≤ s.a <;> simp [step, total, hc] <;> omega
    · by_cases hc : amt ≤ s.b <;> simp [step, total, hc] <;> omega

/-- Invariant 2: any sequence of transactions conserves the total. -/
theorem run_total (ts : List Tx) : ∀ s : State, total (run s ts) = total s := by
  induction ts with
  | nil => intro s; rfl
  | cons t ts ih =>
    intro s
    show total (run (step s t) ts) = total s
    rw [ih, step_total]

/-- Unauthorized transactions never change the state. -/
theorem step_unauthorized (s : State) (t : Tx) (h : t.authorized = false) :
    step s t = s := by
  simp [step, h]

/-- A list consisting only of unauthorized transactions leaves the state unchanged. -/
theorem run_unauthorized (ts : List Tx) (h : ∀ t ∈ ts, t.authorized = false) :
    ∀ s : State, run s ts = s := by
  induction ts with
  | nil => intro s; rfl
  | cons t ts ih =>
    intro s
    show run (step s t) ts = s
    rw [step_unauthorized s t (h t (by simp))]
    exact ih (fun t' ht' => h t' (by simp [ht'])) s

/-- An underfunded transfer from A is rejected. -/
theorem underfunded_rejected (s : State) (amt : Nat) (h : s.a < amt) :
    step s ⟨true, .aToB, amt⟩ = s := by
  have hn : ¬ amt ≤ s.a := by omega
  simp [step, hn]

#print axioms step_total
#print axioms run_total
#print axioms step_unauthorized
#print axioms run_unauthorized
#print axioms underfunded_rejected

/-! ## Positive concrete tests (must all be checked by the kernel) -/

example : step ⟨100, 0⟩ ⟨true, .aToB, 30⟩ = ⟨70, 30⟩ := by decide
example : step ⟨100, 0⟩ ⟨false, .aToB, 30⟩ = ⟨100, 0⟩ := by decide
example : step ⟨10, 5⟩ ⟨true, .aToB, 11⟩ = ⟨10, 5⟩ := by decide
example : step ⟨10, 5⟩ ⟨true, .bToA, 5⟩ = ⟨15, 0⟩ := by decide
example : run ⟨50, 50⟩ [⟨true, .aToB, 20⟩, ⟨true, .bToA, 70⟩, ⟨false, .aToB, 99⟩] = ⟨100, 0⟩ := by decide
example : total (run ⟨7, 3⟩ [⟨true, .aToB, 7⟩, ⟨true, .bToA, 1⟩]) = 10 := by decide

end Ledger
