import MAP.Reconstitution
import MAP.ConsequentialReach

namespace MAP.Developmental

open Consequence Reconstitution ConsequentialReach

/-- Compare constitutions on a supplied family of consequential questions.
Outputs may be later states in which new choices take place. -/
def Extends (v : Access H C) (family : (H → O → Prop) → Prop)
    (old new : H → C → O) : Prop :=
  ∀ good, family good → CanEffect v old good → CanEffect v new good

def StrictlyExtends (v : Access H C) (family : (H → O → Prop) → Prop)
    (old new : H → C → O) : Prop :=
  Extends v family old new ∧ ¬ Extends v family new old

/-- On the full task family the comparison is exactly physical effect
transport by an accessible translation. No finite alphabet is required. -/
theorem fullComparisonIff (v : Access H C) (old new : H → C → O) :
    Extends v (fun _ => True) old new ↔
      ∃ translate : v.View → C → C,
        ∀ h c, new h (translate (v.read h) c) = old h c := by
  constructor
  · intro inclusion
    have implements (c : C) : ∃ p : v.View → C, ∀ h, new h (p (v.read h)) = old h c :=
      inclusion (fun h out => out = old h c) trivial ⟨fun _ => c, fun _ => rfl⟩
    choose policy works using implements
    exact ⟨fun view c => policy c view, fun h c => works c h⟩
  · rintro ⟨translate, preserves⟩ good _ can
    exact preserveEffects v old new translate preserves good can

/-- A strict gain cannot be followed by a nonlosing return to the same
capacity profile. The comparison family and port are held fixed. -/
theorem strictBlocksReturn {v : Access H C} {family : (H → O → Prop) → Prop}
    {old new later : H → C → O} (gain : StrictlyExtends v family old new)
    (keep : Extends v family new later) : ¬ Extends v family later old := by
  intro returnTo
  exact gain.2 fun g hg can => returnTo g hg (keep g hg can)

/-- Comparison of available downstream opportunities. A single local
first command per view must reach the renewable region in every history
and permit the specified later target there. The eventual paths are
existential, not a robust steering policy. -/
theorem transportRenewableAccess (v : Access H C) (old new : H → C → S)
    (allEffects : Extends v (fun _ => True) old new)
    (region : H → Set S) (step : H → S → S → Prop) (goal : H → Set S) :
    CanEffect v old (fun h s =>
      s ∈ region h ∧ Reaches (within (region h) (step h)) (goal h ∩ region h) s) →
    CanEffect v new (fun h s =>
      s ∈ region h ∧ Reaches (within (region h) (step h)) (goal h ∩ region h) s) :=
  allEffects _ trivial

open ReciprocalExample

/-- The existing receipt witness strictly expands consequential capacity.
A forced output instead makes the old and new capacities incomparable. -/
theorem actuatorComparisons :
    StrictlyExtends localView (fun _ => True)
      (fun h => effect (installAfter (fun _ => none) h))
      (fun h => effect (installAfter id h)) ∧
    (¬ Extends localView (fun _ => True) (fun _ _ => false) (fun _ _ => true)) ∧
    (¬ Extends localView (fun _ => True) (fun _ _ => true) (fun _ _ => false)) := by
  refine ⟨⟨(fullComparisonIff _ _ _).mpr ⟨fun _ _ => false, fun _ _ => rfl⟩, ?_⟩, ?_, ?_⟩
  · intro reverse
    exact receiptReconstitutes.2.2.2.2
      (reverse _ trivial (receiptReconstitutes.2.2.2.1 id))
  · intro forward
    exact forcedOutput.2.2 (forward _ trivial forcedOutput.1)
  · intro reverse
    obtain ⟨p, works⟩ := reverse _ trivial forcedOutput.2.1
    have impossible : false = true := works (false,false)
    cases impossible

end MAP.Developmental