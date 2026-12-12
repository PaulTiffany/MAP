import MAP.Betrayal

namespace MAP.OfferedGrace

open Consequence ReciprocalExample Retention Reserve TestTime

/-- The first receipt precedes the modeled betrayal. A local decline of
further delivery preserves it. The breach indicator is supplied as verifiable
evidence in both branches, independently of the retained task record. -/
def afterOffer (code : Bool → Bool) (breach : Bool) : Access Case Bool :=
  ⟨Bool × View, fun h => (breach, membrane.observe (next (fun _ => .decline) h none)),
    fun q => act code q.2⟩

theorem matchedRecords (code : Bool → Bool) (breach : Bool) :
    Reduces (afterOffer code breach) (direction code).actual ∧
    Reduces (direction code).actual (afterOffer code breach) :=
  ⟨⟨Prod.snd, fun _ => rfl⟩, ⟨fun q => (breach,q), fun _ => rfl⟩⟩

/-- Exact robust cost thresholds. The common task is priced with the
existing unit mismatch charge. Both offer branches keep the first receipt.
The additional breach charge is separate from the routing technology. -/
theorem matchedThresholds (code : Bool → Bool) (hi : Function.Injective code)
    (balance fee damage : ℝ) :
    (Can (afterOffer code true)
      (fun h c => affordable (balance - fee - damage) (charge (task code) 0 1 h c) 0) ↔
      fee + damage ≤ balance) ∧
    (Can (afterOffer code false)
      (fun h c => affordable (balance - fee) (charge (task code) 0 1 h c) 0) ↔
      fee ≤ balance) ∧
    (Can (direction code).reference
      (fun h c => affordable balance (charge (task code) 0 1 h c) 0) ↔ 1 ≤ balance) := by
  have compare (b : Bool) (r : ℝ) :
      Can (afterOffer code b) (fun h c => affordable r (charge (task code) 0 1 h c) 0) ↔
        0 ≤ r := by
    obtain ⟨forward, reverse⟩ := matchedRecords code b
    have threshold := (reciprocalThresholds code hi r).1
    exact ⟨fun ok => threshold.mp (pullback reverse ok),
      fun enough => pullback forward (threshold.mpr enough)⟩
  refine ⟨(compare true _).trans ?_, (compare false _).trans ?_,
    (reciprocalThresholds code hi balance).2⟩ <;> constructor <;> intro h <;> linarith

/-- At the witnessed reserve, the honored offer fits a strictly tighter
budget, while the betrayed offer meets a budget that withholding cannot. -/
theorem lossWithoutOfferRegret (code : Bool → Bool) (hi : Function.Injective code)
    (fee damage : ℝ) (hd : 0 < damage) (net : fee + damage < 1) :
    Can (afterOffer code false)
      (fun h c => affordable 0 (charge (task code) 0 1 h c) 0) ∧
    ¬ Can (afterOffer code true)
      (fun h c => affordable (0 - damage) (charge (task code) 0 1 h c) 0) ∧
    Can (afterOffer code true)
      (fun h c => affordable (fee + damage - fee - damage) (charge (task code) 0 1 h c) 0) ∧
    ¬ Can (direction code).reference
      (fun h c => affordable (fee + damage) (charge (task code) 0 1 h c) 0) := by
  obtain ⟨hurt, honor, _⟩ := matchedThresholds code hi fee fee damage
  obtain ⟨covered, _, withheld⟩ := matchedThresholds code hi (fee + damage) fee damage
  refine ⟨?_, ?_, covered.mpr le_rfl, fun h => (not_le_of_gt net) (withheld.mp h)⟩
  · simpa using honor.mpr le_rfl
  · intro ok
    have bad := hurt.mp (by simpa using ok)
    linarith

end MAP.OfferedGrace