import MAP.Retention

namespace MAP.Operative

open Consequence ReciprocalExample Retention

/-- The first bit is the currently endorsed criterion. The other participant
knows which local command respects it when the criterion is active. -/
def respects (h : Case) (command : Bool) : Prop :=
  command = (h.1 && h.2)

def enactCriterion (q : View) : Bool := q.1 && q.2.getD false

/-- After receipt, decline a further input and deploy the retained state.
At this decision no second message or prompt is supplied. -/
def retained : Access Case Bool :=
  ⟨View, fun h => membrane.observe (next (fun _ => .decline) h none), enactCriterion⟩

def silent : Access Case Bool :=
  endpoint (treated membrane membrane id (fun _ => none) ∘ start)
    membrane.observe enactCriterion

/-- A subsidiary activity always issues its own default command while the
same record remains available for explicit reporting. -/
def subsidiary : Access Case Bool := { retained with enact := fun _ => false }

theorem retentionAndUse :
    (∀ h, (retained.read h).1 = h.1 ∧ (silent.read h).1 = h.1) ∧
    Realizes retained respects ∧ ¬ Can silent respects ∧
    Reduces subsidiary retained ∧ Reduces retained subsidiary ∧
    Can subsidiary respects ∧ ¬ Realizes subsidiary respects := by
  have worked : Realizes retained respects := fun _ => rfl
  refine ⟨fun _ => ⟨rfl,rfl⟩, worked, ?_, ⟨id, fun _ => rfl⟩,
    ⟨id, fun _ => rfl⟩, ⟨enactCriterion, worked⟩, ?_⟩
  · apply incompatibleFiber _ _ (true,true) (true,false) rfl
    intro c yes no
    have bad : true = false := yes.symm.trans no
    cases bad
  · intro works
    have bad : false = true := works (true,true)
    cases bad

/-- A new interface can preserve operative success when its record decodes
the old view and its implemented policy uses the decoded command on every
history. Exact decoding alone guarantees only attainable success. -/
theorem operativeTransport {fine coarse : Access H C} (task : H → C → Prop)
    (decode : fine.View → coarse.View)
    (record : ∀ h, decode (fine.read h) = coarse.read h)
    (uses : ∀ h, fine.enact (fine.read h) = coarse.enact (decode (fine.read h)))
    (works : Realizes coarse task) : Realizes fine task := by
  intro h
  rw [uses h, record h]
  exact works h

end MAP.Operative