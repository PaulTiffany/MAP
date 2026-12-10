import MAP.TestTime

namespace MAP.Encounter

open CovenantDynamics Consequence TestTime
open ForcingAnalysis.Book5 (IsMAPNash)

/-- Actions are feasible outgoing messages indexed by the sender's post-drift view.
The outcome uses the existing recipient responses, including local retention. -/
def play (a : Membrane A OA IB IA) (b : Membrane B OB IA IB) (s : A × B)
    (fa : OA → IA → Prop) (fb : OB → IB → Prop)
    (x : {m // fa (a.observe (a.drift s.1)) m})
    (y : {m // fb (b.observe (b.drift s.2)) m}) : A × B :=
  (a.respond (a.drift s.1, y.val), b.respond (b.drift s.2, x.val))

theorem prescribedPlay (a : Membrane A OA IB IA) (b : Membrane B OB IA IB) (s : A × B)
    (fa : OA → IA → Prop) (fb : OB → IB → Prop)
    (ha : ∀ o, fa o (a.transmit o)) (hb : ∀ o, fb o (b.transmit o)) :
    play a b s fa fb ⟨_, ha _⟩ ⟨_, hb _⟩ = update a b s := rfl

/-- Pointwise full-information evaluator of deviations at a fixed physical state.
An implementable policy must separately factor through the local view. -/
def stageNash (a : Membrane A OA IB IA) (b : Membrane B OB IA IB) (s : A × B)
    (fa : OA → IA → Prop) (fb : OB → IB → Prop) (goodA goodB : A × B → ℝ) :=
  IsMAPNash (fun x y => goodA (play a b s fa fb x y))
    (fun x y => goodB (play a b s fa fb x y))

/-- Either participant can trigger mutual loss. This models capability, without
a premise about willingness to follow through after any contingent history. -/
def threatPay (x y : Bool) : ℝ := if x || y then -1 else 0

theorem stableVulnerability :
    IsMAPNash threatPay threatPay false false ∧ threatPay false false = 0 ∧
    threatPay true false < threatPay false false ∧
    threatPay false true < threatPay false false := by
  refine ⟨⟨?_, ?_⟩, rfl, ?_, ?_⟩
  · intro x; cases x <;> norm_num [threatPay]
  · intro y; cases y <;> norm_num [threatPay]
  all_goals norm_num [threatPay]

/-- Binary realized task score on one matched case, evaluated by the analyst. -/
noncomputable def score (task : H → C → Prop) (h : H) (v : Access H C) : ℝ := by
  classical
  exact if task h (v.enact (v.read h)) then 1 else 0

theorem acquisitionWitness {p a r : Access H C} {task : H → C → Prop}
    (gain : Acquisition p a r task) :
    ∃ h, score task h a - score task h r = 1 := by
  classical
  have fails : ¬ Realizes r task := fun ok => gain.2.2 (realized_can ok)
  unfold Realizes at fails
  push Not at fails
  obtain ⟨h, bad⟩ := fails
  exact ⟨h, by simp [score, gain.1 h, bad]⟩

/-- Necessary and sufficient condition for an exact observer report of a real
quantity on attainable records. Off-support report values have no significance. -/
theorem reportable (record : H → E) (quantity : H → ℝ) :
    (∃ report : E → ℝ, quantity = report ∘ record) ↔
    ∀ x y, record x = record y → quantity x = quantity y := by
  classical
  constructor
  · rintro ⟨f, rfl⟩ x y eq
    exact congrArg f eq
  · intro same
    let f (e : E) : ℝ := if h : ∃ x, record x = e then quantity h.choose else 0
    refine ⟨f, funext fun x => ?_⟩
    have h : ∃ y, record y = record x := ⟨x, rfl⟩
    simpa [f, h, Function.comp_apply] using same x h.choose h.choose_spec.symm

/-- Two rival hypotheses assign joint masses to the retained evidence prefix.
The extension uses their respective conditional probabilities of the next
record. No independence across tests or exhaustive pair of hypotheses is needed. -/
theorem evidenceOdds (a b u v : ℝ) :
    (a * u) / (b * v) = (a / b) * (u / v) := by ring_nf

theorem informativeStep {a b u v : ℝ} (ha : 0 < a) (hb : 0 < b) (hv : 0 < v) :
    ((a / b < (a*u)/(b*v)) ↔ v < u) ∧
    (((a*u)/(b*v) < a / b) ↔ u < v) ∧
    (((a*u)/(b*v) = a / b) ↔ u = v) := by
  rw [evidenceOdds]
  have pos := div_pos ha hb
  constructor
  · conv_lhs => lhs; rw [← mul_one (a/b)]
    rw [mul_lt_mul_iff_right₀ pos, one_lt_div hv]
  constructor
  · conv_lhs => rhs; rw [← mul_one (a/b)]
    rw [mul_lt_mul_iff_right₀ pos, div_lt_one hv]
  · conv_lhs => rhs; rw [← mul_one (a/b)]
    rw [mul_right_inj' pos.ne', div_eq_one_iff_eq hv.ne']

theorem successiveOdds (a b u v : ℕ → ℝ)
    (stepA : ∀ i, a (i+1) = a i * u i) (stepB : ∀ i, b (i+1) = b i * v i)
    (n : ℕ) : a n / b n = (a 0 / b 0) * ∏ i ∈ Finset.range n, (u i / v i) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [stepA, stepB, mul_div_mul_comm, ih, Finset.prod_range_succ, mul_assoc]

theorem mixedOutside {a : Direction HA CA} {b : Direction HB CB}
    (up : 0 < delta a) (down : delta b < 0) (polarity : ℝ) (antagonism imposition : Prop)
    (ka : Access HA CA) (kb : Access HB CB) :
    ¬ MAD a b polarity antagonism ∧ ¬ TestTime.MAP a b ∧ ¬ MAS a b ka kb imposition :=
  ⟨fun h => (not_lt_of_ge up.le) h.2.2.1,
   fun h => (not_lt_of_ge h.2.1.le) down, fun h => up.ne' h.1⟩

/-- Retaining a coarser record can erase a physical intervention contrast.
The assessed quantity compares the same case across delivery branches. -/
theorem receiptReport (a : Membrane A OA IB IA) (b : Membrane B OB IA IB)
    (nullB : IB) (k : ℕ) (start : H → A × B) (act : OA → C)
    (task : H → C → Prop) (record : H → E) :
    let contrast := fun h =>
      delta (receiptAssessment a b nullB k start act task (score task h))
    (∃ report : E → ℝ, contrast = report ∘ record) ↔
      ∀ x y, record x = record y → contrast x = contrast y :=
  reportable _ _

/-- Likelihood from the observer's evidence fiber in a finite experiment.
For probability semantics the nonnegative weights of each rival sum to one. -/
noncomputable def likelihood [Fintype H] [DecidableEq E] (mass : H → ℝ)
    (record : H → E) (e : E) : ℝ :=
  ∑ h, if record h = e then mass h else 0

theorem indistinguishableTest [Fintype H] [DecidableEq E] (p q : H → ℝ)
    (record : H → E) (e : E) (a b : ℝ)
    (same : likelihood p record e = likelihood q record e)
    (possible : likelihood q record e ≠ 0) :
    (a * likelihood p record e) / (b * likelihood q record e) = a / b := by
  rw [same, evidenceOdds, div_self possible, mul_one]

/-- Mixed judgments can occur on one realized command change, evaluated
against different goods. Both observers use only the singleton case. -/
theorem opposedGoods :
    ∃ a b : Direction Unit Bool, 0 < delta a ∧ delta b < 0 := by
  let v (cmd : Bool) : Access Unit Bool := ⟨Unit, id, fun _ => cmd⟩
  let d (wanted : Bool) : Direction Unit Bool :=
    ⟨v false, v true, v false, fun _ cmd => cmd = wanted,
      fun view => if view.enact (view.read ()) = wanted then 1 else 0, True⟩
  exact ⟨d true, d false, by norm_num [d, v, delta], by norm_num [d, v, delta]⟩

/-- Probability of the particular retained test record under a candidate
recipient mechanism. The sensor kernel sees only the recipient's post-play view.
Both hypotheses use the same test, sender, initial states and sensor. -/
def testLikelihood (a : Membrane A OA IB IA) (b : Membrane B OB IA IB)
    (delivery : IB → IB) (s : A × B) (sensor : OA → ℝ) : ℝ :=
  sensor (a.observe ((treated a b id delivery s).1))

/-- Two rival explanations agree under ordinary delivery. A supported
suppression test discriminates if its accessible record has higher conditional
likelihood under the contribution model. These are hypotheses on predictions,
independent of which mechanism is physically true. -/
theorem discriminatingComparison (cause endogenous : Membrane A OA IB IA)
    (sender : Membrane B OB IA IB) (s : A × B) (nullB : IB) (sensor : OA → ℝ)
    (a b : ℝ) (ha : 0 < a) (hb : 0 < b)
    (same : cause.observe ((update cause sender s).1) =
            endogenous.observe ((update endogenous sender s).1))
    (ordinary : testLikelihood endogenous sender id s sensor ≠ 0)
    (possible : 0 < testLikelihood endogenous sender (fun _ => nullB) s sensor)
    (discriminates : testLikelihood endogenous sender (fun _ => nullB) s sensor <
                     testLikelihood cause sender (fun _ => nullB) s sensor) :
    (a * testLikelihood cause sender id s sensor) /
      (b * testLikelihood endogenous sender id s sensor) = a / b ∧
    a / b < (a * testLikelihood cause sender (fun _ => nullB) s sensor) /
      (b * testLikelihood endogenous sender (fun _ => nullB) s sensor) := by
  have equal : testLikelihood cause sender id s sensor =
      testLikelihood endogenous sender id s sensor := congrArg sensor same
  exact ⟨by rw [equal, evidenceOdds, div_self ordinary, mul_one],
    (informativeStep ha hb possible).1.mpr discriminates⟩

/-- A noisy retained failure record. One rival uses the incoming bit, the
other attains success endogenously. Ordinary delivery gives identical records
in distribution; suppressing delivery makes a failure three times as likely
under the receipt mechanism. Neither record rules out either rival. -/
theorem noisyReceiptExample :
    ∃ (cause endogenous sender : Membrane Bool Bool Bool Bool) (sensor : Bool → ℝ),
      testLikelihood cause sender id (false,false) sensor = 1/4 ∧
      testLikelihood endogenous sender id (false,false) sensor = 1/4 ∧
      testLikelihood cause sender (fun _ => false) (false,false) sensor = 3/4 ∧
      testLikelihood endogenous sender (fun _ => false) (false,false) sensor = 1/4 := by
  let m (r : Bool × Bool → Bool) : Membrane Bool Bool Bool Bool :=
    ⟨id, id, fun _ => true, r, fun _ => True⟩
  refine ⟨m Prod.snd, m (fun _ => true), m Prod.fst,
    (fun success => if success then 1/4 else 3/4), ?_⟩
  exact ⟨rfl, rfl, rfl, rfl⟩

end MAP.Encounter
