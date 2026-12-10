import MAP.Encounter

namespace MAP.Recovery

open Consequence

abbrev Plane := ℝ × ℝ

def P (x : Plane) : Plane := (x.1, 0)
def J (x : Plane) : Plane := (-x.2, x.1)
def Au (x : Plane) : Plane := (x.2, 0)
def Av (x : Plane) : Plane := (0, x.1)

theorem linearWitness :
    (∀ x, P (P x) = P x) ∧ P ≠ id ∧
    (∀ x, ((J (P x)).1 - (P (J x)).1, (J (P x)).2 - (P (J x)).2) =
      (x.2, x.1)) ∧
    (∀ x, ((Au (Av x)).1 - (Av (Au x)).1, (Au (Av x)).2 - (Av (Au x)).2) =
      (x.1, -x.2)) := by
  refine ⟨fun _ => rfl, ?_, ?_, ?_⟩
  · intro h
    have eq := congrArg (fun f : Plane → Plane => (f (0, 1)).2) h
    norm_num [P] at eq
  · intro x
    simp [P, J]
  · intro x
    simp [Au, Av]

def history (u v : ℝ) (b : Bool) : Plane := (u, if b then v else -v)

theorem projectionDrift (u v : ℝ) (hv : v ≠ 0) :
    P (history u v true) = P (history u v false) ∧
    P (J (history u v true)) ≠ P (J (history u v false)) ∧
    P (J (P (history u v true))) = P (J (P (history u v false))) := by
  refine ⟨rfl, ?_, rfl⟩
  intro eq
  have h := congrArg Prod.fst eq
  simp [P, J, history] at h
  exact hv (by linarith)

noncomputable def access (u v : ℝ) (evolve : Plane → Plane) (act : Plane → Bool) : Access Bool Bool :=
  ⟨Plane, P ∘ evolve ∘ history u v, act⟩

/-- J is a discrete update. Identify the sign of the hidden coordinate
on the two histories with positive magnitude v. -/
theorem consequentialDrift (u v : ℝ) (hv : 0 < v) :
    let task := fun b c : Bool => c = b
    ¬ Can (access u v id (fun _ => false)) task ∧
    Realizes (access u v J (fun x => @decide (x.1 < 0) (Classical.propDecidable _))) task ∧
    ¬ Can (access u v (J ∘ P) (fun _ => false)) task := by
  classical
  dsimp only
  have facts := projectionDrift u v hv.ne'
  refine ⟨incompatibleFiber _ _ true false facts.1 ?_, ?_,
    incompatibleFiber _ _ true false facts.2.2 ?_⟩
  · simp
  · intro b
    cases b <;> simp [access, P, J, history, hv, not_lt_of_ge hv.le]
  · simp

theorem trackingStep {S : Type*} [PseudoMetricSpace S]
    (phi : ℕ → S → S) (z fixed : ℕ → S) (k : ℝ)
    (contract : ∀ n x y, dist (phi n x) (phi n y) ≤ k * dist x y)
    (orbit : ∀ n, z (n+1) = phi n (z n))
    (fixes : ∀ n, phi n (fixed n) = fixed n) (n : ℕ) :
    dist (z (n+1)) (fixed (n+1)) ≤
      k * dist (z n) (fixed n) + dist (fixed n) (fixed (n+1)) := by
  calc
    _ ≤ dist (z (n+1)) (fixed n) + dist (fixed n) (fixed (n+1)) :=
      dist_triangle _ _ _
    _ ≤ _ := by
      have h := contract n (z n) (fixed n)
      rw [fixes n] at h
      rw [orbit n]
      exact add_le_add h le_rfl

theorem trackingBound (e : ℕ → ℝ) (k d : ℝ) (hk : 0 ≤ k) (h1 : k < 1)
    (step : ∀ n, e (n+1) ≤ k * e n + d) (n : ℕ) :
    e n ≤ k^n * e 0 + d * (1-k^n)/(1-k) := by
  induction n with
  | zero => simp
  | succ n ih =>
    calc
      _ ≤ k * e n + d := step n
      _ ≤ k * (k^n * e 0 + d * (1-k^n)/(1-k)) + d :=
        add_le_add (mul_le_mul_of_nonneg_left ih hk) le_rfl
      _ = _ := by rw [pow_succ]; field_simp [sub_ne_zero.mpr (ne_of_gt h1)]; ring

