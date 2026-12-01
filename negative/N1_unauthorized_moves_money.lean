import Ledger
open Ledger
-- FALSE claim: an unauthorized transfer moves money. Expected: decide refutes it.
example : step ⟨100, 0⟩ ⟨false, .aToB, 30⟩ = ⟨70, 30⟩ := by decide
