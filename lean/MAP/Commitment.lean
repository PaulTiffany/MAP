import MAP.Reconstitution
import MAP.Framing

namespace MAP.Commitment

open Framing ReciprocalExample Consequence

/-- True denotes cooperation. Only the present actions enter these payoffs. -/
def material (own other : Bool) : ℕ :=
  match own, other with
  | true, true => 3
  | true, false => 0
  | false, true => 5
  | false, false => 1

theorem materialDominance (other : Bool) :
    material true other < material false other := by
  cases other <;> decide

/-- After the trial exchange the recipient may ratify a commitment, provided
there was an actual receipt. Release cancels it. The marker records the
undertaking, not the payload or a prediction of future benefits. -/
def undertake (ratify release : Bool) (receipt : Option Bool) : Bool :=
  receipt.isSome && ratify && !release

def constituted (enterA enterB ratifyA ratifyB releaseA releaseB : Bool)
    (h : Case) : Bool × Bool :=
  let trial := enact (false,enterA) (false,enterB) h
  (undertake ratifyA releaseA trial.1.2.1, undertake ratifyB releaseB trial.2.2.1)

/-- A participant can explicitly enact or decline the honoring rule. -/
def terminal (undertaken honor : Bool) := undertaken && honor

/-- Matched trial histories change whether an act honors an undertaking
at the final encounter. The ratification and honoring choices are supplied. -/
theorem matchedHistories (h : Case) :
    constituted true true true true false false h = (true,true) ∧
    constituted true false true true false false h = (false,false) ∧
    constituted true true false true false false h = (false,true) ∧
    constituted true true true true true false h = (false,true) ∧
    (let k := constituted true true true true false false h
     let a := terminal k.1 true
     let b := terminal k.2 true
     (a,b) = (true,true) ∧
     material false b > material a b ∧
     material false a > material b a ∧
     material a b > material false false ∧
     material b a > material false false) := by
  rcases h with ⟨a,b⟩
  cases a <;> cases b <;> decide

/-- A binding code can reproduce the same observed cooperation as the
honoring rule, while eliminating unilateral dissent. -/
theorem identicalCooperationDifferentRefusal :
    let v : Access Unit Bool := ⟨Unit,id,fun _ => true⟩
    let free := fun (_ : Unit) request => terminal true request
    let bound := fun (_ : Unit) (_ : Bool) => true
    free () (v.enact (v.read ())) = bound () (v.enact (v.read ())) ∧
    Reconstitution.CanEffect v free (fun _ out => out = false) ∧
    ¬ Reconstitution.CanEffect v bound (fun _ out => out = false) := by
  dsimp only
  refine ⟨rfl, ⟨fun _ => false, fun _ => rfl⟩, ?_⟩
  intro unavailable
  obtain ⟨policy, works⟩ := unavailable
  have bad : true = false := works ()
  cases bad

end MAP.Commitment