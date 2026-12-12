import MAP.Commitment

namespace MAP.Solidarity

/-- Authority is a participant in the causal description. An exploitative
uptake removes an affected person's option when a report is made. -/
inductive Uptake | bypass | safeguard | exploit
  deriving DecidableEq

structure Case where
  familiar : Bool
  uptake : Uptake
  paid : Bool

def optionSurvives (x : Case) (report : Bool) : Bool :=
  match x.uptake with
  | .exploit => !report
  | .bypass | .safeguard => true

/-- Paired cases supply evidence of authority uptake and of the difference
between reporting and silence. Payment is outside this comparison. -/
def exploitation (x : Case) : Bool :=
  (decide (x.uptake ≠ .bypass)) &&
    optionSurvives x false && !optionSurvives x true

inductive Reading | personal | anyAuthority | consequential
  deriving DecidableEq

def classifies (r : Reading) (x : Case) : Bool :=
  match r with
  | .personal => x.familiar
  | .anyAuthority => decide (x.uptake ≠ .bypass)
  | .consequential => exploitation x

/-- Two public contrasts identify this category in a stated hypothesis
class. Compatibility concerns which cases belong to the category, rather
than the action a participant must choose. -/
theorem sharedContrasts (r : Reading) :
    (classifies r ⟨false,.exploit,true⟩ = true ∧
      classifies r ⟨false,.safeguard,true⟩ = false) ↔ r = .consequential := by
  cases r <;> decide

/-- The transferred distinction survives removal of the financial offer
and generalizes to either value of the familiarity flag. -/
theorem beyondInterpersonalTrust (familiar paid : Bool) :
    classifies .consequential ⟨familiar,.exploit,paid⟩ = true ∧
    classifies .consequential ⟨familiar,.safeguard,paid⟩ = false := ⟨rfl,rfl⟩

/-- A selective channel leaves both choices open in the safeguard case.
A binding blanket rule blocks the report there, even if both regimes
produce identical observed silence in the exploitative case. -/
def executed (blanket : Bool) (x : Case) (report : Bool) : Bool :=
  if blanket && decide (x.uptake ≠ .bypass) then false else report

theorem enforcedSolidarityLosesDissent :
    executed false ⟨false,.exploit,true⟩ false =
      executed true ⟨false,.exploit,true⟩ false ∧
    (∃ c, executed false ⟨false,.safeguard,false⟩ c = true ∧
      optionSurvives ⟨false,.safeguard,false⟩ c = true) ∧
    ¬ ∃ c, executed true ⟨false,.safeguard,false⟩ c = true := by
  refine ⟨rfl, ⟨true,rfl,rfl⟩, ?_⟩
  rintro ⟨c, does⟩
  have bad : false = true := does
  cases bad

end MAP.Solidarity