import MAP.Renewal

namespace MAP.Framing

open Consequence CovenantDynamics ReciprocalExample
open ForcingAnalysis.Book5 (IsMAPNash)

abbrev Action := Bool × Bool

def deterrence (loss fee : ℝ) (a b : Bool) : ℝ :=
  -(if a || b then loss else 0) - (if a then fee else 0)

noncomputable def payoff (loss fee cost : ℝ) (a b : Action) : ℝ :=
  deterrence loss fee a.1 b.1 +
    (if a.1 || b.1 then 0 else
      (if a.2 && b.2 then 1/2 else 0) - (if a.2 then cost else 0))

theorem restraintUnique (L d : ℝ) (hL : 0 < L) (hd : 0 < d) (a b : Bool) :
    IsMAPNash (deterrence L d) (fun a b => deterrence L d b a) a b ↔
      a = false ∧ b = false := by
  cases a <;> cases b <;> simp [IsMAPNash, Bool.forall_bool, deterrence] <;> intros <;> linarith

theorem deterrencePreserved (L d c : ℝ) (hL : c < L) (hd : 0 < d) (hc : 0 ≤ c)
    (e : Bool) (b : Action) :
    payoff L d c (true,e) b < payoff L d c (false,e) b := by
  rcases b with ⟨attack, exchange⟩
  cases attack <;> cases exchange <;> cases e <;> norm_num [payoff, deterrence] <;> linarith

theorem peaceEquilibria (L d c : ℝ) (hc : 0 < c) (h : c < 1/2) (hL : c < L) (hd : 0 < d)
    (e f : Bool) :
    IsMAPNash (payoff L d c) (fun a b => payoff L d c b a) (false,e) (false,f) ↔ e = f := by
  cases e <;> cases f <;>
    norm_num [IsMAPNash, Prod.forall, Bool.forall_bool, payoff, deterrence] <;>
    (try constructor) <;> intros <;> linarith

/-- Attack destroys both reserves. Peace uses the same reciprocal update
with delivery gated by bilateral consent. -/
def enact (a b : Action) (h : Case) : State × State :=
  if a.1 || b.1 then ((h.1,none,false),(h.2,none,false))
  else if a.2 && b.2 then update membrane membrane (start h)
  else start h

theorem coexistingCapabilities (h : Case) :
    ¬ membrane.viable (enact (true,false) (false,true) h).1 ∧
    ¬ membrane.viable (enact (false,true) (true,false) h).2 ∧
    membrane.viable (enact (false,true) (false,true) h).1 ∧
    membrane.viable (enact (false,true) (false,true) h).2 ∧
    TestTime.MAP (direction id) (direction not) :=
  ⟨by simp [enact, membrane], by simp [enact, membrane], rfl, rfl, reciprocalMAP⟩

def receipt (a b : Action) :=
  endpoint (enact a b) membrane.observe (act id)

theorem developmentNotReportable :
    ¬ ∃ report : Bool → Bool → Prop, ∀ a b : Action,
      report a.1 b.1 ↔ Can (receipt a b) (task id) := by
  rintro ⟨report, eq⟩
  have yes : Can (receipt (false,true) (false,true)) (task id) :=
    ⟨act id, fun _ => rfl⟩
  have no : ¬ Can (receipt (false,false) (false,false)) (task id) := by
    apply incompatibleFiber _ _ (false,true) (false,false) rfl
    intro c x y
    have bad : true = false := x.symm.trans y
    cases bad
  exact no ((eq (false,false) (false,false)).mp ((eq (false,true) (false,true)).mpr yes))

theorem deviationMargin (base before after omittedBefore omittedAfter margin : ℝ)
    (reduced : after - before ≤ -margin) (omitted : omittedAfter - omittedBefore < margin) :
    base + after + omittedAfter < base + before + omittedBefore := by linarith

theorem invisibleDeviation (L d c : ℝ) (hc : 0 < c) :
    payoff L d c (false,true) (false,false) < payoff L d c (false,false) (false,false) := by
  simpa [payoff, deterrence] using hc

/-- A change in cost changes the equilibrium prospect at the same peaceful
profile and with the same restricted deterrence payoff. -/
theorem indistinguishableExtensions (L d cheap dear : ℝ)
    (hc : 0 < cheap) (cheapEnough : cheap < 1/2) (hl : cheap < L)
    (hd : 0 < d) (dearCost : 1/2 < dear) :
    IsMAPNash (payoff L d cheap) (fun a b => payoff L d cheap b a)
        (false,true) (false,true) ∧
    ¬ IsMAPNash (payoff L d dear) (fun a b => payoff L d dear b a)
        (false,true) (false,true) := by
  refine ⟨(peaceEquilibria L d cheap hc cheapEnough hl hd true true).mpr rfl, ?_⟩
  intro eq
  have deviation := eq.1 (false,false)
  norm_num [payoff, deterrence] at deviation
  linarith

/-- On a fair remote bit, each fixed local signal leaves both possibilities
equally likely in silence. Receipt supplies the appropriate command. -/
theorem fairTaskScore (code : Bool → Bool) (hi : Function.Injective code) (localBit : Bool) :
    Development.mean (fun _ : Bool => 1/2)
        (fun bit => if act code (localBit,some bit) = code bit then 1 else 0) = 1 ∧
    ∀ cmd : Bool, Development.mean (fun _ : Bool => 1/2)
        (fun bit => if cmd = code bit then 1 else 0) = 1/2 := by
  classical
  constructor
  · norm_num [Development.mean, act]
  · intro cmd
    have diff : code true ≠ code false := fun eq => by cases hi eq
    cases ht : code true <;> cases hf : code false <;> cases cmd <;>
      simp_all [Development.mean]

/-- A monetary interpretation with no other physical charges must cover
the cost for each participant separately. -/
theorem affordableParticipation (a b cost floorA floorB : ℝ) :
    (Retention.affordable a cost floorA ∧ Retention.affordable b cost floorB) ↔
      floorA + cost ≤ a ∧ floorB + cost ≤ b := by
  simp only [Retention.affordable, le_sub_iff_add_le]

end MAP.Framing