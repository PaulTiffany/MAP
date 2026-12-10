import MAP.ReciprocalExample

namespace MAP.Development

open Consequence Encounter TestTime
open scoped BigOperators

noncomputable def mean [Fintype H] (mass : H → ℝ) (pay : H → ℝ) : ℝ :=
  ∑ h, mass h * pay h

noncomputable def performance [Fintype H] (mass : H → ℝ) (task : H → C → Prop)
    (v : Access H C) : ℝ := mean mass (fun h => score task h v)

/-- A performance threshold available to an admissible policy, which can
differ from the policy currently enacted. -/
def Attains [Fintype H] (mass : H → ℝ) (task : H → C → Prop) (v : Access H C)
    (admissible : (v.View → C) → Prop) (threshold : ℝ) : Prop :=
  ∃ policy, admissible policy ∧ threshold ≤ performance mass task {v with enact := policy}

theorem transportPerformance [Fintype H] {fine coarse : Access H C}
    (reduction : Reduces fine coarse) (mass : H → ℝ) (task : H → C → Prop)
    (fineAllowed : (fine.View → C) → Prop) (coarseAllowed : (coarse.View → C) → Prop)
    (closed : ∀ (decode : fine.View → coarse.View) (policy : coarse.View → C),
      (∀ h, decode (fine.read h) = coarse.read h) →
      coarseAllowed policy → fineAllowed (policy ∘ decode))
    (threshold : ℝ) (available : Attains mass task coarse coarseAllowed threshold) :
    Attains mass task fine fineAllowed threshold := by
  obtain ⟨decode, eq⟩ := reduction
  obtain ⟨policy, allowed, bound⟩ := available
  refine ⟨policy ∘ decode, closed decode policy eq allowed, ?_⟩
  classical
  have scores (h : H) :
      score task h {fine with enact := policy ∘ decode} =
        score task h {coarse with enact := policy} := by
    change (if task h (policy (decode (fine.read h))) then (1 : ℝ) else 0) =
      (if task h (policy (coarse.read h)) then 1 else 0)
    rw [eq h]
  unfold performance at bound ⊢
  simp only [scores]
  exact bound

/-- Full support gives positive weight to the isolated policy's failure witness.
Normalization is needed for probability semantics, but not for the inequality. -/
theorem acquisitionImproves [Fintype H] (mass : H → ℝ) (support : ∀ h, 0 < mass h)
    {p a r : Access H C} {task : H → C → Prop} (gain : Acquisition p a r task) :
    performance mass task r < performance mass task a := by
  classical
  obtain ⟨h, strict⟩ := acquisitionWitness gain
  unfold performance mean
  apply Finset.sum_lt_sum
  · intro x _
    exact mul_le_mul_of_nonneg_left (by
      simp only [score, if_pos (gain.1 x)]
      split <;> norm_num) (support x).le
  · exact ⟨h, Finset.mem_univ _, mul_lt_mul_of_pos_left (by linarith) (support h)⟩

/-- Size and power use the same laws before and after transport.
The predicate on rules represents local computational and embodied feasibility. -/
theorem transportTest [Fintype H] {fine coarse : Access H C}
    (reduction : Reduces fine coarse) (null alt : H → ℝ)
    (admissible : (fine.View → ℝ) → Prop) (rule : coarse.View → ℝ)
    (closed : ∀ decode : fine.View → coarse.View,
      (∀ h, decode (fine.read h) = coarse.read h) → admissible (rule ∘ decode)) :
    ∃ transported, admissible transported ∧
      mean null (transported ∘ fine.read) = mean null (rule ∘ coarse.read) ∧
      mean alt (transported ∘ fine.read) = mean alt (rule ∘ coarse.read) := by
  obtain ⟨decode, eq⟩ := reduction
  refine ⟨rule ∘ decode, closed decode eq, ?_, ?_⟩ <;>
    simp [mean, Function.comp_def, eq]

noncomputable def occupied [Fintype H] (v : Access H C) : ℕ := by
  classical
  exact (Finset.univ.image v.read).card

/-- Exact preservation plus a newly attainable task forces a strictly finer
partition, measured by the number of occupied views. -/
theorem newTaskRefines [Fintype H] {fine coarse : Access H C}
    (reduction : Reduces fine coarse) (task : H → C → Prop)
    (new : Can fine task) (old : ¬ Can coarse task) :
    occupied coarse < occupied fine := by
  classical
  obtain ⟨decode, eq⟩ := reduction
  have imageEq : (Finset.univ.image fine.read).image decode = Finset.univ.image coarse.read := by
    rw [Finset.image_image]
    congr 1
    exact funext eq
  unfold occupied
  have le := Finset.card_image_le (s := Finset.univ.image fine.read) (f := decode)
  rw [imageEq] at le
  refine lt_of_le_of_ne le ?_
  intro same
  have inj := Finset.card_image_iff.mp ((congrArg Finset.card imageEq).trans same)
  apply old
  obtain ⟨policy, works⟩ := new
  apply (capacityIffCommonResponse coarse task).2
  intro q
  by_cases seen : ∃ h, coarse.read h = q
  · obtain ⟨h, rfl⟩ := seen
    refine ⟨policy (fine.read h), ?_⟩
    intro x hx
    have sameView : fine.read x = fine.read h :=
      inj (Finset.mem_image_of_mem _ (Finset.mem_univ x))
        (Finset.mem_image_of_mem _ (Finset.mem_univ h)) (by simpa only [eq] using hx)
    simpa only [sameView] using works x
  · exact ⟨coarse.enact q, fun h he => (seen ⟨h, he⟩).elim⟩

