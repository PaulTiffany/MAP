import MAP.Development

namespace MAP.Retention

open CovenantDynamics Consequence ReciprocalExample

def acquired (h : Case) := update membrane membrane (start h)

def continuing (code : Bool → Bool) :=
  endpoint (fun h => update membrane membrane (acquired h)) membrane.observe (act code)

def interrupted (code : Bool → Bool) :=
  endpoint (fun h => treated membrane membrane id (fun _ => none) (acquired h))
    membrane.observe (act code)

/-- Same acquisition prefix, followed by a second encounter. Silence changes
the receiving slot while preserving the reserve. Codes include id and not. -/
theorem interruptionLoss (code : Bool → Bool) (injective : Function.Injective code) :
    Realizes (continuing code) (task code) ∧ ¬ Can (interrupted code) (task code) ∧
    ∀ h, membrane.viable ((treated membrane membrane id (fun _ => none) (acquired h)).1) := by
  refine ⟨fun _ => rfl, incompatibleFiber _ _ (false,true) (false,false) rfl ?_, fun _ => rfl⟩
  intro cmd yes no
  have bad : true = false := injective (yes.symm.trans no)
  cases bad

/-- A local continuation choice after receipt. Declining deploys the retained
state independently of the next incoming message. Listening uses the original
physical response. The selector reads only the acquired view. -/
inductive Choice | listen | decline
  deriving DecidableEq

def next (choose : View → Choice) (h : Case) (incoming : Option Bool) : State :=
  let localState := (acquired h).1
  match choose (membrane.observe localState) with
  | .listen => membrane.respond (localState, incoming)
  | .decline => localState

theorem declineRetains (code : Bool → Bool) (h : Case) (incoming : Option Bool) :
    task code h (act code (membrane.observe (next (fun _ => .decline) h incoming))) ∧
    membrane.viable (next (fun _ => .decline) h incoming) := ⟨rfl,rfl⟩

/-- A locally selected continuation can implement either deployment of the
old receipt or acceptance of a fresh offer. The choice precedes the offer. -/
theorem controlledRevision (choose : View → Choice) (code : Bool → Bool)
    (h : Case) (fresh : Bool) :
    act code (membrane.observe (next choose h (some fresh))) =
      match choose (membrane.observe (acquired h).1) with
      | .listen => code fresh
      | .decline => code h.2 := by
  dsimp only [next]
  cases choose (membrane.observe (acquired h).1) <;> rfl

/-- Gross resource balance and a charge for exercising the continuation.
A zero residual is viable in this explicit budget specialization. -/
def affordable (balance charge floor : ℝ) := floor ≤ balance - charge

theorem viableDeclineIff (balance charge floor : Case → ℝ) (code : Bool → Bool) :
    (∃ choose : View → Choice, ∀ h incoming,
      choose (membrane.observe (acquired h).1) = .decline ∧
      task code h (act code (membrane.observe (next choose h incoming))) ∧
      affordable (balance h) (charge h) (floor h)) ↔
    ∀ h, floor h + charge h ≤ balance h := by
  constructor
  · rintro ⟨choose, ok⟩ h
    exact (le_sub_iff_add_le).mp (ok h none).2.2
  · intro enough
    exact ⟨fun _ => .decline, fun h incoming =>
      ⟨rfl, (declineRetains code h incoming).1, (le_sub_iff_add_le).mpr (enough h)⟩⟩

/-- A single accessible choice must satisfy the good and budget across all
matched cases in its observation fiber and all allowed responses of the other. -/
theorem authorityOnFibers (v : Access H C) (allowed : H → C → Prop)
    (possible : H → I → Prop) (succeeds : H → C → I → Prop)
    (balance floor : H → ℝ) (cost : H → C → I → ℝ) :
    (∃ choose : v.View → C, ∀ h, allowed h (choose (v.read h)) ∧
      ∀ i, possible h i → succeeds h (choose (v.read h)) i ∧
        affordable (balance h) (cost h (choose (v.read h)) i) (floor h)) ↔
    ∀ q : v.View, ∃ c, ∀ h, v.read h = q → allowed h c ∧
      ∀ i, possible h i → succeeds h c i ∧ floor h + cost h c i ≤ balance h := by
  simp only [affordable, le_sub_iff_add_le]
  exact capacityIffCommonResponse v (fun h c => allowed h c ∧ ∀ i, possible h i →
    succeeds h c i ∧ floor h + cost h c i ≤ balance h)

/-- Fixed-temperature specialization when E, S and their changes have been
calibrated for this participant. The same local continuation must meet the
good and the strict free-energy condition under every admitted response. -/
theorem metabolicControl (v : Access H C) (allowed : H → C → Prop)
    (possible : H → I → Prop) (good : H → C → I → Prop)
    (E S : H → ℝ) (dE dS : H → C → I → ℝ) (T : ℝ) :
    Can v (fun h c => allowed h c ∧ ∀ i, possible h i → good h c i ∧
      0 < (E h + dE h c i) - T * (S h + dS h c i)) ↔
    ∀ q : v.View, ∃ c, ∀ h, v.read h = q → allowed h c ∧
      ∀ i, possible h i → good h c i ∧ T * dS h c i - dE h c i < E h - T * S h := by
  simp_rw [freeEnergyMargin]
  exact capacityIffCommonResponse v _

/-- Even perfect retention of the acquired bit and a feasible route in every
physical case do not supply a uniform affordable choice on a hidden budget
fiber. The two routes differ only in their state-dependent charge. -/
theorem pointwiseExitInsufficient :
    let v : Access (Bool × Bool) Bool := ⟨Bool, Prod.fst, id⟩
    let cost := fun (h : Bool × Bool) (route : Bool) => if route = h.2 then (0 : ℝ) else 1
    Realizes v (fun h c => c = h.1) ∧
    (∀ h, ∃ route, affordable 0 (cost h route) 0) ∧
    ¬ Can v (fun h route => affordable 0 (cost h route) 0) := by
  dsimp only
  refine ⟨fun _ => rfl, fun h => ⟨h.2, by simp [affordable]⟩, ?_⟩
  apply incompatibleFiber _ _ (false,true) (false,false) rfl
  intro route
  cases route <;> norm_num [affordable]

end MAP.Retention
