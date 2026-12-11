import MAP.Retention

namespace MAP.Reserve

open Consequence Retention TestTime ReciprocalExample Development

/-- A specified material schedule in common units: an unavoidable fee and
an additional loss for missing the local good. -/
noncomputable def charge (task : H → C → Prop) (fee loss : ℝ) (h : H) (c : C) : ℝ := by
  classical
  exact fee + if task h c then 0 else loss

/-- All reserve levels permitting a deterministic guarantee. Each history is
possible, including low-probability histories. -/
theorem guaranteeIff [Nonempty H] (v : Access H C) (task : H → C → Prop)
    (reserve fee loss : ℝ) (hl : 0 ≤ loss) :
    Can v (fun h c => affordable reserve (charge task fee loss h c) 0) ↔
      fee ≤ reserve ∧ (Can v task ∨ fee + loss ≤ reserve) := by
  classical
  constructor
  · rintro ⟨p, ok⟩
    have within (h : H) : charge task fee loss h (p (v.read h)) ≤ reserve :=
      (sub_nonneg.mp (ok h))
    obtain ⟨h⟩ := ‹Nonempty H›
    have base := within h
    simp only [charge] at base
    constructor
    · split at base <;> linarith
    · by_cases enough : fee + loss ≤ reserve
      · exact Or.inr enough
      · left
        refine ⟨p, fun x => ?_⟩
        by_contra bad
        exact enough (by simpa [charge, bad] using within x)
  · rintro ⟨base, capable | enough⟩
    · obtain ⟨p, ok⟩ := capable
      exact ⟨p, fun h => by simpa [affordable, charge, ok h] using sub_nonneg.mpr base⟩
    · refine ⟨v.enact, fun h => ?_⟩
      unfold affordable charge
      dsimp only
      split <;> linarith

/-- Acquisition displaces the mismatch loss from the guaranteed reserve
requirement. Separate fees account for obtaining and using each interface. -/
theorem acquisitionThresholds [Nonempty H] {p a r : Access H C} {task : H → C → Prop}
    (gain : Acquisition p a r task) (reserve receivedFee silentFee loss : ℝ)
    (hl : 0 ≤ loss) :
    (Can a (fun h c => affordable reserve (charge task receivedFee loss h c) 0) ↔
      receivedFee ≤ reserve) ∧
    (Can r (fun h c => affordable reserve (charge task silentFee loss h c) 0) ↔
      silentFee + loss ≤ reserve) := by
  constructor
  · rw [guaranteeIff _ _ _ _ _ hl]
    exact ⟨And.left, fun h => ⟨h, Or.inl (realized_can gain.1)⟩⟩
  · rw [guaranteeIff _ _ _ _ _ hl]
    exact ⟨fun h => h.2.resolve_left gain.2.2, fun h => ⟨by linarith, Or.inr h⟩⟩

/-- The counterpart of the hidden-exit example with the route bit revealed.
The fine observer also retains the previously visible first coordinate. -/
theorem hiddenExitThresholds (reserve : ℝ) :
    let hidden : Access Case Bool := ⟨Bool, Prod.fst, id⟩
    let revealed : Access Case Bool := ⟨Case, id, Prod.snd⟩
    let good := fun (h : Case) (c : Bool) => c = h.2
    (Can hidden (fun h c => affordable reserve (charge good 0 1 h c) 0) ↔ 1 ≤ reserve) ∧
    (Can revealed (fun h c => affordable reserve (charge good 0 1 h c) 0) ↔ 0 ≤ reserve) := by
  dsimp only
  let hidden : Access Case Bool := ⟨Bool, Prod.fst, id⟩
  let revealed : Access Case Bool := ⟨Case, id, Prod.snd⟩
  let good := fun (h : Case) (c : Bool) => c = h.2
  have impossible : ¬ Can hidden good :=
    incompatibleFiber hidden good (false,true) (false,false) rfl (by intro c h g; cases h; cases g)
  have gain : Acquisition hidden revealed hidden good := ⟨fun _ => rfl, impossible, impossible⟩
  simpa [hidden,revealed,good] using (acquisitionThresholds gain reserve 0 0 1 (by norm_num)).symm