theorem thresholdCrossing (m : ℕ → ℝ) (eps threshold : ℝ) (he : 0 < eps)
    (step : ∀ n, m (n+1) ≤ m n - eps) :
    (∀ n : ℕ, m n ≤ m 0 - n * eps) ∧ ∃ n, m n < threshold := by
  have bound : ∀ n : ℕ, m n ≤ m 0 - n * eps := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      push_cast
      linarith [step n]
  refine ⟨bound, ?_⟩
  obtain ⟨n, hn⟩ := exists_nat_gt ((m 0 - threshold) / eps)
  exact ⟨n, by linarith [bound n, (div_lt_iff₀ he).mp hn]⟩

/-- The Book VII domain uses directional residuals of the revised reflections.
A joint distance controls both residuals via the supplied coordinate bounds. -/
theorem revisedDomain {A B : Type*} [PseudoMetricSpace A] [PseudoMetricSpace B]
    (ra : B → A) (rb : A → B) (x : A × B) (center : A × B)
    (ha : ra center.2 = center.1) (hb : rb center.1 = center.2)
    (la lb radius : ℝ)
    (lipA : dist (ra x.2) (ra center.2) ≤ la * radius)
    (lipB : dist (rb x.1) (rb center.1) ≤ lb * radius)
    (nearA : dist center.1 x.1 ≤ radius) (nearB : dist center.2 x.2 ≤ radius)
    (epsA epsB : ℝ) (ea : la * radius + radius < epsA)
    (eb : lb * radius + radius < epsB) :
    dist (ra x.2) x.1 < epsA ∧ dist (rb x.1) x.2 < epsB := by
  rw [ha] at lipA
  rw [hb] at lipB
  exact ⟨lt_of_le_of_lt ((dist_triangle _ center.1 _).trans (add_le_add lipA nearA)) ea,
    lt_of_le_of_lt ((dist_triangle _ center.2 _).trans (add_le_add lipB nearB)) eb⟩

/-- Explicit absorbing loss condition for the threshold argument. -/
theorem irreversibleAfterThreshold (m : ℕ → ℝ) (eps threshold : ℝ) (he : 0 < eps)
    (step : ∀ n, m (n+1) ≤ m n - eps) (reentry : ℕ → Prop)
    (requiresMargin : ∀ n, reentry n → threshold ≤ m n) :
    ∃ n, ∀ j, ¬ reentry (n+j) := by
  obtain ⟨_, n, hn⟩ := thresholdCrossing m eps threshold he step
  use n
  have below : ∀ j, m (n+j) < threshold := by
    intro j
    induction j with
    | zero => simpa using hn
    | succ j =>
      have h := step (n+j)
      rw [Nat.add_succ]
      linarith
  exact fun j h => (not_le_of_gt (below j)) (requiresMargin _ h)

/-- Finite specialization of the identity kernel with one atom of unit mass,
embedding p ↦ p.1 and scalar kernel 1. -/
def stability (p q : Plane) : ℝ := p.1 * q.1

/-- Partial ordinary reflection. On its domain it preserves the record. -/
noncomputable def regulate (q : Plane) : Option Plane := by
  classical
  exact if 1 < q.1 then some q else none

/-- A separate discrete basin flow, reaching its fixed center in one step. -/
def basinFlow (_ : Plane) : Plane := (2,0)

/-- Exact arrival, followed by stationarity, specializes the positive-radius
limiting-flow condition. Basin membership uses no partial reflection. -/
def basin (center q : Plane) : Prop :=
  1 < stability center q ∧ basinFlow q = center ∧ basinFlow center = center


/-- Constant unit integration kernel and coordinate gradient (p.1,0).
The second coordinate carries the unresolved distinction. -/
def graceStep (p : Plane) : Plane := (p.1 + p.1, p.2)

theorem finiteGrace (v : ℝ) :
    let p : Plane := (1,v)
    let center : Plane := (2,0)
    regulate p = none ∧ 1 < stability p (graceStep p) ∧
    basin center (graceStep p) ∧ regulate center = some center ∧
    regulate (graceStep p) = some (graceStep p) ∧ (graceStep p).2 = p.2 := by
  norm_num [regulate, stability, basin, basinFlow, graceStep]

/-- Constant local reflections give a small revised-domain example.
The second reflection retains the breach record v in the new configuration. -/
theorem repairChangesDomain (v : ℝ) :
    let oldA : ℝ → ℝ := fun _ => 1
    let newA : ℝ → ℝ := fun _ => 2
    let reflectB : ℝ → ℝ := fun _ => v
    let q := graceStep (1,v)
    q.2 = v ∧ 1 < stability (1,v) q ∧
    ¬ (dist (oldA q.2) q.1 < 1/2) ∧
    dist (newA q.2) q.1 < 1/2 ∧ dist (reflectB q.1) q.2 < 1/2 := by
  norm_num [graceStep, stability, Real.dist_eq]

end MAP.Recovery
