# Roadmap: regularized optimal transport

**Summary.** Regularized optimal transport replaces the Kantorovich problem by
`inf_π ∫ c dπ + ε ∫ h(dπ/dP) dP` over couplings `π` of two probability measures `μ` and `ν` that are
absolutely continuous with respect to a reference probability measure `P` on `X × Y` (usually
`μ ⊗ ν`), where `ε > 0` and `h : [0, ∞) → ℝ` is convex, continuous and superlinear
(`h(t)/t → ∞`) with `h(1) = 0`. No sign condition is imposed on `h`: the penalty
`∫ h(dπ/dP) dP` is nonnegative by Jensen's inequality, because `π` and `P` are probability
measures. The cost `c` may change sign and may take the value `+∞`: it is required only to be
bounded below by `a(x) + b(y)` with `a ∈ L¹(μ)` and `b ∈ L¹(ν)`, which covers `c(x, y) = −x · y`
for marginals of finite second moment.
Relative entropy, `h(t) = t log t − t + 1` or equally `h(t) = t log t`, gives entropic transport;
the quadratic function `h(t) = (t − 1)²/2` gives quadratically regularized transport, whose
optimal couplings are sparse;
the power functions `h(t) = (t^p − 1 − p(t − 1))/(p(p − 1))`, `p > 1`, give `L^p` (Tsallis)
regularization. This roadmap develops the theory that holds for every such `h`, with the
hypotheses on `h` that each theorem actually uses.

The headline theorems are these.

- *Existence and uniqueness.* On Polish spaces, for a lower semicontinuous cost bounded below by
  integrable split terms and any Borel probability reference `P`, an optimal coupling exists. If `h` is
  strictly convex and the value is finite, it is unique.
- *Duality.* On measurable spaces, with `P = μ ⊗ ν`, a bounded measurable cost, `ε > 0` and `h`
  strictly convex and differentiable on `(0, ∞)`, the regularized cost equals
  `sup_{f, g} ∫ f dμ + ∫ g dν − ε ∫ h*((f ⊕ g − c)/ε) d(μ ⊗ ν)`, with `h*` the convex conjugate of
  `h`. The supremum is attained by bounded potentials, and the optimal coupling has density
  `(h*)'((f ⊕ g − c)/ε)` with respect to `μ ⊗ ν`. The potentials are unique up to one additive
  constant when `ε (h'(1) − h'(0))` exceeds twice the oscillation of the cost in one variable, in
  particular when `h'(0) = −∞`, and when the cost is continuous and one marginal has connected
  support; but not in general: for quadratic regularization of a two-point problem they form a
  nondegenerate interval.
- *Generalized Sinkhorn.* Alternating the `(c, ε, h)`-transforms, the analogue of the `c`-transform,
  produces measures of the form `(h*)'((φ ⊕ ψ − c)/ε) · (μ ⊗ ν)`, each with one marginal exact, that
  converge to the optimal coupling, under the same hypotheses.
- *Small regularization.* As `ε ↓ 0` the regularized cost decreases to the transport cost for
  continuous costs dominated by integrable split terms (costs of polynomial growth with marginals
  of the matching moment, and `−x · y` with finite second moments), and for costs that are
  uniformly close to constants on the cells of finite partitions. In both cases every coupling is a
  weak limit of couplings of finite penalty with converging costs, so every limit of optimal
  couplings is an optimal transport plan. When some optimal plan has finite penalty, the optimal
  couplings converge in total variation to the unique optimal plan of least penalty and the cost
  converges at rate `O(ε)`; the rate `O(ε)` holds exactly when such a plan exists.
- *Quadratic regularization.* For `h(t) = t²/2` up to an affine term, a cost in `L²(P)` bounded
  below by integrable split terms, and a product reference `P = μ̃ ⊗ ν̃` comparable to the
  marginals, strong duality holds and potentials exist, with no boundedness of the cost.

The roadmap builds on OptimalTransport, whose couplings, transport cost with its signed interface,
compactness of coupling sets, lower semicontinuity of the cost functional, dual value, and
Γ-convergence it consumes, and whose entropic theory it generalizes: the entropic transport cost
and its dual value are the case of relative entropy of the objects here, while everything that
depends on the exponential form of the entropic optimizer stays in OptimalTransport. The convex
analysis it needs is one-dimensional and is built here, with one exception: the duality theorem
for general product references uses Tau Ceti's Fenchel–Rockafellar theorem. Mathlib supplies the
Kullback–Leibler divergence, written as an integral of `t log t − t + 1` of the density.

Layer 0 builds penalty functions, their conjugates, and the penalty functional
`π ↦ ∫ h(dπ/dP) dP` with its variational formula, lower semicontinuity and behaviour under images.
Layer 1 defines the regularized problem and proves existence, uniqueness and stability. Layer 2
proves duality and studies the potentials. Layer 3 specializes to finite spaces. Layer 4 is the
generalized Sinkhorn algorithm. Layer 5 is the small-regularization limit. Layer 6 is quadratic
regularization with unbounded costs. Layer 7 reduces regularized transport on path space to the
static problem.

## How to read the build

The layers are numbered in dependency order. Layers 0 and 1 are the common foundation. Layers 2,
5 and 7 need only Layers 0 and 1 and can proceed in parallel, as can §3.1 and §3.4. §3.2 is a
combinatorial lemma that needs only Mathlib. §3.3 and Layer 4 need Layer 2. Layer 6 needs Layers 0
and 1 and, for its last section, §3.2. A section is complete only when its definitions carry the
basic API it describes. Claims should take one section, or one definition with its API.

## Conventions

### The generality contract

1. **All measures are probability measures, and the reference is explicit.** The marginals `μ`,
   `ν`, the couplings `π` and the reference `P` are probability measures in every definition and
   theorem, as are the measures of Layers 0 and 7; measures of other masses are outside the
   roadmap (Scope and ownership). The regularized cost takes the reference `P`, a probability
   measure on `X × Y`, as an argument. Results that need `P = μ ⊗ ν` say so. For relative entropy, replacing
   `μ ⊗ ν` by another product reference `μ̃ ⊗ ν̃` with `μ ∼ μ̃`, `ν ∼ ν̃`, `klDiv μ μ̃ < ∞` and
   `klDiv ν ν̃ < ∞` does not change the optimal coupling; for other `h` it does (Check of §1.1), so
   no theorem here identifies two references.
2. **The penalty is superlinear throughout.** Every coupling of finite penalty is absolutely
   continuous with respect to `P`, so no singular part enters any definition. Penalties of linear
   growth (Hellinger, total variation) are outside the roadmap (Scope and ownership).
3. **Further hypotheses on `h` are stated per theorem.** Besides superlinearity, the properties used
   are *strict convexity* on `[0, ∞)` and *differentiability* on `(0, ∞)`. A *regular* penalty
   function, in this README, is a superlinear one with both; the Lean statements carry the
   hypotheses separately and no bundled predicate is introduced. Existence (§1.3) uses only
   superlinearity; uniqueness (§1.2), the cost derivative (§3.4) and the selection theorem (§5.4)
   add strict convexity; the transform (§2.2), duality for bounded costs (§2.3), uniqueness of
   potentials (§2.4) and the Sinkhorn theorem (§4.2) use regularity.
4. **Costs are extended-real and bounded below by integrable split terms.** The cost is a function
   `c : X × Y → EReal` together with a lower bound `lb : TauCeti.IntegrableSplitLowerBound c μ ν`:
   real functions `lb.fst` on `X` and `lb.snd` on `Y`, integrable for `μ` and `ν`, with
   `lb.fst x + lb.snd y ≤ c (x, y)` for all `x`, `y`. This is the signed interface of
   OptimalTransport §1.1, and this roadmap defines no cost integral of its own; it proves, in
   §§1.1 and 1.3, the lemmas about that interface which it uses and the library lacks. The cost of a
   coupling `π` is Tau Ceti's `TauCeti.planCostBddBelow` (Pinned conventions), written `∫ c dπ`,
   with values in `(−∞, ∞]`; no value or statement depends on the choice of `lb` (§1.1). A real
   cost enters through the coercion `ℝ → EReal`, and a cost `X × Y → ℝ≥0∞` through the coercion
   `ℝ≥0∞ → EReal`, with the lower bound `0`. The value `+∞` is allowed and encodes a constraint.
   The hypothesis holds for a cost bounded below by a constant, and for `c(x, y) = −x · y` on
   `ℝ^d` with marginals of finite second moment (`lb.fst = −|x|²/2`, `lb.snd = −|y|²/2`).
   Measurability or semicontinuity of the cost is a hypothesis of the theorems that use it.
   Duality (Layer 2) is stated for bounded measurable real costs, and Layer 6 for real costs in
   `L²(P)`.
5. **Polish spaces are the most general topological setting.** No theorem needs anything beyond
   a Polish space with its Borel σ-algebra (`[TopologicalSpace X] [PolishSpace X]
   [MeasurableSpace X] [BorelSpace X]`): lower semicontinuity, the weak topology on measures,
   existence, stability, the continuity and connected-support statements of duality, the Sinkhorn
   algorithm, the small-regularization limit and quadratic regularization are stated on Polish
   spaces. Results whose proofs use no topology are stated without it, which includes the Polish
   case: the definitions, the variational formula over bounded measurable functions, uniqueness
   of the optimal coupling, the elementary properties of the value, the transform, strong duality
   and dual attainment for bounded costs, finite-penalty recovery by partition cells, and the
   path-space reduction. The compact metric spaces of §2.5 and the finite types of Layer 3 are
   Polish. On Polish factors the Borel σ-algebra of `X × Y` is the product σ-algebra, so the weak
   topology on `ProbabilityMeasure (X × Y)` is available with no further condition.

### Pinned conventions

* **Penalty functions** are functions `h : ℝ → ℝ`, as Mathlib's `InformationTheory.klFun` is. A
  *penalty function* satisfies `ConvexOn ℝ (Set.Ici 0) h`, `ContinuousOn h (Set.Ici 0)` and
  `h 1 = 0`; it is *superlinear* when `Tendsto (fun t ↦ h t / t) atTop atTop`. Only the values on
  `[0, ∞)` matter. No sign condition is imposed: `t log t` is a penalty function, and it is
  negative on `(0, 1)`. Continuity is a condition only at `0`, since a convex function is
  continuous on `(0, ∞)`; without it `h` can jump up at `0` (for instance `h 0 = 5` above the limit
  `1` of `(t − 1)²` at `0⁺`), and then `h` is not lower semicontinuous and the penalty functional
  of §0.2 is not lower semicontinuous either.
* **A subgradient of `h` at `1`** is a real `a` with `a * (t − 1) ≤ h t` for all `t ≥ 0`. A penalty
  function has one, because `1` is an interior point of `[0, ∞)`. The subgradients form a compact
  interval, which is `{h'(1)}` when `h` is differentiable at `1`, and which contains `0` exactly
  when `h ≥ 0` on `[0, ∞)`.
* **The penalty functional** is
  `TauCeti.densityPenalty h π P = if π ≪ P then ∫⁻ z, ENNReal.ofReal (h (π.rnDeriv P z).toReal) ∂P − ∫⁻ z, ENNReal.ofReal (−h (π.rnDeriv P z).toReal) ∂P else ∞`
  in `ℝ≥0∞`, for probability measures `π` (penalized) and `P` (reference): the integral of the
  positive part of `h(dπ/dP)` minus the integral of its negative part, with the truncated
  subtraction of `ℝ≥0∞`. For probability measures and a penalty function the second integral is
  finite and at most the first, by Jensen's inequality (§0.2), so the subtraction is exact and
  the value is `∫ h(dπ/dP) dP ∈ [0, ∞]`. For `h ≥ 0` the second integral is `0` and the formula
  has the shape of Mathlib's `InformationTheory.klDiv_eq_lintegral_klFun`. The argument order is
  that of `klDiv π P`. For measures that are not probability measures the value is junk and no
  theorem uses it. For superlinear `h` it is the `f`-divergence of `h`; the roadmap uses no
  general `f`-divergence theory.
* **The conjugate** is `TauCeti.penaltyConj h s = ⨆ t : Set.Ici (0 : ℝ), s * t − h t`, written
  `h*(s) = sup_{t ≥ 0} (s t − h t)`, a real supremum. For superlinear `h` the family is bounded
  above, so the supremum is a genuine one (§0.1); otherwise the value is junk and no theorem uses
  it. Only nonnegative `t` enter: this is not the conjugate of `h` on all of `ℝ`.
  `TauCeti.penaltyConjDeriv h = deriv (penaltyConj h)`, written `(h*)'`.
* **The slope at zero** is
  `TauCeti.penaltyDerivZero h = ⨅ t : Set.Ioi (0 : ℝ), (((h t − h 0) / t : ℝ) : EReal)`, in `EReal`,
  written `h'(0)`: the infimum of the difference quotients of `h` at `0`. For a penalty function
  the quotients are nondecreasing in `t`, so `h'(0)` is their limit as `t ↓ 0`, the right
  derivative of `h` at `0`, with values in `[−∞, ∞)` (§0.1). It is defined directly because `0`
  is a boundary point of `[0, ∞)`, where Mathlib's lemmas on one-sided derivatives of convex
  functions do not apply, and because the value `−∞` occurs (`klFun`). An inequality `s ≤ h'(0)`
  for real `s` means `(s : EReal) ≤ penaltyDerivZero h`, and `ε (h'(1) − h'(0))`, for `h`
  differentiable at `1`, means `(ε : EReal) * (((deriv h 1 : ℝ) : EReal) − penaltyDerivZero h)`,
  which is `⊤` when `h'(0) = −∞`.
* **The cost of a coupling** is Tau Ceti's
  `TauCeti.planCostBddBelow π hπ lb = (∫⁻ z, lb.residual z ∂π : EReal) + (∫ x, lb.fst x ∂μ : ℝ) + (∫ y, lb.snd y ∂ν : ℝ)`,
  for `hπ : IsCoupling π μ ν` and `lb : IntegrableSplitLowerBound c μ ν`, where
  `lb.residual z = (c z − (lb.fst z.1 + lb.snd z.2 : ℝ)).toENNReal` is the nonnegative part of the
  cost above its lower bound. It is written `∫ c dπ` in this README. It is not the Bochner
  integral of the cost, which is `0` when the cost is not integrable.
* **The regularized cost** is
  `TauCeti.regularizedTransportCost h ε c μ ν P lb = ⨅ (π : Measure (X × Y)) (hπ : IsCoupling π μ ν), planCostBddBelow π hπ lb + ε * densityPenalty h π P`
  in `EReal`, with `ε : ℝ≥0`, `c : X × Y → EReal`, `P : Measure (X × Y)`, and the penalty coerced
  from `ℝ≥0∞`. The product `ε * densityPenalty h π P` is taken in `ℝ≥0∞` and coerced, so `ε`
  reaches `EReal` through `ℝ≥0∞`; every `(ε : EReal)` in this README, as in `ε (h'(1) − h'(0))`, means that
  coercion, so that simp lemmas meet one normal form. Its arguments are ordered as those of Tau Ceti's
  `TauCeti.entropicTransportCost c ε μ ν`, with the penalty function first, and the reference and
  the lower bound last, as in `TauCeti.transportCostBddBelow c μ ν lb`. Probability marginals
  always have a coupling, the product. At `ε = 0` the last term is `0` (`0 * ⊤ = 0` in `EReal`) and the value is
  `transportCostBddBelow c μ ν lb`, the *transport cost*, written `C₀`; for a cost
  `X × Y → ℝ≥0∞` it is the coercion of Tau Ceti's `TauCeti.transportCost c μ ν`.
