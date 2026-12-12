import MAP.Operative

namespace MAP.Revision

/-- Recognition, means, permission and endorsement are modeled conditions
of a revision decision. Endorsement is a policy input. -/
inductive Condition | recognition | means | permission | endorsement
  deriving DecidableEq, Fintype

def revise (ready : Condition → Bool) : Bool :=
  ready .recognition && ready .means && ready .permission && ready .endorsement

def missing (barrier : Condition) (c : Condition) : Bool := decide (c ≠ barrier)

/-- The same unchanged behavior has four distinct explanations in this
model. Restoring a single condition distinguishes them if the others are
held fixed and exactly one is missing. -/
theorem singleBarrier (barrier repaired : Condition) :
    revise (missing barrier) = false ∧
    (revise (fun c => if c = repaired then true else missing barrier c) = true ↔
      repaired = barrier) := by
  cases barrier <;> cases repaired <;> decide

/-- If an incumbent evaluator governs revision, strictly preferring
retention under that evaluator suffices to block a maximizing revision.
A successor evaluator can prefer the revised alternative. -/
theorem incumbentVeto (current successor : Bool → ℝ) (decision : Bool)
    (betterKeep : current true < current false)
    (betterChange : successor false < successor true)
    (maximizes : ∀ alternative, current alternative ≤ current decision) :
    decision = false ∧ successor decision < successor true := by
  cases decision
  · exact ⟨rfl, betterChange⟩
  · exact ((not_le_of_gt betterKeep) (maximizes false)).elim

open ReciprocalExample Operative

/-- One shared rule for both observations. The evidence can authorize
review only through the recipient's supplied criteria and permissions. -/
def review (permitted : Bool) (view : View) : Bool :=
  revise fun c => match c with
    | .recognition => view.2.getD false
    | .means => true
    | .permission => permitted
    | .endorsement => view.1

/-- A receipt can make a warranted change expressible as a local decision.
The earlier criterion can also warrant retaining the status quo. -/
theorem receiptEnablesReview :
    (Consequence.Realizes {retained with enact := review true} respects) ∧
    ¬ Consequence.Realizes {silent with enact := review true} respects ∧
    (∀ h, review false (retained.read h) = false) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    rcases h with ⟨endorsed, evidence⟩
    cases endorsed <;> cases evidence <;> rfl
  · intro works
    have impossible : false = true := works (true,true)
    cases impossible
  · intro h
    rcases h with ⟨endorsed, evidence⟩
    cases endorsed <;> cases evidence <;> rfl

end MAP.Revision