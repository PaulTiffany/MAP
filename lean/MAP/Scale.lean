import MAP.Framing

namespace MAP.Scale

open Framing ReciprocalExample

structure Balances where
  common : ℝ
  a : ℝ
  b : ℝ

/-- Transfers move funds between accounts. Spending leaves these three
accounts. Funding is an explicit external inflow to the common account. -/
def settle (s : Balances) (transferA transferB spendA spendB funding : ℝ) : Balances :=
  ⟨s.common + funding - transferA - transferB,
    s.a + transferA - spendA, s.b + transferB - spendB⟩

def total (s : Balances) : ℝ := s.common + s.a + s.b

theorem accounting (s : Balances) (ta tb ea eb funding : ℝ) :
    total (settle s ta tb ea eb funding) = total s + funding - ea - eb := by
  unfold total settle
  ring

/-- End-of-round reserve conditions. Prepayment or sequential settlement
requires separate liquidity premises. -/
theorem reserveComposition (s : Balances) (ta tb ea eb funding floorA floorB optionCost : ℝ) :
    let after := settle s ta tb ea eb funding
    (floorA ≤ after.a ∧ floorB ≤ after.b ∧ optionCost ≤ after.common) ↔
      ea + floorA ≤ s.a + ta ∧ eb + floorB ≤ s.b + tb ∧
      ta + tb + optionCost ≤ s.common + funding := by
  dsimp [settle]
  constructor <;> rintro ⟨ha,hb,hc⟩ <;> exact ⟨by linarith, by linarith, by linarith⟩

def opening : Balances := ⟨4,1,1⟩

/-- Payment for each participant's protective service has a fixed unit
operating bill. Both service providers remain viable at a one-unit floor. -/
def providerViable (s : Balances) : Prop := 1 ≤ s.a ∧ 1 ≤ s.b

def revisionAvailable (s : Balances) : Prop := 1 ≤ s.common

/-- The same consent controls the physical encounter and the payments.
Here only peaceful mutual participation buys service and delivers bits. -/
noncomputable def encounter (a b : Action) (rate : ℝ) (s : Balances) (h : Case) :
    (State × State) × Balances :=
  (enact a b h, if a.1 || b.1 || !(a.2 && b.2) then s else settle s rate rate 1 1 0)

theorem localGainCommonLoss :
    TestTime.MAP (direction id) (direction not) ∧
    (∀ h, (encounter (false,true) (false,true) 2 opening h).1 =
      CovenantDynamics.update membrane membrane (start h)) ∧
    providerViable opening ∧ revisionAvailable opening ∧
    (∀ h, providerViable (encounter (false,true) (false,true) 2 opening h).2 ∧
      ¬ revisionAvailable (encounter (false,true) (false,true) 2 opening h).2 ∧
      (encounter (false,true) (false,true) 2 opening h).2.a = 2 ∧
      (encounter (false,true) (false,true) 2 opening h).2.b = 2 ∧
      total (encounter (false,true) (false,true) 2 opening h).2 = total opening - 2) := by
  refine ⟨reciprocalMAP, fun _ => rfl, ?_, ?_, ?_⟩
  · norm_num [providerViable, opening]
  · norm_num [revisionAvailable, opening]
  · intro h
    norm_num [encounter, settle, providerViable, revisionAvailable, total, opening]

/-- With zero outside funding and the same unit bills, a symmetric rate
keeps both providers viable and the common option funded exactly in this
interval. The physical exchange does not depend on the rate. -/
theorem protectedReallocation (rate : ℝ) (h : Case) :
    let result := encounter (false,true) (false,true) rate opening h
    (providerViable result.2 ∧ revisionAvailable result.2 ↔ 1 ≤ rate ∧ rate ≤ 3/2) ∧
    result.1 = (encounter (false,true) (false,true) 2 opening h).1 := by
  refine ⟨?_, rfl⟩
  change ((1 ≤ (1 : ℝ) + rate - 1 ∧ 1 ≤ 1 + rate - 1) ∧
      1 ≤ (4 : ℝ) + 0 - rate - rate) ↔ 1 ≤ rate ∧ rate ≤ 3/2
  constructor
  · rintro ⟨⟨ha,_⟩,hc⟩
    exact ⟨by linarith, by linarith⟩
  · rintro ⟨lo,hi⟩
    exact ⟨⟨by linarith, by linarith⟩, by linarith⟩

end MAP.Scale