theorem acquisitionBound [Fintype H] (v : ℕ → Access H C) (task : ℕ → H → C → Prop)
    (n : ℕ) (decode : ∀ i < n, Reduces (v (i+1)) (v i))
    (new : ∀ i < n, Can (v (i+1)) (task i) ∧ ¬ Can (v i) (task i)) :
    occupied (v 0) + n ≤ Fintype.card H := by
  classical
  have grow : ∀ i ≤ n, occupied (v 0) + i ≤ occupied (v i) := by
    intro i
    induction i with
    | zero => simp
    | succ i ih =>
      intro hi
      have lt := Nat.lt_of_succ_le hi
      have step := newTaskRefines (decode i lt) (task i) (new i lt).1 (new i lt).2
      have before := ih (Nat.le_of_lt lt)
      change occupied (v i) < occupied (v (i+1)) at step
      omega
  refine (grow n le_rfl).trans ?_
  simpa [occupied] using (Finset.card_image_le (s := Finset.univ) (f := (v n).read))

open ReciprocalExample

def good (_ : Bool) (cmd : Bool) : Prop := cmd = true

/-- Hold the recipient's prior bit fixed and vary the other's signal. -/
def localStart (bit : Bool) : State × State := start (false,bit)

noncomputable def comparison (value : Access Bool Bool → ℝ) : Direction Bool Bool :=
  receiptAssessment membrane membrane none 1 localStart (act id) good value

theorem improvementWithoutAcquisition :
    let d := comparison (performance (fun _ => 1/2) good)
    delta d = 1/2 ∧ Can d.reference d.task ∧
      ¬ Acquisition d.prior d.actual d.reference d.task := by
  change delta (comparison (performance (fun _ => 1/2) good)) = 1/2 ∧ _ ∧ _
  have attainable : Can (comparison (performance (fun _ => 1/2) good)).reference good :=
    ⟨fun _ => true, fun _ => rfl⟩
  refine ⟨?_, attainable, fun h => h.2.2 attainable⟩
  norm_num [delta, comparison, performance, mean, good, score,
    receiptAssessment, endpoint, horizon, treated, CovenantDynamics.update, membrane,
    localStart, start, act]

/-- The local command selects one of two probes. The hypothesis only affects
the subsequent physical outcome. The receiving policy sees the context bit,
not the truth of the hypothesis. A wrong probe always yields a null record. -/
def probe (alternative context selected : Bool) : Bool :=
  alternative && (context == selected)

noncomputable def rejection (alternative : Bool) (v : Access Bool Bool) : ℝ :=
  mean (fun _ => 1/2) (fun h => if probe alternative h (v.enact (v.read h)) then 1 else 0)

theorem receiptEnablesInquiry :
    let d := comparison (performance (fun _ => 1/2) good)
    rejection false d.actual = 0 ∧ rejection true d.actual = 1 ∧
      (∀ policy : d.reference.View → Bool,
        rejection false {d.reference with enact := policy} = 0 ∧
        rejection true {d.reference with enact := policy} = 1/2) := by
  dsimp only
  refine ⟨?_, ?_, ?_⟩
  · simp [rejection, probe, mean]
  · simp only [rejection, mean, Fintype.sum_bool]
    change (1/2 : ℝ) * (if probe true true true then 1 else 0) +
        (1/2 : ℝ) * (if probe true false false then 1 else 0) = 1
    norm_num [probe]
  · intro policy
    have same :
        (comparison (performance (fun _ => 1/2) good)).reference.read true =
        (comparison (performance (fun _ => 1/2) good)).reference.read false := rfl
    constructor
    · simp [rejection, probe, mean]
    · simp only [rejection, mean, Fintype.sum_bool]
      let ref := (comparison (performance (fun _ => 1/2) good)).reference
      change (1/2 : ℝ) * (if probe true true (policy (ref.read true)) then 1 else 0) +
        (1/2 : ℝ) * (if probe true false (policy (ref.read false)) then 1 else 0) = 1/2
      rw [show ref.read true = ref.read false from same]
      cases policy (ref.read false) <;> norm_num [probe]

end MAP.Development
