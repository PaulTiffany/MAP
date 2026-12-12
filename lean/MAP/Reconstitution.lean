import MAP.Operative

namespace MAP.Reconstitution

open Consequence CovenantDynamics ReciprocalExample Retention

/-- Commands are requests. The embodiment determines their effects.
The observer can choose only from its accessible view. -/
def CanEffect (v : Access H C) (effect : H → C → O) (good : H → O → Prop) :=
  Can v (fun h c => good h (effect h c))

/-- Old consequential capabilities survive an embodied change if one
accessible translation preserves each command's physical effect. -/
theorem preserveEffects (v : Access H C) (old new : H → C → O)
    (translate : v.View → C → C)
    (preserves : ∀ h c, new h (translate (v.read h) c) = old h c)
    (good : H → O → Prop) :
    CanEffect v old good → CanEffect v new good := by
  rintro ⟨policy, works⟩
  exact ⟨fun q => translate q (policy q), fun h => by
    change good h (new h (translate (v.read h) (policy (v.read h))))
    rw [preserves h]
    exact works h⟩

/-- A receipt can install a persistent actuator. The register retains the
local signal, installation status and reserve; it drops the received bit. -/
def install (s : State) : State :=
  (s.1, if s.2.1.isSome then some false else none, s.2.2)

/-- The installed actuator uses the marker and ignores the discarded bit. -/
def effect (s : State) (request : Bool) : Bool := s.2.1.isSome && request

def localView : Access Case Bool := ⟨Bool, Prod.fst, id⟩

def installAfter (deliver : Option Bool → Option Bool) (h : Case) : State :=
  install (treated membrane membrane id deliver (start h)).1

/-- In local coordinate order, receipt installs an actuator even after the
message content is discarded. The participant chooses the subsequent good. -/
theorem receiptReconstitutes :
    (∀ h, (installAfter id h).1 = (installAfter (fun _ => none) h).1 ∧
      membrane.viable (installAfter id h) ∧ membrane.viable (installAfter (fun _ => none) h)) ∧
    (∀ h request, effect (installAfter id h) request = request) ∧
    (∀ h request, effect (installAfter (fun _ => none) h) request = false) ∧
    (∀ good : Bool → Bool,
      CanEffect localView (fun h => effect (installAfter id h))
        (fun h out => out = good h.1)) ∧
    ¬ CanEffect localView (fun h => effect (installAfter (fun _ => none) h))
      (fun h out => out = h.1) := by
  refine ⟨fun _ => ⟨rfl,rfl,rfl⟩, fun _ _ => rfl, fun _ _ => rfl,
    fun good => ⟨good, fun _ => rfl⟩, ?_⟩
  rintro ⟨policy, works⟩
  have impossible : false = true := works (true,false)
  cases impossible

/-- Gaining an output can eliminate a previously realizable refusal,
with identical information and requests. -/
theorem forcedOutput :
    CanEffect localView (fun _ _ => false) (fun _ out => out = false) ∧
    CanEffect localView (fun _ _ => true) (fun _ out => out = true) ∧
    ¬ CanEffect localView (fun _ _ => true) (fun _ out => out = false) := by
  refine ⟨⟨id, fun _ => rfl⟩, ⟨id, fun _ => rfl⟩, ?_⟩
  rintro ⟨policy, works⟩
  have impossible : true = false := works (false,false)
  cases impossible

/-- The new effect makes the already observable local distinction usable
for the task. Erasing that local bit defeats the same embodied capability. -/
theorem localDistinctionMatters :
    let erased : Access Case Bool := ⟨Unit, fun _ => (), fun _ => false⟩
    CanEffect localView (fun h => effect (installAfter id h)) (fun h out => out = h.1) ∧
    ¬ CanEffect erased (fun h => effect (installAfter id h)) (fun h out => out = h.1) := by
  dsimp only
  refine ⟨receiptReconstitutes.2.2.2.1 id, ?_⟩
  apply incompatibleFiber _ _ (true,false) (false,false) rfl
  intro c yes no
  have impossible : true = false := yes.symm.trans no
  cases impossible

end MAP.Reconstitution