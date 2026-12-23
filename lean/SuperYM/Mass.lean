import SuperYM.Lattice

/-! Position-space Ward mass at reference separation 1. The fit and both
operator normalizations are functions of actual finite-lattice integrals. -/
noncomputable section
namespace SuperYM
open YM YM.Lattice YM.QCD.Lat YM.QCD.Grass Filter
open scoped BigOperators Topology

abbrev SpinField (n : Side) := Site n → Pinor → Insertion n

def clover {n : Side} (U : LinksAt n) (x : Site n) (μ ν : Axis) : Pauli :=
  let a := posDir μ
  let b := posDir ν
  let paths := [oriented a b, oriented b a.rev, oriented a.rev b.rev, oriented b.rev a]
  let q := (paths.map fun w => linkMatrix (travel U x w)).sum
  (8 * Complex.I)⁻¹ • (q - q.conjTranspose)

def strength {n : Side} (U : LinksAt n) (x : Site n) (μ ν : Axis) (b : Color) : ℂ :=
  (pauli b * clover U x μ ν).trace

def sigma (μ ν : Axis) : Spike := (2 : ℂ)⁻¹ • (gamma μ * gamma ν - gamma ν * gamma μ)

inductive SpinLabel where
  | chi | magnetic | supercurrent (μ : Axis) | mixing (μ : Axis)
  deriving DecidableEq

def spinFactor (label : SpinLabel) (i j : Axis) : Spike :=
  match label with
  | .chi => sigma i j
  | .magnetic => if j < timeAxis then sigma i j else 0
  | .supercurrent μ => -(sigma i j * gamma μ)
  | .mixing μ => if i = μ then gamma j else if j = μ then -gamma i else 0

/-- i < j accounts for the 1/2 in the full antisymmetric tensor contraction. -/
def spinField {n : Side} (label : SpinLabel) : SpinField n := fun x s U =>
  ∑ i : Axis, ∑ j : Axis, if i < j then
    ∑ b : Color, ∑ h : Pinor, (strength U x i j b * spinFactor label i j s h) •
      atom (x, h, b) else 0

def divergence {n : Side} (k : ℕ) (channel : Axis → SpinLabel) : SpinField n := fun x s U =>
  ∑ μ : Axis, ((2 * spacing k : ℂ)⁻¹) •
    (spinField (channel μ) (x + step μ) s U - spinField (channel μ) (x - step μ) s U)

def spinPair (C : Run) (v k : ℕ) (X Y : SpinField (side v k)) (t : ℝ) : Spike :=
  fun i j => C.mean v k (X (meshPoint k (t • basis timeAxis)) i * Y 0 j)

/-- Both spin components are left open. Right multiplying every probe by
the same unitary charge-conjugation matrix leaves the real Gram fit invariant. -/
abbrev Readings := Fin 2 → Spike

def readings (C : Run) (v k : ℕ) (X : SpinField (side v k)) : Readings :=
  fun j => spinPair C v k X (spinField .magnetic) (if j = 0 then 1 else 3/2)

def dot (A B : Readings) : ℝ :=
  ∑ t, ∑ i, ∑ j, ((star (A t i j)) * B t i j).re

structure WardFit where
  s : Readings
  t : Readings
  x : Readings

def fit (C : Run) (v k : ℕ) : WardFit :=
  ⟨readings C v k (divergence k .supercurrent),
   readings C v k (divergence k .mixing), readings C v k (spinField .chi)⟩

namespace WardFit
def det (w : WardFit) := dot w.t w.t * dot w.x w.x - (dot w.t w.x)^2

/-- Real least squares for S + z T = b X. -/
def mix (w : WardFit) : ℝ :=
  (dot w.t w.x * dot w.x w.s - dot w.x w.x * dot w.t w.s) / w.det

def coefficient (w : WardFit) : ℝ :=
  (dot w.t w.t * dot w.x w.s - dot w.t w.x * dot w.t w.s) / w.det
end WardFit

def current {n : Side} (z : ℝ) (μ : Axis) : SpinField n :=
  fun x h U => spinField (.supercurrent μ) x h U + (z : ℂ) • spinField (.mixing μ) x h U

def squareNorm (A : Spike) : ℝ := ∑ i, ∑ j, ‖A i j‖^2

/-- Divide each operator by the square root of its two-point matrix norm.
For the vector-spinor sum over all component pairs before taking the roots. -/
def chiScale (C : Run) (v k : ℕ) : ℝ :=
  Real.sqrt (Real.sqrt (squareNorm (spinPair C v k (spinField .chi) (spinField .chi) 1)))

def currentScale (C : Run) (v k : ℕ) : ℝ :=
  let J := current (n := side v k) (fit C v k).mix
  Real.sqrt (Real.sqrt (∑ μ : Axis, ∑ ν : Axis, squareNorm (spinPair C v k (J μ) (J ν) 1)))

/-- The free spin contractions have squared Frobenius norms in the ratio
144/768 = 3/16. Restore the canonical tree mass in the position-space scheme. -/
def wardTreeFactor : ℝ := Real.sqrt (Real.sqrt (16 / 3))

def massConversion (C : Run) (v k : ℕ) : ℝ :=
  wardTreeFactor * chiScale C v k / currentScale C v k

def gluinoMassAt (C : Run) (v k : ℕ) : ℝ :=
  (fit C v k).coefficient * massConversion C v k

/-- Sine squared of the angle between the two real fit columns. -/
def relativeGram (w : WardFit) : ℝ :=
  w.det / (dot w.t w.t * dot w.x w.x)

def calibrationResidual (C : Run) (v k : ℕ) : ℝ :=
  let w := fit C v k
  let residual := w.s + (w.mix : ℂ) • w.t - (w.coefficient : ℂ) • w.x
  massConversion C v k * Real.sqrt (dot residual residual / dot w.x w.x)

/-- A third separation and a different source test the fitted coefficient.
Use the response to χ itself as the unit, so loss of the probe signal alone
cannot suppress the residual. -/
def validationPair (C : Run) (v k : ℕ) (X : SpinField (side v k)) : Spike :=
  spinPair C v k X (spinField .chi) (5/4)

def validationResidual (C : Run) (v k : ℕ) : ℝ :=
  let w := fit C v k
  let atProbe := validationPair C v k
  let x := atProbe (spinField .chi)
  let residual := atProbe (divergence k .supercurrent) +
    (w.mix : ℂ) • atProbe (divergence k .mixing) - (w.coefficient : ℂ) • x
  massConversion C v k * Real.sqrt (squareNorm residual / squareNorm x)

def massDomain (C : Run) (v k : ℕ) : Prop :=
  0 < (fit C v k).det ∧ 0 < chiScale C v k ∧ 0 < currentScale C v k ∧
    0 < squareNorm (validationPair C v k (spinField .chi))

def MeasuredGluinoMass (C : Run) (m : ℝ) : Prop :=
  (∀ v, ∀ᶠ k in atTop, massDomain C v k) ∧
  (∃ δ : ℝ, 0 < δ ∧ ∀ᶠ j in atTop, ∀ᶠ k in atTop, δ ≤ relativeGram (fit C (C.volumes j) k)) ∧
  OrderedLimit C (gluinoMassAt C) m ∧ OrderedLimit C (calibrationResidual C) 0 ∧
  OrderedLimit C (validationResidual C) 0

end SuperYM
