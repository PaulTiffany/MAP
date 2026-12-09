import MAP.CrossReflection
import MAP.Interaction
import MAP.Reciprocity

namespace MAP.CovenantDynamics

/-- Proposed synchronous timing. The local state may include a retained model.
The outbound message factors through the sender's own observer. -/
structure Membrane (S O I M : Type*) where
  drift : S → S
  observe : S → O
  transmit : O → M
  respond : S × I → S
  viable : S → Prop

def commit (reflect : (X × R) × I → X) (retain : (X × R) × I → R)
    (z : (X × R) × I) := (reflect z, retain z)

def update (a : Membrane A OA IB IA) (b : Membrane B OB IA IB) (s : A × B) :=
  let x := a.drift s.1
  let y := b.drift s.2
  (a.respond (x, b.transmit (b.observe y)), b.respond (y, a.transmit (a.observe x)))

/-- Ignoring the incoming message recovers the individual memory closure. -/
theorem localClosure (x : ℝ × ℝ) (i : I) :
    commit (fun z : (ℝ × ℝ) × I => z.1.1 + z.1.2) (fun z => z.1.1) (x,i)
      = MAP.Reciprocity.step 1 x := by simp [commit, MAP.Reciprocity.step]

section Derivative
variable {A B IA IB : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
  [NormedAddCommGroup B] [NormedSpace ℝ B] [NormedAddCommGroup IA] [NormedSpace ℝ IA]
  [NormedAddCommGroup IB] [NormedSpace ℝ IB]

/-- Derivative of one row with respect to own state and the partner's state.
Only the composite observer/transfer channel needs to be differentiable. -/
theorem rowDerivative (d : A → A) (channel : B → IB) (response : A × IB → A)
    (s : A × B) (D : A →L[ℝ] A) (C : B →L[ℝ] IB) (R : A × IB →L[ℝ] A)
    (hd : HasFDerivAt d D s.1) (hc : HasFDerivAt channel C s.2)
    (hr : HasFDerivAt response R (d s.1, channel s.2)) :
    HasFDerivAt (fun z : A × B => response (d z.1, channel z.2))
      (R.comp ((D.comp (ContinuousLinearMap.fst ℝ A B)).prod
               (C.comp (ContinuousLinearMap.snd ℝ A B)))) s :=
  hr.comp s ((hd.comp s (hasFDerivAt_fst (𝕜 := ℝ))).prodMk
    (hc.comp s (hasFDerivAt_snd (𝕜 := ℝ))))

theorem jointDerivative (a : Membrane A OA IB IA) (b : Membrane B OB IA IB)
    (s : A × B) (DA : A →L[ℝ] A) (DB : B →L[ℝ] B)
    (CA : A →L[ℝ] IA) (CB : B →L[ℝ] IB)
    (RA : A × IB →L[ℝ] A) (RB : B × IA →L[ℝ] B)
    (da : HasFDerivAt a.drift DA s.1) (db : HasFDerivAt b.drift DB s.2)
    (ca : HasFDerivAt (a.transmit ∘ a.observe ∘ a.drift) CA s.1)
    (cb : HasFDerivAt (b.transmit ∘ b.observe ∘ b.drift) CB s.2)
    (ra : HasFDerivAt a.respond RA (a.drift s.1, b.transmit (b.observe (b.drift s.2))))
    (rb : HasFDerivAt b.respond RB (b.drift s.2, a.transmit (a.observe (a.drift s.1)))) :
    let fst := ContinuousLinearMap.fst ℝ A B
    let snd := ContinuousLinearMap.snd ℝ A B
    HasFDerivAt (update a b)
      ((RA.comp ((DA.comp fst).prod (CB.comp snd))).prod
       (RB.comp ((DB.comp snd).prod (CA.comp fst)))) s :=
  (rowDerivative _ _ _ s DA CB RA da cb ra).prodMk
    (rb.comp s ((db.comp s (hasFDerivAt_snd (𝕜 := ℝ))).prodMk
      (ca.comp s (hasFDerivAt_fst (𝕜 := ℝ)))))

theorem blocks (R : A × IB →L[ℝ] A) (D : A →L[ℝ] A) (C : B →L[ℝ] IB)
    (x : A) (y : B) : R (D x,C y) = R (D x,0) + R (0,C y) := by
  rw [← map_add]; simp

end Derivative

theorem crossSquare (P : B → A) (Q : A → B) (z : A × B) :
    MAP.Exchange.interaction P Q (MAP.Exchange.interaction P Q z) =
      (P (Q z.1), Q (P z.2)) := rfl

/-- Signed and unsigned load ratios coincide in absolute value. -/
theorem signedMagnitude (r polarity load : ℝ) (hr : 0 ≤ r) (hl : 0 < load) :
    |r * polarity / load| = r * |polarity| / load := by
  rw [abs_div, abs_mul, abs_of_nonneg hr, abs_of_pos hl]

/-- A polarity-blind magnitude threshold survives reversal at fixed magnitude. -/
theorem reverseRatio (r polarity load : ℝ) :
    r * (-polarity) / load = -(r * polarity / load) := by ring

/-- Negating the positive Fibonacci root does not yield the other root. -/
theorem balancedRootsAsymmetric (x : ℝ) (positive : 0 < x) (root : x^2 = x+1) :
    (-x)^2 ≠ -x+1 := by intro h; nlinarith

/-- Conditional Book II comparison in common units at fixed temperature.
This calculation applies separately to each membrane. -/
theorem freeEnergyMargin (E S dE dS T : ℝ) :
    0 < (E+dE)-T*(S+dS) ↔ T*dS-dE < E-T*S := by
  constructor <;> intro h <;> linarith

theorem freeEnergyImproves (E S dE dS T : ℝ) :
    E-T*S < (E+dE)-T*(S+dS) ↔ T*dS < dE := by
  constructor <;> intro h <;> linarith

/-- Drift and reflection may jointly maintain viability. Each receiver checks
its own post-drift state and the actual message type emitted by its partner. -/
theorem viableOrbit (a : Membrane A OA IB IA) (b : Membrane B OB IA IB)
    (admitA : A → IB → Prop) (admitB : B → IA → Prop)
    (channels : ∀ x y, a.viable x → b.viable y →
      admitA (a.drift x) (b.transmit (b.observe (b.drift y))) ∧
      admitB (b.drift y) (a.transmit (a.observe (a.drift x))))
    (safeA : ∀ x i, admitA x i → a.viable (a.respond (x,i)))
    (safeB : ∀ y i, admitB y i → b.viable (b.respond (y,i)))
    (s : A × B) (ha : a.viable s.1) (hb : b.viable s.2) (n : ℕ) :
    a.viable (((update a b)^[n] s).1) ∧ b.viable (((update a b)^[n] s).2) := by
  induction n with
  | zero => exact ⟨ha,hb⟩
  | succ n ih =>
    rw [Function.iterate_succ_apply']
    obtain ⟨hA,hB⟩ := channels _ _ ih.1 ih.2
    exact ⟨safeA _ _ hA,safeB _ _ hB⟩

/-- An explicit calibration premise is needed to spend a consequential
saving in energy units. No entropy or energy change follows from fiber
separation alone. All quantities here refer to one matched horizon. -/
theorem calibratedSurplusBound (baseE baseS actualE actualS T saving cost entropyLoad : ℝ)
    (temperature : 0 ≤ T)
    (energyBudget : saving - cost ≤ actualE - baseE)
    (entropyBudget : actualS - baseS ≤ entropyLoad) :
    saving - cost - T*entropyLoad ≤ (actualE-T*actualS) - (baseE-T*baseS) := by
  linarith [mul_le_mul_of_nonneg_left entropyBudget temperature]

open scoped goldenRatio

theorem noNegativeGoldenMode (z : ℝ × ℝ)
    (h : MAP.Reciprocity.step 1 z = (-φ) • z) : z = 0 := by
  have hx := congrArg Prod.fst h
  have hy := congrArg Prod.snd h
  change z.1 + 1*z.2 = -φ*z.1 at hx
  change z.1 = -φ*z.2 at hy
  have hmul : (φ^2 + φ - 1)*z.2 = 0 := by
    rw [hy] at hx
    nlinarith only [hx]
  have hp := Real.one_lt_goldenRatio
  have hn : φ^2 + φ - 1 ≠ 0 := by nlinarith [Real.goldenRatio_sq]
  have hz := (mul_eq_zero.mp hmul).resolve_left hn
  exact Prod.ext (by simp [hy,hz]) hz

/-- An injective and surjective *linear* change of state coordinates cannot
identify the pure cross-reflection operator with the balanced memory update. -/
theorem noBalancedConjugacy {A B : Type*} [AddCommGroup A] [Module ℝ A]
    [AddCommGroup B] [Module ℝ B] (P : B →ₗ[ℝ] A) (Q : A →ₗ[ℝ] B)
    (e : (A × B) ≃ₗ[ℝ] (ℝ × ℝ)) :
    ¬ ∀ z, e (MAP.CrossReflection.cross P Q z) = MAP.Reciprocity.step 1 (e z) := by
  intro comm
  let z := e.symm (φ,1)
  have he : e z = (φ,1) := e.apply_symm_apply _
  have mode : MAP.CrossReflection.cross P Q z = φ • z := by
    apply e.injective
    rw [comm,e.map_smul,he]
    exact Prod.ext (by change φ + 1*1 = φ*φ; nlinarith [Real.goldenRatio_sq])
      (by simp [MAP.Reciprocity.step])
  let u : A × B := (z.1,-z.2)
  have flipped : MAP.CrossReflection.cross P Q u = (-φ) • u := by
    have ha := congrArg Prod.fst mode
    have hb := congrArg Prod.snd mode
    change P z.2 = φ • z.1 at ha
    change Q z.1 = φ • z.2 at hb
    exact Prod.ext (by change P (-z.2) = (-φ) • z.1; simp [ha])
      (by change Q z.1 = (-φ) • (-z.2); simp [hb])
  have hu := noNegativeGoldenMode (e u) (by rw [← comm,flipped,e.map_smul])
  have hu0 : u = 0 := e.injective (by simpa using hu)
  have hz : z = 0 := Prod.ext (by simpa [u] using congrArg Prod.fst hu0)
    (by simpa [u] using congrArg Prod.snd hu0)
  have contra := congrArg Prod.snd he
  simp [hz] at contra

/-- One explicit local realization with separate body and retained state.
Drift acts on the body before observation; both next-state components use
the same old retained state and the same incoming message. -/
def embodied (driftBody : X → X) (observe : X × R → O) (send : O → M)
    (reflect : (X × R) × I → X) (retain : (X × R) × I → R)
    (viable : X × R → Prop) : Membrane (X × R) O I M where
  drift s := (driftBody s.1,s.2)
  observe := observe
  transmit := send
  respond := commit reflect retain
  viable := viable

/-- Proposed magnitude normalization relative to a positive load.
Its critical test uses the unsigned coupling; polarity enters separately. -/
theorem magnitudeAndPolarity (r load critical polarity : ℝ) (hl : 0 < load)
    (hr : 0 < r) :
    (critical < r/load ↔ critical*load < r) ∧
    (r*polarity/load < 0 ↔ polarity < 0) := by
  constructor
  · exact lt_div_iff₀ hl
  · rw [div_neg_iff, mul_neg_iff]
    simp [hr,hl,not_lt_of_ge hr.le,not_lt_of_ge hl.le]

end MAP.CovenantDynamics