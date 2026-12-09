import MAP.Consequence

namespace MAP.TestTime
open MAP.Consequence

/-- One bounded observer's retained evidence at the test. Histories represent
matched recorded or modeled cases. The frame contains a single explicit
scoring rule for the specified good and comparator in each direction. -/
structure Direction (H Cmd : Type*) where
  prior : Access H Cmd
  actual : Access H Cmd
  reference : Access H Cmd
  task : H → Cmd → Prop
  value : Access H Cmd → ℝ
  viable : Prop

def delta (d : Direction H Cmd) : ℝ := d.value d.actual - d.value d.reference

inductive Sign where
  | negative | zero | positive
  deriving DecidableEq

def Holds (x : ℝ) : Sign → Prop
  | .negative => x < 0
  | .zero => x = 0
  | .positive => 0 < x

noncomputable def sign (x : ℝ) : Sign := by
  classical
  exact if x < 0 then .negative else if x = 0 then .zero else .positive

theorem sign_spec (x : ℝ) (s : Sign) : Holds x s ↔ sign x = s := by
  classical
  rcases lt_trichotomy x 0 with h | h | h <;>
    cases s <;> simp [sign, Holds, h, ne_of_lt, ne_of_gt, not_lt_of_ge, h.le]

/-- Two independent outputs preserve mixed directional consequences. -/
theorem directionalPartition (a : Direction HA CA) (b : Direction HB CB) :
    ∃! s : Sign × Sign, Holds (delta a) s.1 ∧ Holds (delta b) s.2 := by
  refine ⟨(sign (delta a), sign (delta b)), ⟨?_,?_⟩, ?_⟩
  · exact (sign_spec _ _).2 rfl
  · exact (sign_spec _ _).2 rfl
  · intro s h
    exact Prod.ext ((sign_spec _ _).1 h.1).symm ((sign_spec _ _).1 h.2).symm

/-- Attribution requires a matched antagonistic intervention. The caller
supplies its correspondence to the physical process and comparator. -/
def MAD (a : Direction HA CA) (b : Direction HB CB) (polarity : ℝ)
    (antagonisticComparison : Prop) :=
  polarity < 0 ∧ antagonisticComparison ∧ delta a < 0 ∧ delta b < 0

/-- An assessment of attained acquisition on the retained comparison,
with viability evidenced individually at this test. -/
def MAP (a : Direction HA CA) (b : Direction HB CB) :=
  0 < delta a ∧ 0 < delta b ∧ a.viable ∧ b.viable ∧
  Acquisition a.prior a.actual a.reference a.task ∧
  Acquisition b.prior b.actual b.reference b.task

/-- Imposition is evidenced by a matched common-code intervention. The
progress comparator can differ from the loss-of-distinction comparator. -/
def MAS (a : Direction HA CA) (b : Direction HB CB)
    (keptA : Access HA CA) (keptB : Access HB CB) (imposition : Prop) :=
  delta a = 0 ∧ delta b = 0 ∧ a.viable ∧ b.viable ∧ imposition ∧
  LostByImposition keptA a.actual (fun task => task = a.task) ∧
  LostByImposition keptB b.actual (fun task => task = b.task)

theorem warrantedExclusive (a : Direction HA CA) (b : Direction HB CB)
    (polarity : ℝ) (antagonism imposition : Prop)
    (keptA : Access HA CA) (keptB : Access HB CB) :
    (MAD a b polarity antagonism → ¬ MAP a b ∧ ¬ MAS a b keptA keptB imposition) ∧
    (MAP a b → ¬ MAS a b keptA keptB imposition) := by
  constructor
  · intro h
    exact ⟨fun g => (not_lt_of_ge g.1.le) h.2.2.1,
      fun g => (ne_of_lt h.2.2.1) g.1⟩
  · exact fun h g => (ne_of_gt h.1) g.1

theorem identicalComparisonZero (d : Direction H Cmd) (h : d.actual = d.reference) :
    delta d = 0 := by simp [delta,h]

/-- Public interface for validating a reduction on retained histories.
It requires a decoder on observer views, with no identity of bodies or commands
across participants. A task on this direction keeps its own command type. -/
theorem transferAdequacy (d : Direction H Cmd)
    (decode : d.actual.View → d.reference.View)
    (commutes : ∀ h, decode (d.actual.read h) = d.reference.read h)
    (adequate : Can d.reference d.task) : Can d.actual d.task :=
  pullback ⟨decode,commutes⟩ adequate

/-- Explicit score calibration for a matched Book II energy comparison.
This bridge concerns a particular good at the test. -/
theorem positiveOfEnergy (d : Direction H Cmd) (energyGain : ℝ)
    (calibrated : energyGain ≤ delta d) (gain : 0 < energyGain) :
    Holds (delta d) .positive := lt_of_lt_of_le gain calibrated

/-- A snapshot fixes the bounded observer, test index and evidence. Reports
are obtained by evaluation at that snapshot. -/
structure Frame (Observer Evidence HA CA HB CB : Type*) where
  observer : Observer
  test : ℕ
  retained : Evidence
  assessA : Observer → ℕ → Evidence → Direction HA CA
  assessB : Observer → ℕ → Evidence → Direction HB CB

