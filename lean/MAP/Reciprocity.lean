import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.NumberTheory.Real.GoldenRatio
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

namespace MAP.Reciprocity
open Filter
open scoped Topology goldenRatio

/-- Present model and retained reciprocal model, from Book V's Two-Way Street. -/
def step (w : ℝ) (x : ℝ × ℝ) : ℝ × ℝ := (x.1 + w*x.2, x.1)

theorem eigenmode {w t : ℝ} (h : t^2 = t + w) :
    step w (t,1) = (t*t,t) := by
  simp [step, ← sq, h]

theorem roots (w : ℝ) (hw : 0 ≤ w) :
    let d := Real.sqrt (1+4*w)
    ((1+d)/2)^2 = (1+d)/2+w ∧ ((1-d)/2)^2 = (1-d)/2+w := by
  dsimp
  have h := Real.sq_sqrt (show 0 ≤ 1+4*w by linarith)
  constructor <;> nlinarith

theorem negativeMode : step 1 (ψ,1) = (ψ*ψ,ψ) :=
  eigenmode Real.goldenConj_sq

/-- Exact modal solution with arbitrary real amplitudes. -/
noncomputable def orbit (a b : ℝ) (n : ℕ) : ℝ × ℝ :=
  (a*φ^n*φ + b*ψ^n*ψ, a*φ^n + b*ψ^n)

theorem orbit_step (a b : ℝ) (n : ℕ) :
    step 1 (orbit a b n) = orbit a b (n+1) := by
  apply Prod.ext
  · simp only [step, orbit, pow_succ, one_mul]
    linear_combination -(a*φ^n)*Real.goldenRatio_sq - (b*ψ^n)*Real.goldenConj_sq
  · simp only [step, orbit, pow_succ]
    ring

theorem projectiveLimit (a b : ℝ) (ha : a ≠ 0) :
    Tendsto (fun n => (orbit a b n).1 / (orbit a b n).2) atTop (𝓝 φ) := by
  have hp := Real.one_lt_goldenRatio
  have hs := Real.goldenRatio_add_goldenConj
  have hn := Real.goldenConj_neg
  have hq : |ψ / φ| < 1 := by
    rw [abs_div, abs_of_neg hn, abs_of_pos (by linarith : 0 < φ)]
    exact (div_lt_one (by linarith)).2 (by linarith)
  have h := tendsto_pow_atTop_nhds_zero_of_abs_lt_one hq
  have hlim := ((tendsto_const_nhds (x := a*φ)).add
    (((tendsto_const_nhds (x := b)).mul h).mul (tendsto_const_nhds (x := ψ)))).div
    ((tendsto_const_nhds (x := a)).add ((tendsto_const_nhds (x := b)).mul h))
    (by simpa using ha)
  simp only [mul_zero, zero_mul, add_zero, mul_div_cancel_left₀ _ ha] at hlim
  apply hlim.congr
  intro n
  change (a*φ + b*(ψ/φ)^n*ψ)/(a+b*(ψ/φ)^n) =
    (a*φ^n*φ+b*ψ^n*ψ)/(a*φ^n+b*ψ^n)
  rw [div_pow]
  have hφ : φ^n ≠ 0 := pow_ne_zero _ (by linarith)
  rw [← mul_div_mul_right _ _ hφ]
  congr 1 <;> field_simp

theorem fidelityRatio (X : ℕ → ℝ × ℝ)
    (update : ∀ n, X (n+1) = step 1 (X n))
    (hm : 0 ≤ (X 0).1) (hr : 0 ≤ (X 0).2)
    (live : 0 < (X 0).1 ∨ 0 < (X 0).2) :
    Tendsto (fun n => (X n).1 / (X n).2) atTop (𝓝 φ) := by
  let a := ((X 0).1 - ψ*(X 0).2)/(φ-ψ)
  let b := (X 0).2-a
  have hφ := Real.one_lt_goldenRatio
  have hψ := Real.goldenConj_neg
  have hd : 0 < φ-ψ := by linarith
  have ha : 0 < a := by
    apply div_pos _ hd
    rcases live with h | h
    · linarith [mul_nonpos_of_nonpos_of_nonneg hψ.le hr]
    · linarith [mul_neg_of_neg_of_pos hψ h]
  have eqn (n : ℕ) : X n = orbit a b n := by
    induction n with
    | zero =>
      apply Prod.ext <;> simp only [orbit, pow_zero, mul_one, b]
      · dsimp [a]
        field_simp [hd.ne']
        ring
      · ring
    | succ n ih => rw [update, ih, orbit_step]
  simpa only [eqn] using (projectiveLimit a b ha.ne')

theorem positiveWeightExcludesDiagonal (w : ℝ) (hw : 0 < w) :
    ¬ ∃ t : ℝ, step w (1,1) = (t,t) := by
  rintro ⟨t,h⟩
  have h₁ := congrArg Prod.fst h
  have h₂ := congrArg Prod.snd h
  simp [step] at h₁ h₂
  linarith

end MAP.Reciprocity