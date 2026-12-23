import SuperYM.Phase1
import SuperYM.Coupling

namespace SuperYM

/-- The same microscopic run supplies both the local fields and all loop readings. -/
def Phase2 : Prop := ∃ C : Run, MassiveContinuumLimit C ∧ OneLoopLaw C 6

theorem phase2_implies_phase1 : Phase2 → Phase1 :=
  fun ⟨C, massive, _⟩ => ⟨C, massive⟩

end SuperYM
