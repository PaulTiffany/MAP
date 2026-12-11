import MAP.Reserve

namespace MAP.Continuation

open Consequence Retention Reserve ReciprocalExample

/-- A route must be selected before the future choice of activity is known.
Only the entry requirement of each continuation is specified here. -/
def fundsMenu (v : Access Case Bool) (task : Case → Bool → Prop)
    (balance : ℝ) (entry : G → ℝ) : Prop :=
  ∃ route : v.View → Bool, ∀ h g, affordable balance (charge task 0 1 h (route (v.read h))) (entry g)

/-- A single route policy protects the whole future menu. For each direction
of the original dyad, receipt releases one unit of collateral for every
subsequent choice. The future fees do not enter the route policy. -/
theorem reciprocalMenu (code : Bool → Bool) (hi : Function.Injective code)
    (balance : ℝ) (entry : G → ℝ) :
    let d := direction code
    (fundsMenu d.actual d.task balance entry ↔ ∀ g, entry g ≤ balance) ∧
    (fundsMenu d.reference d.task balance entry ↔ ∀ g, entry g + 1 ≤ balance) := by
  let d := direction code
  have gain := (directionalGain code hi).2.2
  have transfer (v : Access Case Bool) (p : v.View → Bool)
      (ok : ∀ h g, affordable balance (charge d.task 0 1 h (p (v.read h))) (entry g)) (g : G) :
      Can v (fun h c => affordable (balance - entry g) (charge d.task 0 1 h c) 0) := by
    refine ⟨p, fun h => ?_⟩
    have bound := ok h g
    unfold affordable at bound ⊢
    linarith
  constructor
  · constructor
    · rintro ⟨p, ok⟩ g
      have bound := (reciprocalThresholds code hi (balance-entry g)).1.mp (transfer _ p ok g)
      linarith
    · intro ok
      refine ⟨d.actual.enact, fun h g => ?_⟩
      have success : d.task h (d.actual.enact (d.actual.read h)) := gain.1 h
      change entry g ≤ balance - charge d.task 0 1 h (d.actual.enact (d.actual.read h))
      unfold charge
      rw [if_pos success]
      simpa using ok g
  · constructor
    · rintro ⟨p, ok⟩ g
      have bound := (reciprocalThresholds code hi (balance-entry g)).2.mp (transfer _ p ok g)
      linarith
    · intro ok
      refine ⟨d.reference.enact, fun h g => ?_⟩
      have bound := ok g
      unfold charge affordable
      split <;> linarith

end MAP.Continuation