* **Optimal couplings** are those satisfying the structure
  `TauCeti.IsRegularizedOptimal h ε c π μ ν P lb : Prop`, which extends `IsCoupling π μ ν` by the
  field
  `planCostBddBelow π toIsCoupling lb + ε * densityPenalty h π P = regularizedTransportCost h ε c μ ν P lb`,
  as `TauCeti.IsOptimalCoupling` extends `IsCoupling`. An *optimal plan* is an optimal coupling at
  `ε = 0`.
* **The dual value**, for `ε > 0`, superlinear `h`, bounded measurable real potentials `φ : X → ℝ`,
  `ψ : Y → ℝ` and a bounded measurable real cost `c : X × Y → ℝ`, is
  `TauCeti.regularizedDualValue h ε c μ ν φ ψ = kantorovichDualValue μ ν φ ψ − ε * ∫ z, penaltyConj h ((φ z.1 + ψ z.2 − c z) / ε) ∂(μ.prod ν)`.
  For `h = klFun` the conjugate is `s ↦ exp s − 1`, and for a nonnegative cost this is Tau Ceti's
  `TauCeti.entropicDualValue (ENNReal.ofReal ∘ c) ε μ ν φ ψ`, whose cost argument has values in
  `ℝ≥0∞` (§2.1). The dual constraint of OptimalTransport (`φ ⊕ ψ ≤ c`) has no
  counterpart: the penalty replaces it. At `ε = 0` the formula gives `∫ φ dμ + ∫ ψ dν` (in Lean
  `x / 0 = 0`), with no constraint at all; this value is junk. The bridge to `entropicDualValue`,
  gauge invariance and the dependence on almost-everywhere classes are stated for every `ε` and
  say nothing at `ε = 0` (Tau Ceti's `entropicDualValue` has the same junk value); every other
  statement about the dual value assumes `ε > 0`.
* **Potentials** are a pair `(φ, ψ)` attaining the dual supremum. Their gauge is
  `(φ + a, ψ − a)`, `a : ℝ`. "Unique potentials" means unique up to the gauge, `μ`- and
  `ν`-almost everywhere.
* **The named penalty functions** are Mathlib's `InformationTheory.klFun` (`t log t − t + 1`),
  `TauCeti.quadPenalty` (`(t − 1)²/2`) and `TauCeti.powPenalty p` for `1 < p`
  (`(t^p − 1 − p(t − 1))/(p(p − 1))` with the real power on `[0, ∞)`;
  `powPenalty 2 = quadPenalty` there). All three are nonnegative on `[0, ∞)`, so `0` is a
  subgradient of each at `1`. Layer 6 uses Nutz's normalization `t²/2`, which differs
  from `quadPenalty` by an affine term and gives the same optimal couplings (Layer 6).

## Layer 0: penalty functions and the penalty functional

### 0.1 Penalty functions and their conjugates

For a superlinear penalty function `h`, prove: the family `t ↦ s t − h t` on `[0, ∞)` is bounded
above, and the supremum defining `penaltyConj h s` is attained, as `s t − h t → −∞` when `t → ∞` and
`h` is continuous; `penaltyConj h` is convex, monotone and continuous; `penaltyConj h s ≥ s` and
`penaltyConj h s ≥ −h 0`; `penaltyConj h s = s` exactly when `s` is a subgradient of `h` at `1`
(Pinned conventions), so that `penaltyConj h 0 = 0` when `h ≥ 0` on `[0, ∞)`; and the
Fenchel–Young inequality
`s t ≤ h t + penaltyConj h s` for `t ≥ 0`, which is the definition of the supremum. For strictly
convex `h`, prove: the supremum defining `penaltyConj h s` is attained at a unique
`t*(s) ≥ 0`; `penaltyConj h` is differentiable on `ℝ` with `(h*)'(s) = t*(s)`; `(h*)'` is
continuous, monotone, nonnegative, tends to `0` at `−∞` and to `∞` at `∞`, and `(h*)'(s) = 1`
exactly when `s` is a subgradient of `h` at `1`, so that `(h*)'(h'(1)) = 1` when `h` is
differentiable at `1`;
equality holds in Fenchel–Young exactly when `t = (h*)'(s)`; and `(h*)'(s) = 0` exactly when
`s ≤ h'(0)` (Pinned conventions). Prove for `h'(0)`, for a penalty function `h`: the difference
quotients `(h t − h 0)/t` are nondecreasing in `t > 0`; `h'(0)` is their limit as `t ↓ 0`; and
when `h'(0) ≠ ⊥`, `h` has right derivative `h'(0)` at `0` (`HasDerivWithinAt` on
`Set.Ioi 0`), so that `h'(0)` is the coercion of `derivWithin h (Set.Ioi 0) 0` and not the junk
value `0` of `derivWithin`. If `h` is also differentiable on
`(0, ∞)`, prove that `(h*)'` is strictly increasing on `{s | 0 < (h*)'(s)}` and inverse there to
the derivative of `h`, in both directions: `h'((h*)'(s)) = s` when `(h*)'(s) > 0`, and
`(h*)'(h'(t)) = t` for `t > 0`. The proof is one-dimensional: for `s < s'` the maximizers satisfy
`t*(s) ≤ t*(s')` by the two optimality inequalities, the maximizer depends continuously on `s` by
uniqueness and compactness of the sets where `s t − h t` is near its supremum, and the difference
quotients of `penaltyConj h` at `s` are squeezed between `t*(s)` and `t*(s + δ)` (Rockafellar,
*Convex Analysis*, Theorem 26.3, for the general statement).

Define `TauCeti.quadPenalty` and `TauCeti.powPenalty p`, and prove that `klFun`, `quadPenalty` and
`powPenalty p` are regular penalty functions; for `klFun` all but superlinearity are Mathlib's
`InformationTheory.strictConvexOn_klFun`, `InformationTheory.continuous_klFun`,
`InformationTheory.klFun_one` and `InformationTheory.hasDerivAt_klFun`. Prove that all three are
nonnegative on `[0, ∞)`, which for `klFun` is Mathlib's `InformationTheory.klFun_nonneg`. Prove
their conjugates, the derivatives of the conjugates,
and their slopes at `0`:

* for `klFun`: `penaltyConj klFun s = exp s − 1`, `(h*)'(s) = exp s`, and `h'(0) = −∞`;
* for `quadPenalty`: `penaltyConj quadPenalty s = s + s²/2` for `s ≥ −1` and `−1/2` for `s ≤ −1`,
  `(h*)'(s) = max (1 + s) 0`, and `h'(0) = −1`;
* for `powPenalty p` with conjugate exponent `q = p/(p − 1)`:
  `penaltyConj (powPenalty p) s = ((max (1 + (p − 1) s) 0)^q − 1)/p`,
  `(h*)'(s) = (max (1 + (p − 1) s) 0)^(q − 1)`, and `h'(0) = −1/(p − 1)`.

*Needs:* Mathlib `ConvexOn`, `StrictConvexOn`, `ConvexOn.monotoneOn_rightDeriv`, `iSup` on `ℝ`,
`InformationTheory.klFun` and the `klFun` lemmas named above.

**Checks.**

* For `klFun` the maximizer of `s t − t log t + t − 1` is `t = exp s`, which is positive for every
  `s`. For `quadPenalty` the maximizer is `max (1 + s) 0`, which vanishes on
  `(−∞, −1] = (−∞, h'(0)]`: this is where sparsity comes from.
* `powPenalty 2 = quadPenalty` on `[0, ∞)`, and the formulas for `powPenalty 2` are those for
  `quadPenalty`.
* The supremum of `s t − (t − 1)²/2` over all of `ℝ` is `s + s²/2` for every `s`, which differs
  from `penaltyConj quadPenalty` for `s < −1`: the restriction to `t ≥ 0` matters.
* The convex function equal to `(t − 1)²` on `(0, ∞)` and to `5` at `0` is not a penalty function:
  it is not continuous at `0`. For `P` uniform on `[0, 1]`, the densities
  `ρ_n = 2(1 − 1/n) 1_{[0,1/2]} + (2/n) 1_{(1/2,1]}` converge in `L¹(P)` to `ρ = 2 · 1_{[0,1/2]}`, while
  `∫ h(ρ_n) dP = (1 − 2/n)²/2 + (1 − 2/n)²/2 → 1` and `∫ h(ρ) dP = h(2)/2 + h(0)/2 = 3`: the
  integral functional is not lower semicontinuous.
* `t log t` is a regular penalty function that is negative on `(0, 1)`. It is `klFun` plus
  `t − 1`; its conjugate is `s ↦ exp (s − 1)`, with derivative `exp (s − 1)`; and its subgradient
  at `1` is `1`, where the conjugate is `exp 0 = 1` and its derivative is `1`.
* For `p > 1`, `(t^p − 1)/(p − 1)` is a regular penalty function that is negative on `[0, 1)`. It
  is `p · powPenalty p` plus `(p/(p − 1))(t − 1)`; its conjugate is
  `((p − 1) s₊/p)^(p/(p − 1)) + 1/(p − 1)`, with derivative `((p − 1) s₊/p)^(1/(p − 1))`; and its
  subgradient at `1` is `p/(p − 1)`, where the conjugate is `p/(p − 1)` and its derivative is `1`.

### 0.2 The penalty functional

Define `TauCeti.densityPenalty h π P` (Pinned conventions) for measures on an arbitrary measurable
space. In this section `π` and `P` are probability measures and `h` is a penalty function. Prove
Jensen's inequality in the form the definition needs: for `π ≪ P` with density `ρ = dπ/dP` and a
subgradient `a` of `h` at `1`, `h(ρ) ≥ a(ρ − 1)` pointwise and `∫ (ρ − 1) dP = 0`, so the negative
part of `h(ρ)` is `P`-integrable and
`∫⁻ z, ENNReal.ofReal (−h (ρ z)) ∂P ≤ ∫⁻ z, ENNReal.ofReal (h (ρ z)) ∂P`. Deduce that the penalty is
finite exactly when `π ≪ P` and `h(dπ/dP)` is `P`-integrable, that then
`densityPenalty h π P = ENNReal.ofReal (∫ h(dπ/dP) dP)` with `0 ≤ ∫ h(dπ/dP) dP`, and that it is
`∞` when `π` is not absolutely continuous with respect to `P`. Prove: `densityPenalty h P P = 0`;
monotonicity in `h`, for any two functions with `h ≤ h'` on `[0, ∞)`; additivity in `h`, among
penalty functions; homogeneity under multiplication of `h` by a positive constant, which fails
for the constant `0` when `π` is not absolutely continuous with respect to `P`; for strictly
convex `h`,
`densityPenalty h π P = 0 ↔ π = P`; and, for strictly convex `h`, strict convexity of
`π ↦ densityPenalty h π P` on the convex set of probability measures at which it is finite, for
scalars in `ℝ≥0`, over which measures form a module. Prove
the bridge `densityPenalty klFun π P = klDiv π P`. Prove uniform integrability: for superlinear
`h` and `K < ∞`, the densities `dπ/dP` of the probability measures with
`densityPenalty h π P ≤ K` are uniformly integrable with respect to `P`, since
`∫_{ρ > R} ρ dP ≤ (K + h*(0)) sup_{t > R} t / h t` for large `R`, where
`h*(0) = −min_{t ≥ 0} h(t) ≥ 0` (de la Vallée-Poussin's criterion; used in §5.4).

*Needs:* §0.1; Mathlib `MeasureTheory.Measure.rnDeriv`, `MeasureTheory.Measure.AbsolutelyContinuous`,
`MeasureTheory.UnifIntegrable` and `InformationTheory.klDiv_eq_lintegral_klFun`.

**Checks.**

* For `P` uniform on `{0, 1}` and `π = δ₀`: `densityPenalty klFun π P = log 2`, and
  `densityPenalty quadPenalty π P = 1/2`, half the chi-squared divergence `1`.
* For `π = δ₀` and `P = δ₁` both penalties are `∞`, since `π` is not absolutely continuous with
  respect to `P`.
* For probability measures `π ≪ P`, `t log t` and `klFun` give the same penalty, `klDiv π P`: they
  differ by `t − 1`, and `∫ (dπ/dP − 1) dP = 0`. For `P` uniform on `{0, 1}` and
  `π = (3δ₀ + δ₁)/4` the density is `3/2` at `0` and `1/2` at `1`, where `t log t` is
  `(3/2) log (3/2) > 0` and `−(1/2) log 2 < 0`; the two integrals of the definition are
  `(3/4) log (3/2)` and `(1/4) log 2`, and the penalty is `(3/4) log 3 − log 2 > 0`.

### 0.3 The variational formula, lower semicontinuity and images

For probability measures `π`, `P` on a measurable space and superlinear `h`, prove, in `ℝ≥0∞`,
`densityPenalty h π P = ⨆ g, ENNReal.ofReal (∫ g dπ − ∫ penaltyConj h ∘ g dP)`, the supremum over
bounded measurable `g`; the term of a constant `g = a`, with `a` a subgradient of `h` at `1`, is
`a − h*(a) = 0` (§0.1), so the truncation at `0` changes nothing, and
this is the form of Tau Ceti's theorem for relative entropy named below (Liero–Mielke–Savaré,
Theorem 2.7, formula (2.44), p. 19: their entropy functional with
`F'_∞ = ∞` is `densityPenalty`, and their supremum over bounded Borel pairs with `ψ ≤ −h*(φ)`
reduces to the displayed form by taking `ψ = −h*(φ)`; their entropy functions are nonnegative,
and in the proof a penalty function that takes negative values is reduced to that case by
subtracting `a(t − 1)`, which for probability measures changes neither side of the formula). On a Polish space with its Borel
σ-algebra, prove that the supremum may be taken over bounded continuous `g` (their Remark 2.8,
p. 19, for completely regular spaces, which include Polish ones). Deduce joint convexity of
`(π, P) ↦ densityPenalty h π P` on pairs of probability measures, for scalars in `ℝ≥0`, and, on a
Polish space, joint
lower semicontinuity for the weak topology on `ProbabilityMeasure Ω × ProbabilityMeasure Ω`
(their Corollary 2.9, p. 21, which is for pairs of finite measures). The relative-entropy cases are Tau Ceti's
`TauCeti.klDiv_eq_iSup_boundedContinuousFunction_integral_sub_integral_exp_sub_one` and
`TauCeti.lowerSemicontinuous_klDiv_probabilityMeasure`, which these theorems specialize.

For a measurable map `T` and probability measures `π`, `P`, prove
`densityPenalty h (π.map T) (P.map T) ≤ densityPenalty h π P`, since the supremum for the images
runs over the test functions `g ∘ T`; and prove equality when `π ≪ P` with `dπ/dP = ρ ∘ T`
`P`-almost everywhere for a measurable `ρ`, in which case `π.map T = (P.map T).withDensity ρ`
(Hernández–Tangpi, Lemma A.2, p. 22).

*Needs:* §§0.1–0.2; Mathlib `MeasureTheory.ProbabilityMeasure` with its weak topology,
`BoundedContinuousFunction`, `MeasureTheory.Measure.map` and `MeasureTheory.Measure.withDensity`.

**Checks.**

* For `klFun` the formula is `sup ∫ g dπ − ∫ (exp g − 1) dP`, the form of the Tau Ceti theorem above.
* For `t log t` the formula is `sup ∫ g dπ − ∫ exp (g − 1) dP`, which is the previous supremum
  after replacing `g` by `g + 1`, as `∫ (g + 1) dπ = ∫ g dπ + 1`.
* `δ_{1/n} → δ₀` weakly while `densityPenalty klFun δ_{1/n} δ₀ = ∞` for every `n` and the limit is
  `0`: lower semicontinuity is only an inequality.

### Examples

The three named penalty functions with their conjugates; the penalty of a Dirac mass against the
uniform law on two points; the reduction of the variational formula to the formula for relative
entropy; the penalty function `t log t`, which changes sign and gives the same penalties as
`klFun`.

### Dependencies

§§0.1–0.3 use Mathlib: measure theory, convex analysis on the line and `InformationTheory.klFun`.

## Layer 1: the regularized problem

### 1.1 The regularized transport cost

Define `TauCeti.regularizedTransportCost h ε c μ ν P lb` and the structure
`TauCeti.IsRegularizedOptimal h ε c π μ ν P lb` (Pinned conventions). Throughout, `μ`, `ν`, the
couplings and `P` are probability measures (Conventions, item 1).

Prove for the cost of a coupling, Tau Ceti's `planCostBddBelow` (OptimalTransport §1.1), the
lemmas this roadmap uses. For couplings `π`, `π₁`, `π₂` of `μ`, `ν` and a lower
bound `lb`: `∫ lb.fst dμ + ∫ lb.snd dν ≤ planCostBddBelow π hπ lb`; monotonicity in the cost; the
affine identity
`planCostBddBelow πₜ hπₜ lb = t * planCostBddBelow π₁ hπ₁ lb + (1 − t) * planCostBddBelow π₂ hπ₂ lb`
for real `0 ≤ t ≤ 1` and the mixture `πₜ = ENNReal.ofReal t • π₁ + ENNReal.ofReal (1 − t) • π₂`,
which is a coupling; adding integrable split terms `a' ⊕ b'` to the cost adds `∫ a' dμ + ∫ b' dν`;
multiplying the cost by a real `λ > 0` multiplies it by `λ`; for a cost with values in `ℝ≥0∞` it
is the coercion of `∫⁻ z, c z ∂π`; for a real cost integrable for `π` it is the coercion of the
Bochner integral; and it is invariant under `Prod.swap` and under measurable equivalences of the
factors, with the lower bound transported. Each is elementary: the integral of the residual is
linear in `π` and monotone in the cost, and the two marginal integrals are the same for every
coupling. Independence of the lower bound is Tau Ceti's
`TauCeti.planCostBddBelow_congr_lowerBound`.

Prove for the value: it does not depend on `lb`; every coupling bounds it from above, and a lower
bound for the objective of every coupling bounds it from below; monotonicity in `c`, in `ε` and
in `h`; the value at `ε = 0` is `C₀ = transportCostBddBelow c μ ν lb`, and
`C₀ ≤ regularizedTransportCost h ε c μ ν P lb`; the value is at least
`∫ lb.fst dμ + ∫ lb.snd dν`; adding integrable split terms `a' ⊕ b'` to the cost adds
`∫ a' dμ + ∫ b' dν` to the value and does not change the optimal couplings; for a real `λ > 0`,
the cost `z ↦ λ * c z` and the parameter `λ ε` give `λ` times the value; for
`P = μ.prod ν`, the value is at most the cost of `μ.prod ν`, and for `c ≡ 0` it is `0` and
the product coupling is optimal; symmetry under swapping the factors, with `P` mapped by
`Prod.swap`; invariance under measurable equivalences of the factors with `P` transported; and
the exact value for a Dirac marginal, where the only coupling is a product. Prove the bridges for
a cost `c : X × Y → ℝ≥0∞`, coerced to `EReal`: the value is the coercion of
`⨅ π, ⨅ (_ : IsCoupling π μ ν), ∫⁻ z, c z ∂π + ε * densityPenalty h π P`, and
the value for `klFun` and `P = μ.prod ν` is the coercion of `entropicTransportCost c ε μ ν`, from
§0.2's identification of `densityPenalty klFun` with `klDiv`. For `ε > 0`, prove that the value is
less than `⊤` exactly when some coupling has finite cost and finite penalty.

Prove for `IsRegularizedOptimal`: an optimal coupling has objective at most that of every
coupling, and a coupling with this property is optimal; the predicate does not depend on `lb`;
for `ε > 0` and value less than `⊤`, an optimal coupling has finite cost and finite penalty, and
is absolutely continuous with respect to `P`; and for a cost with values in `ℝ≥0∞` and `ε = 0` it
is `TauCeti.IsOptimalCoupling`.

*Needs:* §0.2; OptimalTransport §0.1, §1.1, §13.1; Mathlib `EReal`; Tau Ceti `TauCeti.IsCoupling`,
`TauCeti.IntegrableSplitLowerBound`, `TauCeti.planCostBddBelow`,
`TauCeti.planCostBddBelow_congr_lowerBound`, `TauCeti.transportCostBddBelow`,
`TauCeti.transportCost`, `TauCeti.IsOptimalCoupling` and `TauCeti.entropicTransportCost`.

**Checks.**

* *Sparsity.* For `μ = ν = (δ₀ + δ₁)/2`, `c(x, y) = |x − y|`, `P = μ ⊗ ν` and `quadPenalty`, the
  couplings are `π_s` with mass `s` on each diagonal point and `1/2 − s` on each off-diagonal
  point, of penalty `(4s − 1)²/2`. The optimal coupling is the diagonal coupling `s = 1/2`, of
  value `ε/2`, for every `ε ≤ 1/2`, and `s = 1/4 + 1/(8ε)`, of value `1/2 − 1/(8ε)`, for `ε ≥ 1/2`.
  For `klFun` the optimizer has full support for every `ε > 0` (OptimalTransport §13.1).
* *A cost that changes sign.* For `μ = ν = (δ_{−1} + δ₁)/2` on `ℝ`, `c(x, y) = −x y`, `P = μ ⊗ ν`
  and `quadPenalty`, the coupling `π_s` has cost `1 − 4s`. The optimal coupling is the diagonal
  one, of value `−1 + ε/2`, for `ε ≤ 1`, and `s = 1/4 + 1/(4ε)`, of value `−1/(2ε)`, for `ε ≥ 1`:
  the value is negative. For `ℝ^d` and marginals of finite second moment,
  `|x − y|²/2 = −x · y + |x|²/2 + |y|²/2`, so the value for `|x − y|²/2` is the value for `−x · y`
  plus `(∫ |x|² dμ + ∫ |y|² dν)/2`, with the same optimal couplings; here that constant is `1`.
* *An infinite cost.* For `μ = ν = (δ₀ + δ₁)/2`, `P = μ ⊗ ν`, and `c = 0` on the diagonal and
  `+∞` off it, the diagonal coupling is the only one of finite cost, and the value is
  `ε (h(2) + h(0))/2`: `ε/2` for `quadPenalty` and `ε log 2` for `klFun`.
* *Dependence on the reference.* For `X = Y = {0, 1}`, `c ≡ 0`, `μ = ν = (1 − λ)δ₀ + λδ₁` with
  `0 < λ ≤ 1/4`, `P` the uniform law on the four points and `quadPenalty`, the optimal coupling
  is `(1 − 2λ)δ_{(0,0)} + λδ_{(0,1)} + λδ_{(1,0)}`, which charges no mass at `(1, 1)` and is not
  `μ ⊗ ν` (Nutz, Example A.1, p. 33); the value is `ε (3/2 − 8λ + 12λ²)`, which is positive. For
  `klFun` and any product reference equivalent to `μ ⊗ ν` the optimizer is `μ ⊗ ν`.
* For `c ≡ 0` and `P = μ ⊗ ν`, the value is `0` for every `h` and `ε`,
  attained by `μ ⊗ ν`. For another reference it need not be `0`, by the previous Check.

### 1.2 Uniqueness of the optimal coupling

Let `h` be a strictly convex superlinear penalty function, `P`, `μ`, `ν` probability
measures on arbitrary measurable spaces, `c` a cost with a lower bound `lb`, and `ε > 0`. Prove
that when `regularizedTransportCost h ε c μ ν P lb < ⊤`, at most one coupling is optimal. The
proof: an optimal coupling has finite cost and finite penalty (§1.1); on such couplings the cost
is affine (§1.1) and the penalty strictly convex (§0.2).

*Needs:* §0.2, §1.1.

### 1.3 Existence on Polish spaces

Let `X`, `Y` be Polish with their Borel σ-algebras, `μ`, `ν` probability measures, `P` a probability
measure on `X × Y`, `c : X × Y → EReal` lower semicontinuous with a lower bound `lb`, `ε : ℝ≥0`
and `h` a superlinear penalty function.

Prove that the cost `π ↦ planCostBddBelow π hπ lb` is lower semicontinuous on `Coupling μ ν`.
When `lb.fst` and `lb.snd` are upper semicontinuous this is Tau Ceti's
`TauCeti.lowerSemicontinuous_planCostBddBelow` (OptimalTransport §1.4); the general case follows
by truncation. For `K ≥ 0` the cost `max c (−K)` is lower semicontinuous with the constant lower
bound `−K`, to which that theorem applies, and for every coupling its cost exceeds that of `c` by
at most `∫ (2a⁻ − K)₊ dμ + ∫ (2b⁻ − K)₊ dν`, where `a⁻`, `b⁻` are the negative parts of `lb.fst`,
`lb.snd`; this bound tends to `0` as `K → ∞`, because
`max c (−K) − c ≤ (a⁻ ⊕ b⁻ − K)₊ ≤ (2a⁻ − K)₊ ⊕ (2b⁻ − K)₊`.

Prove that an optimal coupling exists: `∃ π, IsRegularizedOptimal h ε c π μ ν P lb`, with value
possibly `⊤`. The proof is the direct method. The coupling set is compact (OptimalTransport
§1.3), the cost is lower semicontinuous on it by the previous paragraph, and the penalty
`π ↦ densityPenalty h π P` is lower semicontinuous (§0.3).
Bayraktar–Eckstein–Zhang (Lemma 2.1, p. 7) and Lorenz–Mahler (Theorem 3.4, p. 9, compact sets)
state the cases they use.

*Needs:* §0.3, §1.1; OptimalTransport §1.3, §1.4; Tau Ceti
`TauCeti.isCompact_setOfPred_isCoupling_of_polishSpace` and
`TauCeti.lowerSemicontinuous_planCostBddBelow`.

**Checks.**

* On `ℝ^d × ℝ^d` with marginals of finite second moment, `c(x, y) = −x · y` is continuous with the
  continuous lower bound `lb.fst = −|x|²/2`, `lb.snd = −|y|²/2`, so an optimal coupling exists for
  every reference.

### 1.4 Stability under varying data

On Polish `X`, `Y`, let `μs n → μ` and `νs n → ν` in `ProbabilityMeasure`, `Ps n → P` in
`ProbabilityMeasure (X × Y)`, and `ε` fixed. Let `c` be a cost with lower bounds `lbs n` for
`(μs n, νs n)` and `lb` for `(μ, ν)`. Two hypotheses are stated explicitly.

* The *liminf hypothesis*: for every strictly increasing `k : ℕ → ℕ` and couplings `πs j` of
  `(μs (k j), νs (k j))` converging weakly to `π`,
  `planCostBddBelow π hπ lb ≤ liminf_j planCostBddBelow (πs j) (hπs j) (lbs (k j))`.
  It is stated directly, as a hypothesis of the theorems below. Its model is the field
  `le_liminf` of Tau Ceti's `TauCeti.IsCostLiminfStable`, which cannot be used here: that
  structure is for costs with values in `ℝ≥0∞`, along a filter, and has no lower bounds.
* The *recovery hypothesis*: there are couplings `σs n` of `(μs n, νs n)` with
  `limsup_n (planCostBddBelow (σs n) (hσs n) (lbs n) + ε * densityPenalty h (σs n) (Ps n)) ≤ regularizedTransportCost h ε c μ ν P lb`.

Prove the liminf hypothesis in two cases: `c` lower semicontinuous and bounded below by a
constant; and `c` lower semicontinuous with `lbs n = lb` for every `n`, where `lb.fst` and
`lb.snd` are continuous, `∫ lb.fst dμs n → ∫ lb.fst dμ` and `∫ lb.snd dνs n → ∫ lb.snd dν` (for
`c = −x · y`, convergence of the second moments). Prove that couplings `πs n` of `(μs n, νs n)`
are tight and that each of their weak cluster points couples `μ` and `ν`. Under the liminf
hypothesis, prove
`regularizedTransportCost h ε c μ ν P lb ≤ liminf_n regularizedTransportCost h ε c (μs n) (νs n) (Ps n) (lbs n)`,
by the joint lower semicontinuity of the penalty (§0.3). Under both hypotheses, prove convergence
of the values, and, for `ε > 0`, strictly convex `h` and finite limit value, weak convergence of
optimal couplings of the problems with data `(μs n, νs n, Ps n)` to the unique optimal coupling
of the limit problem. The two hypotheses are kept as separate statements, as in
OptimalTransport §1.6.

*Needs:* §0.3, §1.1, §1.2; OptimalTransport §1.3, §1.4; Tau Ceti
`TauCeti.le_liminf_lintegral_of_tendsto_probabilityMeasure`.

### Examples

The two-point sparsity example; the two-point example with the cost `−x y`, whose value is
negative; the two-point example with an infinite cost; the reference-dependence example; the
bridge to the entropic transport cost.

### Dependencies

§§1.1–1.4 use §0.2, §0.3 and OptimalTransport §0.1, §1.1, §1.3, §1.4, §13.1.

## Layer 2: duality and potentials

Throughout §§2.1–2.4, `X` and `Y` are measurable spaces, `μ` and `ν` are
probability measures, `P = μ ⊗ ν`, `ε > 0`, and the cost `c : X × Y → ℝ` is measurable with
`|c| ≤ M` for a real constant `M`. In the primal problem the cost is coerced to `EReal`, with any
lower bound `lb`, for instance the constants `lb.fst = −M`, `lb.snd = 0`; the primal value
`regularizedTransportCost h ε (fun z ↦ (c z : EReal)) μ ν (μ.prod ν) lb` is written `C_ε`, and the
cost of a coupling is the Bochner integral of `c` (§1.1). Di Marino–Gerolin assume
`h(1) = h'(1) = 0`, which makes `h` nonnegative. Their statements are cited below for a
regular `h` with any value of `h'(1)`: replacing `h` by `h − h'(1)(t − 1)` changes neither the
primal problem nor its optimal coupling, and shifts `φ ⊕ ψ` by the constant `ε h'(1)`. Only the continuity of the
transform (§2.2) and the connected-support theorem (§2.4) use a topology; they take `X` and `Y`
Polish with their Borel σ-algebras.

### 2.1 The dual value and weak duality

Define `TauCeti.regularizedDualValue` (Pinned conventions) for bounded measurable potentials and
superlinear `h`. Prove: invariance under the gauge `(φ + a, ψ − a)`; dependence only on the
almost-everywhere classes of `φ` and `ψ`; and, for a nonnegative cost, the bridge
`regularizedDualValue klFun ε c μ ν φ ψ = entropicDualValue (ENNReal.ofReal ∘ c) ε μ ν φ ψ`. Prove
weak duality in `EReal`: for every coupling `π`,
`(regularizedDualValue h ε c μ ν φ ψ : EReal) ≤ planCostBddBelow π hπ lb + ε * densityPenalty h π (μ.prod ν)`,
so that the dual value is at most `C_ε`.
When `h` is also strictly convex, prove the equality case: for a coupling `π` of finite penalty,
equality holds exactly when `π = (μ.prod ν).withDensity ((h*)' ∘ ((φ ⊕ ψ − c)/ε))` (Di
Marino–Gerolin, Proposition 3.5, p. 7). The dual value can be negative, as the value can (Check of
§1.1). The proof integrates the Fenchel–Young inequality of §0.1 against `μ ⊗ ν`.

*Needs:* §§0.1–0.2, §1.1; OptimalTransport §2.1, §13.3; Tau Ceti
`TauCeti.kantorovichDualValue` and `TauCeti.entropicDualValue`.

### 2.2 The (c, ε, h)-transform

Define, for `φ : X → ℝ`,
`TauCeti.regularizedTransform h ε c μ φ y = sInf {t : ℝ | 1 ≤ ∫ x, penaltyConjDeriv h ((φ x + t − c (x, y)) / ε) ∂μ}`,
a function `Y → ℝ`: the least `t` at which `F_y(t) = ∫ (h*)'((φ x + t − c(x, y))/ε) dμ(x)` reaches
`1`. The transform in the other variable, of `ψ : Y → ℝ`, is the same definition for the swapped
cost, `regularizedTransform h ε (c ∘ Prod.swap) ν ψ : X → ℝ`; there is no second definition.

For regular `h` and bounded measurable `φ`, prove: `F_y` is continuous and nondecreasing in `t`,
strictly increasing where it is positive, with limits `0` and `∞`, so the equation `F_y(t) = 1`
has a unique root and the transform at `y` is that root: `F_y(t) = 1` exactly when `t` is the
transform at `y`. Prove that the transform depends only on the `μ`-almost-everywhere class of `φ`;
this holds for every `h`, `ε` and `c`, since `φ` enters only through integrals against `μ`. For
regular `h` and bounded measurable `φ`, prove further: the transform is measurable and bounded,
with oscillation at most `2M` (Di Marino–Gerolin, Lemma 3.1(i), p. 5), and more generally
`|ψ(y) − ψ(y')| ≤ sup_x |c(x, y) − c(x, y')|` for a transform `ψ` (their Lemma 3.1(ii)), so that
it is `L`-Lipschitz in `y` when `c` is `L`-Lipschitz in `y` uniformly in `x`; for fixed `φ` it is
the unique maximizer of `ψ ↦ regularizedDualValue h ε c μ ν φ ψ` up to `ν`-null sets (their
Lemma 3.2, p. 6); the measure `(μ ⊗ ν).withDensity ((h*)' ∘ ((φ ⊕ ψ − c)/ε))` with `ψ` the
transform of `φ` has second marginal `ν`; any bounded measurable pair can be replaced by a pair of
transforms, `φ'` the transform in `x` of a translate `ψ + a` and `ψ'` the transform of `φ'`, with
at least the same dual value and with `φ' − ε h'(1)/2` and `ψ' − ε h'(1)/2` bounded by `2M` (their
Lemma 3.3, p. 6: choose `a` so that the range of `φ'` is centred at `ε h'(1)/2`; the marginal
equation at `y` forces `sup_x (φ'(x) + ψ'(y) − c(x, y)) ≥ ε h'(1)` and
`inf_x (φ'(x) + ψ'(y) − c(x, y)) ≤ ε h'(1)`, since `(h*)' < 1` on `(−∞, h'(1))` and `(h*)' > 1` on
`(h'(1), ∞)`); for `X`, `Y` Polish, the transform is continuous when `y ↦ c(x, y)` is continuous
for every `x`, by dominated convergence in `F_y` and strict monotonicity at the root; and it is
continuous under bounded almost-everywhere convergence: if `sup_n ‖φ_n‖_∞ < ∞`, `φ_n → φ`
`μ`-almost everywhere and `φ` is bounded measurable, the transforms of `φ_n` converge to the
transform of `φ` at every `y`, by bounded convergence in the defining equation and uniqueness of
the root. In particular the graph of the transform is closed under bounded almost-everywhere
convergence. Compactness of the transform, which only the Sinkhorn algorithm uses, is in §4.2.
Di Marino–Gerolin's standing hypotheses on `h` (convex, superlinear, `C¹` on `(0, ∞)`) omit strict
convexity, which their use of `(h*)'` needs; regularity is the hypothesis here.

*Needs:* §0.1, §2.1.

**Checks.**

* For `klFun` the transform is `ψ(y) = −ε log ∫ exp((φ(x) − c(x, y))/ε) dμ(x)`, the soft
  `c`-transform of entropic transport.
* For `quadPenalty` the transform solves `∫ max (1 + (φ(x) + t − c(x, y))/ε) 0 dμ(x) = 1`; for
  `μ = (δ₀ + δ₁)/2`, `φ ≡ 0`, `c(·, y) = (0, 1)` and `ε = 1/4`, the root is `t = 1/4`: the terms are
  `max (1 + 4t) 0 = 2` and `max (4t − 3) 0 = 0`.

### 2.3 Strong duality and dual attainment for bounded costs

For regular `h`, prove: `C_ε.toReal = ⨆ (φ, ψ), regularizedDualValue h ε c μ ν φ ψ` over bounded
measurable pairs; the supremum is attained by a bounded pair; the optimal coupling is
`(μ ⊗ ν).withDensity ((h*)' ∘ ((φ ⊕ ψ − c)/ε))` for every maximizing pair; and for a bounded
measurable pair the following are equivalent: it maximizes the dual value; each potential is
almost everywhere the transform of the other; the displayed measure is a coupling of `μ` and `ν`;
the dual value equals the regularized cost (Di Marino–Gerolin, Theorem 3.4, p. 6, for the
existence of a maximizer, and Theorem 3.6, p. 7; Bayraktar–Eckstein–Zhang, Lemmas 2.1 and 2.3,
pp. 7–8, and Yang–Zhang, Proposition 3, p. 5, under their dual-regularity condition, which §2.4
discusses). The existence proof: given a maximizing sequence, apply the improvement of §2.2,
so that the pairs `(φ_n, ψ_n)` are uniformly bounded. By Mazur's lemma in a Hilbert space, Tau
Ceti's `TauCeti.exists_tendsto_sum_smul_of_isBounded_range`, applied in
`WithLp 2 (Lp ℝ 2 μ × Lp ℝ 2 ν)`, finite convex combinations `Σ_i w_{n,i} (φ_{n+i}, ψ_{n+i})` of
the tails converge in `L²`. They are uniformly bounded, and they still form a maximizing sequence:
the dual value is concave, as `h*` is convex, so the dual value of a combination is at least the
infimum of the dual values of the tail. A subsequence converges almost everywhere, and the dual
value is continuous under bounded almost-everywhere convergence, by dominated convergence, so the
limit, made bounded and measurable, is a maximizer. The proof uses no topology on `X` and `Y`. Di
Marino–Gerolin argue instead by weak-* compactness in `L^∞` and weak lower semicontinuity of
`∫ h*((φ ⊕ ψ − c)/ε)`, which needs the duality between `L¹` and `L^∞`, not available in Mathlib;
the compactness of the transform (§4.2) would also give the limit, at a higher cost. Their
Theorem 3.4 also asserts uniqueness of the maximizer; that part is false in general (§2.4) and is
not a target. For a nonnegative cost, the bounded-cost
entropic case is Tau Ceti's `TauCeti.exists_entropicDualValue_eq_toReal_entropicTransportCost`,
which this specializes. The equality case of §2.1 does not say that the displayed measure is a
coupling; the equivalence above does.

*Needs:* §1.2, §2.2; Tau Ceti `TauCeti.exists_tendsto_sum_smul_of_isBounded_range`.

### 2.4 Uniqueness and non-uniqueness of potentials

A regular `h` is differentiable at `1`, and `h'(1)` is its subgradient at `1`. The slope `h'(0)`
(Pinned conventions) lies in `[−∞, h'(1))`, as `h'(0) ≤ h(1) − h(0) < h'(1)` by strict convexity;
`(h*)'` vanishes exactly on `(−∞, h'(0)]`, is strictly increasing on `(h'(0), ∞)`, and
`(h*)'(h'(1)) = 1` (§0.1). Write
`Δ_X(c) = sup_{x, x'} sup_y |c(x, y) − c(x', y)|` and define `Δ_Y(c)` symmetrically; both are at
most `2M`. Prove, under the hypotheses of §2.3:

1. *Full support.* If `ε (h'(1) − h'(0)) > 2 min {Δ_X(c), Δ_Y(c)}`, and in particular if
   `h'(0) = −∞`, the
   optimal coupling `π*` is equivalent to `μ ⊗ ν`, so
   `φ ⊕ ψ = c + ε h'(dπ*/d(μ ⊗ ν))` holds `μ ⊗ ν`-almost everywhere, with `h'` the derivative of
   `h` on `(0, ∞)`, and the potentials are unique.
   This covers `klFun` for every `ε`. The proof, for `Δ_X`: take `φ` to be everywhere the transform
   of `ψ`, so that `|φ(x) − φ(x')| ≤ Δ_X(c)` (§2.2); for `ν`-almost every `y` the equation
   `∫ (h*)'((φ ⊕ ψ − c)(x, y)/ε) dμ(x) = 1` forces the essential supremum over `x` of
   `(φ ⊕ ψ − c)(x, y)` to be at least `ε h'(1)`, since `(h*)' < 1` on `(−∞, h'(1))`; hence
   `(φ ⊕ ψ − c)(x, y) ≥ ε h'(1) − 2Δ_X(c) > ε h'(0)` for every `x`, and the density is positive.
2. *Connected support.* If `X` and `Y` are Polish, `c` is continuous and the support of `μ` or of
   `ν` (Mathlib's `MeasureTheory.Measure.support`) is connected, the potentials are unique. The
   proof: the transforms are continuous (§2.2), so every pair of
   potentials has a continuous version satisfying both marginal equations at every point; for two
   such pairs the densities agree on `spt μ × spt ν`, so `φ ⊕ ψ = φ' ⊕ ψ'` on the relatively open
   set `A` where the density is positive; every `x ∈ spt μ` has some `y ∈ spt ν` with
   `(x, y) ∈ A`, by its marginal equation, so `φ − φ'` is locally constant on `spt μ`, hence
   constant; and every `y ∈ spt ν` has some `x` with `(x, y) ∈ A`.

Item 1 is Yang–Zhang's Proposition 17 (p. 14), with their Proposition 16 (p. 13) for `h'(0) = −∞`,
and item 2 is their Theorem 14 (p. 12). They assume *dual regularity* (their Definition 1, p. 4;
Bayraktar–Eckstein–Zhang, Definition 2.2, p. 7): `h*` is `C¹`, strictly convex on `[t₀ − δ, ∞)`
with `(h*)'(t₀) = 1`, and `(h*)'(t) ≥ t` for large `t`. For regular `h` the first two conditions
hold with `t₀ = h'(1)` and any `δ < h'(1) − h'(0)`, and their proofs use nothing else; the growth condition,
which fails for `powPenalty p` with `p > 2`, serves their existence theory, which §2.3 replaces.
Dual regularity is therefore not defined here.

Prove that uniqueness fails in general, by the two-point example below. The finite description of
the family of all potentials is §3.3.

*Needs:* §0.1, §2.2, §2.3.

**Checks.**

* In the sparse two-point example of §1.1 with `ε < 1/2`, the pairs `φ = (α, β)`,
  `ψ = (ε − α, ε − β)` are potentials exactly when `|α − β| ≤ 1 − 2ε`: the diagonal entries give
  `α + (ε − α) = ε`, and the off-diagonal entries need `max (1 + (φ_i + ψ_j − 1)/ε) 0 = 0`. The dual
  value of each is `ε/2`, the primal value. With `ε = 3/10`, `(α, β) = (0, 1/2)` violates the
  bound, and its density puts mass `1/12` off the diagonal.
* In the same example `Δ_X(c) = Δ_Y(c) = 1`, `h'(0) = −1` and `h'(1) = 0`, so item 1 gives full support and
  unique potentials for `ε > 2`. The optimal coupling has full support exactly for `ε > 1/2`: the
  condition of item 1 is sufficient, not necessary.
* For `klFun` the same problem has unique potentials for every `ε`, as `(h*)' = exp` is positive.
* For `powPenalty 3`, `(h*)'(t) = (1 + 2t)₊^{1/2}`, which is less than `t` for `t > 1 + √2`: it is
  regular but not dual regular, and items 1 and 2 apply to it.

### 2.5 General product references on compact sets

Let `Ω₁`, `Ω₂` be compact metric spaces, `λ₁`, `λ₂` Borel probability measures with supports `Ω₁` and
`Ω₂`, `c` continuous on `Ω₁ × Ω₂`, `ε > 0`, `h` a superlinear penalty function, and `μ_i ≪ λ_i`
probability measures with `∫ h(dμ_i/dλ_i) dλ_i < ∞`. Prove Lorenz–Mahler's Theorem 3.1 (p. 8) with
`P = λ₁ ⊗ λ₂`: the regularized cost of the coerced cost equals
`sup_{α_i ∈ C(Ω_i)} ∫ α₁ dμ₁ + ∫ α₂ dμ₂ − ε ∫ h*((α₁ ⊕ α₂ − c)/ε) d(λ₁ ⊗ λ₂)`, and the primal
problem has a minimizer when this value is finite. The source takes compact subsets of `ℝⁿ` and
finite measures `λ_i`; its proof uses only compactness, and here the `λ_i` are probability
measures (Conventions, item 1). The integrability hypothesis of the source on the conjugate holds
automatically here, as `c` is bounded and `h*` is finite and continuous. The supremum over
continuous functions is not claimed to be attained (their Remark 3.3, p. 9).

The proof is Fenchel–Rockafellar duality in `C(Ω₁) × C(Ω₂)`, for
`F(α₁, α₂) = −∫ α₁ dμ₁ − ∫ α₂ dμ₂`, the map `(α₁, α₂) ↦ α₁ ⊕ α₂` into `C(Ω₁ × Ω₂)`, and
`G(u) = ε ∫ h*((u − c)/ε) d(λ₁ ⊗ λ₂)`, which is finite and continuous. The dual optimizer is a
continuous linear functional `ℓ` on `C(Ω₁ × Ω₂)`, and three facts identify the dual problem with
the regularized transport problem. The conjugate `G*(ℓ)` is `∞` unless `ℓ` is positive, because
`h*` is nondecreasing and so `G(−t u) ≤ G(0)` for `u ≥ 0` and `t ≥ 0`. A positive `ℓ` is
integration against a finite measure `π`, by the Riesz–Markov–Kakutani theorem. The conjugate
of `F` forces the marginals of `π` to be `μ₁` and `μ₂`, so that `π` is a probability measure. And
for such `π`, `G*(π) = ∫ c dπ + ε densityPenalty h π (λ₁ ⊗ λ₂)`, by the variational formula over
continuous functions (§0.3).

For the powers, on compact subsets of `ℝⁿ` as in the source, with the regularizer
`(1/p) ∫ (dπ/dλ)^p dλ` with weight `γ`, `p > 1` and `dμ_i/dλ_i ∈ L^p(λ_i)` bounded below by a
positive constant (their Assumption 3.6, p. 10, whose lower bound on `c` is automatic for a
continuous cost on a compact set), prove their Proposition 3.12 (p. 13): the relaxed problem
`(P†)` (p. 11), the negative of the dual rescaled and posed over `L¹(λ₁) × L¹(λ₂)`, has a
solution; and, for `p ≥ 2`, their Theorem 3.13 (p. 13): every such solution lies in `L^q(λ_i)`,
`1/p + 1/q = 1`, has bounded negative parts, and gives the optimal density
`((α₁ ⊕ α₂ − c)/γ)₊^{q−1}`. Prove that the optimal value of `(P†)` corresponds to the dual value
over continuous functions — it is at least that value because continuous functions are
admissible, and at most the primal value by weak duality for `L¹` potentials — so that its
solutions are dual optimizers. On couplings this regularizer differs from
`ε densityPenalty (powPenalty p) · (λ₁ ⊗ λ₂)` with `ε = (p − 1)γ` by a constant.

*Needs:* §0.3, §1.1, §1.3; Mathlib `ContinuousMap`, `MeasureTheory.Lp`, `RealRMK.rieszMeasure`
and `RealRMK.integral_rieszMeasure`; Tau Ceti `TauCeti.fenchelRockafellar_of_continuousAt`.

### Examples

The two-point family of potentials; the full-support threshold on two points; the soft
`c`-transform as the entropic case of the `(c, ε, h)`-transform; the bridge to the entropic dual
value.

### Dependencies

§§2.1–2.4 use §0.1, §0.2, §1.1, §1.2, OptimalTransport §2.1, §13.3, and Tau Ceti's Mazur lemma
(§2.3). §2.5 uses §0.3, §1.1, §1.3
and Tau Ceti's Fenchel–Rockafellar theorem.

## Layer 3: finite spaces

### 3.1 The finite problem

For finite types `X`, `Y`, real weights `a : X → ℝ`, `b : Y → ℝ`, a real matrix `C`, `ε : ℝ≥0`
and `h : ℝ → ℝ`, define the objective
`TauCeti.Matrix.regularizedObjective h ε C a b π = ∑ i, ∑ j, C i j * π i j + ε * ∑ i, ∑ j, a i * b j * h (π i j / (a i * b j))`
and the finite program
`TauCeti.Matrix.regularizedValue h ε C a b = sInf (regularizedObjective h ε C a b '' Matrix.transportPolytope a b)`,
a real number, over Tau Ceti's transportation polytope `{π ≥ 0 : π 1 = a, πᵀ 1 = b}`. The weights
are real vectors, as in Tau Ceti's finite entropic theory (`Matrix.entropicTransportValue C ε a b`),
and not vectors of `ℝ≥0`: positivity `0 < a i`, `0 < b j` and total mass `∑ i, a i = 1`,
`∑ j, b j = 1` are hypotheses of the theorems, written "positive weights of mass `1`" below.
Without them the value is junk and no theorem uses it.

The theorems below take `X`, `Y` with measurable singletons, which the definitions do not need.
For positive weights of mass `1`, `ε > 0` and a strictly convex superlinear penalty function `h`,
prove that the infimum is a minimum, attained at a unique `π*(C)` in the polytope, since the
objective is continuous (as `h` is) and strictly convex on the compact polytope. Prove the bridge:
with `μ = ∑ i, ENNReal.ofReal (a i) • Measure.dirac i`, `ν` defined likewise from `b`, and `c` the
cost `(i, j) ↦ C i j` coerced to `EReal` with any lower bound `lb`, the value is
`(regularizedTransportCost h ε c μ ν (μ.prod ν) lb).toReal`, and the measure of weights `π*(C)` is
the optimal coupling. Prove the bridge to the finite entropic theory: for positive weights of
mass `1`, every `ε` (including `0`) and `π` in the polytope,
`regularizedObjective klFun ε C a b π = Matrix.entropicTransportObjective C ε a b π`, with `ε`
coerced to `ℝ` on the right, so that
`regularizedValue klFun ε C a b = Matrix.entropicTransportValue C ε a b`; the identity is
termwise, `a b klFun(π/(a b)) = π log π − π log (a b) − π + a b`, and the last two terms sum to
`0`. OptimalTransport §13.10 is the bridge between that finite theory and the measure-theoretic
one for relative entropy.

*Needs:* §0.2, §1.1; Mathlib `Finset.sum` and `Matrix`; Tau Ceti `Matrix.transportPolytope`,
`Matrix.entropicTransportObjective` and `Matrix.entropicTransportValue`.

### 3.2 Sums `f ⊕ g` with a prescribed image on a bipartite graph

Let `X`, `Y` be nonempty finite types, `w` a real matrix on `X × Y` with nonzero entries, `C` a
real matrix, `ε > 0`, `s₀ ∈ [−∞, ∞)`, and `θ : ℝ → ℝ` a function that vanishes exactly on
`(−∞, s₀]` and is injective on `(s₀, ∞)`. For a real matrix `π`, a pair `(f, g)` of real
functions on `X` and `Y` is *admissible* when `π_{ij} = w_{ij} θ((f_i + g_j − C_{ij})/ε)` for all
`i`, `j`. The pair `(i, j)` is *active* when `π_{ij} ≠ 0`, and `G_1, …, G_N` are the connected
components of the bipartite graph on `X ⊔ Y` whose edges are the active pairs, isolated vertices
included. Prove: if `(f, g)` is admissible, the admissible pairs are exactly
`(f + ∑_k α_k 1_{G_k ∩ X}, g − ∑_k α_k 1_{G_k ∩ Y})` with `α ∈ ℝ^N` satisfying
`f_i + g_j + α_{k(i)} − α_{k(j)} ≤ C_{ij} + ε s₀` for the inactive pairs `(i, j)`, where `k(·)` is
the component of a vertex. These `α` form a convex polyhedron that is invariant under adding a
common constant to all `α_k`, the gauge. When `s₀ = −∞` there are no inactive pairs, the graph is
connected, and the admissible pairs are unique up to the gauge. The proof is that of Nutz's
Theorem 3.5 (p. 14) with his Lemma 3.4, which treat `θ(s) = s₊`: on the active pairs
admissibility fixes `f_i + g_j`, because `θ` is injective where it does not vanish, and a function
of the form `f ⊕ g` is determined on a connected set up to the gauge; on the inactive pairs
admissibility says `(f_i + g_j − C_{ij})/ε ≤ s₀`.

*Needs:* Mathlib `SimpleGraph.ConnectedComponent` and `SimpleGraph.Reachable`.

**Checks.**

* For `X = Y = {0, 1}`, `w ≡ 1/4`, `C_{ij} = |i − j|`, `θ(s) = max (1 + s) 0`, `s₀ = −1`,
  `0 < ε < 1/2` and `π` the matrix with entries `1/2` on the diagonal and `0` off it, the pair
  `f = (0, 0)`, `g = (ε, ε)` is admissible, the active pairs are the two diagonal ones, the graph
  has two components, and the polyhedron is `|α₁ − α₂| ≤ 1 − 2ε`.
* With `θ = exp` and `s₀ = −∞` in the same example, every entry of an admissible `π` is nonzero
  and the admissible pairs are `(f + α, g − α)`.

### 3.3 Potentials of the finite problem

In the setting of §3.1 (positive weights of mass `1`, `ε > 0`) with regular `h`, deduce from §2.3, which applies because a finite discrete
space is Polish and a finite cost is bounded: `π*(C)` is the unique `π` in the polytope for which
there are real `f`, `g` with `π_{ij} = a_i b_j (h*)'((f_i + g_j − C_{ij})/ε)` for all `i`, `j`;
and the pairs `(f, g)` with this property are exactly the maximizers of the finite dual
`∑ a_i f_i + ∑ b_j g_j − ε ∑ a_i b_j h*((f_i + g_j − C_{ij})/ε)`, whose maximum is the minimum of
§3.1; they are the potentials of the measure-theoretic problem.

Prove the description of all potentials: by the previous paragraph they are the admissible pairs
of §3.2 for `w = a ⊗ b`, `θ = (h*)'`, `s₀ = h'(0)` and `π = π*(C)`, where `θ` has the required
properties by §0.1; so they form the polyhedron of §3.2, and they are unique when `h'(0) = −∞`.
Yang–Zhang's Corollary 15 (p. 13) is a sufficient condition of the same kind, for a graph of
strongly active pairs.

*Needs:* §0.1, §2.3, §3.1, §3.2.

**Checks.**

* In the two-point example of §1.1 with `ε < 1/2`, the potentials are the pairs of the first Check
  of §3.2, which is the family computed in §2.4.

### 3.4 Dependence on the cost

In the setting of §3.1 (positive weights of mass `1`, `ε > 0`), with `h` strictly convex and
superlinear (differentiability of `h` is not used), prove that `C ↦ regularizedValue h ε C a b` is
concave and differentiable on the space of real matrices, with derivative
`H ↦ ∑_{i,j} π*_{ij}(C) H_{ij}`; that is, its gradient at `C` for the Frobenius inner product is
`π*(C)`, the form of Tau Ceti's `Matrix.hasGradientAt_entropicTransportValue`. The proof is direct. The value is
concave as a minimum of affine functions of `C`. The minimizer depends continuously on `C`, by
uniqueness and compactness. Using `π*(C)` and `π*(C + H)` as competitors gives
`⟨H, π*(C + H)⟩ ≤ V(C + H) − V(C) ≤ ⟨H, π*(C)⟩`, so the remainder is at most
`‖H‖ ‖π*(C + H) − π*(C)‖ = o(‖H‖)`. For `h = klFun` it specializes to the cost derivative of
OptimalTransport §13.4; the marginal derivatives and Sinkhorn divergences of that section stay
there.

*Needs:* §3.1.

**Checks.**

* In the two-point example with `ε ≤ 1/2`, raising the off-diagonal cost leaves the optimizer and
  the value `ε/2` unchanged, and the derivative in the off-diagonal entries is `0`; raising a
  diagonal entry `C_{00}` by `δ` raises the value by `δ/2` to first order.

### Examples

The two-point sparse problem with its polyhedron of potentials; the finite form of the optimality
system for `klFun`, `π_{ij} = a_i b_j exp((f_i + g_j − C_{ij})/ε)`.

### Dependencies

§3.1 and §3.4 use §0.2 and §1.1. §3.2 uses Mathlib. §3.3 uses §0.1, §2.3, §3.1 and §3.2.

## Layer 4: the generalized Sinkhorn algorithm

The setting is that of §§2.1–2.4; §4.2 takes `X` and `Y` Polish with their Borel σ-algebras.

### 4.1 Alternating transforms

Define `TauCeti.regularizedSinkhorn h ε c μ ν ψ₀ n`, the sequence of pairs `(φ_n, ψ_n)`, `n ≥ 0`,
obtained from a bounded measurable `ψ₀` by `φ_n = ` the transform of `ψ_n` in the `x` variable and
`ψ_{n+1} = ` the transform of `φ_n` in the `y` variable (§2.2). Write `π_n` for the candidate
`(μ ⊗ ν).withDensity ((h*)' ∘ ((φ ⊕ ψ − c)/ε))` of the pair `(φ_n, ψ_n)` and `π'_n` for that of
`(φ_n, ψ_{n+1})`. Prove that `π_n` has first marginal `μ` and `π'_n` has second marginal `ν`,
exactly; that the dual values are nondecreasing along
`(φ_0, ψ_0), (φ_0, ψ_1), (φ_1, ψ_1), (φ_1, ψ_2), …`; and that every pair after `(φ_0, ψ_0)` can be
normalized by the gauge so that `φ − ε h'(1)/2` and `ψ − ε h'(1)/2` are bounded by `2M`.

*Needs:* §2.1, §2.2.

**Checks.**

* The first marginal of `π_n` is `μ`, whatever `ψ_n` was.
* For `klFun`, `φ_n(x) = −ε log ∫ exp((ψ_n(y) − c(x, y))/ε) dν(y)`.

### 4.2 Convergence for bounded costs

Prove that the dual values converge to the regularized cost; that the normalized potentials are
precompact in `L^p(μ) × L^p(ν)` for every `1 ≤ p < ∞`, by the compactness of the transform, which is
proved here: the transform is a `1`-Lipschitz compact operator from `L^∞(μ)` to `L^p(ν)` for
every `1 ≤ p < ∞` (Di Marino–Gerolin, Proposition D.1, p. 15, whose compactness proof uses Lusin's
theorem on the Polish space `X × Y`, Tau Ceti's
`Measurable.exists_isClosed_measure_sdiff_lt_continuousOn`);
that each of their limit points is a pair of optimal potentials, by the closed graph of the
transform (§2.2) and the uniqueness of the maximizer in each variable; and that the densities of
`π_n` and `π'_n` converge in `L^p(μ ⊗ ν)` to the density of the optimal coupling (Di
Marino–Gerolin, Theorem 4.1, p. 8, with the proof in their Appendix D, pp. 15–17). When the
potentials are unique (§2.4), the normalized potentials converge. Di Marino–Gerolin state
convergence of the potentials without that hypothesis; the target here is the statement above,
whose coupling part follows from the potential part because the optimal coupling is unique and
`(h*)'` is continuous.

*Needs:* §2.3, §2.4, §4.1; Tau Ceti `Measurable.exists_isClosed_measure_sdiff_lt_continuousOn`.

### 4.3 The entropic case

For `klFun` and `ψ₀ = 0`, let `R = (μ.prod ν).withDensity (fun z ↦ ENNReal.ofReal (exp (−c z / ε)))`
be the Gibbs measure. Prove that `π_0, π'_0, π_1, π'_1, …` are the successive half-steps of
proportional fitting started from `R`, fitting the first marginal first, as built in
OptimalTransport §13.7: `π'_n = R.proportionalFitting μ ν (n + 1)` and
`π_n = (R.proportionalFitting μ ν n).fitLaw Prod.fst μ` for every `n`.

*Needs:* §4.1; OptimalTransport §13.7; Tau Ceti `MeasureTheory.Measure.fitLaw` and
`MeasureTheory.Measure.proportionalFitting`.

### Examples

The soft and quadratic transforms on two points; the coincidence with proportional fitting.

### Dependencies

§§4.1–4.2 use §§2.1–2.4. §4.3 uses §4.1 and OptimalTransport §13.7.

## Layer 5: the small-regularization limit

In this layer `h` is a superlinear penalty function, `μ` and `ν` are probability measures, `c` is
a cost with a lower bound `lb`, and `P` is a probability measure on `X × Y`. Write
`C_ε = regularizedTransportCost h ε c μ ν P lb` and `C₀ = transportCostBddBelow c μ ν lb`, its
value at `ε = 0` (§1.1). An *optimal plan* is a coupling of cost `C₀`.

### 5.1 Monotonicity in ε

Prove that `ε ↦ C_ε` is nondecreasing; that it is less than `⊤` for one `ε > 0` exactly when it
is for every `ε > 0`, namely when some coupling has finite cost and finite penalty; that it is
then concave on `(0, ∞)`, as an infimum of affine functions of `ε`; and that
`⨅ ε > 0, C_ε = ⨅ π, ⨅ (hπ : IsCoupling π μ ν), ⨅ (_ : densityPenalty h π P ≠ ∞), planCostBddBelow π hπ lb`,
the infimum of the cost over the couplings of finite penalty, to which `C_ε` converges as
`ε ↓ 0` and which can exceed `C₀`. For relative entropy and a cost with values in `ℝ≥0∞` these are
Tau Ceti's `TauCeti.iInf_entropicTransportCost` and
`TauCeti.tendsto_entropicTransportCost_nhdsGT_zero`.

*Needs:* §1.1.

**Checks.**

* For `μ = ν` uniform on `[0, 1]`, `P = μ ⊗ ν`, `c = 1` off the diagonal and `0` on it, every
  coupling of finite penalty is absolutely continuous with respect to `μ ⊗ ν`, which gives the
  diagonal measure `0`, so `C_ε = 1 > 0 = C₀` for every `ε > 0`, and the optimal coupling is
  `μ ⊗ ν` for every `ε > 0`, which is not an optimal plan.

### 5.2 Recovery of couplings and convergence of values

In this section `P = μ ⊗ ν`. Define two recovery hypotheses, as `Prop`-valued definitions with
the bodies given.

* *Finite-penalty recovery*, for probability measures `μ`, `ν`:
  `TauCeti.FinitePenaltyRecovery h c μ ν lb` is
  `∀ π (hπ : IsCoupling π μ ν), ∀ δ : ℝ, 0 < δ → ∃ σ (hσ : IsCoupling σ μ ν), densityPenalty h σ (μ.prod ν) ≠ ∞ ∧ planCostBddBelow σ hσ lb ≤ planCostBddBelow π hπ lb + δ`.
  Its model is the hypothesis of Tau Ceti's
  `TauCeti.tendsto_entropicTransportCost_transportCost_of_forall_exists`, which is the case of
  relative entropy and of a cost with values in `ℝ≥0∞`.
* *Weak recovery*, for `μ : ProbabilityMeasure X`, `ν : ProbabilityMeasure Y` on Polish spaces
  with their Borel σ-algebras (Conventions, item 5). `TauCeti.WeakRecovery h c μ ν lb` says that for every
  `π : ProbabilityMeasure (X × Y)` coupling `μ` and `ν` there is a sequence
  `σ : ℕ → ProbabilityMeasure (X × Y)` of couplings of `μ` and `ν` with
  `densityPenalty h (σ k) (μ.prod ν) ≠ ∞` for every `k`, `Tendsto σ atTop (𝓝 π)`, and
  `limsup_k planCostBddBelow (σ k) (hσ k) lb ≤ planCostBddBelow π hπ lb`.
  Its model is the field `exists_recovery` of Tau Ceti's `TauCeti.HasRecoveryPlans`, which cannot
  be used here: that structure is for costs with values in `ℝ≥0∞`, along a filter, and has
  neither a lower bound nor the requirement of finite penalty.

Prove that finite-penalty recovery holds exactly when `C_ε → C₀` as `ε ↓ 0`, by §5.1, and that
weak recovery implies it.

The tool is the block approximation (Carlier–Duval–Peyré–Schmitzer; invoked for general `h` by Di
Marino–Gerolin on p. 14). For measurable maps `p : X → ι`, `q : Y → κ` to finite types with
measurable singletons and a coupling `π` of `μ`, `ν`, the block approximation is
`(μ.prod ν).fitLaw (Prod.map p q) (π.map (Prod.map p q))`: on each cell `p⁻¹(i) × q⁻¹(j)` it is
`μ ⊗ ν` rescaled to the mass that `π` gives the cell. Prove
`π.map (Prod.map p q) ≪ (μ.prod ν).map (Prod.map p q)` for every coupling `π`: a cell of
`μ ⊗ ν`-measure `0` has `μ`- or `ν`-measure `0` in one factor, so `π` does not charge it. This is
the hypothesis of Tau Ceti's `TauCeti.IsCoupling.isCoupling_fitLaw_prodMap`, so the block
approximation is a coupling of `μ` and `ν` with the cell masses of `π`, and no statement of this
section carries an absolute-continuity hypothesis. Prove that its penalty is finite,
`densityPenalty h _ (μ.prod ν) ≠ ∞`, for every function `h : ℝ → ℝ`, because its density with
respect to `μ ⊗ ν` takes finitely many values; this needs no hypothesis on `h` and none of
absolute continuity. For relative entropy these facts are Tau Ceti's
`TauCeti.IsCoupling.exists_isCoupling_klDiv_ne_top_map_prodMap_eq`. On Polish spaces, prove that
for every coupling `π` and every sequence `δ_k > 0` tending to `0` there are compact sets `K_k`,
`L_k` with `μ(K_kᶜ) + ν(L_kᶜ) ≤ 1/k` and measurable maps `p_k`, `q_k` to finite types such that
each cell `p_k⁻¹(i) × q_k⁻¹(j)` meeting `K_k × L_k` has diameter at most `δ_k`; and that the
block approximations of `π` for such maps converge weakly to `π`, by tightness and because a
continuous function is uniformly continuous near a compact set. The maps can be taken to refine
given measurable maps to finite types.

Prove recovery in two regimes:

1. *Partition cells.* For a real cost such that for every `η > 0` there are measurable maps `p`,
   `q` to finite types with `c (x, y) ≤ c (x', y') + η` whenever `p x = p x'` and `q y = q y'`,
   the hypothesis of Tau Ceti's `TauCeti.tendsto_entropicTransportCost_transportCost`; such a cost
   is bounded. The block approximation for `p`, `q` has cost within `η` of that of `π`, which
   gives finite-penalty recovery on arbitrary measurable spaces; on Polish spaces, refining the
   maps as above gives weak recovery.
2. *Continuous costs dominated by split terms.* On Polish spaces, for a continuous real cost with
   `|c (x, y)| ≤ a x + b y` for nonnegative `a`, `b` integrable for `μ` and `ν`, prove weak
   recovery, with convergence of the costs. With `δ_k` small enough that `c` varies by at most
   `1/k` on the cells meeting `K_k × L_k`, the costs of `π` and of its block approximation differ
   by at most `1/k` on those cells, and on the others by at most
   `2 M (μ(K_kᶜ) + ν(L_kᶜ)) + 2 ∫ (2a − M)₊ dμ + 2 ∫ (2b − M)₊ dν` for every `M > 0`, as
   `|c| ≤ M + (2a − M)₊ ⊕ (2b − M)₊`. This covers costs of polynomial growth,
   `|c(x, y)| ≤ K(1 + d(x, x₀)^p + d(y, y₀)^p)` with marginals of finite `p`-th moment, for which
   the convergence of the values is Eckstein–Nutz's Proposition 3.1 (p. 9), proved there by another
   approximation; and it covers `c(x, y) = −x · y` with marginals of finite second moment. Strict
   convexity of `h`, a standing assumption of Eckstein–Nutz, is not needed. For a nonnegative
   cost and relative entropy, finite-penalty recovery in this regime is Tau Ceti's
   `TauCeti.IsCoupling.exists_isCoupling_klDiv_ne_top_lintegral_le_of_le_add`.

*Needs:* §0.2, §5.1; OptimalTransport §13.5; Mathlib `MeasureTheory.IsTightMeasureSet`; Tau Ceti
`MeasureTheory.Measure.fitLaw` and `TauCeti.IsCoupling.isCoupling_fitLaw_prodMap`.

**Checks.**

* The cost of the Check of §5.1 is in neither regime: it is not continuous, and for any finite
  partitions of `[0, 1]` some product cell contains both diagonal and off-diagonal points, on
  which it varies by `1`. Finite-penalty recovery fails for it: the diagonal coupling has cost
  `0` and every coupling of finite penalty has cost `1`.

### 5.3 Optimality of limit couplings

On Polish spaces, let `c` be lower semicontinuous. Prove that if `C_ε → C₀ < ⊤` as `ε ↓ 0`, every
weak cluster point, as `ε ↓ 0`, of couplings `π_ε` optimal for `C_ε` is an optimal plan, by the
lower semicontinuity of the cost on the coupling set (§1.3); for relative entropy
and a cost with values in `ℝ≥0∞` this is Tau Ceti's
`TauCeti.isOptimalCoupling_of_tendsto_of_entropicTransportCost`. For `P = μ ⊗ ν` and under weak
recovery (§5.2), prove that for every sequence `ε_n ↓ 0` the functionals
`π ↦ planCostBddBelow π hπ lb + ε_n * densityPenalty h π (μ.prod ν)` on the compact space
`Coupling μ ν` Γ-converge to `π ↦ planCostBddBelow π hπ lb`, in the sense of Tau Ceti's
`TauCeti.TendstoGamma`, which is stated for sequences of functionals: the lower bound is the lower semicontinuity of the cost, and a recovery
sequence for `π` is `σ_{k(n)}` with `k(n) → ∞` slowly enough that
`ε_n densityPenalty h σ_{k(n)} (μ.prod ν) → 0`. Convergence of the values alone does not give
Γ-convergence (Check). Di Marino–Gerolin's Proposition 3.8 (p. 7, the sentence after its item (b),
with the proof on p. 14) states the convergence of the values and of the optimal couplings for
bounded costs, with no continuity hypothesis; in that generality it is false, by the Check of
§5.1.

*Needs:* §1.3, §5.2; OptimalTransport §1.3, §10.6; Tau Ceti `TauCeti.TendstoGamma` and
`TauCeti.Coupling`.

**Checks.**

* Let `μ = ν` be uniform on `[0, 1]`, `Q = [0, 1/2]² ∪ [1/2, 1]²`, and `c = 0` on `Q`, `c = 1/2` on
  the antidiagonal `{y = 1 − x}` outside `Q`, and `c = 1` elsewhere. The cost is lower
  semicontinuous, and `C_ε → C₀ = 0`, because the coupling with density `2 · 1_Q` has cost `0` and
  finite penalty. The antidiagonal coupling `σ` has cost `1/2`, but couplings `σ_k` of finite
  penalty converging weakly to `σ` have `σ_k(Q) → 0` and give the antidiagonal measure `0`, so
  their costs tend to `1`: finite-penalty recovery holds and weak recovery fails.

### 5.4 Selection and first-order behaviour

On Polish spaces, let `c` be lower semicontinuous, `C₀ < ⊤`, `h` strictly convex, and suppose some
optimal plan `σ` has `densityPenalty h σ P < ∞`. Prove:

1. `C₀ ≤ C_ε ≤ C₀ + ε densityPenalty h σ P`;
2. among optimal plans there is exactly one, `π°`, of least penalty `densityPenalty h π° P`;
3. the couplings `π_ε` optimal for `C_ε` converge weakly to `π°`, and
   `densityPenalty h π_ε P → densityPenalty h π° P`;
4. the densities `dπ_ε/dP` converge to `dπ°/dP` in `L¹(P)`, so `π_ε → π°` in total variation;
5. `(C_ε − C₀)/ε → densityPenalty h π° P`.

Prove also Eckstein–Nutz's Proposition A.1 (p. 27): `C_ε − C₀ = O(ε)` exactly when some optimal
plan has finite penalty. The proof of 3: `∫ c dπ_ε ≥ C₀` and 1 give
`densityPenalty h π_ε P ≤ densityPenalty h π P` for every optimal `π`; cluster points are optimal
(§5.3) with penalty at most the least one, hence equal `π°` by 2 and lower semicontinuity. The
proof of 4: the midpoints `(π_ε + π°)/2` converge weakly to `π°`, so by lower semicontinuity and 3
the convexity gaps `∫ [h(ρ_ε)/2 + h(ρ°)/2 − h((ρ_ε + ρ°)/2)] dP` tend to `0`, where `ρ_ε`, `ρ°` are
the densities; by strict convexity of `h` this forces `ρ_ε → ρ°` in `P`-measure, because for fixed
`b` the gap `h(a)/2 + h(b)/2 − h((a + b)/2)` is nondecreasing in `|a − b|` and positive for
`a ≠ b`; and the densities are uniformly integrable (§0.2), as their penalties are bounded, so
Vitali's theorem gives convergence in `L¹(P)`. For relative entropy on arbitrary measurable
spaces, the corresponding statement is OptimalTransport §13.5, item 3, which this specializes only
on Polish spaces.

*Needs:* §0.2, §0.3, §1.2, §1.3, §5.3; Mathlib
`MeasureTheory.tendsto_Lp_finite_of_tendstoInMeasure`.

**Checks.**

* In the two-point example of §1.1, `π° = (δ_{(0,0)} + δ_{(1,1)})/2` with penalty `1/2`, and
  `C_ε = ε/2 = C₀ + ε densityPenalty h π° P` exactly for `ε ≤ 1/2`: the regularized optimizer is
  the unregularized one for small `ε`. For `klFun` the optimizer has full support for every
  `ε > 0` and is never optimal for `C₀`.

### Examples

The two-point example, where quadratic regularization is exact below `ε = 1/2`; the diagonal
counterexample, where regularization never reaches `C₀`; the antidiagonal example, where the
values converge and Γ-convergence fails.

### Dependencies

§5.1 uses §1.1. §§5.2–5.4 use §0.2, §0.3, §1.2, §1.3 and OptimalTransport §1.3, §10.6, §13.5.

## Layer 6: quadratic regularization

In this layer `X`, `Y` are Polish probability spaces `(X, μ)`, `(Y, ν)`, and `μ̃`, `ν̃` are probability
measures with `μ ∼ μ̃`, `ν ∼ ν̃`, `dμ/dμ̃ ∈ L²(μ̃)`, `(dμ/dμ̃)⁻¹ ∈ L^∞(μ̃)`, and likewise for `ν`
(Nutz, (2.1), p. 5); `P = μ̃ ⊗ ν̃`. The cost is a measurable `c : X × Y → ℝ` in `L²(P)` with
`c ≥ c₁ ⊕ c₂` for `c₁ ∈ L¹(μ) ∩ L¹(μ̃)` and `c₂ ∈ L¹(ν) ∩ L¹(ν̃)` (Nutz, (2.3), p. 5); coerced to
`EReal`, it has the lower bound `lb` with `lb.fst = c₁` and `lb.snd = c₂`.

The primal value is `C_ε = regularizedTransportCost quadPenalty ε (fun z ↦ (c z : EReal)) μ ν P lb`.
On couplings, `(ε/2) ‖dπ/dP‖²_{L²(P)} = ε densityPenalty quadPenalty π P + ε/2`, as `π` and `P` are
probability measures, so Nutz's value `inf_π ∫ c dπ + (ε/2) ‖dπ/dP‖²` is `C_ε + ε/2`, with the
same optimal coupling. The dual value, for `f` and `g` integrable for `μ` and `ν`, is
`TauCeti.quadraticDualValue ε c μ ν μ̃ ν̃ f g = (∫ f dμ + ∫ g dν : EReal) − (1/(2ε)) * ∫⁻ z, ENNReal.ofReal ((f z.1 + g z.2 − c z)₊²) ∂P`,
in Nutz's normalization. When `(μ̃, ν̃) = (μ, ν)`, for bounded `f`, `g`, `c` it is
`regularizedDualValue quadPenalty ε c μ ν (f − ε/2) (g − ε/2) + ε/2`, because
`ε h*((u − ε)/ε) = u₊²/(2ε) − ε/2` for `h = quadPenalty`: potentials in Nutz's normalization are
then the potentials of §2.1 shifted by `ε/2` each. For another reference there is no such
identity: `regularizedDualValue` integrates the conjugate against `μ ⊗ ν`, and
`quadraticDualValue` against `μ̃ ⊗ ν̃`.

### 6.1 Projection and duality for square-integrable costs

Define `TauCeti.quadraticDualValue` (above) and prove: invariance under the gauge
`(f + a, g − a)`; dependence only on the almost-everywhere classes of `f` and `g`; the identity
with `regularizedDualValue quadPenalty` stated above, for bounded `f`, `g`, `c` and
`(μ̃, ν̃) = (μ, ν)`; and weak duality,
`quadraticDualValue ε c μ ν μ̃ ν̃ f g ≤ planCostBddBelow π hπ lb + ε * densityPenalty quadPenalty π P + ε/2`
for every coupling `π`, by Young's inequality `s t ≤ s₊²/(2ε) + ε t²/2` for `t ≥ 0`.

Prove Nutz's Theorem 2.2 (p. 7), with the general `ε` of his Remark 2.3 (p. 8): strong duality,
`C_ε + ε/2 = ⨆ (f, g), quadraticDualValue ε c μ ν μ̃ ν̃ f g` over `f ∈ L¹(μ)`, `g ∈ L¹(ν)`,
that is, between `inf_π ∫ c dπ + (ε/2) ‖dπ/dP‖²` and
`sup ∫ f dμ + ∫ g dν − (1/(2ε)) ∫ (f ⊕ g − c)₊² dP`; the unique optimal density is the
`L²(P)`-projection of `−c/ε` onto the closed convex set of coupling densities, characterized by
the variational inequality; there exist measurable potentials, and for measurable `f`, `g` the
following are equivalent: `(f ⊕ g − c)₊/ε` is the optimal density; it is the density of some
coupling; `(f, g)` solves the dual problem; `(f, g)` satisfies the two marginal equations
`∫ (f(x) + g(y) − c(x, y))₊ dν̃(y) = ε (dμ/dμ̃)(x)` and
`∫ (f(x) + g(y) − c(x, y))₊ dμ̃(x) = ε (dν/dν̃)(y)` almost everywhere. The proof of existence
approximates the constraint set by finitely many linear constraints (Nutz, Lemma 5.4, p. 25,
Lemma 5.5, p. 26, Proposition 5.8, p. 28). In the symmetric case `(X, μ, μ̃) = (Y, ν, ν̃)` with
symmetric `c`, prove that the potentials can be taken equal.

*Needs:* §0.2, §1.1, §1.2; Mathlib `MeasureTheory.Lp`,
`exists_norm_eq_iInf_of_complete_convex` and `norm_eq_iInf_iff_real_inner_le_zero`.

**Checks.**

* For `c ≡ 0`, `μ = ν = (1 − λ)δ₀ + λδ₁` and `μ̃ = ν̃` uniform on `{0, 1}`, with `0 < λ ≤ 1/4`, the
  potentials `f = g = (2 − 4λ, −2 + 8λ)` at `ε = 1` give the optimal density `(f ⊕ f)₊`, equal to
  `4 − 8λ`, `4λ`, `4λ` and `0` at `(0, 0)`, `(0, 1)`, `(1, 0)`, `(1, 1)` (Nutz, Example A.1, p. 33),
  the coupling of the Check of §1.1.
* For `X = Y = ℝ^d`, `(μ̃, ν̃) = (μ, ν)` with finite second moments and `c(x, y) = −x · y`, the cost
  is in `L²(P)`, as `∫ |x · y|² d(μ ⊗ ν) ≤ ∫ |x|² dμ ∫ |y|² dν`, and it is bounded below by
  `−|x|²/2 − |y|²/2`, so the layer applies.

### 6.2 Potentials

Prove that one potential determines the other (Nutz, Lemma 2.4, p. 9).

Prove uniqueness under connectedness. Let `c` be continuous on `spt μ × spt ν`, and let `(f, g)`,
`(f', g')` be potentials that are continuous on `spt μ` and `spt ν`, such that every `x ∈ spt μ`
has some `y ∈ spt ν` with `f(x) + g(y) > c(x, y)`, and every `y ∈ spt ν` has some such `x`. If
`spt μ` or `spt ν` is connected, then `f − f'` and `g' − g` are equal to one constant on the
supports. The argument is that of §2.4, item 2: the two continuous densities agree on
`spt μ × spt ν`, so `f ⊕ g = f' ⊕ g'` on the relatively open set where they are positive, and
`f − f'` is locally constant on `spt μ`. Prove that potentials have versions with these properties
when `c(·, y)` and `c(x, ·)` are uniformly continuous, uniformly in the other variable, and either
`(μ̃, ν̃) = (μ, ν)` (Nutz, Lemma 2.5) or the densities `dμ/dμ̃`, `dν/dν̃` and their inverses are
bounded and Lipschitz with `c` bounded and Lipschitz (Nutz, Lemma 2.6): the continuous versions
satisfy the marginal equations of §6.1 at every point of the supports, by continuity of both
sides, and the right sides are positive. Nutz's Theorem 3.7 (p. 16) is the case `X = Y = ℝ^d`
with `μ` equivalent to Lebesgue measure on its support and `c` Lipschitz and differentiable near
`spt μ × spt ν`, when `spt μ` is the closure of its connected interior; its proof goes through
Rademacher's theorem, which this argument does not need.

Prove, for finitely supported marginals and a product reference `μ̃ ⊗ ν̃` with positive weights,
that the family of all potentials is the polytope of Nutz's Theorem 3.5 (p. 14): by §6.1 the
potentials are the admissible pairs of §3.2 for `w = μ̃ ⊗ ν̃`, `θ(s) = s₊`, `s₀ = 0` and `π` the
optimal coupling, and §3.2 describes them.

*Needs:* §3.2, §6.1.

### Dependencies

§6.1 uses §0.2, §1.1 and §1.2. §6.2 uses §3.2 and §6.1.

## Layer 7: path-space formulation

### 7.1 Reduction to the static problem

Let `Ω` be a measurable space, `e : Ω → X × Y` measurable, `R` a probability measure on `Ω`, `ε > 0`,
`h` a superlinear penalty function, `μ`, `ν` probability measures and `c` a cost with a lower bound
`lb`. Define
`TauCeti.dynamicRegularizedTransportCost h ε c R e μ ν lb = ⨅ (Q : Measure Ω) (hQ : IsCoupling (Q.map e) μ ν), planCostBddBelow (Q.map e) hQ lb + ε * densityPenalty h Q R`
in `EReal`: the cost of `Q` is the cost of the coupling `Q.map e`. Prove that it does not depend
on `lb`; that it equals `regularizedTransportCost h ε c μ ν (R.map e) lb`; that `Q ↦ Q.map e`
sends optimal `Q` to optimal couplings; and that for every coupling `π ≪ R.map e`, the measure
`Q_π = R.fitLaw e π`, which is `R` reweighted by `(dπ/d(R.map e)) ∘ e`, has `Q_π.map e = π` and
`densityPenalty h Q_π R = densityPenalty h π (R.map e)`, so that `Q_π` is optimal when `π` is. For
strictly convex `h` and value less than `⊤`, prove that at most one `Q` is optimal, by the
argument of §1.2 on `Ω` (the constraint set `{Q | IsCoupling (Q.map e) μ ν}` is convex and the
cost is affine on it), and that `Q` is optimal exactly when `Q = Q_π` for an optimal coupling
`π`; so an optimal `Q` exists exactly when an optimal coupling does, which §1.3 gives on Polish
`X`, `Y` for a lower semicontinuous cost. The proof of the reduction is the behaviour of the
penalty under images with its equality case (§0.3): every admissible `Q` has objective at least
that of `Q.map e`, and `Q_π` has the same objective as `π`. Prove the bridge to relative entropy:
for `c ≡ 0` and `klFun`, the value at `ε = 1` is the coercion of Tau Ceti's
`TauCeti.dynamicSchroedingerValue R e μ ν`, so that the reduction specializes to
`TauCeti.dynamicSchroedingerValue_eq_schroedingerValue` (OptimalTransport §13.11).

*Needs:* §0.3, §1.1, §1.2; OptimalTransport §13.11; Tau Ceti `MeasureTheory.Measure.fitLaw`,
`TauCeti.dynamicSchroedingerValue` and `TauCeti.schroedingerValue`.

**Checks.**

* For `Ω = X × Y` and `e` the identity, the dynamic problem is the static one.
* The optimal `Q` has density a function of the endpoints only; for relative entropy, the
  factorization `f(X₀) g(X₁)` of that density is a further property of the exponential
  (OptimalTransport §13.11), which does not hold for `quadPenalty`.

### Dependencies

§7.1 uses §0.3, §1.1, §1.2 and OptimalTransport §13.11.

## Statements that must not enter the library

* The potentials of regularized transport are unique up to one additive constant. False for
  `quadPenalty` (§2.4); true under the conditions of §2.4, in particular when `h'(0) = −∞`.
* The optimal coupling is equivalent to the reference measure. False in general when `h'(0) > −∞`:
  the two-point example of §1.1 for `ε < 1/2`, and Nutz's Example A.1 (Check of §1.1) with constant
  cost. For `P = μ ⊗ ν` and a bounded cost it holds when `ε (h'(1) − h'(0)) > 2 min {Δ_X(c), Δ_Y(c)}`, in
  particular when `h'(0) = −∞` (§2.4).
* The optimal coupling does not depend on the choice of product reference equivalent to `μ ⊗ ν`.
  True for relative entropy; false for `quadPenalty` (§1.1; Nutz, Remark 2.1(a), p. 6).
* The regularized cost is a penalty projection of a Gibbs measure. Only relative entropy turns the
  cost into a change of reference (OptimalTransport §13.1).
* The optimal density factorizes as `a(x) b(y) K(x, y)`. Only for relative entropy.
* The cost of a coupling is the Bochner integral of the cost. The Bochner integral is `0` for a
  cost that is not `π`-integrable, so couplings of infinite cost would cost nothing; the cost of
  a coupling is `TauCeti.planCostBddBelow` (Pinned conventions).
* The cost of a coupling is defined for every measurable real cost. Without an integrable split
  lower bound it can be `∞ − ∞`: for `c(x, y) = x − y` and `μ = ν` a Cauchy law, the diagonal
  coupling has cost `0` and the product coupling has no cost.
* A penalty function is nonnegative, or `∫ h(dπ/dP) dP` is nonnegative for finite measures of any
  mass. `t log t` is a penalty function and is negative on `(0, 1)`; for it, `P = 2 P₀` and
  `π = P₀` with `P₀` a probability measure, the density is `1/2` and the integral is `−log 2`.
  Jensen's inequality needs equal masses. Every measure in this roadmap is a probability measure,
  and `densityPenalty` returns a junk value otherwise (Pinned conventions).
* The regularized cost is nonnegative, or its dual value can be truncated at `0`. Both can be
  negative for a signed cost (Check of §1.1).
* The regularized cost tends to the transport cost as `ε ↓ 0` for every bounded measurable cost,
  and limits of optimal couplings are optimal plans. False for the diagonal cost of §5.1; the
  values converge exactly under finite-penalty recovery (§5.2). Di Marino–Gerolin's
  Proposition 3.8 is stated without it.
* Convergence of the values `C_ε → C₀` gives Γ-convergence of the regularized functionals to the
  transport functional. False (Check of §5.3); it needs weak recovery (§5.2).
* The debiased value `C_ε(μ, ν) − (C_ε(μ, μ) + C_ε(ν, ν))/2` is nonnegative for general `h`.
  Di Marino–Gerolin (p. 7) record this as open; the positive-kernel proof of Feydy et al. is special
  to relative entropy.
* The penalty satisfies a chain rule with equality under disintegration. Only the inequality for
  images holds in general (§0.3); the composition-product identity of relative entropy
  (OptimalTransport §11.1) is special to it, and Hernández–Tangpi (Definition 3.3, p. 5,
  Assumptions 3.5 and 3.10) have to assume super- or subadditivity to replace it.
* Strong duality with dual attainment holds for unbounded costs and general `h`. Proved here only for
  bounded costs (Layer 2) and for quadratic regularization with costs in `L²(P)` (Layer 6).
* The Sinkhorn potentials converge. Proved here only up to subsequences, and for the whole sequence
  when the potentials are unique (§4.2); Di Marino–Gerolin's Theorem 4.1 asserts it in general.
* `C_ε − C₀` behaves like `ε log(1/ε)` for every `h`. The rate depends on `h`; for `powPenalty p` it
  is a power of `ε` (Eckstein–Nutz, Corollary 3.14, p. 19).

## Scope and ownership

This roadmap owns penalty functions, the penalty functional `π ↦ ∫ h(dπ/dP) dP` for superlinear `h`
with its variational formula, lower semicontinuity and behaviour under images, and optimal transport
regularized by it against an explicit reference, for extended-real costs bounded below by
integrable split terms: existence, uniqueness and stability of optimizers, duality and potentials,
the `(c, ε, h)`-transform, the generalized Sinkhorn algorithm, the finite problem, the
small-regularization limit with the selection of the least-penalty optimal plan, quadratic
regularization with square-integrable costs, and the reduction of the path-space problem. It
also proves the lemmas about OptimalTransport's signed cost of a coupling that it uses and that
the library lacks: its elementary algebra (§1.1) and its lower semicontinuity without upper
semicontinuity of the split terms (§1.3). The definitions stay OptimalTransport's.

OptimalTransport owns couplings, transport costs, the signed cost of a coupling (its §1.1),
Kantorovich duality, Γ-convergence and, in its Layer 13, everything specific to relative
entropy: the Gibbs-measure identity and the static Schrödinger problem, the exponential form and integrability of Schrödinger potentials, Sinkhorn
divergences and their positivity, entropic barycenters, iterative proportional fitting with its
Pythagorean identities, matrix scaling and Hilbert's projective metric, and Brownian Schrödinger
bridges with Schilder's principle. The general theorems here specialize to `klFun` through the
bridges of §§1.1, 2.1, 4.3 and 7.1. Where a general theorem here contains an entropic theorem of
OptimalTransport as a special case (§§2.3, 3.4, 5.1–5.3 and 5.4 against §§13.3, 13.4 and 13.5),
the entropic statement is that roadmap's and is not restated; where the entropic theorem is
stronger (§13.5's total-variation convergence on arbitrary measurable spaces), it stays there.
Mathlib owns the Kullback–Leibler divergence. The convex analysis used here is one-dimensional or
finite and is built here (§§0.1 and 3.4); the only convex-analysis result consumed is Tau Ceti's
Fenchel–Rockafellar theorem, in §2.5.

Outside this roadmap: general `f`-divergences and regularization by penalties of linear growth,
such as the squared Hellinger distance and total variation (Terjék–González-Sánchez);
convergence rates as `ε ↓ 0` beyond the first-order behaviour of §5.4 (Eckstein–Nutz's
Theorems 3.3 and 3.8; Cardoso-Perelló–González-Sanz–Nutz); sample complexity and central limit
theorems; the geometry, sparsity and regularity of optimal supports and potentials as `ε ↓ 0`
(Nutz's Theorem 4.1, González-Sanz–Nutz, Wiesel–Xu, Gvalani–Koch and their sequels); quantitative
stability (Bayraktar–Eckstein–Zhang's Theorem 3.3); multi-marginal and barycentric problems;
measures and references that are not probability measures; unbalanced transport with penalties on
the marginals (Liero–Mielke–Savaré); convergence rates of algorithms; and quantum transport.

## Exact supplier contracts

### From Mathlib

* `InformationTheory.klDiv`, `InformationTheory.klFun`, `InformationTheory.klDiv_eq_lintegral_klFun`
  (`Mathlib/InformationTheory/KullbackLeibler/Basic.lean`): for finite measures,
  `klDiv μ ν = if μ ≪ ν then ∫⁻ x, ENNReal.ofReal (klFun (μ.rnDeriv ν x).toReal) ∂ν else ∞`.
* `InformationTheory.strictConvexOn_klFun`, `InformationTheory.continuous_klFun`,
  `InformationTheory.klFun_one`, `InformationTheory.klFun_nonneg`,
  `InformationTheory.hasDerivAt_klFun` (`Mathlib/InformationTheory/KullbackLeibler/KLFun.lean`).
* `MeasureTheory.Measure.rnDeriv`, `MeasureTheory.Measure.withDensity`, `MeasureTheory.Measure.map`,
  `MeasureTheory.Measure.prod`.
* `ConvexOn`, `StrictConvexOn`, the right derivative `derivWithin f (Set.Ioi x) x`, and
  `ConvexOn.monotoneOn_rightDeriv` (`Mathlib/Analysis/Convex/Deriv.lean`), which is for interior
  points; the slope `h'(0)` at the boundary point `0` is defined in this roadmap (Pinned
  conventions).
* `MeasureTheory.ProbabilityMeasure` with the topology of weak
  convergence, `BoundedContinuousFunction`, `MeasureTheory.IsTightMeasureSet` and Prokhorov's
  theorem `isCompact_closure_of_isTightMeasureSet` (`Mathlib/MeasureTheory/Measure/Prokhorov.lean`),
  `MeasureTheory.Lp` and `ContinuousMap`.
* `MeasureTheory.UnifIntegrable` and `MeasureTheory.tendsto_Lp_finite_of_tendstoInMeasure`
  (`Mathlib/MeasureTheory/Function/UniformIntegrable.lean`): uniform integrability and Vitali's
  convergence theorem, used in §§0.2 and 5.4.
* `EReal`, for the values of signed costs (§1.1).
* `RealRMK.rieszMeasure` and `RealRMK.integral_rieszMeasure`
  (`Mathlib/MeasureTheory/Integral/RieszMarkovKakutani/Real.lean`): the Riesz–Markov–Kakutani
  theorem for positive linear functionals on continuous functions, used in §2.5.
* `SimpleGraph.ConnectedComponent` and `SimpleGraph.Reachable`
  (`Mathlib/Combinatorics/SimpleGraph/Connectivity/Connected.lean`), used in §3.2.
* `exists_norm_eq_iInf_of_complete_convex` and `norm_eq_iInf_iff_real_inner_le_zero`
  (`Mathlib/Analysis/InnerProductSpace/Projection/Minimal.lean`): existence of the nearest point of
  a complete convex set and its variational inequality, used in §6.1.
* `WithLp 2 (E × F)` with its inner product (`Mathlib/Analysis/InnerProductSpace/ProdL2.lean`),
  `MeasureTheory.tendstoInMeasure_of_tendsto_eLpNorm` and
  `MeasureTheory.TendstoInMeasure.exists_seq_tendsto_ae`
  (`Mathlib/MeasureTheory/Function/ConvergenceInMeasure.lean`), used in §2.3;
  `MeasureTheory.Measure.support` (`Mathlib/MeasureTheory/Measure/Support.lean`), used in §2.4.

### From Tau Ceti

* `TauCeti/Analysis/Convex/FenchelRockafellar.lean`: `TauCeti.fenchelRockafellar_of_continuousAt`,
  Fenchel–Rockafellar duality on real normed spaces under a continuity qualification, with dual
  attainment, used in §2.5 only.
* `TauCeti/MeasureTheory/Function/Lusin.lean`:
  `Measurable.exists_isClosed_measure_sdiff_lt_continuousOn`, Lusin's theorem, used in §4.2.
* `TauCeti/Analysis/InnerProductSpace/Projection/Minimal.lean`:
  `TauCeti.exists_tendsto_sum_smul_of_isBounded_range` and
  `TauCeti.exists_tendsto_mem_convexHull_image_Ici`, Mazur's lemma in a complete real inner
  product space (finite convex combinations of the tails of a bounded sequence converge in norm),
  used in §2.3.
* `TauCeti/MeasureTheory/OptimalTransport/Coupling.lean`: `TauCeti.IsCoupling π μ ν` and the
  bundled `TauCeti.Coupling μ ν`.
* `TauCeti/MeasureTheory/OptimalTransport/Cost/Basic.lean`: `TauCeti.transportCost`,
  `TauCeti.IsOptimalCoupling`.
* `TauCeti/MeasureTheory/OptimalTransport/Cost/BoundedBelow.lean`:
  `TauCeti.IntegrableSplitLowerBound c μ ν`, a structure with fields `fst`, `snd`,
  `integrable_fst`, `integrable_snd` and `le_cost`; `TauCeti.planCostBddBelow π hπ lb` and
  `TauCeti.transportCostBddBelow c μ ν lb`, both in `EReal`;
  `TauCeti.planCostBddBelow_congr_lowerBound` and `TauCeti.transportCostBddBelow_congr_lowerBound`,
  independence of the lower bound; `TauCeti.transportCostBddBelow_coe_eq_transportCost`, agreement
  with `transportCost`; and `TauCeti.lowerSemicontinuous_planCostBddBelow`, lower semicontinuity on
  `Coupling μ ν` for a lower semicontinuous cost with upper semicontinuous split terms.
* `TauCeti/MeasureTheory/OptimalTransport/Duality/Basic.lean`: `TauCeti.kantorovichDualValue`.
* `TauCeti/MeasureTheory/OptimalTransport/Compactness.lean`:
  `TauCeti.isCompact_setOfPred_isCoupling_of_polishSpace`.
* `TauCeti/MeasureTheory/Measure/LowerSemicontinuousLintegral.lean`:
  `TauCeti.lowerSemicontinuous_lintegral_probabilityMeasure` and
  `TauCeti.le_liminf_lintegral_of_tendsto_probabilityMeasure`.
* `TauCeti/MeasureTheory/OptimalTransport/Entropic/Basic.lean`: `TauCeti.entropicTransportCost`,
  `TauCeti.schroedingerValue`.
* `TauCeti/MeasureTheory/OptimalTransport/Entropic/Duality.lean`: `TauCeti.entropicDualValue`,
  `TauCeti.exists_entropicDualValue_eq_toReal_entropicTransportCost`.
* `TauCeti/MeasureTheory/OptimalTransport/Entropic/ZeroTemperature.lean`:
  `TauCeti.iInf_entropicTransportCost`, `TauCeti.tendsto_entropicTransportCost_nhdsGT_zero`,
  `TauCeti.tendsto_entropicTransportCost_transportCost_of_forall_exists`,
  `TauCeti.tendsto_entropicTransportCost_transportCost`,
  `TauCeti.IsCoupling.isCoupling_fitLaw_prodMap`,
  `TauCeti.IsCoupling.exists_isCoupling_klDiv_ne_top_map_prodMap_eq`,
  `TauCeti.IsCoupling.exists_isCoupling_klDiv_ne_top_lintegral_le_of_le_add` and
  `TauCeti.isOptimalCoupling_of_tendsto_of_entropicTransportCost`: the entropic statements that
  Layer 5 generalizes, and the block approximation it reuses.
* `TauCeti/MeasureTheory/OptimalTransport/Entropic/Dynamic.lean`: `TauCeti.dynamicSchroedingerValue`,
  `TauCeti.dynamicSchroedingerValue_eq_schroedingerValue`.
* `TauCeti/InformationTheory/KullbackLeibler/Projection.lean`: `MeasureTheory.Measure.fitLaw`.
* `TauCeti/Data/Matrix/EntropicTransport.lean`: `Matrix.entropicTransportObjective`,
  `Matrix.entropicTransportValue` and `Matrix.hasGradientAt_entropicTransportValue`, for real
  weights `a : ι → ℝ`, `b : κ → ℝ` and a real `ε`, with Tau Ceti's `Matrix.transportPolytope a b`:
  the finite entropic theory whose conventions §3.1 follows.
* `TauCeti/MeasureTheory/OptimalTransport/ProportionalFitting.lean`:
  `MeasureTheory.Measure.proportionalFittingStep` and `MeasureTheory.Measure.proportionalFitting`.
* `TauCeti/InformationTheory/KullbackLeibler/Variational.lean`:
  `TauCeti.klDiv_eq_iSup_boundedContinuousFunction_integral_sub_integral_exp_sub_one`,
  `TauCeti.lowerSemicontinuous_klDiv_probabilityMeasure`.
* `TauCeti/Topology/Semicontinuity/GammaConvergence.lean`: `TauCeti.TendstoGamma`.

### From other roadmaps

* [OptimalTransport](../OptimalTransport/README.md): §0.1 couplings; §1.1 the transport cost and
  the signed cost of a coupling; §1.3 compactness of coupling sets; §1.4 lower semicontinuity of
  the cost functional, with the signed cost for upper semicontinuous split terms; §2.1 the
  Kantorovich dual value; §10.6 Γ-convergence;
  §13.1 the entropic transport cost; §13.3 the entropic dual value; §13.5 the block
  approximation; §13.7 proportional fitting; §13.11 the dynamic Schrödinger value. §§1.6, 11.1,
  13.4 and 13.10 are cited for comparison only.

## Existing Lean work and coordination

* **Tau Ceti's optimal-transport library** implements OptimalTransport, including its signed
  cost interface and its entropic layer: `TauCeti.entropicTransportCost`,
  `TauCeti.entropicDualValue`, entropic duality, the zero-temperature limit, proportional fitting
  and the dynamic Schrödinger value. Each entropic declaration is a specialization target or a
  model for a general one here; none is restated. Its stability hypotheses
  `TauCeti.IsCostLiminfStable` and `TauCeti.HasRecoveryPlans`
  (`TauCeti/MeasureTheory/OptimalTransport/Stability.lean`) are for costs with values in `ℝ≥0∞`
  along a filter; §§1.4 and 5.2 state their analogues for a signed cost directly and do not
  instantiate them.
* **Tau Ceti's convex analysis** implements the Legendre–Fenchel conjugate
  `TauCeti.fenchelConjugate` and, for real-valued strictly convex superlinear functions on a whole
  finite-dimensional space, differentiability of their Legendre transform
  (`TauCeti/Analysis/Convex/Superlinear.lean`). This roadmap needs only the one-dimensional
  conjugate of a function on `[0, ∞)`, which those theorems do not cover, and builds it directly in
  §0.1. The one result of Tau Ceti's convex analysis it uses is Fenchel–Rockafellar duality,
  `TauCeti.fenchelRockafellar_of_continuousAt`, in §2.5.
* **Mathlib** has `InformationTheory.klDiv`, `InformationTheory.klFun` with its convexity,
  derivative and nonnegativity, and `InformationTheory.klDiv_eq_lintegral_klFun`. It has no
  general `f`-divergence, and no roadmap of this repository owns one. For a nonnegative `h`,
  `densityPenalty` has the shape of `klDiv_eq_lintegral_klFun`, so that its bridge to `klDiv` is
  that lemma.
* **Statlib** (`https://github.com/stat-lib/statlib`, Apache 2.0), which continues the
  TestingLowerBounds project, formalizes general `f`-divergences: `ProbabilityTheory.fDiv f μ ν`
  for a bundled `f : DivFunction` with values in `ℝ≥0∞`, equal to
  `∫⁻ x, f ((∂μ/∂ν) x) ∂ν + f.derivAtTop * μ.singularPart ν univ`, including divergences of
  linear growth, with convexity and data processing. For a nonnegative superlinear penalty function
  `h`, `derivAtTop = ∞`, and `densityPenalty h π P` and `fDiv (DivFunction.ofReal h _ _) π P` are
  the same quantity for probability measures. This roadmap develops independently the much smaller part
  it needs and adapts none of that code.

## References

* Erhan Bayraktar, Stephan Eckstein and Xin Zhang, *Stability and sample complexity of divergence
  regularized optimal transport*, Bernoulli 31 (2025); arXiv:2212.00367.
* Guillaume Carlier, Vincent Duval, Gabriel Peyré and Bernhard Schmitzer, *Convergence of entropic
  schemes for optimal transport and gradient flows*, SIAM J. Math. Anal. 49 (2017); arXiv:1512.02783.
* Simone Di Marino and Augusto Gerolin, *Optimal transport losses and Sinkhorn algorithm with
  general convex regularization*, arXiv:2007.00976v1 (2020).
* Stephan Eckstein and Marcel Nutz, *Convergence rates for regularized optimal transport via
  quantization*, Math. Oper. Res. (2024); arXiv:2208.14391.
* Camilo Hernández and Ludovic Tangpi, *Marginal flows of non-entropic weak Schrödinger bridges*,
  arXiv:2512.21261.
* Matthias Liero, Alexander Mielke and Giuseppe Savaré, *Optimal entropy-transport problems and a
  new Hellinger–Kantorovich distance between positive measures*, Invent. Math. 211 (2018);
  arXiv:1508.07941.
* Dirk Lorenz and Hinrich Mahler, *Orlicz space regularization of continuous optimal transport
  problems*, Appl. Math. Optim. 85 (2022); arXiv:2004.11574.
* Marcel Nutz, *Quadratically regularized optimal transport: existence and multiplicity of
  potentials*, SIAM J. Math. Anal. (2025); arXiv:2404.06847v3.
* R. Tyrrell Rockafellar, *Convex Analysis*, Princeton University Press (1970).
* Dávid Terjék and Diego González-Sánchez, *Optimal transport with f-divergence regularization and
  generalized Sinkhorn algorithm*, AISTATS 2022, PMLR 151; arXiv:2105.14337v2.
* Jiaping Yang and Yunxin Zhang, *General divergence regularized optimal transport: sample
  complexity and central limit theorems*, arXiv:2510.02489.
* Page numbers refer to the arXiv versions in the project's `literature/` folder.
