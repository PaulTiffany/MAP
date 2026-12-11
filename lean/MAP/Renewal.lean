import MAP.Discretion
import Mathlib.Order.FixedPoints

namespace MAP.Renewal

open Consequence CovenantDynamics ReciprocalExample

def alternating : Membrane State View (Option Bool) (Option Bool) :=
  { membrane with respond := fun z =>
      membrane.respond (z.1, if z.1.2.1.isSome then none else z.2) }

def phase (n : ℕ) (h : Case) : State × State :=
  if n % 2 = 0 then start h else Retention.acquired h

theorem phaseStep (n : ℕ) (h : Case) :
    phase (n+1) h = update alternating alternating (phase n h) := by
  by_cases even : n % 2 = 0
  · have odd : (n+1) % 2 ≠ 0 := by omega
    simp only [phase, if_pos even, if_neg odd]
    rfl
  · have nextEven : (n+1) % 2 = 0 := by omega
    simp only [phase, if_pos nextEven, if_neg even]
    rfl

def actual (code : Bool → Bool) (n : ℕ) :=
  endpoint (phase n) membrane.observe (act code)

def silent (code : Bool → Bool) (n k : ℕ) :=
  endpoint (horizon alternating alternating id (fun _ => none) k (phase n))
    membrane.observe (act code)

theorem alternatingRecurs (code : Bool → Bool) (hi : Function.Injective code) :
    Recurs (Gain (actual code) (silent code) (· = task code)) := by
  intro t
  have even : (2*t) % 2 = 0 := by omega
  have odd : (2*t+1) % 2 ≠ 0 := by omega
  refine ⟨2*t, 1, by omega, by decide, task code, rfl,
    acquisitionOfResolvedFibers _ _ _ _ (false,true) (false,false) ?_ ?_ ?_ ?_⟩
  · simp [actual, endpoint, phase, even, start, membrane]
  · simp [silent, horizon, treated, endpoint, phase, even, start, alternating, membrane, update]
  · intro c yes no
    have bad : true = false := hi (yes.symm.trans no)
    cases bad
  · intro h
    simp only [actual, endpoint, phase, if_neg odd]
    rfl

/-- The same two tasks cycle, with no accumulation in either retained view.
The surplus in Progress is supplied independently of the transitions. -/
theorem periodicProgress :
    Progress (fun _ => 1)
      (fun n => ∀ h, alternating.viable (phase n h).1)
      (fun n => ∀ h, alternating.viable (phase n h).2)
      (Gain (actual id) (silent id) (· = task id))
      (Gain (actual not) (silent not) (· = task not)) ∧
    (∀ n h, phase (n+2) h = phase n h) ∧
    (∀ n, ¬ Can (actual id (2*n)) (task id)) := by
  refine ⟨⟨⟨1, by norm_num, tendsto_const_nhds⟩, ?_, alternatingRecurs id (fun _ _ h => h),
    alternatingRecurs not (by intro x y; cases x <;> cases y <;> simp)⟩, ?_, ?_⟩
  · intro n
    by_cases even : n % 2 = 0 <;> simp only [phase, even, if_true, if_false] <;> exact ⟨fun _ => rfl, fun _ => rfl⟩
  · intro n h
    have eq : (n+2) % 2 = n % 2 := by omega
    simp [phase, eq]
  · intro n
    have even : (2*n) % 2 = 0 := by omega
    apply incompatibleFiber _ _ (false,true) (false,false)
    · simp [actual, endpoint, phase, even, start, membrane]
    · intro c yes no
      have bad : true = false := yes.symm.trans no
      cases bad

/-- A state is a comparison frame. Preparation policies are intrinsically
local. Every response and every offered later choice must lead back into
the region. The initial viability test applies to the whole frame. -/
def predecessor (viable : S → Prop) (Policy Response Choice : S → Type*)
    (admit : ∀ s, Policy s → Prop)
    (next : ∀ s, Policy s → Response s → Choice s → S) : Set S →o Set S where
  toFun region := {s | viable s ∧ Nonempty (Response s) ∧ Nonempty (Choice s) ∧ ∃ p, admit s p ∧
    ∀ r g, next s p r g ∈ region}
  monotone' := by
    rintro A B inclusion s ⟨ok, responses, choices, p, allowed, stays⟩
    exact ⟨ok, responses, choices, p, allowed, fun r g => inclusion (stays r g)⟩