noncomputable def report (f : Frame O E HA CA HB CB) : Sign × Sign :=
  (sign (delta (f.assessA f.observer f.test f.retained)),
   sign (delta (f.assessB f.observer f.test f.retained)))

/-- The historical or modeled branch supplies evidence through a recipient's
sensor. The horizon lies within the cases retained for this test. -/
def receiptAssessment (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (nullB : IB)
    (k : ℕ) (start : H → A × B) (act : OA → Cmd) (task : H → Cmd → Prop)
    (value : Access H Cmd → ℝ) : Direction H Cmd :=
  let branch := horizon a b id id k start
  ⟨endpoint start a.observe act, endpoint branch a.observe act,
    endpoint (horizon a b id (fun _ => nullB) k start) a.observe act,
    task, value, ∀ h, a.viable (branch h).1⟩

/-- A finite-horizon positive assessment can be warranted directly by the
acquisition witness of the corresponding physical branch. -/
theorem receiptAcquisition (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (nullB : IB)
    (k : ℕ) (start : H → A × B) (act : OA → Cmd) (task : H → Cmd → Prop)
    (value : Access H Cmd → ℝ) (x y : H)
    (before : a.observe (start x).1 = a.observe (start y).1)
    (silent : a.observe ((horizon a b id (fun _ => nullB) k start x).1) =
              a.observe ((horizon a b id (fun _ => nullB) k start y).1))
    (conflict : ∀ c, task x c → ¬ task y c)
    (works : ∀ h, task h (act (a.observe ((horizon a b id id k start h).1)))) :
    let d := receiptAssessment a b nullB k start act task value
    Acquisition d.prior d.actual d.reference d.task :=
  receiptGain a b nullB k start act task x y before silent conflict works

theorem preservedTaskPrecludesMAS (a : Direction HA CA) (b : Direction HB CB)
    (keptA : Access HA CA) (keptB : Access HB CB) (imposition : Prop)
    (preserved : Can a.actual a.task) : ¬ MAS a b keptA keptB imposition := by
  intro h
  obtain ⟨_,task,eq,_,lost⟩ := h.2.2.2.2.2.1
  exact lost (eq ▸ preserved)

theorem noImpositionPrecludesMAS (a : Direction HA CA) (b : Direction HB CB)
    (keptA : Access HA CA) (keptB : Access HB CB) (imposition : Prop)
    (absent : ¬ imposition) : ¬ MAS a b keptA keptB imposition :=
  fun h => absent h.2.2.2.2.1

/-- One certified imposition event. The matched bypass keeps both views.
The correspondence is equality of codes on common histories. -/
def CommonCode (a : Direction H CA) (b : Direction H CB)
    (keptA : Access H CA) (keptB : Access H CB) :=
  ∃ (V : Type) (qa : keptA.View → V) (qb : keptB.View → V)
    (pa : V → CA) (pb : V → CB),
    a.actual = impose keptA qa pa ∧ b.actual = impose keptB qb pb ∧
    ∀ h, qa (keptA.read h) = qb (keptB.read h)

theorem masOfCommonCode (a : Direction H CA) (b : Direction H CB)
    (keptA : Access H CA) (keptB : Access H CB)
    (zeroA : delta a = 0) (zeroB : delta b = 0) (va : a.viable) (vb : b.viable)
    (event : CommonCode a b keptA keptB)
    (worksA : Realizes keptA a.task) (worksB : Realizes keptB b.task)
    (lossA : ∃ x y, a.actual.read x = a.actual.read y ∧ ∀ c, a.task x c → ¬ a.task y c)
    (lossB : ∃ x y, b.actual.read x = b.actual.read y ∧ ∀ c, b.task x c → ¬ b.task y c) :
    MAS a b keptA keptB (CommonCode a b keptA keptB) := by
  refine ⟨zeroA,zeroB,va,vb,event,?_,?_⟩
  · obtain ⟨V,qa,_,pa,_,ha,_,_⟩ := event
    obtain ⟨x,y,merged,conflict⟩ := lossA
    refine ⟨?_,a.task,rfl,worksA,incompatibleFiber _ _ x y merged conflict⟩
    rw [ha]
    exact ⟨qa,fun _ => rfl⟩
  · obtain ⟨V,_,qb,_,pb,_,hb,_⟩ := event
    obtain ⟨x,y,merged,conflict⟩ := lossB
    refine ⟨?_,b.task,rfl,worksB,incompatibleFiber _ _ x y merged conflict⟩
    rw [hb]
    exact ⟨qb,fun _ => rfl⟩

theorem positiveOfCalibratedBudget (d : Direction H Cmd)
    (baseE baseS actualE actualS T saving cost entropyLoad : ℝ)
    (temperature : 0 ≤ T)
    (energyBudget : saving - cost ≤ actualE - baseE)
    (entropyBudget : actualS - baseS ≤ entropyLoad)
    (calibration : (actualE-T*actualS) - (baseE-T*baseS) ≤ delta d)
    (net : 0 < saving - cost - T*entropyLoad) : Holds (delta d) .positive :=
  lt_of_lt_of_le net ((CovenantDynamics.calibratedSurplusBound _ _ _ _ _ _ _ _
    temperature energyBudget entropyBudget).trans calibration)

end MAP.TestTime