import MAP.Exchange
import Mathlib.Analysis.Calculus.FDeriv.Prod
import Mathlib.Analysis.Calculus.FDeriv.Comp

namespace MAP.Exchange
variable {A B : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
  [NormedAddCommGroup B] [NormedSpace ℝ B]

/-- The Book VII simultaneous update in normed-space coordinates. -/
theorem interactionDerivative (toA : B → A) (toB : A → B) (s : A × B)
    (dA : B →L[ℝ] A) (dB : A →L[ℝ] B)
    (ha : HasFDerivAt toA dA s.2) (hb : HasFDerivAt toB dB s.1) :
    HasFDerivAt (interaction toA toB)
      ((dA.comp (ContinuousLinearMap.snd ℝ A B)).prod
       (dB.comp (ContinuousLinearMap.fst ℝ A B))) s :=
  (ha.comp s (hasFDerivAt_snd (𝕜 := ℝ))).prodMk
    (hb.comp s (hasFDerivAt_fst (𝕜 := ℝ)))

/-- If the energy functional is unspecified, even a fixed orbit admits
observables with arbitrary limiting values. -/
theorem unspecifiedSurplus {S : Type*} (trajectory : ℕ → S) (L : ℝ) :
    ∃ energy : S → ℝ, Filter.Tendsto (energy ∘ trajectory) Filter.atTop (nhds L) :=
  ⟨fun _ => L, tendsto_const_nhds⟩

end MAP.Exchange