/-- The participant has a strict reserve advantage for some balance exactly
when the additional fee is smaller than the displaced mismatch loss. -/
theorem strictReserveWindow [Nonempty H] {p a r : Access H C} {task : H → C → Prop}
    (gain : Acquisition p a r task) (receivedFee silentFee loss : ℝ) (hl : 0 ≤ loss) :
    (∃ balance, Can a (fun h c => affordable balance (charge task receivedFee loss h c) 0) ∧
       ¬ Can r (fun h c => affordable balance (charge task silentFee loss h c) 0)) ↔
      receivedFee - silentFee < loss := by
  constructor
  · rintro ⟨b, yes, no⟩
    obtain ⟨actual, silent⟩ := acquisitionThresholds gain b receivedFee silentFee loss hl
    have low := actual.mp yes
    have high := lt_of_not_ge (fun h => no (silent.mpr h))
    linarith
  · intro h
    obtain ⟨actual, silent⟩ := acquisitionThresholds gain receivedFee receivedFee silentFee loss hl
    exact ⟨receivedFee, actual.mpr le_rfl, fun ok => (by linarith [silent.mp ok] : False)⟩

/-- In each participant's local coordinate order, equal zero fees and unit
mismatch loss recover the exact zero/one thresholds for the same covenant. -/
theorem reciprocalThresholds (code : Bool → Bool) (hi : Function.Injective code) (reserve : ℝ) :
    let d := direction code
    (Can d.actual (fun h c => affordable reserve (charge d.task 0 1 h c) 0) ↔ 0 ≤ reserve) ∧
    (Can d.reference (fun h c => affordable reserve (charge d.task 0 1 h c) 0) ↔ 1 ≤ reserve) := by
  simpa using acquisitionThresholds (directionalGain code hi).2.2 reserve 0 0 1 (by norm_num)

/-- For the published two-probe technology, a mismatch incurs the unit
loss exactly when the probe misses under the alternative. -/
theorem expectedChargeAndPower (v : Access Bool Bool) :
    mean (fun _ => 1/2) (fun h => charge (fun x c => c = x) 0 1 h (v.enact (v.read h))) +
      rejection true v = 1 := by
  classical
  simp only [mean, rejection, Fintype.sum_bool]
  cases v.enact (v.read true) <;> cases v.enact (v.read false) <;>
    norm_num [charge, probe]

/-- If commands can name coarse records, all guaranteed-budget decisions
characterize exact decoding. The reverse direction only needs the schedule
charging one for failing to reproduce the coarse record. -/
theorem budgetOrderIffReduces [Nonempty H] (fine coarse : Access H C)
    (encode : coarse.View → C) (readBack : C → coarse.View)
    (faithful : Function.LeftInverse readBack encode) :
    (∀ (cost : H → C → ℝ) (reserve : ℝ),
      Can coarse (fun h c => affordable reserve (cost h c) 0) →
      Can fine (fun h c => affordable reserve (cost h c) 0)) ↔ Reduces fine coarse := by
  constructor
  · intro dominates
    let good := fun (h : H) (c : C) => c = encode (coarse.read h)
    have coarseOK : Can coarse (fun h c => affordable 0 (charge good 0 1 h c) 0) :=
      (guaranteeIff coarse good 0 0 1 (by norm_num)).mpr
        ⟨le_rfl, Or.inl ⟨encode, fun _ => rfl⟩⟩
    have fineOK := (guaranteeIff fine good 0 0 1 (by norm_num)).mp
      (dominates _ _ coarseOK)
    obtain ⟨p, ok⟩ := fineOK.2.resolve_right (by norm_num)
    exact ⟨readBack ∘ p, fun h => (congrArg readBack (ok h)).trans (faithful _)⟩
  · intro decoder cost reserve ok
    exact pullback decoder ok

end MAP.Reserve
