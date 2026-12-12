import Mathlib.Logic.Function.Iterate

namespace MAP.Integration

/-- The source stays live throughout. A receiver can perform its local
demonstration when powered, with either wiring configuration. -/
structure Circuit where
  source : Bool
  powered : Bool
  connected : Bool
  deriving DecidableEq

def sourceWorks (s : Circuit) : Prop := s.source = true

def receiverWorks (s : Circuit) : Prop := s.powered = true
def closes (s : Circuit) : Prop := s.connected = true ∧ sourceWorks s ∧ receiverWorks s

inductive Edit | powerOn | powerOff | wire
  deriving DecidableEq

/-- The physical edit constraint is that wiring occurs only with the
receiver powered down. Each admitted edit keeps the source operable. -/
def admitted (s : Circuit) : Edit → Prop
  | .wire => s.powered = false
  | _ => True

def applyEdit (s : Circuit) : Edit → Circuit
  | .powerOn => {s with powered := true}
  | .powerOff => {s with powered := false}
  | .wire => {s with connected := true}

inductive Path (keep : Circuit → Prop) : Circuit → Circuit → Prop
  | done (s) : Path keep s s
  | step {s t} (e : Edit) : admitted s e → keep (applyEdit s e) →
      Path keep (applyEdit s e) t → Path keep s t

def staged : Circuit := ⟨true,true,false⟩
def idle : Circuit := ⟨true,false,false⟩
def native : Circuit := ⟨true,true,true⟩

/-- Even preserving the receiver capability alone at every intermediate
stage is too strong under this edit protocol. Keeping its specific staged
implementation is a stronger restriction. -/
theorem preservationBlocks {keep : Circuit → Prop}
    (preserves : ∀ s, keep s → receiverWorks s)
    {s t : Circuit} (p : Path keep s t) (on : receiverWorks s) :
    t.connected = s.connected := by
  induction p with
  | done => rfl
  | @step s t e allowed kept tail ih =>
    have eq : (applyEdit s e).connected = s.connected := by
      cases e with
      | powerOn => rfl
      | powerOff => rfl
      | wire =>
        have off : s.powered = false := allowed
        have on' : s.powered = true := on
        cases off.symm.trans on'
    exact (ih (preserves _ kept)).trans eq

theorem revisionCloses :
    sourceWorks staged ∧ receiverWorks staged ∧ ¬ closes staged ∧
    (¬ ∃ t, Path receiverWorks staged t ∧ closes t) ∧
    Path sourceWorks staged native ∧ closes native := by
  refine ⟨rfl, rfl, ?_, ?_, ?_, ⟨rfl,rfl,rfl⟩⟩
  · intro h
    cases h.1
  · rintro ⟨t, p, closed⟩
    have impossible : true = false := closed.1.symm.trans
      (preservationBlocks (fun _ h => h) p rfl)
    cases impossible
  · exact .step .powerOff trivial rfl
      (.step .wire rfl rfl (.step .powerOn trivial rfl (.done native)))

/-- Enabling the independent receiver is genuine local progress, but it
removes the immediate opportunity to perform the wiring edit. -/
theorem localGainLosesEdit :
    ¬ receiverWorks idle ∧ applyEdit idle .powerOn = staged ∧
    receiverWorks staged ∧ admitted idle .wire ∧ ¬ admitted staged .wire := by
  exact ⟨Bool.false_ne_true, rfl, rfl, rfl, (by decide : true ≠ false)⟩

/-- A dashboard of local demonstration results cannot identify closure.
The same source and receiver both work before and after the repair. -/
theorem closureNotReportable :
    ¬ ∃ report : Bool → Bool → Prop, ∀ s, report s.source s.powered ↔ closes s := by
  rintro ⟨report, faithful⟩
  exact revisionCloses.2.2.1 ((faithful staged).mp ((faithful native).mpr revisionCloses.2.2.2.2.2))

end MAP.Integration