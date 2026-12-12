import Mathlib.Logic.Function.Iterate

namespace MAP.Enactment

open scoped Function

/-- Current exposure and two individual discretionary reserves.
The guard charge is drawn from discretionary reserves above protected
maintenance floors. Once those reserves are exhausted, the guard still runs. -/
abbrev State := Bool × ℕ × ℕ

abbrev safe (threat guard : Bool) : Prop := threat = true → guard = true

abbrev optionalActivity (s : State) : Prop := 0 < s.2.1 ∧ 0 < s.2.2

/-- The initial exposure expires. Operating the guard creates next-period
exposure unless a bilateral reform is enacted with room in both reserves.
This feedback is a premise of the witness. Reform leaves guard available. -/
def update (guard reform : Bool) (s : State) : State :=
  let canReform := reform && decide (2 ≤ s.2.1 ∧ 2 ≤ s.2.2)
  (guard && !canReform,
    s.2.1 - (if guard then 1 else 0), s.2.2 - (if guard then 1 else 0))

/-- The restricted policy reads only exposure and supplies precisely the
guard required by its immediate safety question. -/
def restricted (s : State) : State := update s.1 false s

theorem precautionJustified (s : State) :
    safe s.1 s.1 ∧ (s.1 = true → ¬ safe s.1 false) := by
  cases s.1 <;> simp [safe]

/-- Turning the guard off removes its induced next-period exposure, at the
expense of immediate safety in the exposed case. -/
theorem guardFeedback (s : State) (exposed : s.1 = true) :
    ¬ safe s.1 false ∧ (update false false s).1 = false ∧
      safe s.1 true ∧ (update true false s).1 = true := by
  simp [safe, update, exposed]

def initial : State := (true,2,2)

theorem locallySafeDiscretionLost :
    (∀ n : ℕ, safe ((restricted^[n]) initial).1 ((restricted^[n]) initial).1) ∧
    optionalActivity initial ∧
    ¬ optionalActivity ((restricted^[2]) initial) ∧
    (∀ n : ℕ, ((restricted^[n]) initial).1 = true) := by
  refine ⟨fun n => (precautionJustified _).1, by decide, by decide, ?_⟩
  intro n
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Function.iterate_succ_apply', restricted, ih]
    rfl

/-- Reform and the restricted first action apply the same guard and charge.
The first restricted step also removes the slack needed to reform later. -/
theorem guardedReform :
    safe initial.1 true ∧ update true true initial = (false,1,1) ∧
    restricted initial = (true,1,1) ∧
    update true true (restricted initial) = (true,0,0) ∧
    optionalActivity (update true true initial) ∧
    safe (update true true initial).1 false ∧
    restricted (update true true initial) = update true true initial := by
  decide

end MAP.Enactment