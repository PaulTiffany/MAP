import MAP.OfferedGrace
import MAP.Scale

namespace MAP.Uplift

open Consequence CovenantDynamics ReciprocalExample Retention Reserve TestTime OfferedGrace

/-- A directional test pays the offer, damage, the specified task charge
and an individual floor out of this participant's own balance. -/
def Directional (code : Bool → Bool) (balance floor fee damage : ℝ) : Prop :=
  Can (afterOffer code true) (fun h c =>
      affordable (balance - fee - damage) (charge (task code) 0 1 h c) floor) ∧
    ¬ Can (direction code).reference (fun h c =>
      affordable balance (charge (task code) 0 1 h c) floor)

theorem directionalIff (code : Bool → Bool) (hi : Function.Injective code)
    (balance floor fee damage : ℝ) :
    Directional code balance floor fee damage ↔
      floor + fee + damage ≤ balance ∧ balance < floor + 1 := by
  obtain ⟨after, _, silent⟩ := matchedThresholds code hi (balance-floor) fee damage
  unfold Directional
  have shift (r cost : ℝ) : affordable r cost floor ↔ affordable (r-floor) cost 0 := by
    unfold affordable
    constructor <;> intro h <;> linarith
  have eq : balance - fee - damage - floor = balance - floor - fee - damage := by ring
  simp only [shift balance, shift (balance-fee-damage), eq, after, silent, not_le]
  constructor <;> rintro ⟨a,b⟩ <;> exact ⟨by linarith, by linarith⟩

/-- One physical delivery prefix supports both directional comparisons.
Each comparison suppresses only the relevant incoming direction. -/
theorem commonEncounter (h : Case) :
    (afterOffer id true).read h =
      (true, membrane.observe (update membrane membrane (start h)).1) ∧
    (afterOffer not true).read h.swap =
      (true, membrane.observe (update membrane membrane (start h)).2) ∧
    (direction id).reference.read h =
      membrane.observe (treated membrane membrane id (fun _ => none) (start h)).1 ∧
    (direction not).reference.read h.swap =
      membrane.observe (treated membrane membrane (fun _ => none) id (start h)).2 :=
  ⟨rfl,rfl,rfl,rfl⟩

/-- Two distinct local tasks enjoy unequal reserve improvements. Both
participants can pay their respective charges and retain their own floors. -/
theorem unequalMutualGain :
    Directional id (9/4) 2 0 (1/4) ∧ Directional not (15/4) 3 (1/4) (1/2) ∧
    1 - ((1/4 : ℝ) + 1/2) < 1 - (0 + (1/4 : ℝ)) := by
  have no : Function.Injective not := by intro x y; cases x <;> cases y <;> simp
  refine ⟨(directionalIff id (fun _ _ h => h) _ _ _ _).mpr ?_,
    (directionalIff not no _ _ _ _).mpr ?_, ?_⟩ <;> norm_num

/-- An extraction request can transfer four units, unless defense prevents
one unit of it. A separate outside inflow of one goes to B. -/
def transfer (defends extracts : Bool) : ℤ := if extracts then (if defends then 3 else 4) else 0

def balances (defends extracts : Bool) : ℤ × ℤ :=
  (4 - transfer defends extracts, 4 + transfer defends extracts + 1)

/-- Gaining a defensive effect and an extractive effect is consistent with
higher aggregate balances and deterioration below an individual floor. -/
theorem resilienceExtraction :
    (balances false true).1 < (balances true true).1 ∧
    (balances true false).2 < (balances true true).2 ∧
    (balances true true).1 < (balances true false).1 ∧
    (balances true true).1 < 2 ∧
    (8 : ℤ) < (balances true true).1 + (balances true true).2 := by
  decide

end MAP.Uplift