theorem renewableRegion (viable : S → Prop) (Policy Response Choice : S → Type*)
    (admit : ∀ s, Policy s → Prop)
    (next : ∀ s, Policy s → Response s → Choice s → S) (region : Set S)
    (closed : ∀ s ∈ region, viable s ∧ Nonempty (Response s) ∧ Nonempty (Choice s) ∧ ∃ p, admit s p ∧ ∀ r g, next s p r g ∈ region) :
    region ⊆ (predecessor viable Policy Response Choice admit next).gfp :=
  (predecessor viable Policy Response Choice admit next).le_gfp closed

/-- Any repeatedly exercisable viable decline loop defeats universal
recurrence of an opportunity that the loop never realizes. -/
theorem declineObstructs [Nonempty S] (step : S → S → Prop) (event : S → S → Prop)
    (viable : S → Prop) (s : S) (ok : viable s) (decline : step s s)
    (miss : ¬ event s s) :
    ¬ (∀ path : ℕ → S, path 0 = s →
      (∀ n, viable (path n) ∧ step (path n) (path (n+1))) →
      ∀ t, ∃ n, t ≤ n ∧ event (path n) (path (n+1))) := by
  intro guarantee
  obtain ⟨_, _, hit⟩ := guarantee (fun _ => s) rfl (fun _ => ⟨ok, decline⟩) 0
  exact miss hit

/-- Two robust guarantees compose when the chosen local policies jointly
qualify and each other's choice lies in the advertised response class. -/
theorem robustComposition (allowA : A → Prop) (allowB : B → Prop)
    (joint goodA goodB : A → B → Prop)
    (a : A) (b : B) (ha : allowA a) (hb : allowB b)
    (compatible : ∀ x y, allowA x → allowB y → joint x y)
    (guaranteeA : ∀ y, allowB y → goodA a y)
    (guaranteeB : ∀ x, allowA x → goodB x b) :
    joint a b ∧ goodA a b ∧ goodB a b :=
  ⟨compatible a b ha hb, guaranteeA b hb, guaranteeB a ha⟩

/-- A productive service supplies the specified positive net increment to
both reserves if both accept. Either can choose to leave both balances
unchanged. Net yield is an input, rather than derived from the channel. -/
def service (s : ℤ × ℤ) (_ : Unit) (_ : Unit) (choice : Bool × Bool) : ℤ × ℤ :=
  if choice.1 && choice.2 then (s.1+1,s.2+1) else s

def solvent (s : ℤ × ℤ) := 0 ≤ s.1 ∧ 0 ≤ s.2

theorem renewableService (s : ℤ × ℤ) (ok : solvent s) :
    s ∈ (predecessor solvent (fun _ => Unit) (fun _ => Unit)
      (fun _ => Bool × Bool) (fun _ _ => True) service).gfp ∧
    (∀ n : ℕ, service (s.1+n,s.2+n) () () (true,true) =
      (s.1+((n+1 : ℕ) : ℤ),s.2+((n+1 : ℕ) : ℤ))) ∧
    service s () () (false,false) = s := by
  refine ⟨renewableRegion _ _ _ _ _ _ {z | solvent z} ?_ ok, ?_, rfl⟩
  · intro z hz
    change solvent z at hz
    refine ⟨hz, ⟨()⟩, ⟨(false,false)⟩, (), trivial, fun _ g => ?_⟩
    change solvent (service z () () g)
    unfold service
    split
    · exact ⟨by linarith [hz.1], by linarith [hz.2]⟩
    · exact hz
  · intro n
    simp [service, add_assoc]

end MAP.Renewal