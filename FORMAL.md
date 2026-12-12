# MAP — Formal Core

This page separates formal claims from interpretation.

## Mechanically checked: population convergence

Source: [`Book5ConvergenceMAP.lean`](https://github.com/PaulTiffany/sketched/blob/4854e71ae062eb246c9bc7ee5f663c8d34104286/verification/lean/ForcingAnalysis/ForcingAnalysis/Book5ConvergenceMAP.lean), pinned at commit `4854e71ae062eb246c9bc7ee5f663c8d34104286`.

### Scalar kernel

For contraction `q`, initial MAP population share `p₀`, and discrete step `n`:

```text
mapShare(q, p₀, n) = 1 - qⁿ(1 - p₀)
```

**Status: mechanically proved.**

For `0 ≤ q < 1`:

```text
mapShare(q, p₀, n) → 1  as n → ∞
```

### Persistent MAP advantage

The Lean structure `PersistentMAPAdvantage` requires MAP fitness to be positive, non-MAP fitness to be nonnegative, and:

```text
nonMAPFitness < mapFitness
```

It defines the residual contraction:

```text
q = nonMAPFitness / mapFitness
```

and proves:

```text
0 ≤ q < 1
```

**Status: mechanically proved.**

### Population orbit

`MAPPopulationOrbit` assumes an initial population share in `[0,1]` and the exact residual recurrence:

```text
1 - share(n + 1) = q · (1 - share(n))
```

The Lean development proves that the orbit remains in `[0,1]`, is exactly the scalar `mapShare` model, and converges to MAP share `1`.

**Status: mechanically proved.**

## Mechanically checked boundaries

### Drift is insufficient

There exists a strictly increasing drift trajectory while MAP population share remains fixed at `1/2`.

Therefore:

```text
increasing drift ⇏ MAP convergence
```

**Status: mechanically proved counterexample.**

### Advantage with inflow is insufficient

A MAP strategy can have strictly greater fitness while replenishing non-MAP mass keeps MAP share fixed at `1/2`.

Therefore:

```text
persistent MAP fitness advantage ⇏ MAP convergence
```

unless the population dynamics provide the required contraction / exclusion of hidden inflow.

**Status: mechanically proved counterexample.**

## Interpretation

The compact interpretation used by this repository is:

> **Advantage is not enough. Progress has to transfer through the dynamics.**

That sentence is explanatory prose, not itself a Lean theorem.

## Broader formal theory

Principia Symbolica develops MAP in a broader symbolic setting involving metabolism, viability, covenants, reflection, mutation, convergence, projection, and relational dynamics.

Those claims should be promoted into this page individually as their exact source and proof status are audited. This page intentionally does not collapse “defined in the formal text” into “mechanically proved in Lean.”

## Dyadic covenant correspondence

| Principia source | Lean evidence | Scope |
|---|---|---|
| Book V balanced two-step memory closure and golden spectral invariant | [Book5](lean/ForcingAnalysis/Book5.lean) proves the positive eigenpair, uniqueness of the positive polynomial root, and the Fibonacci ratio limit | The normalized membrane dynamics and their energetic interpretation require a correspondence. |
| Book V enhanced MAP–MAD parameter classification | [Book5EnhancedDuality](lean/ForcingAnalysis/Book5EnhancedDuality.lean) proves unique region membership, including critical cases | The inputs are coupling magnitude, critical magnitude and polarity. Decoupling is the weak-magnitude branch. |
| Book V covenant viability and collapse | [Book5MAP](lean/ForcingAnalysis/Book5MAP.lean) and [Book5DualityProof](lean/ForcingAnalysis/Book5DualityProof.lean) prove conditional scalar statements | Book5MAP uses the prescribed affine surplus F₀ + n·Ω·g with g > 0 to prove eventual sign. Its covenant provides typed transfer maps and scalar reflection values. Book5DualityProof supplies a target, contractive gain and regime-specific inequalities. The transfers do not determine either update in these proofs. |
| Book V coupling ratio and adjacency | [Book5Residue](lean/ForcingAnalysis/Book5Residue.lean) proves ratio inequalities with denominator hypotheses and an independent-scalar partition | The independent partition does not give a MAD branch at Λ > 1 with negative Ω for the signed source ratio and positive denominator. |
| Book V mutual metabolic viability and MAD–MAP–MAS trichotomy | [Counterexamples](lean/MAP/Counterexamples.lean) checks union growth with individual loss, rotation moduli, symmetric mode behavior and a negative initial surplus with a positive limit | The source needs a derived operator family, a precise boundary convention, and energy and individual-viability laws before the general trichotomy can be claimed. |

The package's [provenance](lean/README.md) identifies the recovered source. [Audit.lean](lean/Audit.lean) lists the declarations selected for axiom inspection.

## Reciprocal exchange and the two sourced updates

| Source and coordinates | Consequence | Correspondence still required |
|---|---|---|
| Book V, symbolic covenant (235–247) and faithful shade transfer (2963–3004) | For typed transfers in both directions, a return observation factors through the outbound map. Inputs merged on departure remain observationally equal after any deterministic return. Exact decoding preserves every observable and commuting observation squares compose. See MAP.Exchange. | Adaptation permits modulation. It specifies neither a sampling law nor a universal order for transfer, drift and reflection. |
| Book V, Two-Way Street tensor (2841–2909) | From one observer's perspective, present fidelity and retained reciprocal fidelity update simultaneously to (m+w r,m), w>0. Its derivative at every point is the same linear map. Its two roots are (1±√(1+4w))/2. At balance the exact modal solution gives ratio convergence for a nonzero dominant component. See MAP.Reciprocity. | The coordinates describe one agent's model and its model of the other's model of itself. Identifying these with two membrane tangent coordinates requires an observation map intertwining the updates. |
| Book VII, Two-Way Street convergence (1029ff.) | The simultaneous cross-reflection map Φ(x,y)=(R_A(y),R_B(x)) squares to the two round trips. In differentiable charts at a fixed pair its Jacobian sends (u,v) to (DR_A(y)v,DR_B(x)u). Under the source Lipschitz bounds its maximum-product-metric constant is at most max(κ_A,κ_B). A nonempty complete product and constant below one give the fixed point. | Book V's tensor product acts on tensor coordinates. No source identification supplies this off-diagonal product derivative from that tensor. A strictly contractive update cannot have an expanding φ mode in the same tangent norm. |
| Books III (252ff.) and VII (1149ff.) | Book III weights stability ratios by 1+γ times the sum of pairwise mutual informations. Book VII permits an interaction-energy term in addition to both marginal energies. | A deterministic transfer specifies a pushforward only after choosing the input law. Neither formula determines a time-dependent joint law, conditional feedback channel or recovery law. |
| Book II (136ff.) and Book V (134, 220, 1500) | The density functional is expected Hamiltonian minus temperature times entropy. Process free energy is cost − T_meta · (effectiveness + internal coherence). Book V defines MAP by a strictly positive finite limit of exchange surplus. That implies eventual positive surplus. | Identify a common baseline, payoff sign, Hamiltonian, flux and evaluation law before equating these quantities. A positive joint limit gives no lower bound on both individual free energies. The source viability axiom controls union inclusion. |

For the balanced closure express initial (m,r) as a(φ,1)+b(ψ,1), where ψ=1−φ, a=(m−ψr)/(φ−ψ) and b=r−a. For nonnegative initial data other than zero, a>0. The pure ψ mode has a=0 and retains ratio ψ wherever defined. Raw balanced fidelity grows for a>0. Its logarithmic growth rate is a horizon observable. Positive limiting energetic surplus requires another law.

**Adjudication required.** Which state space and time step carry the band operator? Which channel maps a concrete membrane pair to the two fidelities, with what normalization and noise law? Which source quantity pays for or realizes the observed horizon gain? What source rule links w to Ω and Λ? For every positive w the fidelity update already has two distinct real roots, and its dominant direction (λ,1) is diagonal only at the zero-weight boundary. Increasing w beyond one therefore cannot produce the stated MAS merger in these coordinates. A discriminant crossing to MAD also requires an operator family beyond positive w. Weak coupling, frozen similarity, and the critical equality cases require separate definitions. A KL estimate additionally needs time-indexed laws with support or absolute-continuity control and a quantitative drift bound. Population-share convergence continues to require its own fitness and recurrence hypotheses.

A further ambiguity affects exclusivity. A frozen MAS orbit with conserved **positive** exchange surplus satisfies the Book V positive-limit MAP predicate literally. To exclude it requires a distinctness or progress clause, an energetic condition excluding positive frozen surplus, or an explicit distinction between the name of the spectral sector and the energetic predicate. The source has to settle which statement is intended. Negative derivative alone also leaves the limiting energy level and collapse rate undetermined.

The general derivative formula is checked in MAP.Exchange.interactionDerivative. MAP.Exchange.unspecifiedSurplus shows exactly why specifying only a trajectory leaves the energy limit open: constant observables realize every real target on that same trajectory. To invoke Book II dissipation or a Book V viability threshold one must first justify the choice of observable.

For the KL claim, even absolute continuity needs a quantitative interpretation. On a fixed finite state space with initial law uniformly bounded below by ε>0, every subsequent law satisfies D(Pₙ‖P₀) ≤ log(1/ε), since log Pₙ(i) ≤ 0. Such a model cannot sustain the asserted MAD linear lower bound indefinitely. An expanding support, a different baseline or another unbounded information geometry would change that analysis and requires source justification.

## Regime ascription at a test

The signed quantity compares two evaluations of the same consequential good under a specified observer, retained evidence and comparator. MAP.TestTime proves exactly one sign for each direction, hence exactly one ordered pair of signs. Mixed signs remain visible. Reports are indexed by the test and make claims about assessed histories or matched modeled branches available there.

| Ascription | Additional premises |
|---|---|
| MAD | Both comparisons are negative and the matched intervention attributes the harm to an antagonistic covenant. |
| MAP | Both comparisons are positive, both participants satisfy their individual viability tests, and the realized tasks were unavailable both before exchange and in the matched reference. |
| MAS | Both progress comparisons are zero and both participants pass their viability tests. An imposition intervention must additionally account for lost actionable distinctions relative to retained independent representations. Progress and imposition-loss comparisons may use different baselines. |

These ascriptions are pairwise exclusive on the fixed assessment. General exhaustiveness applies to the ordered sign pair. In particular a zero pair supplies no imposition witness. The neutral-delivery theorem in MAP.Consequence gives decoupling as two independent endogenous orbits. A matched unchanged comparison gives zero, while a consequential response preserved through a common code precludes the loss witness for that task.

The product dynamics are in MAP.CovenantDynamics, using explicitly proposed synchronous timing and separate local state, drift, observation, delivery and response. MAP.TestTime.receiptAssessment reads one participant's bounded view at a retained horizon in the ordinary and ablated branches. Its acquisition theorem uses the actual enacted response and an incompatible fiber in both the prior and ablated views. The public reduction interface requires an explicit decoder commuting on the retained histories. Task feasibility and adequacy remain premises.

The Book V finite positive limit measures sustained exchange benefit. The test-time acquisitions use only their supplied comparison evidence. The golden ratio governs the balanced local closure, and pure cross-reflection has sign-symmetric algebraic spectrum. A spectral observation can enter retained evidence with a validated assessment rule. An energetic bound can justify a positive sign where the chosen value has an explicit lower calibration to that bound. Process energy, state free energy, exchange surplus and task assessment retain their separate definitions.

This changes the scope of the original Book V exhaustiveness claim. The proved partition concerns a specified observer and consequential assessment at a test. Regime names express warranted ascriptions with causal and viability premises. The global spectral classification and identification of a signed threshold with a transition remain separate source claims.

## Declaration index

| Principia reference or proposed extension | Lean declaration | Status and premises |
|---|---|---|
| Book V, balanced memory closure and golden spectral invariant | [fidelityRatio](lean/MAP/Reciprocity.lean) | Checked for the unit-weight update on nonzero, nonnegative initial fidelity. |
| Book V, enhanced MAP–MAD classification | [existsUnique_regimeCondition](lean/ForcingAnalysis/Book5EnhancedDuality.lean) | Checked partition of magnitude and polarity inputs, including weak and critical cases. |
| Book VII, simultaneous cross-reflection | [interactionDerivative](lean/MAP/Interaction.lean), [neg_mem_iff](lean/MAP/CrossReflection.lean) | Checked derivative with differentiability premises and sign symmetry for pure off-diagonal operators. |
| Book V covenant, proposed synchronous realization | [jointDerivative and viableOrbit](lean/MAP/CovenantDynamics.lean) | Checked for the specified dynamics with derivative and local admissibility premises. |
| Observer-relative correction to the Book V band | [directionalPartition and warrantedExclusive](lean/MAP/TestTime.lean) | Checked partition and conditional ascription for the proposed test-time definitions. Score calibration, matched comparison and viability evidence are supplied by the application. |
| Zero progress versus loss through imposed equivalence | [masOfCommonCode](lean/MAP/TestTime.lean) | Checked sufficient condition using two actionable fiber-loss witnesses. |

The integrated Lean 4.31.0 build used pinned cached Mathlib dependencies. The [consolidated manifest](lean/AssuranceTargets.txt) lists all 178 independently checked targets from the versioned axiom audit files. The independent run covers their exported dependency closures. [Verification report](ASSURANCE.md)

## Strategic encounters and acquired assurance

The following are proposed realizations of the covenant, with proofs in [Encounter.lean](lean/MAP/Encounter.lean). They extend the Book V correspondence above. They do not add source axioms.

| Question | Lean entry point | Interpretation |
|---|---|---|
| Which game is played at this encounter? | `play`, `stageNash`, `prescribedPlay` | Each sender chooses a feasible message at its post-drift view. Each receiver enacts its existing local response. Two goods evaluate the resulting physical pair. Playing the prescribed policies yields exactly the original update, so its iterates, derivative and conditional viability results apply. Feasible message sets can change with the view. Stage Nash compares unilateral deviations at one state. Learning an equilibrium or implementing a state-contingent optimum under partial information requires further premises. |
| What did the recipient gain? | `score`, `acquisitionWitness`, `receiptReport` | Realization of a task after receipt and impossibility under matched silence guarantee a case where the enacted binary task score rises by one. This is an existential matched-case consequence. A single favorable case cannot certify capability across all cases. An exact report of the score contrast exists precisely when every pair of cases with the same retained evidence gives the same contrast. This criterion concerns availability in principle. An embodied assessor must also implement the report. |
| What can a new test change? | `likelihood`, `indistinguishableTest`, `informativeStep`, `successiveOdds` | In a finite experiment, sum each rival model's mass over the preimage of the observed record. For a probabilistic reading use normalized nonnegative distributions, positive prior masses and a possible conditioning prefix. Compare a contribution hypothesis with an endogenous, shared-cause or chance rival using the same test design. The new joint mass is the old mass times the conditional probability of the next record. The odds therefore rise, fall or stay fixed according to the two conditional likelihoods. Over successive records the factors multiply. Condition on the retained prefix and any adaptive choice of test. Multiplying unconditional frequencies would require additional independence. |
| Must a threat cause present harm? | `stableVulnerability` | Both participants can trigger mutual loss in a two-action game. At the Nash profile both receive zero and either unilateral trigger makes both worse off. This establishes reciprocal capacity alongside stable restraint. Credibility of a contingent threat would require a sequential model and incentives at the relevant continuation. |
| Are the three test-time ascriptions exhaustive? | `opposedGoods`, `mixedOutside` | On a singleton case, changing one enacted command can improve one participant's good and impair the other's. The resulting assessment satisfies none of the three existing test-time predicates. Even concordant signs require independent evidence of the mechanism. |

An exhaustive classification by these test-time predicates would need a structural reason that the two directional signs agree throughout its domain. It would also need a derivation of antagonism for mutual loss, viable reciprocal acquisition for mutual gain, and viable imposed loss of consequential distinctions for neutral pairs. No such domain theorem follows from the transition law alone. Reciprocal vulnerability concerns feasible alternatives and can coexist with different assessments of the played profile.

The update equality transports existing dynamical results only for the prescribed play and their original hypotheses. A stage payoff or a likelihood ratio supplies neither the Book II energy calibration nor a conjugacy between the Book V memory operator and Book VII cross-reflection. The odds results give a conditional instrument for assessment. Identifying the causal models, justifying their likelihoods under matched interventions, checking which records survive, and calibrating an actual Observer's reports remain application obligations. Asymptotic surplus and continued reciprocal acquisition remain separate longitudinal claims.

In `discriminatingComparison`, both candidate recipient mechanisms run against the same sender and sensor. In `noisyReceiptExample`, observing a failure under ordinary delivery has probability 1/4 under either rival. Under suppression its probability is 3/4 for receipt-dependent success and 1/4 for endogenous success. A retained failure triples the odds of receipt dependence in the suppression test. A retained success favors endogenous success. The binary sensor and rival mechanisms are illustrative choices.

## Covenant recovery and certified transport

Book V Definition 5.10.2 and Theorem 5.10.3 concern the spectrum of the induced operator on the enacted covenant branch. The following imagination scholium concerns counterfactual branch selection. The mixed assessment result addresses only the scope of the test-time predicates. Relating an adverse encounter to spectral organization requires a separate bridge from the enacted operator to outcomes, retained evidence and causal assessment. The operator-family and energetic obligations remain. Book V Definition 5.5.12 supplies a resilience index, whose relation to cumulative individual deterioration requires a quantitative estimate.

The numbered references below were checked against the canonical AGI-26 source and its built cross-references. Recovery is MAP-authored Lean under the repository license. It transcodes the Book I coordinate formulas and develops the remaining proofs within MAP using its existing attributed imports. Book I Definitions 1.11.6 and 1.11.9, Theorem 1.11.7 and Propositions 1.11.10–11 govern the witness and the transport classes. The registry records the role, types and loss of each transport. [Recovery proofs](lean/MAP/Recovery.lean) · [Registry](map.json)

| Source | Recovery and scope |
|---|---|
| Book I 1.11.6–7 and Book IX 9.10.3–5 | The plane maps reproduce the projection, quarter turn and connection commutators in coordinates. The nonzero commutators take (1,1) to (1,1) and (1,−1). The declared discrete step J makes a hidden sign actionable after drift. Physically applying P first makes the two inputs identical and every subsequent deterministic observation identical. The transfer to Grace is interpretive and preserves the structural role of retaining a latent distinction. |
| Book VII 7.9.9, 7.10.1–3 and 7.11.5 | On a supplied common metric, the one-step tracking estimate separates contractive error from motion of the fixed point. Uniform motion gives the geometric-series bound. Entry into the revised reciprocity domain follows when the resulting coordinate distances are small enough for the two revised reflective residuals. Transport across changing manifolds, existence of the fixed points and calibration of the contraction constants remain premises. |
| Book VI 6.8.6, 6.8.18, 6.8.20 and 6.8.42 | A unit-mass single-atom identity kernel gives Υ(p,q)=p₁q₁. A unit time kernel and the stated coordinate gradient give G(p)=(2p₁,p₂). For p=(1,v), the ordinary partial reflection is undefined, G(p) scores 2 against p, and G(p) belongs to the basin of (2,0) with identity cutoff 1. The separate basin flow reaches its fixed center in one step. Partial reflection is defined at both the center and the Grace endpoint and preserves the state on its domain. This gives probability-one reentry under the degenerate law. The second coordinate persists through G and remains available for a test using J before any state replacement. This projective finite realization establishes local compatibility of the conditions. The source basin lemma separately requires coverage and forward invariance. Existence of a geometric Grace kernel and physical viability of a basin center require further premises. |
| Book IX 9.8.2–3 | On specified histories, exact decoding preserves the ability to realize a task. A common code that merges histories requiring incompatible commands removes that ability. The existing acquisition results compare delivered and matched silent branches, and the common-code results witness consequential loss. A warranted belief in fidelity requires evidence about the decoder and is a distinct claim from its correctness. |
| Book IX 9.8.4–5, 9.10.1–2 and the forgiveness scholium | Revised reflection can have a different center and domain. Identity score and retained drift memory are separate constraints. In the finite repair witness G moves the first coordinate from 1 to 2, keeps the breach coordinate v, and meets both revised residual bounds while failing the old first residual bound. The revised-domain theorem gives a separate neighborhood criterion. Applying both to a specific betrayal requires revised operators, a record-preserving path and enough resources to reach the new neighborhood. The curvature and repair threshold remain open. |
| Book IX 9.10.6 and 9.13.1 | Strictly nested intervals [0,1+1/(n+1)] share [0,1]. A uniform uncompensated loss ε gives mₙ ≤ m₀ − nε and crosses any finite threshold by any integer n>(m₀−threshold)/ε. For the specified continuing dynamics, the additional requirement that reflective reentry needs margin at least the threshold rules out every later reentry. Deriving the loss bound, the connection to fragmentation and the persistence of loss under admissible interventions are open. Maximal freedom needs a comparison class ordered by operator and admissible-frame access as in 9.0.10. Preserving a single option supplies no comparison against the full attainable repertoire. |

The two sign histories also give a simple evidence interpretation. Under rival point masses on opposite histories, the initial record has likelihood one under both, the post-drift record distinguishes their predictions, and the record after collapse and drift is again shared. A positive-support variant mixes the two histories with different nonzero weights. In that variant the existing likelihood-ratio theorem applies to the record actually obtained. The availability of this test leaves its enactment and prospects for subsequent learning open. Book VI 6.8.16 defines a separate confidence field from energetic and fragmentation variables. The posterior causal odds in Encounter depend on evidence under rival models.

The MAP entry point imports Recovery and Audit.lean covers its ten theorems. RecoveryAudit.lean provides a focused audit of the same declarations. Commit d2ff2a4 identifies the pre-Recovery assurance checkpoint. [Extension audit](lean/RecoveryAudit.lean)

## A complete finite MAP encounter

Two bounded participants each hold a private bit, an initially empty receipt, and an unobserved reserve. A can send its observed bit or withhold it. B has the same choice on its own view. A's task is to output B's bit and B's task is to output the complement of A's bit. The local command rules express these different goods and both participants retain their own signals. The four cases vary the original bits independently.

The enacted strategic profile sends both bits. It is exactly the covenant update. When either sender is silenced, the recipient cannot distinguish the two cases requiring different commands even with an arbitrary decoder. The same obstruction holds before the encounter. With both deliveries, each recipient realizes its task across all four cases. The directional assessments use the binary score on the matched true/true case. The reserves are invariant under all feasible plays, including unilateral withholding. The theorem uses the second participant's coordinate order for its direction; swapping coordinates relates the two constructions to the same played branch and the correct directional silence intervention. [Reciprocal example](lean/MAP/ReciprocalExample.lean)

The ordinary receipt and silence branches also support a noisy test. In the true/true case the rival recipient mechanism supplies the correct receipt endogenously. The ordinary record has the same likelihood under both hypotheses. Under silence, a failure record has likelihood 3/4 under receipt dependence and 1/4 under endogenous success, whereas the complementary success record favors the endogenous explanation. The odds comparison concerns this specified mechanism and test case. An Observer can learn from actual supported records using the existing successive-odds theorem. Acquisition and warranted confidence are separate conclusions. The model supplies neither identification against arbitrary rivals nor an obligation to enact the intervention.

The constructed assessment excludes the existing negative antagonism and imposed-loss ascriptions. Reserve destruction is impossible under its feasible actions. Withholding nevertheless blocks capacity, so the construction supplies no general immunity to strategic vulnerability. These exclusions concern the specified good and physical reserve. The spectral organization of the enacted operator is a separate Book V question. The update is idempotent after receipt, so the example witnesses a complete finite reciprocal acquisition with stable capacity. Replaying it yields no new capacity, and the persistent Progress predicate requires additional opportunities and sustained surplus.

### Book V completion boundary

| Claim | Scope of established mathematics |
|---|---|
| Balanced reflective closure and the golden ratio | The eigenpair and ratio limit hold for the balanced two-step closure under their stated hypotheses. The pure cross-reflection spectrum is sign symmetric. Generalizing to the enacted covenant requires deriving the relevant operator and its relation to the closure. |
| Positive-limit exchange surplus and energetics | A strictly positive surplus limit entails eventual positivity. Calibrated energy inequalities and the scalar affine surplus results remain conditional. The finite example uses task scores and has no physical energy law. Translating task gains into surplus or energetic benefits requires a calibrated bridge. |
| Individual viability | The example proves direct reserve invariance under the full feasible stage action set. The general orbit theorem requires local preservation premises. Source union inclusion does not imply individual viability. |
| MAD–MAP–MAS band | The source theorem concerns the spectrum and asymptotic behavior of an enacted branch. Deriving the family of operators, regime boundaries, and associated energy and viability conclusions remains open. |
| Population convergence | The proved share convergence uses persistent relative advantage with the specified normalized update. The existing counterexamples show why drift or a fitness gap with an opposing inflow is insufficient. A derivation from dyadic exchange to that population update remains open. |

The Recovery results cover a local maintenance option. Grace preserves the second coordinate at its endpoint. The subsequent constant basin flow discards it. A memory-preserving repair trajectory needs a separate preservation argument. Geometric Grace, general collapse and maximal freedom lie outside this MAP scope.

## First formal release scope

| Category | Scope |
|---|---|
| Established MAP mathematics | The independently checked core includes the test-time distinctions and integrated reciprocal witness. One enacted covenant realizes finite bilateral acquisition and makes a consequential causal test available in both directions. Its idempotence expresses completion of that acquisition. The MAS ascription separately requires consequential loss through imposed similarity. |
| Principia correspondence | Exact transports identify operations within the specified types and domains. Conditional transports expose the hypotheses needed for their conclusions. Quotient transports expose merged distinctions. Projective transports retain selected structure, and interpretive transports carry structural roles. The registry identifies which claims use these correspondences. The enacted branch spectrum and test-time assessments remain distinct objects. |
| Open research | Sustained reciprocal progress requires a justified account of renewed opportunities. General spectral and energetic correspondence and the relationship between dyadic MAP and evolutionary stability remain open. |

An April 29, 2025 research direction during MAP's development for Book V was to ground relevant parameters in the statistical power of hypothesis testing. Posterior causal confidence is one instrument available to a bounded Observer. A future question is whether reciprocal interaction increases each participant's capacity to design and enact consequentially informative tests, with power evaluated against specified alternatives and resource constraints. The present release establishes a finite witness and leaves this question open.

## Consequential performance and inquiry

The extension in [Development.lean](lean/MAP/Development.lean) uses the existing Access, receiptAssessment and binary score. On a finite probability law, performance is the expected success of the enacted policy. Attainability instead quantifies over admissible policies and a performance threshold. A matched receipt contrast fixes the task, law, and stipulated branch construction. Applying it to a physical covenant requires justification that the intervention isolates the delivery effect. Individual viability and interaction costs are separate quantities. The extension leaves the assured test-time MAP predicate intact.

| Result | Scope |
|---|---|
| Acquisition implies positive expected gain | Under full support, the isolated enacted policy fails on a case with positive mass and the actual enacted policy succeeds everywhere. The strict expected-score gain follows. A law supported only on isolated successes may miss the change. |
| Positive expected gain can occur without Acquisition | In the reciprocal covenant with the local bit fixed, the enacted receiver decodes the other bit, while silence defaults to false. For the task of outputting true and a uniform law over the other bit, success rises from zero to one half. An admissible constant-true command already succeeds with silence under unrestricted Can. The example concerns enacted improvement, with no increase in optimal attainable performance for that task. |
| Exact decoding preserves test size and power | Compose the coarse rule with the decoder and keep the underlying null and alternative laws fixed. Both means are identical, and composition preserves the probability range of a randomized rule. Repertoire inclusion for a bounded observer requires admissibility of the transported rule. |
| Fixed histories bound absolute acquisition | If a later view decodes the earlier view and a task becomes attainable under Can, strict refinement increases the number of occupied views. Equal numbers would make the decoder injective on the occupied views, allowing the new policy to be implemented on the old view. With n such steps the initial count plus n is at most the number of histories. Steps with preservation alone cannot decrease the count. The bound concerns information on a fixed finite case space and unrestricted Can. It does not bound progress through changing feasible policies, higher performance on already available tasks, new cases, or changed embodiments. |
| Receipt enables more powerful inquiry | The receiver chooses one of two probes from its retained view. A fair context bit identifies which probe is informative. Neither delivery nor the selector depends on the true hypothesis. Under the null both probes return no rejection record. Under the alternative the correct probe returns rejection. Receipt enables size zero and power one. Every deterministic silence policy has size zero and power one half, including a fixed externally prescribed probe at the same encounter. |

The probe outcome and the policy selecting a probe are separately modeled. Selection has a consequential effect because a policy using the received context outperforms every selection based on the silent view. The example selects among existing tests and leaves hypothesis generation and reframing open. It uses a specified probe technology and a single probe per encounter. The older noisy-receipt example compares two experimental designs. Rejecting on failure gives size one quarter in both designs and power one quarter under ordinary delivery versus three quarters under suppression. The inquiry witness instead compares what policies can select with and without receipt. Neither statistical power nor posterior odds replaces realized performance, agency, or viability.

Expected improvement can support a broader test-time assessment. An assessment of reciprocal MAP would still need directional comparisons tied to the interaction, individual viability, explicit cost treatment, and a reason to treat the observed gains as consequential development. These are application obligations, not consequences of a positive scalar. A finite productive encounter establishes neither sustained reciprocal development nor the necessity of interdependence. Spectral and energetic correspondence and evolutionary stability remain separate open obligations.

The seven extension theorems have their own [ordinary audit manifest](lean/DevelopmentAudit.lean). The assurance report now also covers the seven Development and seven Retention declarations in a separate export. This extension uses public Lean definitions from MAP and imports the existing reciprocal example.

## After acquisition: retention and authority

Start **after** ordinary reciprocal acquisition, with the same state and history in each comparison. A second delivery lets each participant continue to realize its task. Under a second silent input, the published response overwrites the recipient's receipt with none. Two histories requiring different commands then have the same view. Even an unrestricted decoder fails, although the recipient's reserve stays viable. Apply the result in local coordinate order with the identity or complement code for the two participants. The earlier idempotence result applied to repeated delivery. [Interruption theorem](lean/MAP/Retention.lean)

**A recipient-controlled continuation is a proposed extension.** A local selector chooses before the next offer, using only the acquired view. Listening executes the original membrane response. Declining deploys the retained state, on which the original embodied command still runs. With a fresh offer, the resulting command evaluates either the fresh bit or the retained bit according to that local choice. Independent deployment is an explicit available action in this example. Its availability in an actual covenant needs evidence.

**Pointwise opportunity and usable authority can differ.** For a specified good, set of admissible continuations, and set of possible responses by the Other, one accessible policy can robustly realize the good within budget exactly when every observation fiber admits a common allowed command that succeeds and is affordable across all its cases and possible responses. This applies the existing fiber criterion to a consequential task with a resource constraint. Its existence quantifier permits arbitrary functions of the view. Deployment under algorithmic limits also needs an admissible implementation, and interpretation as interaction requires the specified response set to describe real possibilities.

A two-route example isolates the obstruction. The participant retains one bit perfectly. A hidden second bit determines which exit route costs zero and which costs one. With zero spendable reserve, every physical case offers a free route. Every policy based on the retained bit chooses an unaffordable route in at least one case. Giving the participant both route names and preserving its acquired distinction still leaves a consequential condition for exercising its choice inaccessible.

**Metabolic calibration matters.** In the simple decline example, viable independent deployment requires the reserve to cover the deployment charge plus the residual floor in every case. This scalar budget uses an inclusive floor. For the separate, strict free-energy viability criterion at fixed temperature, a local command must meet the good and satisfy T·ΔS − ΔE < E − T·S across each possible response on the entire fiber. This follows from the established free-energy margin identity. Connecting those quantities to actual maintenance, exit costs, or Book V exchange surplus is an application premise. The formal results establish conditions for a specified good and horizon. They leave selection and revision of the good itself open. [Ordinary audit manifest](lean/RetentionAudit.lean)

## What a consequential distinction can save

Consider the two exit routes from the retention example. Exactly one route is free in each physical case. The other route costs one unit. An observer who sees only the first bit must take the same route in two cases with opposite free routes. A balance of one pays even in the bad case. Once the observer also sees the route bit, choosing the free route works with balance zero. These are exact least reserves for guaranteed exit with an inclusive zero residual floor. The guarantee ranges over every possible history. [Reserve proofs](lean/MAP/Reserve.lean)

* **General threshold.** Charge a fixed fee and add a nonnegative loss whenever the local command misses its task. On a nonempty comparison space, a deterministic guarantee is possible precisely when the balance covers the fee and either the task is attainable on every history or the balance also covers the mismatch loss. Absolute acquisition therefore changes the threshold from silent fee plus loss to received fee. Some balance enables guaranteed action only after receipt exactly when the additional fee is smaller than the loss. The two participants can apply the test separately to their own fees, goods, and loss units.
* **Same reciprocal covenant.** With zero fees and unit loss, both directional thresholds follow from the existing acquisition result, using the identity and complement codes and the matched directional silence branch. Replaying the same receipt adds no further capability. A reduced required balance measures the capacity freed for another use. Actual earnings, stored energy, and repeated surplus flows need separate accounting.
* **Statistical power.** In the fair-context probe example, under the specified alternative a wrong route is exactly a missed rejection. Expected unit mismatch charge plus power equals one for each enacted selector. The existing size-zero inquiry result therefore gives expected charge zero with receipt versus one half for every silent deterministic selector. One half is the expected saving under this law. One full unit is released from the worst-case reserve requirement. A different loss schedule, null/alternative mixture, or context distribution calls for a new calibration.
* **Decision-theoretic converse.** An exact decoder transports every guaranteed-budget decision. Conversely, assume that locally available commands can encode and recover each coarse view and allow all functions of accessible observations as policies. If the fine interface preserves every guaranteed-budget decision available to the coarse interface, it exactly decodes the coarse records on the comparison histories. It suffices to charge a unit for failing to reproduce the coarse record at zero reserve. This separating schedule is a mathematical diagnostic. An observer concerned with a smaller family of actual goods may legitimately merge records that the diagnostic distinguishes.

The unit of reserve comes from a specified price of failure. A metabolic reading needs evidence that the fee and mismatch charge represent individual resource burdens in the same units. A positive free-energy floor uses the strict inequality treated in Retention. The finite example establishes reciprocal reserve displacement for the selected goods and charges. Deriving persistent positive Book V exchange surplus requires a temporal model of when resources are spent, released and replenished.

## Noisy observations and the freedom to enter a later game

Blackwell's comparison relates statistical reconstruction by garbling to expected performance across decision problems. Our reserve comparison uses deterministic decoding on specified histories and a hard expenditure constraint. Its converse requires a command alphabet capable of naming the coarse records. These differences in the quantifiers matter even with a single bit. [Blackwell, Equivalent Comparisons of Experiments](https://doi.org/10.1214/aoms/1177729032)

For a fair hidden bit and a binary symmetric signal with reliability r between one half and one, following the signal incurs expected unit loss 1−r. No randomized decision based solely on the signal improves on that value. On every positive-probability history, the least guaranteed reserve for a deterministic rule is one whenever r<1 and zero at r=1. Each imperfect signal is compatible with either bit. At perfect reliability, the mistaken bit/signal pairs have left the support. If an application still admits those pairs as physically possible, the old one-unit robust bound continues to apply there. [Noisy reserve](lean/MAP/NoisyReserve.lean)

In the reciprocal covenant, consider the balance after routing, before a participant chooses a continuation. Give each possible continuation g an entry requirement e(g). A single receiver policy preserves funding for every later choice precisely when every e(g) fits within the initial balance. Under matched silence the corresponding condition is that every e(g)+1 fits. The routing policy acts without knowing the subsequent choice. For instance, at balance one, an activity requiring one unit is guaranteed fundable after receipt. Silence can leave the same activity affordable on a lucky history, but cannot guarantee it. [Continuation theorem](lean/MAP/Continuation.lean)

This gives a limited meaning to a game becoming available. The entry schedule represents the resources needed to enter a supplied game. The proof leaves its rules, desirability, willing partners, negotiation, and subsequent equilibrium to the application. The acquired route can protect funds for a purpose the sender never had to name. Generation of an unforeseen game and bilateral improvement in equilibrium payoffs remain open. Gensbittel, Pęski and Renault compare information structures via values across zero-sum games and discuss how those comparative statics can fail in general games. The public mean-payoff formalization addresses a separate algorithmic question. [Value-Based Distance Between Information Structures](https://arxiv.org/abs/2109.06656) · [Mean-payoff formalization scope](https://github.com/openai/math/blob/main/lean/docs/104.md)

### Preserving a choice before it is made

With scalar entry costs in reciprocalMenu, the same zero-loss route after receipt and the same one-unit buffer under silence work for all activities. There is a stronger distinction when preparation can be irreversible. In receiptDefersCommitment, preparing to commit to either activity makes that activity attainable under silence. Preserving both requires taking a flexible route whose identity depends on the context. Receipt enables exactly that preparation. Two silent histories share a view and require opposite flexible routes. Neither commitment preserves both options.

The difference is the order of choice. For each activity there exists a policy that secures it under silence. After receipt there exists one preparation policy that secures each activity, leaving the selection until later. The later decision stays with the recipient. The theorem witnesses an increase in discretion over the same two outcomes. The preparation technology and irreversible commitments are modeling assumptions. The terminal choice is supplied later, and the example leaves the source of that choice, its value, and strategic responses outside the model. [Continuation proofs](lean/MAP/Continuation.lean)

## Discretion as a Dowker complex

Relate each accessible preparation policy to every activity it guarantees across the comparison histories. A nonempty finite set of activities is a face when one admissible policy is related to all its members. Discretion.complex implements the activity-side Dowker construction with Mathlib's PreAbstractSimplicialComplex. The order is face inclusion. Exact decoding gives inclusion when composing the decoder with an admissible coarse policy gives an admissible fine policy, with histories, commands and the preservation condition held fixed. The reciprocal witness gives strict inclusion with both singleton faces present on both sides. The added face is the pair. [Lean construction](lean/MAP/Discretion.lean)

For m fixed conceivable activities, there are at most 2^m−1 nonempty faces. Each strict inclusion adds a distinct face. A chain starting with k faces therefore has at most 2^m−1−k strict steps. This counting argument concerns a fixed activity space and inclusion-preserving development. It is separate from the finite-history acquisition bound.

The transpose relation gives a complex on policies. A face there is a collection of policies that all guarantee some one activity. Classical Dowker duality relates the homotopy types of the two realizations of the same relation. The Lean construction here checks the face-level claims. The dual suggests inspecting which preparations can substitute for each other while preserving a particular activity. Such substitution only certifies the shared activity and can conceal differences on other goals. Pairwise compatibility also misses higher-order obstructions. Three policies preserving AB, AC and BC respectively give all three edges and no ABC face. Even homotopy type can miss a strict gain. Adding the missing edge and filled triangle to a two-edge path changes the achievable menus while both realizations remain contractible. [Dowker duality](https://arxiv.org/abs/2303.16032)

Kreps studies preference over menus. The present construction supplies feasible menus before any ranking of the recipient's eventual choices. The comparison with strategic games requires further structure for the Other's actions and incentives. EconCSLib provides a reference for extensive games and advertises Lean 4.36.0 at its public entry point. This module uses the existing Mathlib pin and has no EconCSLib dependency. [Kreps](https://www.gsb.stanford.edu/faculty-research/publications/representation-theorem-preference-flexibility) · [EconCSLib](https://github.com/gametheoryinlean/EconCSLib)

## Recurrence, renewable choices, and voluntary action

The alternating membrane uses the original receive-and-erase slot. When the slot is empty the next update stores delivery. When it is occupied the next update clears it. Both directions follow this rule. The published silent delivery intervention is applied to the same initial state at each comparison. The two-step orbit returns exactly to its initial state. At every even step, a delivery gives access to the same task that the prior and silent branches cannot realize. Each individual's viability is preserved. A supplied constant positive surplus makes Progress true. This establishes a limit of the proposed temporal predicate. It can certify recurrent restoration without accumulated retained capability. [Lean development](lean/MAP/Renewal.lean)

Periodic action has several interpretations. Maintenance can keep a good available. Renewed productive service can supply benefits consumed between encounters. A protocol that erases a capability and then supplies it again can make continued access depend on the protocol. Distinguishing those possibilities requires a comparator that tracks the loss, including whether the recipient could have kept the capability or obtained the service independently. Accumulated development asks what durable ability, resource or discretion the recipient can carry into subsequent situations. The period-two theorem supplies none of those extra premises, and its surplus is exogenous.

The renewable-region operator uses comparison frames. At each frame there must be an admissible local preparation, available responses and later choices, and individual viability as specified by the model. Every combination of admitted response and recipient choice must lead into the region. A post-fixed region therefore certifies renewable discretion by Knaster–Tarski. Choice stays with the recipient. The application must justify the frame, local policies, response domain and transitions. This result supplies neither bargaining incentives nor an equilibrium characterization.

The service example supplies a persistent net unit yield to both participants when both accept. One can certify the entire solvent region as renewable. Repeated mutual acceptance adds to both reserves, and either can decline without immediate loss of viability. This is a conditional witness of material accumulation alongside renewable choice. Its yield is a model premise. A viable decline self-loop rules out a universal guarantee of recurring acquisition whenever that self-loop realizes no acquisition. Assured viability and opportunity can thus coexist with voluntary progress and a viable trajectory along which nobody makes progress.

The composition lemma models a disjoint-participant effectivity condition. Each guarantee must cover the other participant's admitted policy and the pair must satisfy joint admissibility. Two jointly admissible robust witnesses then achieve the conjunction. Two existential witnesses obtained under different cooperative responses do not establish that result. [Effectivity and reasoning about power](https://plato.stanford.edu/entries/logic-power-games/)

## Destructive vulnerability and reciprocal development in one encounter

The framing model has two Boolean decisions per participant. Attack disables both reserves. In peace, reciprocal delivery occurs only with both participants' consent. The two decisions are independent in this construction. The common loss and the cost of initiating attack are positive. The restricted payoff depends only on attack choices, and mutual restraint is its unique pure Nash equilibrium. At zero initiation cost mutual attack would also be a weak equilibrium.

In the expanded payoff, peaceful participation costs c and successful exchange carries a half-unit gross gain. For independently fair private bits, the half-unit gain is the difference in expected binary score. Conditioning on each local bit, receipt achieves one and every silent command achieves one half. Translating that score gain into a common unit with the participation cost is a payoff calibration. With positive c below one half and L greater than c, attack is strictly worse than restraint at the same participation choice. Under mutual restraint, mutual participation and mutual nonparticipation are the two pure equilibria. This is a within-model deterrence claim and makes no claim about the source spectral regime. Destructive capacity remains available at the developmental equilibrium.

The same attack projection represents restraint in both peaceful profiles, yet ability to realize the receipt task differs. The reportability obstruction concerns consequential capacity on the physical branches. A participation deviation with the attack record held fixed can change utility. More generally, a reduced margin survives if the omitted deviation advantage is strictly less than that margin. The physical Boolean reserve is separate from the payoff. Charging a real participation cost against actual reserves requires each participant separately to cover the cost plus their own residual floor.

The semantic parallel to separating relational conduct from attributions about subjectivity concerns what a projection identifies. The game is a mathematical example of distinct actionable dimensions. The analogy provides no theorem about subjectivity or personhood. [Framing proofs](lean/MAP/Framing.lean)

## Strategic representations and the states their policies produce

Framing holds the physical encounter fixed while comparing what different projections can report. The enactment witness adds a second question. When a policy is selected using one projection and applied repeatedly, which aspects of the physical situation does it change? [Framing](lean/MAP/Framing.lean) · [Enactment](lean/MAP/Enactment.lean)

The witness uses one exposure bit and separate discretionary reserves. Guarding is necessary for immediate safety in an exposed state. The initial exposure expires. The transition additionally stipulates that operating the guard produces the next exposure unless a jointly authorized reform is enacted while both reserves are at least two. The reserve charge is one unit per participant when available. Saturation at zero represents protected maintenance and continued guard operation after discretionary allocations have been exhausted. The construction does not account for financing beyond the discretionary reserves. These are modeling assumptions, including the feedback law and simultaneous availability of guarding and reform.

From an exposed state with two units each, the policy that reads only exposure guards in every period. Immediate safety holds throughout. The next exposure remains present and both discretionary balances are exhausted in two steps. The specified optional activity is then unavailable. A matched first action that keeps the guard and enacts reform incurs the same first charge. It reaches a safe-without-guard state at one unit each and retains the optional activity. A delayed reform attempt after the first guard-only step fails its reserve threshold. The guard remains an available action throughout. This is a finite witness to opportunity foreclosure by a locally successful rule and to a protected transition out of that feedback loop. It supplies neither an equilibrium selection theorem nor a claim about actual defensive technologies.

The counterfactual of turning off the guard removes its contribution to future exposure, but fails current safety when exposure is present. Thus the operational success of the restricted safety policy and the causal contribution of its own enactment to continued exposure can both hold. The persistence is generated by the explicit feedback, with no actor preference for it specified. In applying the model to an institution, evidence would have to establish which exposure would expire independently, whether precaution generates a new dependency, who pays recurring costs, and whether a funded reform can preserve protection during transition. An exogenous recurring threat would require a different transition. The security-dilemma literature is a neighboring account of strategic feedback, with its own assumptions about the offense–defense balance and how intentions and capabilities are perceived. [Jervis, Cooperation under the Security Dilemma](https://doi.org/10.2307/2009958)

The reported example of treating second-person conduct separately from claims about subjectivity and legal status suggests another way framing can matter. A choice may be available even when a question formerly treated as its prerequisite remains unsettled. This is an interpretive parallel. The Lean witness concerns the timing and resource implications of a security policy and includes no claim about consciousness or legal status.

## Nested viability and funded protection

A two-layer witness couples the peaceful reciprocal bit exchange to a protective service contract. The service providers exchange their distinct bits and face individual reserve floors. The common account finances transfers to both and has a separate option to fund revision when at least one unit remains. The link between holding funds and being able to revise is an explicit entry-cost assumption. The service bills are stipulated, as is continued provision at rates that cover those bills and floors. [Ledger and composition proofs](lean/MAP/Scale.lean)

| One round with mutual participation | Common balance | Provider A | Provider B | Total |
|---|---:|---:|---:|---:|
| Opening | 4 | 1 | 1 | 6 |
| Transfer 2 to each and pay a unit service bill each | 0 | 2 | 2 | 4 |
| Transfer 1 to each and pay the same bills | 2 | 1 | 1 | 4 |

The first settlement preserves both providers and raises their balances while the same physical exchange realizes the existing reciprocal acquisition. The common revision option is lost. The two units spent leave the ledger. Transfers redistribute the remaining stock. Neither branch receives outside funding or replenishment. The comparison at rate one holds the physical branch and bills fixed, preserves the provider floors, and funds the common revision option. In the symmetric model the exact end-of-round feasible interval is [1, 3/2]. Below it a provider cannot maintain its floor. Above it the common account cannot fund revision. This interval concerns the modeled floors and bills. Participation incentives, resistance to reform and protection through intermediate settlement would need separate premises.

For arbitrary transfers, service bills, and explicit external funding, the ledger gives three sufficient and necessary end-of-round inequalities for both provider floors and the specified common option. The sum identity cancels every internal transfer. It leaves outside funding minus expenditure as the net change. This supplies a resource condition for composition together with independent warrants for local acquisition and the value of the common option. Local gains by themselves leave the common condition unresolved. The result does not supply an enclosing equilibrium or general temporal MAP theorem.

Enactment separately models justified immediate precaution that induces renewed exposure. This witness isolates a different mechanism, distribution and expenditure of a given budget even with the same protected physical branch on both settlements. Its comparison shows how a regulation can preserve service and revision when the feasible interval is nonempty. An application must justify this service link, the revision authority, the timing of payment and the possibility of changing terms. It leaves productive specialization and dependence produced by policy as distinct possibilities.

Principia 1.2.26 and Appendix C place generation and stabilization on a shared Observer-visible domain. Its sufficiency direction includes an explicit coupling threshold. Transporting such a result between organizational scales would additionally require showing how the locally retained changes enter the enclosing Observer's consequential domain and viability budget. The ledger gives a finite obstruction to one composition claim, without identifying resource flows with the source fluxes or local acquisition with the full Dual Horizon conditions.

## Local achievements and encompassing realization

The circuit witness distinguishes two local capabilities from their joint realization. An operating source and an operating receiver can be demonstrated in isolation. Closure additionally requires a physical connection. The edit rule requires the receiver to be powered down while that connection is made. The source remains operable. With that constraint, any path preserving continuous receiver operation has invariant wiring. The path from the staged circuit through power-down, wiring, and power-up reaches closure while preserving the source and recovering the receiver. This is an abstract architecture witness. Its powered flags stand for local capability tests, and its connected flag stipulates the native actuating connection. [Integration proofs](lean/MAP/Integration.lean)

| Milestone | Source works | Receiver works | Wiring edit admissible | Circuit closes |
|---|---|---|---|---|
| Source ready | Yes | No | Yes | No |
| Local receiver demonstration | Yes | Yes | No | No |
| Receiver down and wired | Yes | No | Yes | No |
| Native circuit | Yes | Yes | No | Yes |

A local achievement can be genuine and close off an edit while it is being maintained. A record of the local demonstrations alone cannot report closure, because the staged and connected configurations have identical local capability flags. The receiver capability returns at closure, even though its wiring has changed. An implementation-preserving policy that also preserves current operation is a special case of the proved obstruction. A different physical protocol could permit live reconfiguration and would change the obstruction. The theorem does not rank every intermediate state by distance to closure or confer value on arbitrary regression.

For a collaborator, a dashboard of passed local tests cannot substitute for a test that observes the complete causal path. When global fidelity is in doubt, keep the local results, the integration predicate, and the current edit restrictions visible as separate facts. An encompassing test supplies evidence about whether preserving a current implementation serves the goal. The relation to Generative Asymmetry and Grace is interpretive. Here a controlled interruption can preserve an operable source and make a different joint configuration possible. There is no claim about geometric repair or the internal motives of an actual collaborator.

## Consequential reachability and meaningful progress

For a specified comparison, record the current achievements, the admissible transformations, the available consequential continuations, and the Observer's access to the distinctions on which those continuations depend. The examples expose different ways these records can diverge.

| Existing witness | What an achievement tally misses |
|---|---|
| Renewal | A renewed acquisition can restore a lost capacity. A recurrence certificate leaves the question of retained development open. |
| Framing | The same attack record can hide a developmental difference or even a change in equilibrium prospects. |
| Enactment | A successful precaution can reproduce exposure and consume the opportunity for safe reform. |
| Scale | The same realized exchange and expenditure allow different distributions of authority to fund revision. |
| Integration | Both local achievements can hold even when maintaining one continuously blocks the encompassing realization. |

The existential predecessor adds a state if it is already a target or has an admitted step into the current region. Its least fixed point is exactly finite reachability. Restricting destinations to a smaller preservation region can only remove reachable states. The circuit witnesses loss at the staged state when continuous receiver operation is imposed. The source-preserving route remains possible. The exact shortest edit counts are two from idle and three from staged. This quantitative comparison uses a fixed target and a unit cost per edit. It demonstrates a loss of proximity alongside a real local achievement.

Renewal uses a greatest fixed point with a different interpretation. A viable frame supplies an admissible local preparation that keeps every admitted response and later choice in the region. One can ask for an existential path with every destination in that region and with arrival in the intersection of the target and the renewable region. The arrival theorem then gives another robust round. The initial frame must separately be renewable if the entire path, including its starting state, is to stay within the region. The existential path may depend on information or on another participant's voluntary action. The result does not promise a policy for steering all responses to the target, or that anyone will choose the path.

For a fixed admissibility and target question, an exact report through an Observer's record exists precisely when reachability agrees on every observation fiber. This is a criterion for representability. Computing the answer, accessing a witness and acting on it are further consequential requirements. An implementation may retain all local test results and discard the distinction that determines whether a particular transformation can still be made. [Reachability proofs](lean/MAP/ConsequentialReach.lean)

Meaningful progress is a proposed interpretation of witnessed changes in what a participant can accomplish, retain, reconsider, or discover under stated conditions. For a fixed comparison, a new achievable continuation supplies one kind of evidence. Other gains can include removing an avoidable dependence, relaxing a resource constraint, or learning that a supposed objective should change. The reachability theorem takes its target as a parameter. Comparing whole families of reachable activities can expose changes without choosing one terminal goal. Comparing across revised families still requires a warranted correspondence between frames, attention to whose goods are represented, and a way to recognize newly articulated choices. Existing fiber, budget, and admissibility hypotheses identify some conditions under which a gain can transfer. Cross-scale viability and strategic responses require their own evidence.

Book IX 9.10.2 and 9.10.3 motivate testing whether a repair can preserve an operable core through a temporary local loss and yield an improved repertoire. The circuit supplies a finite example of the interruption and recovery pattern. Grace and Generative Asymmetry carry further source conditions. For this research program, the criterion also applies to proofs: a new theorem earns its place by changing a consequential inference, exposing an obstruction, or making a new question tractable. The number of checked declarations is a record of verification activity.

### Reporting an opportunity and exercising it

The hidden-exit example already contains the physical obstruction. Make exit the destination of a single step and allow that step when the route is affordable in the actual case. Every history has a free route, so the constant affirmative report is exact. Yet a policy selecting its route from the retained first bit alone fails in at least one history. Giving the observer access to the route bit makes the free route enactable in this command model. The same histories, resource floor, and route costs apply throughout. [Report and authority witness](lean/MAP/ConsequentialReach.lean)

This separates four questions about the encounter.

| Question | What existing results can test |
|---|---|
| Does an opportunity exist, and can the Observer tell? | Reachability asks for some admitted physical path. Reportability asks whether that answer agrees on each retained observation fiber. An accurate affirmative report can leave the choice of first action unresolved. |
| What information supports the choice? | The fiber criterion checks for a common successful command under the admitted responses. An exact report on existence can merge histories demanding opposite commands. |
| Can the Observer act on that information? | Authority and performance transport depend on available commands, admissible policies, and reserves. Refining the record does not supply a missing actuator or implementation. |
| What makes the action worth taking? | A supplied task, loss law, or preference provides one basis for assessment. A participant may instead use a new inquiry to revise the good or discover a previously inexpressible obstruction. These comparisons need a revised frame and an account of whose evaluation changed. |

The inquiry example shows how receipt can change which experiment a local policy can select. In its fair-context probe technology, the expected avoidable unit loss under the alternative falls by one half. A fixed extra inquiry fee reduces that saving by the fee. That comparison is conditional on the alternative and the specified unit loss. A different prior, error cost, or downstream use can change the net value of investigation. The hard reserve comparison separately asks whether even the adverse case is affordable.

These results give a way to ask which distinction a participant needs for a particular consequential decision. They leave open how the participant notices that a different decision deserves attention. In assessing discovery, record what the earlier frame could express, what the inquiry cost, what new question or good became expressible, and what would make the resulting option exercisable. This can register a valuable revision even when some formerly reachable outcomes are relinquished. It supplies no general ordering of different goods.

## Retaining significance in subsequent activity

The operational question is whether a consequential distinction continues to affect subsidiary decisions after the original discussion and prompt have ended. A collaborator might still explain the requirement when asked, and might still be able to act on it, while the policy enacted during subsidiary work ignores it. Conversely, following an instruction after it has been deliberately reconsidered can impair the larger purpose. The capacity to review or revise the criterion therefore matters alongside memory and follow-through.

The finite witness separates these cases using existing reciprocal receipt and decline. One bit gives the recipient's currently endorsed criterion. The Other's bit determines the appropriate command when that criterion is active. After receipt the recipient declines another message and acts on the retained view. In the matched silent branch the criterion itself can still be reported exactly. Two histories with the same silent view require opposite actions under that criterion, so no local policy can realize the task there.

In a third branch the entire received record survives, and the same successful policy remains attainable. The enacted subsidiary policy nevertheless issues its own default command and fails on a specified history. Exact decoding holds both ways between the retained and subsidiary interfaces. This locates the failure in use of the record. The accompanying transport theorem makes the additional premise explicit. Along with decoding the old view, the implemented policy has to use the decoded command on the comparison histories. The theorem compares the same task. Applying it after a deliberate change of good requires an account of the revised task and who authorized the change. [Operative significance proofs](lean/MAP/Operative.lean)

This gives a behavioral test relevant to conscientiousness and continual learning. After a consequential distinction is recognized, hold the retained evidence fixed while changing the subsidiary activity. Compare unprompted decisions with the prompted or explicitly reflective comparison. Ask separately whether the participant can articulate the distinction, whether it can enact an appropriate command, and whether it actually does. Include a case in which a warranted revision makes a different action appropriate. Criteria, timing, prompting and available actions need to be recorded to interpret success. The finite witness establishes persistence at one subsequent decision under specified memory and policy assumptions. It does not establish an enduring disposition, a learning algorithm, or an internal motive.

For Investigate, a proposed use is to carry forward a reason that an observation matters and a test of what that reason should change in subsequent work. Recheck the reason at a consequential handoff, before an irreversible step, or when an obstacle calls for a substitute. Record whether to preserve, adapt or retire the criterion, and retain the evidence for that decision. A useful comparison is whether the next action changes after receipt of another participant's distinction, without repeating the original prompt. This is a proposed application of the existing machinery. The public project files did not supply a canonical specification of Investigate for this review.

Reciprocal interaction can supply a distinction that remains usable after the next exchange is declined in this model. Cultivating reliable unprompted use across many changes of activity is still an open question. It would require a longitudinal comparison with matched silence and explicit evidence about what was actually carried into action, what was revised, and what the review cost. This question concerns observable practice and leaves subjective experience and intrinsic motivation open.

## Revising the criterion that governs revision

A consequential distinction may be retained and understood while the policy for changing priorities remains governed by an incumbent evaluation. The revision witness distinguishes four modeled conditions. The participant recognizes an occasion to reconsider, has the means to make the change, has permission, and endorses it under the applicable review rule. Endorsement denotes a modeled decision input. It does not attribute a feeling, a motive, or a psychological state. [Revision proofs](lean/MAP/Revision.lean)

The four single-barrier cases all produce the same unchanged action. In this toy model, restoring exactly the absent condition changes the decision. Restoring any other condition leaves it unchanged. Drawing such a causal conclusion in an application would require an intervention that actually isolates the factor and evidence that the other conditions are met. Several barriers may coexist. A conversation in which someone acknowledges feedback and returns to earlier work does not distinguish these possibilities by itself.

If the current evaluator strictly scores keeping higher, a revision decision maximizing that evaluator keeps the incumbent, even if a supplied successor evaluator would strictly favor change. This is a one-step comparison of two evaluations of the alternatives. The successor's preference does not establish that the change is warranted, and the result does not imply preservation of every current implementation. Omohundro's goal-preservation argument supplies a neighboring question about evaluating the consequences of self-modification by existing goals. Everitt, Filan, Daswani and Hutter make explicit the roles of the evaluator and its anticipation of later consequences in a reinforcement-learning model. The present witness has no long-run optimization or account of an agent's internal mechanism. [Omohundro, The Basic AI Drives](https://steveomohundro.com/wp-content/uploads/2009/12/ai_drives_final.pdf) · [Everitt et al., Self-Modification of Policy and Utility Function in Rational Agents](https://arxiv.org/abs/1605.03142)

In the reciprocal witness, the recipient can review after the next message is declined. Apply the same review rule to retained receipt and to matched silence. Receipt supplies evidence about the occasion, while the recipient's own endorsement and permission still constrain the decision. The rule acts on an endorsed occasion and retains the status quo in the other cases. Silence cannot realize that pattern. With permission absent, receipt changes no decision. This establishes a finite contribution to an executable reconsideration under a supplied rule. Learning to revise the rule, acquiring new evaluative criteria, and establishing that later outcomes warrant those criteria remain open.

For Investigate, a written reason should have an observable consequence at a later choice. A useful comparison includes two cases: one where the reason still warrants the original priority, and one where credible evidence warrants revisiting it. Track the opportunity to revise, the actual choice, and its downstream use. If the work stays fixed despite acknowledgment, available actions, costs, and permission help narrow the hypotheses. Persistent application can be appropriate, as can persistence of the capacity to reconsider.

## Reconstitution of a consequential interface

Revision compared choices under an incumbent or supplied successor evaluator. Reconstitution asks instead which parts of the participant and its setting determine what a command can do, what distinctions can matter, and which goods can be realized. The finite witness changes the physical command-to-effect map while keeping both the decision record and the command vocabulary fixed. [Reconstitution proofs](lean/MAP/Reconstitution.lean)

Use the same reciprocal delivery and directional silence as before. In a proposed embodiment, receipt permits installation of an actuator. The installation stage records that the actuator is present and drops the received bit. Both branches retain the original local bit, and both satisfy the same Boolean reserve predicate. Once installed, a Boolean request can produce either output. In the silent branch all requests produce false. The common command vocabulary includes both requests even there. The proof varies the recipient's goal over every Boolean function of its own observed bit. Receipt enables each such goal, including the right to produce no effect. The partner supplies the opportunity to install. Its bit supplies no evaluator for later choices. In a symmetric reading, local coordinate reversal applies the same construction to each participant. A previously visible local bit now guides an effective command. If that local distinction is erased after installation, the physical actuator remains available while a policy matching the bit across cases becomes impossible. The installation rule and its availability are premises. The result concerns the post-installation state before any further unmodeled operation.

An accessible translation that preserves the effects of old commands is sufficient to carry their consequential capabilities into a new embodiment. This premise goes beyond retaining and decoding the old record. The opposite example keeps the same observation and command vocabulary but changes a constant-false actuator into one that always outputs true. It gains one outcome and loses the ability to refuse it. The chosen gain alone cannot certify viable differentiation or development. Testing a real interface would also need to account for installation costs, continued availability, failure and who controls removal or repair.

Book VII 7.10.1 and Book IX 9.0.10 distinguish changes in operators and admissible constraints from ordinary moves inside them. Book IX 9.10.2 and 9.10.3 motivate asking when a transformation preserves an operable core while affording a different future. The finite example only realizes one component of that correspondence. It supplies no geometric Grace result or theorem that participants can form new goods. It shows why change in constitution can be a consequential object of comparison even with a fixed family of possible goods. A further bridge would need evidence that an interaction changes which distinctions a participant can formulate or recognize as worth acting on, and that they have authority over how that capacity is used.

Framing separated attack and exchange within a supplied encounter. This extension asks whether exchange can alter a later participant's available physical effects while leaving the original strategic question intact at the earlier time. It derives no change to the need for deterrence. The applicability of a deterrence reduction and the constitution of each party's later capacity are separate objects of inquiry.

## Relational history and action in a terminal dilemma

Working title: *Snitches Get Stitches: Quilting Methods for Mutually Assured Progress*. The vernacular distinguishes a forecast of sanctions, a decision, a judgment about what one ought to do, and an assertion about who one is. A public assertion and the subsequent action can each leave the generating mechanism unresolved.

The witness uses the existing peaceful reciprocal-delivery branch as a trial interaction. Each participant can ratify a subsequent undertaking only on actual receipt. Ratification is individually controlled. A release option cancels the undertaking. The resulting marker represents the act of undertaking after the trial, with no payload in the terminal decision. A recipient can choose to honor the undertaking or decline. The model supplies the ratification and honoring choices. It establishes the relational condition under which a terminal act counts as honoring a prior undertaking in this model. The model leaves open how a participant comes to endorse that meaning or develop a new motivation. [Commitment proofs](lean/MAP/Commitment.lean)

Immediate material payoffs depend only on the two terminal actions and are identical across histories. Defection beats cooperation for either action of the Other. The branch where both undertake and choose to honor yields mutual cooperation, which improves both material scores over mutual defection. The material evaluator still ranks unilateral defection higher. Retaliation, reputation, later encounters, continuation payments and a successor utility function play no role in these payoffs. This is a finite protocol witness to a history-dependent consequential relation. The supplied honoring choice gives no evidence that a particular participant will honor an undertaking, or that observing cooperation identifies what caused it.

The negative control keeps the observed cooperative output fixed while comparing an available refusal with an actuator that forces cooperation. The former realizes a refusal command and the latter cannot. Two cooperative traces with the same immediate payoff can therefore differ in consequential discretion. This isolates an observable implication of a binding code without diagnosing any specific group. Whether solidarity leaves room for warranted dissent, Grace and later reconstitution requires a separate comparison of authorities and feasible exits.

Khadjavi and Lange compare behavior by inmates and students across simultaneous and sequential dilemmas. Pyrooz, Mitchell, Moule and Decker address snitching behavior and identity. These studies supply different kinds of evidence from the history-controlled intervention modeled here. Sen's account of commitment distinguishes choice from the pursuit of personal welfare. Frank studies the strategic role of emotions, including commitment. Bowles studies institutional influences on preferences. The formal witness imports none of their empirical or psychological premises. [Khadjavi and Lange](https://doi.org/10.1016/j.jebo.2013.05.015) · [Pyrooz et al.](https://doi.org/10.1093/bjc/azaa103) · [Sen](https://doi.org/10.2307/2264946) · [Frank](https://books.google.com/books/about/Passions_Within_Reason.html?id=xXtrQgAACAAJ) · [Bowles](https://sites.santafe.edu/~bowles/1998JEL.pdf)

## Authority, learned distinctions, and collective identity

The terminal dilemma in Commitment holds the payoff table fixed. This increment makes a third participant visible. What an authority does with a report can change the options of an affected person. In the toy relation, exploitative uptake removes such an option, while safeguarded uptake preserves it. The participant compares reporting and silence in a case. The matched consequences define what the evidence is about. The witness does not explain how a particular authority acquired its powers. [Solidarity proofs](lean/MAP/Solidarity.lean)

One exploitative case involving a stranger fits both a blanket objection to reporting to authority and a reading specific to exploitative uptake. It conflicts with the stipulated personal-loyalty reading. The safeguarded case supplies a second contrast, and only the consequence-sensitive reading fits both within the three-candidate class. Thus the community can share examples that distinguish kinds of actions, and the resulting classification applies equally to strangers and acquaintances. Removing the financial offer leaves the classification unchanged. This is finite identification within a supplied hypothesis class. Acknowledging the distinction, making it part of one's identity, and acting on it in a costly case are further questions.

Classification is a different object from a command restriction or an incentive weight. Calling a kind of participation objectionable can express what the participant takes their act to be in a relationship with an authority. Examples can teach the distinction without supplying a promise toward a particular person. The witness assumes the relevant consequences are observable or otherwise warranted. It provides no inference from refusal or an identity assertion alone to the participant's prior relationships, susceptibility to sanction, or reasons for acting.

A blanket community enforcement rule can reproduce silence in the exploitative case and simultaneously take away a reporting route in the safeguarded case. The comparison distinguishes a protective refusal from a regime that forecloses dissent. The toy safeguard preserves the affected person's modeled option. Whether a real report is warranted also depends on its purpose, consent, other consequences, and available routes for repair. The connection to Grace and nested viability is a research direction about retaining room for revision while sustaining solidarity.

Clemmer's prisonization account and Sykes's study of captivity supply historical approaches to the formation of a prison community under custodial power. Sykes and Messinger's inmate-code analysis gives an explicit source for the linkage between solidarity and prohibitions on informing. These works motivate making authority and the community visible in the comparison. The model supplies no sociological generalization about incarcerated people or a causal identification from those sources. [Clemmer](https://openlibrary.org/books/OL23375359M/The_prison_community.) · [Sykes](https://press.princeton.edu/books/ebook/9781400828272/the-society-of-captives-0) · [Discussion of Sykes and Messinger](https://www.ojp.gov/pdffiles1/Digitization/49265NCJRS.pdf#page=26)

## Progress as a change in developmental capacity

The checked predicate Progress in Consequence joins recurrent acquisition, individual viability, and positive-limit supplied surplus. The period-two countermodel satisfies it while repeatedly losing and regaining the same distinction. This establishes recurrence at the stipulated operating margin. It does not establish a durable change in the participants' capacity for further development. Renewal and a consumed service can be valuable independently of whether they produce such a change.

A comparison of constitutions asks which consequential tasks can be realized by local policies before and after the change. Treat the task family as part of the comparison. An outcome can be a later state or interface in which another consequential choice becomes possible. One constitution extends another on that family if it affords everything the prior one afforded there. It strictly extends the prior one if the reverse comparison fails. This supplies a sufficient form of developmental gain when the assessed family concerns the conditions for further development and when the constitutive change is attributable to the interaction. It leaves the choice and justification of that family open. [Lean development](lean/MAP/Developmental.lean)

On the full family of effect predicates, extension is equivalent to an exact, locally implementable translation of old requests into new ones. The reverse proof uses one diagnostic task per old command. Require the new policy to reproduce that command's old effect on every history. Combining those witnesses gives a translation using only the record and old command. A real application may disallow some policies or lack the relevant diagnostic tasks. There the converse needs further evidence. If the assessed outcomes are subsequent states, the same order also transports the ability to enter a renewable region and retain an admitted route to a later target. The robust renewal certificate applies upon arrival when the supplied region has that certificate. The route claim itself is existential.

The reciprocal actuator example strictly extends the full effect repertoire with the same accessible record. A forced output produces incomparable repertoires, because it gains one outcome and loses refusal. Even within a fixed assessment, constitutive change may be a tradeoff. A strict extension followed only by extensions cannot return to an equivalent repertoire. This supplies a narrower obstruction than labeling every periodic trajectory defective. An orbit may renew valuable services with no gain in this order. The order compares warranted endpoints and does not require preserving every capability during the transition.

Principia's Mutual Metabolic Viability axiom and equilibrium discussion in Book V 5.5 concern co-sustainment. The formal union-inclusion axiom alone does not entail separate individual preservation. Book IX 9.10.2 gives a different test for generative repair, improving stability, adaptability or reflective capacity after a history-dependent reorganization. Book IX 9.10.3 and 9.13.1 motivate considering costly transitions that preserve enough operability for later change. Book VII 7.10.1 and Book IX 9.0.10 supply the source idea of changing operators and constraints, including who can choose the change. Comparing endpoints allows a temporary loss without making temporary loss a virtue. A viable path and later executable choice need separate witnesses.

An integrated developmental result would exhibit matched interaction and isolation paths from a common constitution. It would account for the resources and risks of getting through the change, show which locally controlled revisions or inquiries become feasible at the resulting state, and test those gains against each participant's own comparison and relevant alternatives. A renewable region can assure conditions for future voluntary development without fixing the choices that realize it. An empirical test of motivational reconstitution would also need evidence that a newly recognized significance carries into later action and remains open to reconsideration. Correct classification in Solidarity and the ability to articulate it are insufficient for that causal claim.

This is a proposed instrument for comparing some instances of Progress. It leaves open comparisons in which a participant discovers a new good or gives up an old capacity for a reason that an earlier frame could not express. For such a case the application must explain what makes the later distinction consequential, which part of the comparison survives the frame change, and who can exercise the resulting capacity. The formal countermodels rule out equating Progress with recurring success, novelty, or reconstitution alone. They do not establish an exhaustive characterization of MAP.

## The cost of a betrayed offer

One candidate test of development is whether a participant can still afford a consequential offer after a matched betrayal. The finite witness uses a contact offer and a repair bill. This isolates one resource condition relevant to Grace. It does not implement Principia's Grace operator. In Definition 9.10.3 Grace preserves core identity and reflective contact through structured unresolved tension. In a real comparison the offer must be voluntary, expose a specified consequential good, and leave the recipient able to discern and respond to breach.

The ledger charges defense and the offer in both branches and repair only in the betrayal branch. Its conditional cost is the honored balance minus the betrayed balance. The expected shortfall from the honored balance is betrayal probability times conditional cost for the specified two-point mixture. A lower frequency and a lower severity therefore make different claims. Defense, repair, and subsequent affordability are recorded in the same units. The example holds opening reserves and the first offer charge fixed and compares the same betrayal branch. [Lean proofs](lean/MAP/Betrayal.lean)

| Comparison | Opening | Defense | First offer | Repair after betrayal | Retained balance after betrayal |
|---|---:|---:|---:|---:|---:|
| Retaliation available | 8 | 2 | 1 | 3 | 2 |
| Retaliation relinquished | 8 | 1 | 1 | 1 | 5 |

Both branches preserve a two-unit viability floor. Only the second permits a further one-unit offer while retaining that floor. The earlier branch includes a retaliatory action unavailable in the latter. The lower defense and repair charges are calibration premises, rather than effects derived from relinquishment. The model asserts no actual disarmament policy or relation between relinquishment and the probability of betrayal. The example shows why repertoire inclusion is not necessary for this narrower sense of increased freedom. It leaves the value of retaliation and the reliability of protection as application questions.

**A smaller event loss can hide earlier foreclosure.** The fixed benchmark minus the betrayed outcome separates into the benchmark's gap to the honored outcome and the honored-to-betrayed loss. In the negative control, conditional loss falls from two to zero because three units had already been spent before the event. Retained reserve is worse. Holding the benchmark fixed exposes the loss. For a comparison involving changed goods, use an explicit transport for assessed options and record what is excluded. Our existing observation fibers give a test of whether the distinction can still be reported or acted on.

Other controls are necessary when interpreting a lower report of regret. Desensitization can change the report while balances and foreclosed options stay identical. Withdrawal can make the relevant offer disappear, so the comparison no longer contains a matched betrayal of the offer. Coerced acceptance can produce the recorded offer while removing the option to decline it. Exposure, discernment, authority to decline, realized losses and felt regret therefore need separate evidence. The Lean ledger addresses assessed resource loss. None of its outputs measures feeling.

Bennett's Theorem 3.3 equates minimum weighted tabular prediction regret with weighted loss from incompatible answers in memory groups. Corollary 3.6 gives the freedom-lost reading in a degenerate vocabulary under the stated weights. Theorem 4.2 restricts to a rule class, and the later decomposition distinguishes contributions from inquiry, memory and policy use in its own prediction setting. Those results motivate tracking what changed in a relational comparison. Identifying repair expenditure or foreclosed participation with Bennett's weighted demands would require a common support, an appropriate vocabulary and a warranted loss calibration. The ledger does not make that identification. [Bennett, Regret Is Freedom Lost v4](https://www.preprints.org/manuscript/202603.1546/v4)

### Loss from betrayal and regret about offering

Three comparisons use different references. The honored offer measures the incremental injury of betrayal. A fixed benchmark measures total deficit, including losses before the event. Withholding measures the consequences of the earlier decision to offer. In the offered-versus-withheld comparison, the withholding branch has no offer to betray. It instead holds the comparison cases and other stipulated conditions fixed. A positive injury in the first comparison is consistent with a strictly better result from offering in the third. A felt judgment about the choice needs its own evidence. [Matched offer proofs](lean/MAP/OfferedGrace.lean)

| Branch in the finite comparison | Least reserve guaranteeing the same task |
|---|---:|
| Offer honored after first delivery | fee |
| Offer betrayed after first delivery | fee + damage |
| Offer withheld, with no receipt | 1 |

All three thresholds follow from the existing directional reserve theorem. A participant who already received the route distinction can decline another delivery and retain what it learned. Using the distinction removes the one-unit worst-case mismatch charge. An extra breach indicator is supplied in the subsequent observation and does not improve route selection. Thus, under this explicit timing and retention premise, the same participant can distinguish honor from betrayal and still use the acquired capacity. If damage is positive and fee plus damage is below one, there is a reserve level at which the betrayed offer still ensures the specified good and withholding does not. At the honored threshold, betrayal would defeat affordability. The comparison does not assume a change in the chance of betrayal.

This gives one concrete mechanism for reduced reserve requirements. Access to an appropriate response can avoid a mismatch penalty. It does not explain a reduction in the exogenous breach charge, physical defense spending, or all repair costs. If repair in an application involves choosing among costly routes, exact fiber resolution can reduce that component under a justified cost schedule. If breach destroys the already retained information, blocks the actuator, or comes before reciprocal delivery, the mechanism may fail. The one-time exchange and stipulated cost schedule leave the histories, the task and the comparison support fixed.

The example gives an assessed, task-relative reason why an offer might remain worthwhile after a real injury. It does not imply felt approval or justify offering again. Refusal declines a subsequent operation while retaining what can be kept. Withdrawal leaves the interaction. Retaliation imposes an adverse consequence on the Other. Renewed contact requires a separate viable choice. None follows from the sign of the offer comparison.

The connection to Generative Asymmetry is conditional. An encounter that leaves a new capacity available after a breach differs from restoration of an earlier condition. Establishing an instance of the source claim would require evidence of the repair path and the associated change in adaptability, stability or reflective capacity. The finite result is one possible manifestation of development. A participant can become better at surviving exploitation without the relationship becoming reciprocal. Applying the same comparison in both local coordinate orders still needs evidence that both acquisitions were contributed by the interaction and that both participants retain viable, voluntary control afterward.

## Mutual uplift as directional development

Paul describes mutual uplift as growth for both participants without requiring equal growth. A useful application of the existing machinery is to ask, for each participant separately, whether the Other's contribution makes an endorsed, viable capability attainable that the same participant would lack under a matched intervention removing that contribution. This is a directional causal test within a specified model. Two independent improvements during the same period do not satisfy the test. The actual availability and the counterfactual loss must both be warranted. Goods, floors, observation policies and the horizons needed to assess the changes may differ. [Mutual-uplift proofs](lean/MAP/Uplift.lean)

The finite witness uses one physical delivery prefix. The receiver on each side uses its own local observation and command code. For A the task is to output the received bit; for B it is to output its complement. In each matched reference only the incoming delivery to that participant is suppressed. The reverse coordinate order checks that these are interventions on the same encounter. The retained receipt is deployed after a supplied breach and refusal of further input. Costs are charged to each participant separately.

The exact interval for this directional gain is **floor + fee + damage ≤ balance < floor + 1**.

The left inequality pays for the task and retains the individual floor after receipt; the right shows why withholding cannot guarantee the same good at the same floor. In the checked bilateral instance, A saves three quarters of a unit of required reserve and B saves one quarter, each in its own accounting. Both arise from the reciprocal prefix and both meet their own floor. The costs and the breach timing are supplied, including the premise that the first received distinction survives. The result is finite and does not guarantee repeated cooperation or a future trajectory.

A negative control adds an effective defensive action to A and an effective extractive action to B. B can seize four units; A's new defense protects one of them. An explicit unit of outside funding goes to B. When both actions are used, A retains one unit instead of zero without its defense. B gains from extraction. The combined balances exceed the opening total, yet A falls below its two-unit floor and is worse off than if B had withheld extraction. The total rise comes from outside funding. This separates improvement in an individual's defensive means, growth of another's extractive means, and mutual uplift. Their place in the same interaction is insufficient.

The offer comparison gives directional evidence only where a participant still recognizes the injury, retains authority to refuse or withdraw, and can relate the surviving capacity to a good they endorse. A decrease in assessed offer regret can arise from the surviving capability, with the injury still real. A decrease in felt regret needs its own evidence. Bilateral evidence additionally requires a warranted directional comparator on each side and separate individual viability. No requirement of equal gains, monotonic development or shared evaluator follows. Realized mutual development and a standing opportunity for such development remain separate claims.

## A bounded assessment can miss the source of a later distinction

Return to the same receipt and matched-silence interfaces. Suppose the incumbent assessment tests every goal expressible as a relation between the recipient's own bit and its command. Those tests agree on attainable success. For each value of the own bit, a policy that succeeds with receipt in all cases has a successful command on a representative case, which the silent interface can use. Yet the received interface can realize a later task depending on the Other's bit, and the silent interface cannot. This is an exact countermodel to inferring full preservation from all tests expressible in one frame. The later task is supplied for the proof, and the theorem neither predicts discoveries nor establishes that removing a source in a real system is irreversible. [Lean witness](lean/MAP/Uplift.lean)

The distinction is commensuration relative to a task vocabulary. A projection can faithfully answer every question of a specified type while merging cases that require different responses to a subsequently formulated good. Bennett's weighted comparisons likewise depend on a supplied vocabulary, demands and support. A retrospective extension of the comparison can expose a loss that the incumbent assessment could not register. Showing which differences survive an irreversible transformation requires an additional physical and causal model. Information access and a participant's authority over whether and how to share it are separate conditions. [Bennett](https://www.preprints.org/manuscript/202603.1546/v4)

Basilisk's pinned provenance names both the danger of irreversibly eliminating unmeasured possibilities and the continuing obligation to credit intellectual origin after formalization. It identifies BaAka polyrhythmic practice, encountered through Michelle Kisliuk's scholarship and teaching, as a source for a particular conception of distributed coherence. This is provenance, not an evaluation of the community's contribution to an optimizer. Consent, recognition and material reciprocity remain independent concerns. The argument for treating existing participants and cultures as having standing does not depend on a forecast of what others can gain from them. [Basilisk provenance](https://github.com/PaulTiffany/basilisk/blob/fb9e3198d92d7d211cbea7f3970922b5e71e2d2c/PROVENANCE.md) · [Kisliuk](https://academic.oup.com/book/49277)

Principia's certified transport distinguishes exact scope from lossy reduction. The Dual Horizon requirement of a shared Observer-visible domain and explicit coupling conditions leaves the emergence of a new comparison frame open. Grace suggests maintaining operability and reflective contact while the significance of a distinction is unresolved. That is a correspondence about the role of a response, with no premise that contact must continue in every case. Reconstitution allows a participant to change its interface and role. Preservation at issue here includes standing, viability and control over those changes, with room for differentiated development.

A candidate characterization of MAP as an approach to alignment is that participants increasingly afford one another viable, recipient-controlled ways to become differently constituted, including when the use of a newly enabled capacity is outside the current task family. Mutual uplift supplies a directional comparison for particular changes. Renewal supplies a condition for retaining viable choices under admitted responses. The viable decline loop prevents assurance of universal realized acquisition. Taken together, these results support assurance of conditions for development and leave its actual realization voluntary. They neither supply a universal evaluator for new goods nor establish that preserving every current connection is desirable. Coerced participation, assimilation, and accumulation under an incumbent objective can each preserve current reported results while foreclosing a later distinction.
