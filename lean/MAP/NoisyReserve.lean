import MAP.Reserve

namespace MAP.NoisyReserve

open Retention

/-- Uniform hidden bit followed by a binary symmetric channel. -/
noncomputable def mass (r : ℝ) (bit signal : Bool) : ℝ :=
  (if bit = signal then r else 1-r) / 2

/-- q s is the conditional probability of guessing true at signal s. -/
noncomputable def risk (r : ℝ) (q : Bool → ℝ) : ℝ :=
  ∑ bit : Bool, ∑ signal : Bool, mass r bit signal * (if bit then 1-q signal else q signal)

theorem optimalRisk (r : ℝ) (hr : 1/2 ≤ r) (q : Bool → ℝ)
    (valid : ∀ s, 0 ≤ q s ∧ q s ≤ 1) :
    risk r (fun s => if s then 1 else 0) = 1-r ∧ 1-r ≤ risk r q := by
  simp [risk, mass]
  nlinarith [mul_nonneg (show 0 ≤ 2*r-1 by linarith) (valid false).1,
    mul_nonneg (show 0 ≤ 2*r-1 by linarith) (sub_nonneg.mpr (valid true).2)]

/-- Guaranteed affordability on every positive-mass history for a pure rule. -/
def secure (r balance : ℝ) := ∃ rule : Bool → Bool, ∀ bit signal,
  0 < mass r bit signal → affordable balance (if rule signal = bit then 0 else 1) 0

theorem supportThreshold (r balance : ℝ) (hr : 1/2 ≤ r) (upper : r ≤ 1) :
    secure r balance ↔ (if r = 1 then (0 : ℝ) else 1) ≤ balance := by
  classical
  by_cases perfect : r = 1
  · subst r
    simp
    constructor
    · rintro ⟨p, ok⟩
      have h := ok true true (by norm_num [mass])
      cases e : p true <;> simp [affordable, e] at h <;> linarith
    · intro budget
      refine ⟨id, fun b s pos => ?_⟩
      by_cases same : b = s
      · subst b; simpa [affordable] using budget
      · simp [mass, same] at pos
  · rw [if_neg perfect]
    constructor
    · rintro ⟨p, ok⟩
      have ht := ok true false (by simp [mass]; linarith [lt_of_le_of_ne upper perfect])
      have hf := ok false false (by simp [mass]; linarith)
      cases e : p false <;> simp [affordable, e] at ht hf <;> linarith
    · intro budget
      refine ⟨id, fun b s _ => ?_⟩
      unfold affordable
      split <;> linarith

end MAP.NoisyReserve
