import YM.QCD.Grass.Foundation
import YM.Massive.Target.Covers
import YM.Wilson.Law

/-! Microscopic regulator, in lattice units. The adjoint Wilson operator acts
on one set of Grassmann generators. All observables use the same integral. -/
noncomputable section
namespace SuperYM
open YM YM.Lattice YM.QCD.Lat YM.QCD.Grass MeasureTheory
open scoped BigOperators Matrix.Norms.Frobenius

def su2 : Gauge where
  n := 1
  imageGroup := {
    carrier := {X | X.val.det = 1}
    one_mem' := Matrix.det_one
    mul_mem' {X Y} hx hy := Matrix.det_mul X.val Y.val |>.trans (by rw [hx, hy, one_mul])
    inv_mem' {X} hx := by
      change (star X.val).det = 1
      rw [Matrix.star_eq_conjTranspose, Matrix.det_conjTranspose, hx, star_one] }
  closed_imageGroup := isClosed_eq (show Continuous fun X : GaugeU 1 => X.val.det from by fun_prop)
    continuous_const

abbrev Color := Fin 3
abbrev LinksAt (n : Side) := Wilson.Config su2 n
abbrev Mode (n : Side) := Site n × Pinor × Color
abbrev Insertion (n : Side) := LinksAt n → Alg (Mode n)

def pauli : Color → Pauli := ![sx, sy, sz]

def linkMatrix (u : su2.El) : Pauli := su2.mat u

/-- Ad(U) in the Pauli basis. Fundamental traces use tr(σa σb) = 2 δab. -/
def adjointLink (u : su2.El) (a b : Color) : ℂ :=
  (pauli a * linkMatrix u * pauli b * linkMatrix u⁻¹).trace / 2

/-- Antiperiodic time, periodic space. The seam is at the far side of the centered box. -/
def seam {n : Side} (x : Site n) (μ : Axis) : ℂ :=
  if μ = timeAxis ∧ (x μ).val + 1 = n.val / 2 then -1 else 1

def wilsonDirac {n : Side} (m : ℝ) (U : LinksAt n) (i j : Mode n) : ℂ :=
  (if i = j then (m : ℂ) + 4 else 0) - ∑ μ : Axis,
    ((if j.1 = i.1 + step μ then seam i.1 μ * lo μ i.2.1 j.2.1 *
       adjointLink (U (i.1, μ)) i.2.2 j.2.2 else 0) +
     (if j.1 = i.1 - step μ then seam j.1 μ * hi μ i.2.1 j.2.1 *
       adjointLink (U (j.1, μ)) j.2.2 i.2.2 else 0))

def majoranaKernel {n : Side} (m : ℝ) (U : LinksAt n) (i j : Mode n) : ℂ :=
  ∑ s : Pinor, Massive.chargeMatrix i.2.1 s * wilsonDirac m U (i.1, s, i.2.2) j

def fermionExponent {n : Side} (m : ℝ) (U : LinksAt n) : Alg (Mode n) :=
  ∑ i, ∑ j, (-majoranaKernel m U i j / 2) • (atom i * atom j)

/-- Finite Grassmann exponential. Its oriented top coefficient is the signed
Majorana weight, including at links where the Dirac matrix is singular. -/
def fermionWeight {n : Side} (m : ℝ) (U : LinksAt n) : Alg (Mode n) :=
  ∑ k ∈ Finset.range (Fintype.card (Mode n) / 2 + 1),
    ((Nat.factorial k : ℂ)⁻¹) • (fermionExponent m U) ^ k

def integrand {n : Side} (β m : ℝ) (O : Insertion n) (U : LinksAt n) : ℂ :=
  (Wilson.bare β U : ℂ) * coef Finset.univ (O U * fermionWeight m U)

def integral {n : Side} (β m : ℝ) (O : Insertion n) : ℂ :=
  ∫ U, integrand β m O U ∂(Wilson.prior su2 n)

def expectation {n : Side} (β m : ℝ) (O : Insertion n) : ℂ :=
  integral β m O / integral (n := n) β m 1

/-- Common bare tuning across physical periods. Lengths are in reference units. -/
structure Run where
  beta : ℕ → ℝ
  bareMass : ℕ → ℝ
  volumes : ℕ → ℕ

def side (v k : ℕ) : Side := ⟨2 * (k+1) * (v+4), by positivity⟩
def spacing (k : ℕ) : ℝ := (2 * ((k : ℝ) + 1))⁻¹
def Run.mean (C : Run) (v k : ℕ) := expectation (n := side v k) (C.beta k) (C.bareMass k)

def meshPoint {n : Side} (k : ℕ) (x : E4) : Site n :=
  wrap n (fun μ => ⌊x μ / spacing k⌋)

open Filter
open scoped Topology

/-- Full cutoff limit at each period followed by the run's volume subsequence. -/
def OrderedLimit (C : Run) (f : ℕ → ℕ → ℝ) (x : ℝ) : Prop :=
  ∃ box : ℕ → ℝ, (∀ v, Tendsto (f v) atTop (𝓝 (box v))) ∧
    Tendsto (box ∘ C.volumes) atTop (𝓝 x)

theorem orderedLimit_unique {C : Run} {f : ℕ → ℕ → ℝ} {x y : ℝ}
    (hx : OrderedLimit C f x) (hy : OrderedLimit C f y) : x = y := by
  obtain ⟨b, hb, h⟩ := hx
  obtain ⟨c, hc, h'⟩ := hy
  have e : b = c := funext fun v => tendsto_nhds_unique (hb v) (hc v)
  exact tendsto_nhds_unique (e ▸ h) h'

end SuperYM
