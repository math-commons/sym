import SuperYM.Lattice

namespace SuperYM
open YM YM.Lattice Filter
open scoped Topology
noncomputable section

def rectangle (p q : ℕ) : Walk :=
  List.replicate p (posDir 0) ++ List.replicate q (posDir timeAxis) ++
  List.replicate p (negDir 0) ++ List.replicate q (negDir timeAxis)

def wilsonLoop {n : Side} (p q : ℕ) : Insertion n := fun U =>
  ((su2.mat (travel U 0 (rectangle p q))).trace / 2) • 1

abbrev LoopTable := ℕ → ℕ → ℕ → ℕ → ℂ

def coupledLoops (C : Run) : LoopTable :=
  fun v k p q => C.mean v k (wilsonLoop p q)

/-- Same fundamental trace and Wilson action, with the fermion integral removed. -/
def pureLoops (C : Run) : LoopTable := fun v k p q =>
  Wilson.moment (G := su2) (n := side v k) (C.beta k)
    (fun U => (linkMatrix (travel U 0 (rectangle p q))).trace / 2)

/-- R² times the mixed log derivative for a square, divided by the infinite-volume
tree coefficient for SU(2) fundamental generators with tr(Ta Tb) = δab/2. -/
def squareTree : ℝ := (3/4 : ℝ) * (Real.pi + 2) / (4 * Real.pi ^ 2)

def loopSide (k : ℕ) (r : ℝ) : ℕ := ⌊r / spacing k⌋₊

def creutzG2 (loops : LoopTable) (v k : ℕ) (r : ℝ) : ℝ :=
  let p := loopSide k r
  let w := fun i j => (loops v k i j).re
  let ratio := w (p+1) (p+1) * w p p / (w (p+1) p * w p (p+1))
  Real.log ratio * (-((p : ℝ) + 1/2)^2 / squareTree)

def loopDomain (loops : LoopTable) (v k : ℕ) (r : ℝ) : Prop :=
  let p := loopSide k r
  ∀ i j : Fin 2, 0 < (loops v k (p+i.val) (p+j.val)).re ∧
    (loops v k (p+i.val) (p+j.val)).im = 0

/-- The challenge measures square loops at side lengths 0 < r ≤ 1. Every box has period ≥ 4. -/
def LoopMeasurement (C : Run) (loops : LoopTable) (r g2 : ℝ) : Prop :=
  (∀ v, ∀ᶠ k in atTop, loopDomain loops v k r) ∧
    OrderedLimit C (fun v k => creutzG2 loops v k r) g2

def LoopLaw (C : Run) (loops : LoopTable) (b₀ : ℝ) : Prop :=
  ∃ g2 : ℝ → ℝ, (∀ r, 0 < r → r ≤ 1 → 0 < g2 r ∧ LoopMeasurement C loops r (g2 r)) ∧
    Tendsto (fun r => (g2 r)⁻¹ / Real.log r⁻¹) (𝓝[>] 0) (𝓝 (b₀ / (8 * Real.pi^2)))

def MeasuredCouplingSq (C : Run) := LoopMeasurement C (coupledLoops C)
def OneLoopLaw (C : Run) := LoopLaw C (coupledLoops C)

/-- Separate control problem. The pure theory may tune its own bare coupling. -/
def PureGaugeControl : Prop :=
  ∃ C : Run, StrictMono C.volumes ∧ Tendsto C.beta atTop atTop ∧
    (∀ k, 0 < C.beta k) ∧ LoopLaw C (pureLoops C) (22/3)

theorem loopLaw_unique {C : Run} {loops : LoopTable} {b d : ℝ}
    (hb : LoopLaw C loops b) (hd : LoopLaw C loops d) : b = d := by
  obtain ⟨g, hg, h⟩ := hb
  obtain ⟨f, hf, h'⟩ := hd
  have small : ∀ᶠ r : ℝ in 𝓝[>] 0, r < 1 :=
    mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (by norm_num : (0 : ℝ) < 1))
  have eqn : g =ᶠ[𝓝[>] 0] f := by
    filter_upwards [self_mem_nhdsWithin, small] with r hr hr'
    exact orderedLimit_unique (hg r hr hr'.le).2.2 (hf r hr hr'.le).2.2
  have equalSlope := tendsto_nhds_unique
    (h.congr' (eqn.mono fun r e => congrArg (fun y : ℝ => y⁻¹ / Real.log r⁻¹) e)) h'
  exact (div_left_inj' (by positivity : (8 : ℝ) * Real.pi^2 ≠ 0)).mp equalSlope

end
end SuperYM
