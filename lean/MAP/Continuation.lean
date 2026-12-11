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

/-- Commit immediately, or attempt to preserve both later choices using
a route that must match the context. -/
inductive Preparation
  | commit (choice : Bool)
  | flexible (route : Bool)

def permits (context : Bool) (preparation : Preparation) (later : Bool) : Prop :=
  match preparation with
  | .commit choice => choice = later
  | .flexible route => route = context

/-- Each terminal choice is attainable even under silence. A policy that
preserves both must choose before learning which choice will be wanted. -/
theorem receiptDefersCommitment (code : Bool → Bool) (hi : Function.Injective code) :
    let d := direction code
    let actual : Access Case Preparation :=
      ⟨d.actual.View, d.actual.read, fun q => .flexible (d.actual.enact q)⟩
    let silent : Access Case Preparation :=
      ⟨d.reference.View, d.reference.read, fun _ => .commit false⟩
    (∀ g, Can silent (fun h c => permits (code h.2) c g)) ∧
    Realizes actual (fun h c => ∀ g, permits (code h.2) c g) ∧
    ¬ Can silent (fun h c => ∀ g, permits (code h.2) c g) := by
  dsimp only
  refine ⟨fun g => ⟨fun _ => .commit g, fun _ => rfl⟩, ?_, ?_⟩
  · intro h g
    exact (directionalGain code hi).2.2.1 h
  · apply incompatibleFiber _ _ (false,true) (false,false) rfl
    intro c good bad
    cases c with
    | commit choice =>
      have impossible : true = false := (good true).symm.trans (good false)
      cases impossible
    | flexible route =>
      have impossible : true = false := hi ((good false).symm.trans (bad false))
      cases impossible

end MAP.Continuation
