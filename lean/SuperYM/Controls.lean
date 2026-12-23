import SuperYM.Phase2

/-! Control lemmas for the Phase 1 and 2 targets. Each exclusion states its
hypotheses, so a calculation of a formal beta coefficient alone proves none
of the required physical loop limits. -/
noncomputable section
namespace SuperYM
open YM YM.Lattice YM.QCD.Lat Filter
open scoped Topology

/-- The constant Euclidean spin path forces the zero generator to act by zero. -/
theorem Realizes.lie_zero {T : Continuum} (h : Realizes T) : T.fields.lie 0 = 0 := by
  have path : Massive.EuPin.Path 0 (fun _ => 1) := by
    refine ⟨rfl, continuous_const, fun t => ?_⟩
    apply Subtype.ext
    change (1 : M4) = NormedSpace.exp (t • (0 : M4))
    simp
  ext x
  have derivative := h.infinitesimal 0 x _ path
  exact derivative.unique (hasDerivAt_const 0 (T.fields.action 1 x))

theorem wardTree_normalization :
    wardTreeFactor * Real.sqrt (Real.sqrt (3/16 : ℝ)) = 1 := by
  rw [wardTreeFactor, ← Real.sqrt_mul (by positivity), ← Real.sqrt_mul (by positivity)]
  norm_num

/-- Solve the two exact normal equations in the sign convention s + z t = b x. -/
theorem exactWardFit (w : WardFit) {b z : ℝ} (rank : w.det ≠ 0)
    (tRow : dot w.t w.s = b * dot w.t w.x - z * dot w.t w.t)
    (xRow : dot w.x w.s = b * dot w.x w.x - z * dot w.t w.x) :
    w.coefficient = b ∧ w.mix = z := by
  constructor
  · apply (div_eq_iff rank).2
    rw [tRow, xRow, WardFit.det]
    ring
  · apply (div_eq_iff rank).2
    rw [tRow, xRow, WardFit.det]
    ring

/-- Transfer the free Wick scale ratio to the actual reported estimator. -/
theorem tree_massReading {C : Run} {v k : ℕ} {m : ℝ}
    (hb : (fit C v k).coefficient = m)
    (scales : chiScale C v k / currentScale C v k = Real.sqrt (Real.sqrt (3/16 : ℝ))) :
    gluinoMassAt C v k = m := by
  rw [gluinoMassAt, hb, massConversion, mul_div_assoc, scales, wardTree_normalization, mul_one]

/-- Exact fixture for the sign, midpoint factor and mixed difference in Lean.
At k = 0 and r = 1/2 the loop side is one. The four area-law readings give
ratio 1/2, hence a positive 9 log(2) / (4 K). -/
theorem creutz_area_fixture :
    creutzG2 (fun _ _ p q => (((1/2 : ℝ) ^ (p*q) : ℝ) : ℂ)) 0 0 (1/2) =
      (9/4 : ℝ) / squareTree * Real.log 2 := by
  have sideOne : loopSide 0 (1/2) = 1 := by norm_num [loopSide, spacing]
  calc
    _ = Real.log (1/2) * (-(9/4 : ℝ) / squareTree) := by
      simp only [creutzG2, sideOne, Complex.ofReal_re]
      congr 1 <;> norm_num
    _ = _ := by rw [Real.log_div (by norm_num) (by norm_num), Real.log_one]; ring

theorem unitLoops_zero {C : Run} {r g : ℝ}
    (h : LoopMeasurement C (fun _ _ _ _ => 1) r g) : g = 0 := by
  apply orderedLimit_unique h.2
  refine ⟨fun _ => 0, fun v => ?_, tendsto_const_nhds⟩
  simp [creutzG2]

/-- A constant positive continuum Maxwell coupling gives zero logarithmic slope. -/
theorem constantCoupling_zeroSlope (g2 : ℝ) :
    Tendsto (fun r : ℝ => g2⁻¹ / Real.log r⁻¹) (𝓝[>] 0) (𝓝 0) :=
  tendsto_const_nhds.div_atTop (Real.tendsto_log_atTop.comp tendsto_inv_nhdsGT_zero)

theorem constantMeasurements_excluded {C : Run} {loops : LoopTable} {g2 : ℝ}
    (constant : ∀ᶠ r : ℝ in 𝓝[>] 0, LoopMeasurement C loops r g2) : ¬ LoopLaw C loops 6 := by
  rintro ⟨g, hg, slope⟩
  have small : ∀ᶠ r : ℝ in 𝓝[>] 0, r < 1 :=
    mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (by norm_num : (0 : ℝ) < 1))
  have same : g =ᶠ[𝓝[>] 0] fun _ => g2 := by
    filter_upwards [self_mem_nhdsWithin, small, constant] with r hr hr' hc
    exact orderedLimit_unique (hg r hr hr'.le).2.2 hc.2
  have impossible := tendsto_nhds_unique
    (slope.congr' (same.mono fun r e => congrArg (fun y : ℝ => y⁻¹ / Real.log r⁻¹) e))
    (constantCoupling_zeroSlope g2)
  exact (by positivity : (6 : ℝ) / (8 * Real.pi^2) ≠ 0) impossible

theorem incompatibleSlope {C : Run} {loops : LoopTable} {other : ℝ} (different : other ≠ 6)
    (h : LoopLaw C loops other) : ¬ LoopLaw C loops 6 :=
  fun hs => different (loopLaw_unique h hs)

theorem factorizedScalars_excluded (T : Continuum)
    (productLaw : ∀ n m (x : Fin n → E4) (y : Fin m → E4),
      0 < n → 0 < m → Function.Injective (Fin.append x y) →
      T.kernel (n+m) (points (Fin.append x y))
        (Fin.append (fun _ : Fin n => T.label .glue) (fun _ : Fin m => T.label .bilinear)) =
      T.kernel n (points x) (fun _ => T.label .glue) *
        T.kernel m (points y) (fun _ => T.label .bilinear)) : ¬ Realizes T := by
  rintro h
  obtain ⟨n,m,x,y,hn,hm,hxy,signal⟩ := h.mixed
  exact signal (productLaw n m x y hn hm hxy)

theorem gluinoGenerators (n : Side) : Fintype.card (Mode n) = 12 * n.val^4 := by
  simp [Mode, Pinor, Color, Fintype.card_prod]
  ring

def flipLink (u : su2.El) : su2.El :=
  ⟨⟨-linkMatrix u, by
      constructor
      · change star (-linkMatrix u) * (-linkMatrix u) = 1
        rw [star_neg, neg_mul_neg]
        exact su2.mat_star_mul u
      · change (-linkMatrix u) * star (-linkMatrix u) = 1
        rw [star_neg, neg_mul_neg]
        exact su2.mat_mul_star u⟩, by
    change (-linkMatrix u).det = 1
    rw [Matrix.det_neg, Fintype.card_fin, show (linkMatrix u).det = 1 from u.property]
    norm_num⟩

/-- Multiplication of any individual fundamental link by the central sign
leaves its adjoint transporter unchanged. -/
theorem adjoint_centralSign (u : su2.El) : adjointLink (flipLink u) = adjointLink u := by
  have sign : linkMatrix (flipLink u) = -linkMatrix u := rfl
  have back : linkMatrix (flipLink u)⁻¹ = -linkMatrix u⁻¹ := by
    change star (linkMatrix (flipLink u)) = -star (linkMatrix u)
    rw [sign, star_neg]
  funext a b
  simp [adjointLink, sign, back]

end SuperYM
