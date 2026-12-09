import MAP.CovenantDynamics
import ForcingAnalysis.Book5MAP

/-!
Strengthened criteria. The source surplus predicate is retained verbatim in
Progress. Gain uses local tasks, embodied commands, a prior observation and
a matched counterfactual over the same horizon. Can permits every function
of the accessible view: an impossibility for Can applies even to an ideal
decoder. Positive acquisition always uses the actually enacted controller.
Task families and feasible responses must be supplied by the application.

Similarity below describes a sufficient persistent bilateral case. Its
causal realization, commonRepresentationSimilarity, applies a common code
to the same histories in both observer frames. AntagonisticMAD uses loss
on supplied task evaluations and an independent polarity condition. A
single partition of arbitrary interactions would need an additional
relationship between the chosen tasks, energy observables and interventions.
-/
namespace MAP.Consequence

/-- Histories index matched scenarios. Commands and success are local to the
participant. Success may include physical executability and an outcome test. -/
structure Access (H Cmd : Type*) where
  View : Type
  read : H → View
  enact : View → Cmd

def Realizes (v : Access H Cmd) (task : H → Cmd → Prop) :=
  ∀ h, task h (v.enact (v.read h))

def Can (v : Access H Cmd) (task : H → Cmd → Prop) :=
  ∃ policy : v.View → Cmd, ∀ h, task h (policy (v.read h))

theorem realized_can {v : Access H Cmd} {task : H → Cmd → Prop}
    (h : Realizes v task) : Can v task := ⟨v.enact,h⟩

/-- Deterministic commensuration on the comparison histories. -/
def Reduces (fine coarse : Access H Cmd) :=
  ∃ f : fine.View → coarse.View, ∀ h, f (fine.read h) = coarse.read h

theorem pullback {fine coarse : Access H Cmd} (r : Reduces fine coarse)
    {task : H → Cmd → Prop} (h : Can coarse task) : Can fine task := by
  obtain ⟨f,hf⟩ := r
  obtain ⟨p,hp⟩ := h
  exact ⟨p ∘ f, fun x => by simpa [Function.comp_apply, hf] using hp x⟩

theorem incompatibleFiber (v : Access H Cmd) (task : H → Cmd → Prop) (x y : H)
    (same : v.read x = v.read y) (conflict : ∀ c, task x c → ¬ task y c) :
    ¬ Can v task := by
  rintro ⟨p,h⟩
  exact conflict _ (h x) (same ▸ h y)

/-- Worst-case consequential regret on a two-history witness. The premise
is evaluated against the participant's feasible alternative on each history. -/
theorem fiberRegret (v : Access H Cmd) (loss : H → Cmd → ℝ) (baseline : H → ℝ)
    (x y : H) (same : v.read x = v.read y) (gap : ℝ)
    (conflict : ∀ c, gap ≤ max (loss x c - baseline x) (loss y c - baseline y)) :
    gap ≤ max (loss x (v.enact (v.read x)) - baseline x)
              (loss y (v.enact (v.read y)) - baseline y) := by
  rw [← same]; exact conflict _

/-- Sender and receiver need only share a correspondence of histories.
Keeping the receiver's view alongside a message preserves old capabilities. -/
def augment (v : Access H Cmd) (msg : H → M) (p : v.View × M → Cmd) : Access H Cmd :=
  ⟨v.View × M, fun h => (v.read h,msg h), p⟩

theorem augmentPreserves (v : Access H Cmd) (msg : H → M) (p : v.View × M → Cmd) :
    Reduces (augment v msg p) v := ⟨Prod.fst, fun _ => rfl⟩

/-- Proposed horizon criterion. Compare the same task before the window and
after it under a matched intervention suppressing the reciprocal channel. -/
def Acquisition (prior received isolated : Access H Cmd) (task : H → Cmd → Prop) :=
  Realizes received task ∧ ¬ Can prior task ∧ ¬ Can isolated task

