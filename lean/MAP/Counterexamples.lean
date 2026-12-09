import Mathlib.Analysis.Complex.Norm
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.Complex.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open scoped Filter Topology

namespace MAP

theorem unionGrowthDoesNotImplyIndividualGrowth :
    ∃ a b a' b' : Set Bool, a ∪ b ⊆ a' ∪ b' ∧ ¬ a ⊆ a' := by
  refine ⟨{true}, ∅, ∅, {true}, by simp, ?_⟩
  simp

theorem polarityIncompatibleWithAdjacency
    (r omega load : ℝ) (hr : 0 ≤ r) (ho : omega < 0) (hl : 0 < load) :
    ¬ 1 < r * omega / load := by
  have h := div_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonneg_of_nonpos hr ho.le) hl.le
  linarith

-- Rotation by a quarter turn at any of three scales. Its characteristic
-- polynomial is x² + r², with nonreal roots ±ri for positive r.
theorem rotationScales :
    ∀ r : ℂ, (r * Complex.I)^2 + r^2 = 0 := by
  intro r
  rw [mul_pow, Complex.I_sq]
  ring

theorem quarterTurnEigenpair (r : ℂ) :
    let M : Matrix (Fin 2) (Fin 2) ℂ := Matrix.of ![![0, -r], ![r, 0]]
    M.mulVec ![1, -Complex.I] = (r * Complex.I) • ![1, -Complex.I] := by
  ext i
  fin_cases i <;>
    simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, mul_assoc]

theorem rotationDiscriminant (r : ℝ) (hr : 0 < r) :
    (0 : ℝ) ^ 2 - 4 * r^2 < 0 := by nlinarith

-- A symmetric update can amplify the common mode and preserve differences.
theorem symmetricModes :
    let M : Matrix (Fin 2) (Fin 2) ℝ := Matrix.of ![![2, 1], ![1, 2]]
    M.transpose = M ∧ M.mulVec ![1, 1] = ![3, 3] ∧
      M.mulVec ![1, -1] = ![1, -1] := by
  constructor
  · ext i j
    fin_cases i <;> fin_cases j <;> rfl
  · constructor <;> ext i <;> fin_cases i <;>
      norm_num [Matrix.mulVec, dotProduct, Fin.sum_univ_two]

theorem symmetricNondiagonalDominant :
    let M : Matrix (Fin 2) (Fin 2) ℝ := Matrix.of ![![2, 0], ![0, 1]]
    M.transpose = M ∧ M.mulVec ![1, 0] = ![2, 0] ∧
      M.mulVec ![1, 1] = ![2, 1] := by
  constructor
  · ext i j
    fin_cases i <;> fin_cases j <;> rfl
  · constructor <;> ext i <;> fin_cases i <;>
      norm_num [Matrix.mulVec, dotProduct, Fin.sum_univ_two]

theorem rotationModuli :
    ‖((1 / 2 : ℂ) * Complex.I)‖ < 1 ∧
    ‖Complex.I‖ = 1 ∧ 1 < ‖(2 : ℂ) * Complex.I‖ := by
  rw [Complex.norm_mul, Complex.norm_mul, Complex.norm_I]
  have h : ‖(1 : ℂ)‖ = 1 := by
    change ‖((1 : ℝ) : ℂ)‖ = 1
    rw [Complex.norm_real]
    norm_num [Real.norm_eq_abs]
  norm_num [Complex.norm_div, h]

theorem positiveLimitWithNegativeInitialSurplus :
    ∃ f : ℕ → ℝ, Filter.Tendsto f Filter.atTop (nhds 1) ∧ f 0 < 0 := by
  refine ⟨fun n => if n = 0 then -1 else 1, ?_, by norm_num⟩
  have h : (fun n : ℕ => if n = 0 then (-1 : ℝ) else 1) =ᶠ[Filter.atTop]
      (fun _ => (1 : ℝ)) := by
    filter_upwards [Filter.eventually_ge_atTop (1 : ℕ)] with n hn
    simp [show n ≠ 0 by omega]
  exact tendsto_const_nhds.congr' h.symm

end MAP
