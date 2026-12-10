import MAP.Encounter

namespace MAP.ReciprocalExample

open CovenantDynamics Consequence TestTime Encounter

/-- Local signal, retained receipt, and a reserve hidden from the interface. -/
abbrev State := Bool × Option Bool × Bool
abbrev View := Bool × Option Bool
abbrev Case := Bool × Bool

def membrane : Membrane State View (Option Bool) (Option Bool) where
  drift := id
  observe s := (s.1, s.2.1)
  transmit o := some o.1
  respond z := (z.1.1, z.2, z.1.2.2)
  viable s := s.2.2 = true

def start (h : Case) : State × State := ((h.1, none, true), (h.2, none, true))

def task (code : Bool → Bool) (h : Case) (cmd : Bool) : Prop :=
  cmd = code h.2

def act (code : Bool → Bool) (o : View) : Bool := code (o.2.getD false)

noncomputable def direction (code : Bool → Bool) : Direction Case Bool :=
  receiptAssessment membrane membrane none 1 start (act code) (task code)
    (score (task code) (true,true))

/-- Swapping cases indexes the second participant's comparison in its own order. -/
theorem swappedUpdate (h : Case) :
    (update membrane membrane (start h)).swap = update membrane membrane (start h.swap) ∧
    (treated membrane membrane (fun _ => none) id (start h)).swap =
      treated membrane membrane id (fun _ => none) (start h.swap) := ⟨rfl,rfl⟩

theorem directionalGain (code : Bool → Bool) (injective : Function.Injective code) :
    let d := direction code
    0 < delta d ∧ d.viable ∧ Acquisition d.prior d.actual d.reference d.task := by
  change 0 < delta (direction code) ∧ _ ∧ _
  have different : code true ≠ code false := fun h => by cases injective h
  refine ⟨?_, fun _ => rfl, ?_⟩
  · norm_num [delta, direction, receiptAssessment, score, endpoint, horizon,
      treated, update, membrane, start, act, task, different.symm]
  · apply receiptAcquisition membrane membrane none 1 start (act code) (task code)
      (score (task code) (true,true)) (false,true) (false,false) rfl rfl
    · intro c yes no
      exact different (yes.symm.trans no)
    · intro h
      rfl

theorem reciprocalMAP : TestTime.MAP (direction id) (direction not) := by
  have a := directionalGain id fun _ _ h => h
  have b := directionalGain not (by intro x y; cases x <;> cases y <;> simp)
  exact ⟨a.1,b.1,a.2.1,b.2.1,a.2.2,b.2.2⟩

/-- On both directions the same signal can be acquired, or its absence tested
against a rival that supplies it endogenously. The record is noisy. -/
def rival : Membrane State View (Option Bool) (Option Bool) :=
  { membrane with respond := fun z => (z.1.1, some true, z.1.2.2) }

noncomputable def failureRecord (o : View) : ℝ :=
  match o.2 with
  | some true => 1/4
  | _ => 3/4

theorem reciprocalEvidence (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    let s := start (true,true)
    (a * testLikelihood membrane membrane id s failureRecord) /
      (b * testLikelihood rival membrane id s failureRecord) = a / b ∧
    a / b < (a * testLikelihood membrane membrane (fun _ => none) s failureRecord) /
      (b * testLikelihood rival membrane (fun _ => none) s failureRecord) :=
  discriminatingComparison membrane rival membrane (start (true,true)) none failureRecord
    a b ha hb rfl (by norm_num [testLikelihood, treated, update, membrane, rival, start, failureRecord])
    (by norm_num [testLikelihood, treated, update, membrane, rival, start, failureRecord])
    (by norm_num [testLikelihood, treated, update, membrane, rival, start, failureRecord])

theorem reservePreserved (s : State × State) :
    (update membrane membrane s).1.2.2 = s.1.2.2 ∧
    (update membrane membrane s).2.2.2 = s.2.2.2 := ⟨rfl,rfl⟩

def feasible (view : View) (msg : Option Bool) : Prop :=
  msg = none ∨ msg = some view.1

theorem strategicReceipt (s : State × State) :
    play membrane membrane s feasible feasible ⟨_, Or.inr rfl⟩ ⟨_, Or.inr rfl⟩ =
      update membrane membrane s :=
  prescribedPlay membrane membrane s feasible feasible (fun _ => Or.inr rfl)
    (fun _ => Or.inr rfl)

theorem noReserveHarm (s : State × State)
    (a : {m // feasible (membrane.observe (membrane.drift s.1)) m})
    (b : {m // feasible (membrane.observe (membrane.drift s.2)) m}) :
    (play membrane membrane s feasible feasible a b).1.2.2 = s.1.2.2 ∧
    (play membrane membrane s feasible feasible a b).2.2.2 = s.2.2.2 := ⟨rfl,rfl⟩

theorem testTimeExclusions (polarity : ℝ) (antagonism imposition : Prop)
    (ka kb : Access Case Bool) :
    ¬ MAD (direction id) (direction not) polarity antagonism ∧
    ¬ MAS (direction id) (direction not) ka kb imposition := by
  obtain ⟨againstMAD, againstMAS⟩ :=
    warrantedExclusive (direction id) (direction not) polarity antagonism imposition ka kb
  exact ⟨fun harm => (againstMAD harm).1 reciprocalMAP, againstMAS reciprocalMAP⟩

theorem completedReceipt (s : State × State) :
    update membrane membrane (update membrane membrane s) =
      update membrane membrane s := rfl

end MAP.ReciprocalExample
