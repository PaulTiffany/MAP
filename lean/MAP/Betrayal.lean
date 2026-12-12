import MAP.Developmental

namespace MAP.Betrayal

/-- Compare both outcomes of the same offer. Repairs here represent
additional spending conditional on betrayal, in the reserve's units. -/
structure Ledger where
  opening : ℝ
  defense : ℝ
  offer : ℝ
  repair : ℝ

def remaining (x : Ledger) (betrayed : Bool) : ℝ :=
  x.opening - x.defense - x.offer - if betrayed then x.repair else 0

theorem conditionalCost (x : Ledger) :
    remaining x false - remaining x true = x.repair := by
  simp [remaining]

/-- Conditional severity and frequency vary independently in this
binary mixture. The honored branch is the reference for the event loss. -/
theorem expectedLoss (x : Ledger) (prob : ℝ) :
    remaining x false -
      ((1-prob) * remaining x false + prob * remaining x true) = prob * x.repair := by
  simp only [remaining, Bool.false_eq_true, if_false, if_true, sub_zero]
  ring

/-- Lower conditional severity is compatible with worse retained freedom.
The fixed reference exposes losses already incurred before the event. -/
theorem foreclosedBaseline :
    let before : Ledger := ⟨4,0,0,2⟩
    let after : Ledger := ⟨4,3,0,0⟩
    remaining after false - remaining after true <
      remaining before false - remaining before true ∧
    remaining after true < remaining before true ∧
    (4 : ℝ) - remaining before true < 4 - remaining after true := by
  norm_num [remaining]

/-- One affordability comparison after a matched betrayal. The later
offer's charge and the viability floor must both fit the retained reserve. -/
theorem canOfferAgain (x : Ledger) (nextOffer floor : ℝ) :
    Retention.affordable (remaining x true) nextOffer floor ↔
      x.defense + x.offer + x.repair + nextOffer + floor ≤ x.opening := by
  simp only [Retention.affordable, remaining, if_true]
  constructor <;> intro h <;> linarith

/-- An example of a constitution described by the resources available for
contact and a separately available retaliatory action. Neither choice is
assumed to be taken. -/
def permits (retaliatory : Bool) (x : Ledger) (contact : Bool) : Prop :=
  if contact then Retention.affordable (remaining x true) 1 2 else retaliatory = true

theorem relinquishmentCanRestoreContact :
    let before : Ledger := ⟨8,2,1,3⟩
    let after : Ledger := ⟨8,1,1,1⟩
    2 ≤ remaining before true ∧ 2 ≤ remaining after true ∧
    remaining after false - remaining after true <
      remaining before false - remaining before true ∧
    permits true before false ∧ ¬ permits false after false ∧
    ¬ permits true before true ∧ permits false after true := by
  norm_num [permits, Retention.affordable, remaining]

/-- Relational deficit against a fixed benchmark separates prior
foreclosure from the additional change in the betrayal branch. -/
theorem fixedReference (benchmark honored betrayed : ℝ) :
    benchmark - betrayed = (benchmark - honored) + (honored - betrayed) := by
  ring

end MAP.Betrayal