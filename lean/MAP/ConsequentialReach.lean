import MAP.Renewal
import MAP.Integration

namespace MAP.ConsequentialReach

/-- Finite existential reachability under the supplied physical steps. -/
inductive Reaches (step : S → S → Prop) (goal : Set S) : S → Prop
  | hit {s} : s ∈ goal → Reaches step goal s
  | move {s t} : step s t → Reaches step goal t → Reaches step goal s

def predecessor (step : S → S → Prop) (goal : Set S) : Set S →o Set S where
  toFun region := {s | s ∈ goal ∨ ∃ t ∈ region, step s t}
  monotone' := by
    intro a b sub s mem
    exact mem.imp id (fun ⟨t, ht, e⟩ => ⟨t, sub ht, e⟩)

theorem reachesIffLfp (step : S → S → Prop) (goal : Set S) (s : S) :
    Reaches step goal s ↔ s ∈ (predecessor step goal).lfp := by
  let F := predecessor step goal
  constructor
  · intro path
    induction path with
    | hit inside =>
      have mem : _ ∈ F F.lfp := Or.inl inside
      rwa [F.map_lfp] at mem
    | move edge _ ih =>
      have mem : _ ∈ F F.lfp := Or.inr ⟨_, ih, edge⟩
      rwa [F.map_lfp] at mem
  · intro mem
    apply F.lfp_le (a := {x | Reaches step goal x}) ?_ mem
    rintro x (inside | ⟨y, tail, edge⟩)
    · exact .hit inside
    · exact .move edge tail

/-- Keeping a region constrains each destination. Reaching a target while
staying renewable is an additional requirement on the transition system. -/
def within (region : Set S) (step : S → S → Prop) (s t : S) : Prop :=
  t ∈ region ∧ step s t

theorem preservingRestricts {small large : Set S} (sub : small ⊆ large)
    (step : S → S → Prop) (goal : Set S) :
    (predecessor (within small step) goal).lfp ⊆
      (predecessor (within large step) goal).lfp := by
  intro s hs
  apply (reachesIffLfp _ _ _).mp
  have path := (reachesIffLfp _ _ _).mpr hs
  clear hs
  induction path with
  | hit inside => exact .hit inside
  | move edge _ ih => exact .move ⟨sub edge.1, edge.2⟩ ih

open Integration

def editStep (s t : Circuit) : Prop := ∃ e, admitted s e ∧ t = applyEdit s e

theorem circuitPreservationGap :
    staged ∈ (predecessor (within {s | sourceWorks s} editStep) {s | closes s}).lfp ∧
    staged ∉ (predecessor (within {s | receiverWorks s} editStep) {s | closes s}).lfp := by
  constructor
  · apply (reachesIffLfp _ _ _).mp
    exact .move ⟨rfl, .powerOff, trivial, rfl⟩
      (.move ⟨rfl, .wire, rfl, rfl⟩
        (.move ⟨rfl, .powerOn, trivial, rfl⟩ (.hit ⟨rfl,rfl,rfl⟩)))
  · intro mem
    have path := (reachesIffLfp _ _ _).mpr mem
    have convertPath (s : Circuit)
        (r : Reaches (within {s | receiverWorks s} editStep) {s | closes s} s) :
        ∃ t, Path receiverWorks s t ∧ closes t := by
      induction r with
      | hit goal => exact ⟨_, .done _, goal⟩
      | move edge _ ih =>
        obtain ⟨keep,e,allowed,rfl⟩ := edge
        obtain ⟨t, tail, goal⟩ := ih
        exact ⟨t, .step e allowed keep tail, goal⟩
    exact revisionCloses.2.2.2.1 (convertPath staged path)

/-- Minimum remaining edits for configurations with a working source. -/
def rank (s : Circuit) : ℕ :=
  if s.connected then (if s.powered then 0 else 1) else (if s.powered then 3 else 2)

inductive EditCount : Circuit → ℕ → Circuit → Prop
  | done (s) : EditCount s 0 s
  | step {s t n} (e : Edit) : admitted s e →
      EditCount (applyEdit s e) n t → EditCount s (n+1) t

theorem rankLowerBound {s t : Circuit} {n : ℕ} (p : EditCount s n t) (goal : closes t) :
    rank s ≤ n := by
  induction p with
  | done s =>
    have on : s.powered = true := goal.2.2
    rw [rank, if_pos goal.1, if_pos on]
  | @step s t n e allowed tail ih =>
    have stepBound : rank s ≤ rank (applyEdit s e) + 1 := by
      rcases s with ⟨src,on,wire⟩
      cases on <;> cases wire <;> cases e <;>
        simp_all [rank, admitted, applyEdit]
    have tailBound := ih goal
    omega