theorem acquisitionOfResolvedFibers (prior received isolated : Access H Cmd)
    (task : H → Cmd → Prop) (x y : H)
    (hp : prior.read x = prior.read y) (hi : isolated.read x = isolated.read y)
    (conflict : ∀ c, task x c → ¬ task y c) (act : Realizes received task) :
    Acquisition prior received isolated task :=
  ⟨act, incompatibleFiber _ _ _ _ hp conflict, incompatibleFiber _ _ _ _ hi conflict⟩

theorem reductionPrecludesAcquisition {prior received isolated : Access H Cmd}
    (r : Reduces prior received) (task : H → Cmd → Prop) :
    ¬ Acquisition prior received isolated task :=
  fun h => h.2.1 (pullback r (realized_can h.1))

/-- Re-run one horizon from identical initial states. Both interventions
share drift, observer, transmission, response and retention. Only the
delivered incoming messages are transformed. Identity is ordinary transfer. -/
def treated (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (deliverA : IA → IA) (deliverB : IB → IB) :=
  CovenantDynamics.update {a with transmit := deliverA ∘ a.transmit}
    {b with transmit := deliverB ∘ b.transmit}

def horizon (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (deliverA : IA → IA) (deliverB : IB → IB)
    (k : ℕ) (start : H → A × B) := (treated a b deliverA deliverB)^[k] ∘ start

theorem ordinaryHorizon (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (k : ℕ) (start : H → A × B) :
    horizon a b id id k start = (CovenantDynamics.update a b)^[k] ∘ start := rfl

/-- Project a branch to this participant's bounded view and actual controller. -/
def endpoint (branch : H → A × B) (sensor : A → V) (act : V → Cmd) : Access H Cmd :=
  ⟨V, fun h => sensor (branch h).1, act⟩

/-- Actual common representation destroys a consequential distinction that
would remain actionable with the independent representation. -/
theorem imposedLoss (kept : Access H Cmd) (common : H → V) (act : V → Cmd)
    (task : H → Cmd → Prop) (x y : H) (same : common x = common y)
    (conflict : ∀ c, task x c → ¬ task y c) (works : Realizes kept task) :
    Can kept task ∧ ¬ Can (⟨V,common,act⟩ : Access H Cmd) task :=
  ⟨realized_can works, incompatibleFiber _ _ _ _ same conflict⟩

/-- Windows may have different endpoints for the two participants. -/
def Recurs (event : ℕ → ℕ → Prop) := ∀ t, ∃ n k, t ≤ n ∧ 0 < k ∧ event n k

def Gain (actual : ℕ → Access H Cmd) (alone : ℕ → ℕ → Access H Cmd)
    (tasks : (H → Cmd → Prop) → Prop) (n k : ℕ) :=
  ∃ task, tasks task ∧ Acquisition (actual n) (actual (n+k)) (alone n k) task

/-- Proposed strengthened MAP, parameterized by directional gain predicates
instantiated by Gain and separate viability predicates on the actual orbit. -/
def Progress (surplus : ℕ → ℝ) (va vb : ℕ → Prop) (ga gb : ℕ → ℕ → Prop) :=
  ForcingAnalysis.Book5.MAP surplus ∧ (∀ n, va n ∧ vb n) ∧ Recurs ga ∧ Recurs gb

theorem persistentCoarseningExcludesProgress
    (actual : ℕ → Access H Cmd) (alone : ℕ → ℕ → Access H Cmd)
    (tasks : (H → Cmd → Prop) → Prop) (t : ℕ)
    (hc : ∀ n k, t ≤ n → Reduces (actual n) (actual (n+k)))
    (surplus : ℕ → ℝ) (va vb : ℕ → Prop) (gb : ℕ → ℕ → Prop) :
    ¬ Progress surplus va vb (Gain actual alone tasks) gb := by
  intro h
  obtain ⟨n,k,hn,_,task,_,hacq⟩ := h.2.2.1 t
  exact reductionPrecludesAcquisition (hc n k hn) task hacq

/-- Matched intervention on observation alone. Both policies see the same
histories. Only the observation passed to the controller is coarsened. -/
def impose (v : Access H Cmd) (compress : v.View → V) (act : V → Cmd) : Access H Cmd :=
  ⟨V,compress ∘ v.read,act⟩

theorem compressionDestroysTask (v : Access H Cmd) (compress : v.View → V)
    (task : H → Cmd → Prop) (works : Realizes v task) (x y : H)
    (merge : compress (v.read x) = compress (v.read y))
    (conflict : ∀ c, task x c → ¬ task y c) (act : V → Cmd) :
    Can v task ∧ ¬ Can (impose v compress act) task :=
  imposedLoss v _ act task x y merge conflict works

/-- Counterfactual causal witness for an imposed representation. Here the
controller can be replaced arbitrarily after compression. -/
def LostByImposition (kept actual : Access H Cmd) (tasks : (H → Cmd → Prop) → Prop) :=
  Reduces kept actual ∧ ∃ task, tasks task ∧ Realizes kept task ∧ ¬ Can actual task

def Stasis (actual : ℕ → Access H Cmd) (kept : ℕ → Access H Cmd)
    (tasks : (H → Cmd → Prop) → Prop) :=
  ∃ t, (∀ n k, t ≤ n → Reduces (actual n) (actual (n+k))) ∧
       (∀ n, t ≤ n → LostByImposition (kept n) (actual n) tasks)

/-- Sufficient bilateral MAS case. The kept branches must instantiate the
same drift, initial conditions and task with the compression bypassed. -/
def Similarity (a : ℕ → Access HA CA) (b : ℕ → Access HB CB)
    (keepA : ℕ → Access HA CA) (keepB : ℕ → Access HB CB)
    (ta : (HA → CA → Prop) → Prop) (tb : (HB → CB → Prop) → Prop)
    (va vb : ℕ → Prop) :=
  (∀ n, va n ∧ vb n) ∧ Stasis a keepA ta ∧ Stasis b keepB tb

theorem similarityExcludesProgress
    {a : ℕ → Access HA CA} {b : ℕ → Access HB CB}
    {keepA : ℕ → Access HA CA} {keepB : ℕ → Access HB CB}
    {ta : (HA → CA → Prop) → Prop} {tb : (HB → CB → Prop) → Prop}
    {va vb : ℕ → Prop} (h : Similarity a b keepA keepB ta tb va vb)
    (aloneA : ℕ → ℕ → Access HA CA) (aloneB : ℕ → ℕ → Access HB CB)
    (surplus : ℕ → ℝ) :
    ¬ Progress surplus va vb (Gain a aloneA ta) (Gain b aloneB tb) := by
  obtain ⟨t,hc,_⟩ := h.2.1
  exact persistentCoarseningExcludesProgress _ _ _ t hc _ _ _ _

/-- A bilateral sufficient MAD test. Loss is the assessed consequence of
the enacted command relative to the same feasible reference for each history.
The comparator holds the pre-window state and endogenous evolution fixed. -/
def Deterioration (actual reference : ℕ → ℕ → Access H Cmd)
    (loss : H → Cmd → ℝ) (n k : ℕ) :=
  let a := actual n k
  let b := reference n k
  (∀ h, loss h (b.enact (b.read h)) ≤ loss h (a.enact (a.read h))) ∧
    ∃ h, loss h (b.enact (b.read h)) < loss h (a.enact (a.read h))

def Destruction (polarity : ℝ) (harmA harmB : ℕ → ℕ → Prop) :=
  polarity < 0 ∧ Recurs harmA ∧ Recurs harmB

theorem unchangedBranchPrecludesHarm (v : ℕ → ℕ → Access H Cmd)
    (loss : H → Cmd → ℝ) (n k : ℕ) : ¬ Deterioration v v loss n k := by
  rintro ⟨_,h,worse⟩
  exact (lt_irrefl _) worse

/-- Complete fiber criterion, including tasks with several adequate responses.
Pairwise intersection alone can fail on a fiber of size three. -/
theorem capacityIffCommonResponse (v : Access H Cmd) (task : H → Cmd → Prop) :
    Can v task ↔ ∀ q : v.View, ∃ c, ∀ h, v.read h = q → task h c := by
  constructor
  · rintro ⟨p,hp⟩ q
    exact ⟨p q,fun h he => he ▸ hp h⟩
  · intro h
    classical
    choose p hp using h
    exact ⟨p,fun x => hp _ x rfl⟩

/-- A closed reduced evolution can only garble the earlier observation.
The decoder for a longer horizon is obtained by composition. -/
theorem reductionsAlong (actual : ℕ → Access H Cmd) (n k : ℕ)
    (closed : ∀ j, n ≤ j → Reduces (actual j) (actual (j+1))) :
    Reduces (actual n) (actual (n+k)) := by
  induction k with
  | zero => exact ⟨id,fun _ => rfl⟩
  | succ k ih =>
    obtain ⟨f,hf⟩ := ih
    obtain ⟨g,hg⟩ := closed (n+k) (Nat.le_add_right _ _)
    exact ⟨g ∘ f,fun h => (congrArg g (hf h)).trans (hg h)⟩

/-- A sufficient, intervention-based stasis certificate. Compression is
applied to each *same* uncompressed history. A closed compressed evolution
and a persistently merged actionable fiber imply lasting consequential stasis. -/
theorem stasisOfCommonCode (kept : ℕ → Access H Cmd)
    (code : (n : ℕ) → (kept n).View → V) (act : ℕ → V → Cmd)
    (tasks : (H → Cmd → Prop) → Prop) (t : ℕ)
    (next : ℕ → V → V)
    (closed : ∀ n, t ≤ n → ∀ h, next n (code n ((kept n).read h)) =
                                code (n+1) ((kept (n+1)).read h))
    (witness : ∀ n, t ≤ n → ∃ task, tasks task ∧ Realizes (kept n) task ∧
      ∃ x y, code n ((kept n).read x) = code n ((kept n).read y) ∧
        ∀ c, task x c → ¬ task y c) :
    Stasis (fun n => impose (kept n) (code n) (act n)) kept tasks := by
  refine ⟨t,?_,?_⟩
  · intro n k hn
    exact reductionsAlong (fun i => impose (kept i) (code i) (act i)) n k fun j hj => ⟨next j,closed j (hn.trans hj)⟩
  · intro n hn
    obtain ⟨task,ht,works,x,y,merge,conflict⟩ := witness n hn
    exact ⟨⟨code n,fun _ => rfl⟩,task,ht,works,
      (compressionDestroysTask _ _ _ works x y merge conflict (act n)).2⟩

/-- Directional acquisition with a matched incoming-channel ablation.
Only B's message delivery to A changes; feedback from both bodies evolves
endogenously from the same initial pair in both branches. -/
theorem receiptGain (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (nullB : IB)
    (k : ℕ) (start : H → A × B) (p : OA → Cmd) (task : H → Cmd → Prop)
    (x y : H)
    (before : a.observe (start x).1 = a.observe (start y).1)
    (silent : a.observe ((horizon a b id (fun _ => nullB) k start x).1) =
              a.observe ((horizon a b id (fun _ => nullB) k start y).1))
    (conflict : ∀ c, task x c → ¬ task y c)
    (works : ∀ h, task h (p (a.observe ((horizon a b id id k start h).1)))) :
    Acquisition (endpoint start a.observe p)
      (endpoint (horizon a b id id k start) a.observe p)
      (endpoint (horizon a b id (fun _ => nullB) k start) a.observe p) task :=
  acquisitionOfResolvedFibers _ _ _ _ x y before silent conflict works

/-- A lower bound for the sum of regrets on a consequentially incompatible
fiber transfers to an expected-regret bound for *any* randomized choice
on that fiber as well, by averaging the pointwise bound. Here is the
deterministic weighted bound for two histories. -/
theorem weightedFiberLoss (v : Access H Cmd) (x y : H) (same : v.read x = v.read y)
    (rx ry : Cmd → ℝ) (wx wy gap : ℝ) (hx : 0 ≤ wx) (hy : 0 ≤ wy)
    (nonnegX : ∀ c, 0 ≤ rx c) (nonnegY : ∀ c, 0 ≤ ry c)
    (separation : ∀ c, gap ≤ rx c + ry c) :
    min wx wy * gap ≤ wx * rx (v.enact (v.read x)) + wy * ry (v.enact (v.read y)) := by
  rw [← same]
  let c := v.enact (v.read x)
  calc
    _ ≤ min wx wy * (rx c + ry c) :=
      mul_le_mul_of_nonneg_left (separation c) (le_min hx hy)
    _ = _ := mul_add _ _ _
    _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_right (min_le_left _ _) (nonnegX c))
      (mul_le_mul_of_nonneg_right (min_le_right _ _) (nonnegY c))

def ReciprocalMAP (a : ℕ → Access HA CA) (b : ℕ → Access HB CB)
    (aloneA : ℕ → ℕ → Access HA CA) (aloneB : ℕ → ℕ → Access HB CB)
    (ta : (HA → CA → Prop) → Prop) (tb : (HB → CB → Prop) → Prop)
    (surplus : ℕ → ℝ) (va vb : ℕ → Prop) :=
  Progress surplus va vb (Gain a aloneA ta) (Gain b aloneB tb)

def AntagonisticMAD (a altA : ℕ → ℕ → Access HA CA) (b altB : ℕ → ℕ → Access HB CB)
    (lossA : HA → CA → ℝ) (lossB : HB → CB → ℝ) (polarity : ℝ) :=
  Destruction polarity (Deterioration a altA lossA) (Deterioration b altB lossB)

/-- A sender's signal can realize a local response without identifying the
two state spaces. The agreed correspondence lives on histories. Reception
preserves the recipient's own view as the first component. -/
theorem decodedReceiptGain (before alone : Access H Cmd) (send : H → M)
    (decode : before.View × M → Cmd) (response : H → Cmd)
    (feasible : H → Cmd → Prop) (ok : ∀ h, feasible h (response h))
    (calibration : ∀ h, decode (before.read h,send h) = response h)
    (x y : H) (priorFiber : before.read x = before.read y)
    (aloneFiber : alone.read x = alone.read y) (distinct : response x ≠ response y) :
    Acquisition before (augment before send decode) alone
      (fun h c => feasible h c ∧ c = response h) := by
  apply acquisitionOfResolvedFibers _ _ _ _ x y priorFiber aloneFiber
  · intro c hx hy
    exact distinct (hx.2.symm.trans hy.2)
  · intro h
    change feasible h (decode (before.read h,send h)) ∧ decode (before.read h,send h) = response h
    rw [calibration]; exact ⟨ok h,rfl⟩

/-- Agreement through a jointly readable code is harmless for every task
whose formerly enacted response can still be computed through the code. -/
theorem agreementPreserves (v : Access H Cmd) (code : v.View → V) (p : V → Cmd)
    (calibrated : ∀ h, p (code (v.read h)) = v.enact (v.read h))
    (task : H → Cmd → Prop) (works : Realizes v task) :
    Realizes (impose v code p) task := by
  intro h
  change task h (p (code (v.read h)))
  rw [calibrated]; exact works h

/-- One common history code can be imposed on distinct observers. Each
can still have a different motor policy and a different task family.
The code's closed update is independent of the individual task judgments. -/
theorem commonRepresentationSimilarity
    (a : ℕ → Access H CA) (b : ℕ → Access H CB) (common : ℕ → H → V)
    (qa : (n : ℕ) → (a n).View → V) (qb : (n : ℕ) → (b n).View → V)
    (pa : ℕ → V → CA) (pb : ℕ → V → CB)
    (correspondA : ∀ n h, qa n ((a n).read h) = common n h)
    (correspondB : ∀ n h, qb n ((b n).read h) = common n h)
    (ta : (H → CA → Prop) → Prop) (tb : (H → CB → Prop) → Prop)
    (va vb : ℕ → Prop) (viable : ∀ n, va n ∧ vb n)
    (t : ℕ) (next : ℕ → V → V)
    (closed : ∀ n, t ≤ n → ∀ h, next n (common n h) = common (n+1) h)
    (lossA : ∀ n, t ≤ n → ∃ task, ta task ∧ Realizes (a n) task ∧
      ∃ x y, common n x = common n y ∧ ∀ c, task x c → ¬ task y c)
    (lossB : ∀ n, t ≤ n → ∃ task, tb task ∧ Realizes (b n) task ∧
      ∃ x y, common n x = common n y ∧ ∀ c, task x c → ¬ task y c) :
    Similarity (fun n => impose (a n) (qa n) (pa n))
      (fun n => impose (b n) (qb n) (pb n)) a b ta tb va vb := by
  refine ⟨viable,stasisOfCommonCode a qa pa ta t next ?_ ?_,
    stasisOfCommonCode b qb pb tb t next ?_ ?_⟩
  · simpa only [correspondA] using closed
  · simpa only [correspondA] using lossA
  · simpa only [correspondB] using closed
  · simpa only [correspondB] using lossB

/-- Positive weight on both histories converts a strict regret separation
into strict average deterioration against a feasible zero-regret comparator. -/
theorem strictWeightedHarm (v : Access H Cmd) (x y : H) (same : v.read x = v.read y)
    (rx ry : Cmd → ℝ) (wx wy gap : ℝ) (hx : 0 < wx) (hy : 0 < wy) (hg : 0 < gap)
    (nx : ∀ c, 0 ≤ rx c) (ny : ∀ c, 0 ≤ ry c) (sep : ∀ c, gap ≤ rx c + ry c) :
    0 < wx * rx (v.enact (v.read x)) + wy * ry (v.enact (v.read y)) :=
  lt_of_lt_of_le (mul_pos (lt_min hx hy) hg)
    (weightedFiberLoss v x y same rx ry wx wy gap hx.le hy.le nx ny sep)

/-- A recurring *observable* test for directional progress: a previously
unresolvable pair is handled by the actual policy, and still collides in
the matched no-receipt branch. Different tasks and lags can witness it. -/
theorem recurringResolvedFibers (v : ℕ → Access H Cmd) (alone : ℕ → ℕ → Access H Cmd)
    (tasks : (H → Cmd → Prop) → Prop)
    (events : Recurs (fun n k => ∃ task, tasks task ∧ Realizes (v (n+k)) task ∧
      ∃ x y, (v n).read x = (v n).read y ∧
        (alone n k).read x = (alone n k).read y ∧ ∀ c, task x c → ¬ task y c)) :
    Recurs (Gain v alone tasks) := by
  intro t
  obtain ⟨n,k,hn,hk,task,ht,works,x,y,hp,hi,hc⟩ := events t
  exact ⟨n,k,hn,hk,task,ht,acquisitionOfResolvedFibers _ _ _ _ x y hp hi hc works⟩

/-- Fiber separation implies a strictly worse realized horizon when the
matched comparator attains a feasible zero-regret action on every history. -/
theorem harmFromRegretFiber (v alt : ℕ → ℕ → Access H Cmd) (n k : ℕ)
    (regret : H → Cmd → ℝ) (nonneg : ∀ h c, 0 ≤ regret h c)
    (optimal : ∀ h, regret h ((alt n k).enact ((alt n k).read h)) = 0)
    (x y : H) (same : (v n k).read x = (v n k).read y)
    (sep : ∀ c, 0 < regret x c + regret y c) :
    Deterioration v alt regret n k := by
  constructor
  · intro h; rw [optimal]; exact nonneg _ _
  · by_contra! none
    have hx := none x
    have hy := none y
    rw [optimal] at hx hy
    rw [← same] at hy
    linarith [sep ((v n k).enact ((v n k).read x))]

/-- Exact decoupling under fixed neutral deliveries. Each local endogenous
orbit continues with its own neutral input and its own initial state. -/
theorem neutralHorizon (a : CovenantDynamics.Membrane A OA IB IA)
    (b : CovenantDynamics.Membrane B OB IA IB) (nullA : IA) (nullB : IB)
    (k : ℕ) (start : H → A × B) (h : H) :
    horizon a b (fun _ => nullA) (fun _ => nullB) k start h =
      ((fun x => a.respond (a.drift x,nullB))^[k] (start h).1,
       (fun y => b.respond (b.drift y,nullA))^[k] (start h).2) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change (treated a b (fun _ => nullA) (fun _ => nullB))^[k+1] (start h) = _
    rw [Function.iterate_succ_apply']
    change treated a b _ _ (horizon a b _ _ k start h) = _
    rw [ih]
    simp only [Function.iterate_succ_apply']
    rfl

end MAP.Consequence