theorem exactEditDistances :
    IsLeast {n | ∃ t, EditCount idle n t ∧ closes t} 2 ∧
    IsLeast {n | ∃ t, EditCount staged n t ∧ closes t} 3 := by
  have short : EditCount idle 2 native :=
    .step .wire rfl (.step .powerOn trivial (.done native))
  have longer : EditCount staged 3 native :=
    .step .powerOff trivial short
  exact ⟨⟨⟨native, short, rfl,rfl,rfl⟩, fun _ ⟨_,p,g⟩ => rankLowerBound p g⟩,
    ⟨⟨native, longer, rfl,rfl,rfl⟩, fun _ ⟨_,p,g⟩ => rankLowerBound p g⟩⟩

/-- The physical path remains in a renewable region and reaches a target
there. At arrival the fixed-point equation supplies another robust round. -/
theorem renewableArrival (viable : S → Prop) (Policy Response Choice : S → Type*)
    (admit : ∀ s, Policy s → Prop)
    (next : ∀ s, Policy s → Response s → Choice s → S) (step : S → S → Prop)
    (goal : Set S) (s : S) :
    let F := Renewal.predecessor viable Policy Response Choice admit next
    s ∈ (predecessor (within F.gfp step) (goal ∩ F.gfp)).lfp →
    ∃ t ∈ goal, t ∈ F.gfp ∧ ∃ p, admit t p ∧ ∀ r g, next t p r g ∈ F.gfp := by
  dsimp only
  let F := Renewal.predecessor viable Policy Response Choice admit next
  intro mem
  have route := (reachesIffLfp _ _ _).mpr mem
  clear mem
  induction route with
  | @hit t target =>
    have stable : t ∈ F F.gfp := by rw [F.map_gfp]; exact target.2
    exact ⟨_, target.1, target.2, stable.2.2.2⟩
  | move _ _ ih => exact ih

/-- A bounded report of one specified reachability question is exact iff
the answer is constant on each attainable observation fiber. -/
theorem reachReportable (record : S → V) (step : S → S → Prop) (goal : Set S) :
    (∃ report : V → Prop, ∀ s, report (record s) ↔ Reaches step goal s) ↔
    ∀ x y, record x = record y → (Reaches step goal x ↔ Reaches step goal y) := by
  constructor
  · rintro ⟨report, exactReport⟩ x y same
    rw [← exactReport x, ← exactReport y, same]
  · intro constant
    refine ⟨fun v => ∃ x, record x = v ∧ Reaches step goal x, fun s => ?_⟩
    exact ⟨fun ⟨x, eq, reach⟩ => (constant x s eq).mp reach, fun reach => ⟨s, rfl, reach⟩⟩

/-- A one-step target whose physical attainability is pointwise.
The selected route must be paid for before reaching it. -/
def exitStep (cost : H → C → ℝ) (balance : ℝ) (s t : Option H) : Prop :=
  ∃ h c, s = some h ∧ t = none ∧ Retention.affordable balance (cost h c) 0

/-- Exact reportability of a physical opportunity can coexist with an
observation-fiber obstruction to exercising it. -/
theorem reportWithoutAuthority :
    let v : Consequence.Access (Bool × Bool) Bool := ⟨Bool, Prod.fst, id⟩
    let cost := fun (h : Bool × Bool) (route : Bool) =>
      if route = h.2 then (0 : ℝ) else 1
    (∃ report : Bool → Prop, ∀ h,
      report (v.read h) ↔ Reaches (exitStep cost 0) {none} (some h)) ∧
    ¬ Consequence.Can v (fun h route => Retention.affordable 0 (cost h route) 0) ∧
    (let revealed : Consequence.Access (Bool × Bool) Bool := ⟨Bool × Bool, id, Prod.snd⟩
     Consequence.Realizes revealed (fun h route => Retention.affordable 0 (cost h route) 0)) := by
  dsimp only
  obtain ⟨_, available, impossible⟩ := Retention.pointwiseExitInsufficient
  refine ⟨⟨fun _ => True, fun h => ⟨?_, fun _ => trivial⟩⟩, impossible, ?_⟩
  · intro _
    obtain ⟨route, ok⟩ := available h
    exact .move ⟨h, route, rfl, rfl, ok⟩ (.hit (Set.mem_singleton _))
  · intro h
    simp [Retention.affordable]

end MAP.ConsequentialReach