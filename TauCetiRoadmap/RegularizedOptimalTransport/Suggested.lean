import Mathlib
import TauCeti.Analysis.Convex.FenchelRockafellar
import TauCeti.Data.Matrix.EntropicTransport
import TauCeti.InformationTheory.KullbackLeibler.Projection
import TauCeti.InformationTheory.KullbackLeibler.Variational
import TauCeti.MeasureTheory.Function.Lusin
import TauCeti.MeasureTheory.Measure.LowerSemicontinuousLintegral
import TauCeti.MeasureTheory.OptimalTransport.Compactness
import TauCeti.MeasureTheory.OptimalTransport.Cost.Basic
import TauCeti.MeasureTheory.OptimalTransport.Cost.BoundedBelow
import TauCeti.MeasureTheory.OptimalTransport.Coupling
import TauCeti.MeasureTheory.OptimalTransport.Duality.Basic
import TauCeti.MeasureTheory.OptimalTransport.Entropic.Basic
import TauCeti.MeasureTheory.OptimalTransport.Entropic.Duality
import TauCeti.MeasureTheory.OptimalTransport.Entropic.Dynamic
import TauCeti.MeasureTheory.OptimalTransport.Entropic.ZeroTemperature
import TauCeti.MeasureTheory.OptimalTransport.ProportionalFitting
import TauCeti.MeasureTheory.OptimalTransport.Stability
import TauCeti.Topology.Semicontinuity.GammaConvergence

/-!
# Regularized optimal transport: target signatures

The roadmap is `README.md`; this file is not the roadmap. It states the roadmap's definitions and
headline results against the pinned Mathlib and Tau Ceti: every statement is a `sorry`-bodied
theorem and every definition has a real body. It is not an exhaustive list of targets.

The hypotheses on the penalty function `h : ℝ → ℝ` are carried separately, as `variable`s
included theorem by theorem; no predicate bundles them.

The carriers are Mathlib's `InformationTheory.klDiv` and `InformationTheory.klFun`, measures with
`Measure.rnDeriv`, `Measure.map`, `Measure.prod`, `Measure.withDensity`, `ProbabilityMeasure` and
`FiniteMeasure` with their weak topologies, `EReal`, and `SimpleGraph.ConnectedComponent`; and
Tau Ceti's couplings `TauCeti.IsCoupling` and `TauCeti.Coupling`, the signed interface
`TauCeti.IntegrableSplitLowerBound`, `TauCeti.planCostBddBelow` and
`TauCeti.transportCostBddBelow`, `TauCeti.transportCost`, optimal couplings
`TauCeti.IsOptimalCoupling`, the dual value `TauCeti.kantorovichDualValue`, the entropic
`TauCeti.entropicTransportCost` and `TauCeti.entropicDualValue`, the dynamic
`TauCeti.dynamicSchroedingerValue`, the finite matrices `Matrix.transportPolytope`,
proportional fitting `MeasureTheory.Measure.fitLaw` and
`MeasureTheory.Measure.proportionalFitting`, and Γ-convergence `TauCeti.TendstoGamma`.
-/

open MeasureTheory InformationTheory Set Filter TauCeti
open scoped ENNReal NNReal Topology

noncomputable section

namespace TauCetiRoadmap.RegularizedOptimalTransport

/-! ## Pinned conventions -/

section Definitions

variable {Ω X Y : Type*} [MeasurableSpace Ω] [MeasurableSpace X] [MeasurableSpace Y]

open scoped Classical in
/-- Pinned conventions, §0.2. The penalty functional: `∫⁻ ofReal (h (dπ/dP)) dP` when `π ≪ P`
and `∞` otherwise, in the shape of Mathlib's `klDiv_eq_lintegral_klFun`. -/
def densityPenalty (h : ℝ → ℝ) (π P : Measure Ω) : ℝ≥0∞ :=
  if π ≪ P then ∫⁻ z, ENNReal.ofReal (h (π.rnDeriv P z).toReal) ∂P else ∞

/-- Pinned conventions, §0.1. The conjugate `h*(s) = sup_{t ≥ 0} (s t - h t)`, a real supremum. -/
def penaltyConj (h : ℝ → ℝ) (s : ℝ) : ℝ :=
  ⨆ t : Set.Ici (0 : ℝ), s * t - h t

/-- Pinned conventions, §0.1. The derivative `(h*)'` of the conjugate. -/
def penaltyConjDeriv (h : ℝ → ℝ) : ℝ → ℝ :=
  deriv (penaltyConj h)

/-- Pinned conventions, §0.1. The quadratic penalty function `(t - 1)²/2`. -/
def quadPenalty (t : ℝ) : ℝ :=
  (t - 1) ^ 2 / 2

/-- Pinned conventions, §0.1. The power penalty function
`(t^p - 1 - p (t - 1))/(p (p - 1))` with the real power. -/
def powPenalty (p : ℝ) (t : ℝ) : ℝ :=
  (t ^ p - 1 - p * (t - 1)) / (p * (p - 1))

/-- Pinned conventions, §1.1. The regularized transport cost
`⨅ π, ∫ c dπ + ε * densityPenalty h π P` in `EReal`; at `ε = 0` the penalty term is `0 * ⊤ = 0`. -/
def regularizedTransportCost (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → EReal) (μ : Measure X)
    (ν : Measure Y) (P : Measure (X × Y)) (lb : IntegrableSplitLowerBound c μ ν) : EReal :=
  ⨅ (π : Measure (X × Y)) (hπ : IsCoupling π μ ν),
    planCostBddBelow π hπ lb + ((ε : ℝ) : EReal) * ((densityPenalty h π P : ℝ≥0∞) : EReal)

/-- Pinned conventions, §1.1. An optimal coupling attains the regularized cost; the structure
extends `IsCoupling` as `TauCeti.IsOptimalCoupling` does. -/
structure IsRegularizedOptimal (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → EReal)
    (π : Measure (X × Y)) (μ : Measure X) (ν : Measure Y) (P : Measure (X × Y))
    (lb : IntegrableSplitLowerBound c μ ν) : Prop extends IsCoupling π μ ν where
  /-- An optimal coupling attains the regularized cost. -/
  objective_eq :
    planCostBddBelow π toIsCoupling lb + ((ε : ℝ) : EReal) * ((densityPenalty h π P : ℝ≥0∞) : EReal) =
      regularizedTransportCost h ε c μ ν P lb

/-- Pinned conventions, §2.1. The dual value of bounded measurable potentials `φ`, `ψ` for a
bounded measurable real cost, with `P = μ ⊗ ν`. -/
def regularizedDualValue (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → ℝ) (μ : Measure X) (ν : Measure Y)
    (φ : X → ℝ) (ψ : Y → ℝ) : ℝ :=
  kantorovichDualValue μ ν φ ψ -
    ε * ∫ z, penaltyConj h ((φ z.1 + ψ z.2 - c z) / ε) ∂(μ.prod ν)

/-- 2.2 The `(c, ε, h)`-transform of `φ`: the value at `y` is the root `t` of
`∫ (h*)'((φ x + t - c (x, y))/ε) dμ(x) = 1`. The README pins no body; here it is the least `t`
with `1 ≤ ∫ (h*)'(…) dμ`, which is that root when the left side is continuous, nondecreasing and
has limits `0` and `∞` (the README's hypotheses, §2.2). -/
def regularizedTransform (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → ℝ) (μ : Measure X)
    (φ : X → ℝ) : Y → ℝ :=
  fun y ↦ sInf {t : ℝ | 1 ≤ ∫ x, penaltyConjDeriv h ((φ x + t - c (x, y)) / ε) ∂μ}

/-- 4.1 The potentials of the generalized Sinkhorn algorithm in the variable `y`: `ψ₀`, then
`ψ_{n+1}` is the `y`-transform of `φ_n`, itself the `x`-transform of `ψ_n`. -/
def sinkhornSecond (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → ℝ) (μ : Measure X) (ν : Measure Y)
    (ψ₀ : Y → ℝ) : ℕ → Y → ℝ
  | 0 => ψ₀
  | n + 1 =>
    regularizedTransform h ε c μ
      (regularizedTransform h ε (fun z : Y × X ↦ c (z.2, z.1)) ν (sinkhornSecond h ε c μ ν ψ₀ n))

/-- 4.1 The generalized Sinkhorn sequence of pairs `(φ_n, ψ_n)`, `n ≥ 0`: `φ_n` is the transform
of `ψ_n` in the variable `x` (the transform of the swapped cost against `ν`), and `ψ_{n+1}` the
transform of `φ_n` in `y`. -/
def regularizedSinkhorn (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → ℝ) (μ : Measure X) (ν : Measure Y)
    (ψ₀ : Y → ℝ) (n : ℕ) : (X → ℝ) × (Y → ℝ) :=
  (regularizedTransform h ε (fun z : Y × X ↦ c (z.2, z.1)) ν (sinkhornSecond h ε c μ ν ψ₀ n),
    sinkhornSecond h ε c μ ν ψ₀ n)

/-- 4.1 The candidate coupling `π_n = (μ ⊗ ν).withDensity ((h*)' ∘ ((φ ⊕ ψ - c)/ε))` of a pair of
potentials (the README writes `π_n` and `π'_n` without naming the construction). -/
def potentialPlan (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → ℝ) (μ : Measure X) (ν : Measure Y)
    (φ : X → ℝ) (ψ : Y → ℝ) : Measure (X × Y) :=
  (μ.prod ν).withDensity fun z ↦
    ENNReal.ofReal (penaltyConjDeriv h ((φ z.1 + ψ z.2 - c z) / ε))

/-- Layer 6. The dual value in Nutz's normalization, for potentials `f`, `g` integrable for `μ`
and `ν`, a cost `c`, and the product reference `P = μ' ⊗ ν'`. -/
def quadraticDualValue (ε : ℝ≥0) (c : X × Y → ℝ) (μ : Measure X) (ν : Measure Y)
    (μ' : Measure X) (ν' : Measure Y) (f : X → ℝ) (g : Y → ℝ) : EReal :=
  ((∫ x, f x ∂μ : ℝ) : EReal) + ((∫ y, g y ∂ν : ℝ) : EReal) -
    ((1 / (2 * (ε : ℝ)) : ℝ) : EReal) *
      ((∫⁻ z, ENNReal.ofReal (max (f z.1 + g z.2 - c z) 0 ^ 2) ∂(μ'.prod ν') : ℝ≥0∞) : EReal)

/-- 7.1 The path-space regularized cost: the cost of `Q` is that of the coupling `Q.map e`. -/
def dynamicRegularizedTransportCost (h : ℝ → ℝ) (ε : ℝ≥0) (c : X × Y → EReal) (R : Measure Ω)
    (e : Ω → X × Y) (μ : Measure X) (ν : Measure Y) (lb : IntegrableSplitLowerBound c μ ν) :
    EReal :=
  ⨅ (Q : Measure Ω) (hQ : IsCoupling (Q.map e) μ ν),
    planCostBddBelow (Q.map e) hQ lb + ((ε : ℝ) : EReal) * ((densityPenalty h Q R : ℝ≥0∞) : EReal)

end Definitions

namespace Matrix

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

/-- 3.1 The objective of the finite program at a matrix `π`:
`∑ C_ij π_ij + ε ∑ a_i b_j h(π_ij/(a_i b_j))`. -/
def regularizedObjective (h : ℝ → ℝ) (ε : ℝ≥0) (C : _root_.Matrix ι κ ℝ) (a : ι → ℝ)
    (b : κ → ℝ) (π : _root_.Matrix ι κ ℝ) : ℝ :=
  ∑ i, ∑ j, C i j * π i j + ε * ∑ i, ∑ j, a i * b j * h (π i j / (a i * b j))

/-- 3.1 The finite regularized value: the minimum of `regularizedObjective` over the
transportation polytope. Weights are real vectors `a`, `b` and the polytope is Tau Ceti's
`Matrix.transportPolytope a b`, as for `Matrix.entropicTransportValue`. -/
def regularizedValue (h : ℝ → ℝ) (ε : ℝ≥0) (C : _root_.Matrix ι κ ℝ) (a : ι → ℝ) (b : κ → ℝ) : ℝ :=
  sInf (regularizedObjective h ε C a b '' _root_.Matrix.transportPolytope a b)

end Matrix

/-- 3.1 The measure on a finite type with weights `a`. -/
def weightMeasure {ι : Type*} [Fintype ι] [MeasurableSpace ι] (a : ι → ℝ) : Measure ι :=
  ∑ i, ENNReal.ofReal (a i) • Measure.dirac i

/-- Layers 2 and 4. A bounded measurable real function, the class of potentials and costs. -/
def IsBoundedMeasurable {α : Type*} [MeasurableSpace α] (f : α → ℝ) : Prop :=
  Measurable f ∧ ∃ C : ℝ, ∀ x, |f x| ≤ C

/-- 2.4 The oscillation `Δ_X(c) = sup_{x, x'} sup_y |c(x, y) - c(x', y)|` of a cost in the first
variable (a real supremum; the cost is bounded where it is used). -/
def oscFst {X Y : Type*} (c : X × Y → ℝ) : ℝ :=
  ⨆ (x : X) (x' : X) (y : Y), |c (x, y) - c (x', y)|

/-- 2.4 The oscillation `Δ_Y(c)` of a cost in the second variable. -/
def oscSnd {X Y : Type*} (c : X × Y → ℝ) : ℝ :=
  ⨆ (x : X) (y : Y) (y' : Y), |c (x, y) - c (x, y')|

/-- 0.1, 2.4 The right derivative `h'(0) ∈ [-∞, ∞)` of a convex `h` at `0` as an `EReal`: the
infimum of the difference quotients `(h t - h 0)/t`, `t > 0`, which for convex `h` is their limit
as `t ↓ 0`. The README pins no Lean expression. -/
def penaltyDerivZero (h : ℝ → ℝ) : EReal :=
  ⨅ t : Set.Ioi (0 : ℝ), (((h t - h 0) / t : ℝ) : EReal)

/-! ## Layer 0: penalty functions and the penalty functional -/

section Layer0

variable {Ω Z : Type*} [MeasurableSpace Ω] [MeasurableSpace Z]
variable {h h' : ℝ → ℝ}
variable (hconv : ConvexOn ℝ (Ici 0) h) (hcont : ContinuousOn h (Ici 0)) (h1 : h 1 = 0)
  (hnn : ∀ t, 0 ≤ t → 0 ≤ h t) (hsl : Tendsto (fun t ↦ h t / t) atTop atTop)
  (hsc : StrictConvexOn ℝ (Ici 0) h)

include hconv hcont h1 hnn hsl in
/-- 0.1 Fenchel–Young: `s t ≤ h t + h*(s)` for `t ≥ 0` and superlinear `h`. -/
theorem fenchelYoung (s t : ℝ) (ht : 0 ≤ t) : s * t ≤ h t + penaltyConj h s := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.1 For superlinear `h` the supremum defining `h*(s)` is attained. -/
theorem exists_penaltyConj_eq (s : ℝ) : ∃ t : ℝ, 0 ≤ t ∧ penaltyConj h s = s * t - h t := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.1 `h*` is convex, monotone and continuous, with `h* 0 = 0`, `h* s ≥ s` and
`h* s ≥ -h 0`. -/
theorem penaltyConj_basic :
    ConvexOn ℝ univ (penaltyConj h) ∧ Monotone (penaltyConj h) ∧ Continuous (penaltyConj h) ∧
      penaltyConj h 0 = 0 ∧ (∀ s, s ≤ penaltyConj h s) ∧ ∀ s, -h 0 ≤ penaltyConj h s := by
  sorry

include hconv hcont h1 hnn hsl hsc in
/-- 0.1 For strictly convex superlinear `h`, `h*` is differentiable on `ℝ`; `(h*)'` is
continuous, monotone and nonnegative, tends to `0` at `-∞` and to `∞` at `∞`, and
`(h*)'(0) = 1`. -/
theorem penaltyConj_differentiable :
    Differentiable ℝ (penaltyConj h) ∧ Continuous (penaltyConjDeriv h) ∧
      Monotone (penaltyConjDeriv h) ∧ (∀ s, 0 ≤ penaltyConjDeriv h s) ∧
      Tendsto (penaltyConjDeriv h) atBot (𝓝 0) ∧ Tendsto (penaltyConjDeriv h) atTop atTop ∧
      penaltyConjDeriv h 0 = 1 := by
  sorry

include hconv hcont h1 hnn hsl hsc in
/-- 0.1 Equality in Fenchel–Young holds exactly when `t = (h*)'(s)`. -/
theorem fenchelYoung_eq_iff (s t : ℝ) (ht : 0 ≤ t) :
    s * t = h t + penaltyConj h s ↔ t = penaltyConjDeriv h s := by
  sorry

include hconv hcont h1 hnn hsl hsc in
/-- 0.1 `(h*)'(s) = 0` exactly when `s ≤ h'(0)`, the right derivative of `h` at `0`, possibly
`-∞`, here `penaltyDerivZero h`. -/
theorem penaltyConjDeriv_eq_zero_iff (s : ℝ) :
    penaltyConjDeriv h s = 0 ↔ (s : EReal) ≤ penaltyDerivZero h := by
  sorry

include hconv hcont h1 hnn hsl hsc in
/-- 0.1 If `h` is also differentiable on `(0, ∞)`, `(h*)'` is strictly increasing where positive
and inverse there to `h'`. -/
theorem penaltyConjDeriv_inverse (hdiff : ∀ t, 0 < t → DifferentiableAt ℝ h t) :
    StrictMonoOn (penaltyConjDeriv h) {s | 0 < penaltyConjDeriv h s} ∧
      ∀ s, 0 < penaltyConjDeriv h s → deriv h (penaltyConjDeriv h s) = s := by
  sorry

/-- 0.1 The conjugate of `klFun` is `exp s - 1`, with `(h*)'(s) = exp s`. -/
theorem penaltyConj_klFun (s : ℝ) :
    penaltyConj klFun s = Real.exp s - 1 ∧ penaltyConjDeriv klFun s = Real.exp s := by
  sorry

/-- 0.1 The right derivative of `klFun` at `0` is `-∞`: the difference quotients tend to `-∞`. -/
theorem penaltyDerivZero_klFun : penaltyDerivZero klFun = ⊥ := by
  sorry

/-- 0.1 The conjugate of `quadPenalty`: `s + s²/2` for `s ≥ -1` and `-1/2` for `s ≤ -1`;
`(h*)'(s) = max (1 + s) 0`; the right derivative at `0` is `-1`. -/
theorem penaltyConj_quadPenalty (s : ℝ) :
    penaltyConj quadPenalty s = (if -1 ≤ s then s + s ^ 2 / 2 else -1 / 2) ∧
      penaltyConjDeriv quadPenalty s = max (1 + s) 0 := by
  sorry

/-- 0.1 `h'(0) = -1` for `quadPenalty`. -/
theorem penaltyDerivZero_quadPenalty : penaltyDerivZero quadPenalty = -1 := by
  sorry

/-- 0.1 The conjugate of `powPenalty p`, `1 < p`, with `q = p/(p - 1)`:
`((max (1 + (p - 1) s) 0)^q - 1)/p`, `(h*)'(s) = (max (1 + (p - 1) s) 0)^(q - 1)`. -/
theorem penaltyConj_powPenalty {p : ℝ} (hp : 1 < p) (s : ℝ) :
    penaltyConj (powPenalty p) s =
        ((max (1 + (p - 1) * s) 0) ^ (p / (p - 1)) - 1) / p ∧
      penaltyConjDeriv (powPenalty p) s = (max (1 + (p - 1) * s) 0) ^ (p / (p - 1) - 1) := by
  sorry

/-- 0.1 `h'(0) = -1/(p - 1)` for `powPenalty p`. -/
theorem penaltyDerivZero_powPenalty {p : ℝ} (hp : 1 < p) :
    penaltyDerivZero (powPenalty p) = (((-1 / (p - 1) : ℝ)) : EReal) := by
  sorry

/-- 0.1 `klFun` is a strictly convex superlinear penalty function (superlinearity is the only
condition not already in Mathlib). -/
theorem klFun_superlinear : Tendsto (fun t ↦ klFun t / t) atTop atTop := by
  sorry

/-- 0.1 `quadPenalty` is a strictly convex superlinear penalty function. -/
theorem quadPenalty_isPenalty :
    ConvexOn ℝ (Ici 0) quadPenalty ∧ ContinuousOn quadPenalty (Ici 0) ∧ quadPenalty 1 = 0 ∧
      (∀ t, 0 ≤ t → 0 ≤ quadPenalty t) ∧ Tendsto (fun t ↦ quadPenalty t / t) atTop atTop ∧
      StrictConvexOn ℝ (Ici 0) quadPenalty := by
  sorry

/-- 0.1 `powPenalty p` is a strictly convex superlinear penalty function for `1 < p`, and
`powPenalty 2 = quadPenalty` on `[0, ∞)`. -/
theorem powPenalty_isPenalty {p : ℝ} (hp : 1 < p) :
    ConvexOn ℝ (Ici 0) (powPenalty p) ∧ ContinuousOn (powPenalty p) (Ici 0) ∧
      powPenalty p 1 = 0 ∧ (∀ t, 0 ≤ t → 0 ≤ powPenalty p t) ∧
      Tendsto (fun t ↦ powPenalty p t / t) atTop atTop ∧
      StrictConvexOn ℝ (Ici 0) (powPenalty p) ∧
      EqOn (powPenalty 2) quadPenalty (Ici 0) := by
  sorry

/-! ### 0.2 The penalty functional -/

/-- 0.2 Bridge: `densityPenalty klFun π P = klDiv π P` for finite `π`, `P`. -/
theorem densityPenalty_klFun (π P : Measure Ω) [IsFiniteMeasure π] [IsFiniteMeasure P] :
    densityPenalty klFun π P = klDiv π P := by
  sorry

/-- 0.2 `densityPenalty h P P = 0`. -/
theorem densityPenalty_self (P : Measure Ω) [IsFiniteMeasure P] (h1 : h 1 = 0) :
    densityPenalty h P P = 0 := by
  sorry

/-- 0.2 The penalty is `∞` when `π` is not absolutely continuous with respect to `P`. -/
theorem densityPenalty_of_not_absolutelyContinuous {π P : Measure Ω} (hπ : ¬ π ≪ P) :
    densityPenalty h π P = ∞ := by
  sorry

/-- 0.2 Monotonicity in `h` on `[0, ∞)`. -/
theorem densityPenalty_mono_h {π P : Measure Ω} [IsFiniteMeasure π] [IsFiniteMeasure P]
    (hle : ∀ t, 0 ≤ t → h t ≤ h' t) : densityPenalty h π P ≤ densityPenalty h' π P := by
  sorry

/-- 0.2 Additivity in `h`, for functions nonnegative on `[0, ∞)`. -/
theorem densityPenalty_add_h {π P : Measure Ω} [IsFiniteMeasure π] [IsFiniteMeasure P]
    (hnn : ∀ t, 0 ≤ t → 0 ≤ h t) (hnn' : ∀ t, 0 ≤ t → 0 ≤ h' t) :
    densityPenalty (fun t ↦ h t + h' t) π P = densityPenalty h π P + densityPenalty h' π P := by
  sorry

/-- 0.2 Homogeneity under multiplication of `h` by a nonnegative constant. -/
theorem densityPenalty_const_mul_h {π P : Measure Ω} [IsFiniteMeasure π] [IsFiniteMeasure P]
    (hnn : ∀ t, 0 ≤ t → 0 ≤ h t) (r : ℝ≥0) :
    densityPenalty (fun t ↦ r * h t) π P = r * densityPenalty h π P := by
  sorry

/-- 0.2 For `h t > 0` when `t ≠ 1`: `densityPenalty h π P = 0 ↔ π = P`. -/
theorem densityPenalty_eq_zero_iff {π P : Measure Ω} [IsFiniteMeasure π] [IsFiniteMeasure P]
    (hpos : ∀ t, 0 ≤ t → t ≠ 1 → 0 < h t) (h1 : h 1 = 0) : densityPenalty h π P = 0 ↔ π = P := by
  sorry

include hconv hcont h1 hnn hsl hsc in
/-- 0.2 For strictly convex `h`, `π ↦ densityPenalty h π P` is strictly convex on the convex
set of finite measures at which it is finite. -/
theorem strictConvexOn_densityPenalty (P : Measure Ω) [IsFiniteMeasure P] :
    StrictConvexOn ℝ≥0 {π : Measure Ω | IsFiniteMeasure π ∧ densityPenalty h π P ≠ ∞}
      (fun π ↦ densityPenalty h π P) := by
  sorry

/-- 0.2 Normalization: if `h₀` is convex and continuous on `[0, ∞)` with `h₀ 1 = 0` and `a` is a
subgradient of `h₀` at `1`, then `h₀ - a (· - 1)` is a penalty function. -/
theorem isPenalty_sub_affine {h₀ : ℝ → ℝ} {a : ℝ} (hconv : ConvexOn ℝ (Ici 0) h₀)
    (hcont : ContinuousOn h₀ (Ici 0)) (h1 : h₀ 1 = 0) (ha : ∀ t, 0 ≤ t → a * (t - 1) ≤ h₀ t) :
    ConvexOn ℝ (Ici 0) (fun t ↦ h₀ t - a * (t - 1)) ∧ ContinuousOn (fun t ↦ h₀ t - a * (t - 1)) (Ici 0) ∧
      (fun t ↦ h₀ t - a * (t - 1)) 1 = 0 ∧ ∀ t, 0 ≤ t → 0 ≤ h₀ t - a * (t - 1) := by
  sorry

/-- 0.2 Normalization of the penalty of a coupling: for `π ≪ P` with `h₀ (dπ/dP)`
`P`-integrable, the normalized penalty is finite and
`(densityPenalty (h₀ - a (· - 1)) π P).toReal = ∫ h₀(dπ/dP) dP - a (π univ - P univ)`. -/
theorem densityPenalty_sub_affine {h₀ : ℝ → ℝ} {a : ℝ} (ha : ∀ t, 0 ≤ t → a * (t - 1) ≤ h₀ t)
    {π P : Measure Ω} [IsFiniteMeasure π] [IsFiniteMeasure P] (hπ : π ≪ P)
    (hint : Integrable (fun z ↦ h₀ (π.rnDeriv P z).toReal) P) :
    densityPenalty (fun t ↦ h₀ t - a * (t - 1)) π P ≠ ∞ ∧
      (densityPenalty (fun t ↦ h₀ t - a * (t - 1)) π P).toReal =
        ∫ z, h₀ (π.rnDeriv P z).toReal ∂P - a * (π.real univ - P.real univ) := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.2 Uniform integrability (de la Vallée-Poussin): for superlinear `h`, finite `P` and
`K < ∞`, the densities of the measures with `densityPenalty h π P ≤ K` are uniformly integrable. -/
theorem unifIntegrable_rnDeriv_of_densityPenalty_le (P : Measure Ω) [IsFiniteMeasure P] {K : ℝ≥0∞}
    (hK : K ≠ ∞) :
    UnifIntegrable
      (fun π : {π : Measure Ω // IsFiniteMeasure π ∧ π ≪ P ∧ densityPenalty h π P ≤ K} ↦
        fun z ↦ (π.1.rnDeriv P z).toReal) 1 P := by
  sorry

/-! ### 0.3 The variational formula, lower semicontinuity and images -/

include hconv hcont h1 hnn hsl in
/-- 0.3 The variational formula: for finite `π`, `P` and superlinear `h`,
`densityPenalty h π P = ⨆ g, ∫ g dπ - ∫ h*(g) dP`, over bounded measurable `g` (in `ℝ≥0∞`, as
Tau Ceti's `klDiv_eq_iSup_boundedContinuousFunction_integral_sub_integral_exp_sub_one`). -/
theorem densityPenalty_eq_iSup (π P : Measure Ω) [IsFiniteMeasure π] [IsFiniteMeasure P] :
    densityPenalty h π P =
      ⨆ g : {g : Ω → ℝ // IsBoundedMeasurable g},
        ENNReal.ofReal (∫ z, g.1 z ∂π - ∫ z, penaltyConj h (g.1 z) ∂P) := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.3 On a pseudo-metrizable space with its Borel σ-algebra the supremum may be taken over
bounded continuous functions. -/
theorem densityPenalty_eq_iSup_boundedContinuous {Ω : Type*} [TopologicalSpace Ω]
    [TopologicalSpace.PseudoMetrizableSpace Ω] [MeasurableSpace Ω] [BorelSpace Ω]
    (π P : Measure Ω) [IsFiniteMeasure π] [IsFiniteMeasure P] :
    densityPenalty h π P =
      ⨆ g : BoundedContinuousFunction Ω ℝ,
        ENNReal.ofReal (∫ z, g z ∂π - ∫ z, penaltyConj h (g z) ∂P) := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.3 Joint convexity of `(π, P) ↦ densityPenalty h π P` on pairs of finite measures. -/
theorem convexOn_densityPenalty :
    ConvexOn ℝ≥0 {p : Measure Ω × Measure Ω | IsFiniteMeasure p.1 ∧ IsFiniteMeasure p.2}
      (fun p ↦ densityPenalty h p.1 p.2) := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.3 Joint lower semicontinuity for the weak topology on pairs of finite measures of a
pseudo-metrizable space with its Borel σ-algebra. -/
theorem lowerSemicontinuous_densityPenalty {Ω : Type*} [TopologicalSpace Ω]
    [TopologicalSpace.PseudoMetrizableSpace Ω] [MeasurableSpace Ω] [BorelSpace Ω] :
    LowerSemicontinuous fun p : FiniteMeasure Ω × FiniteMeasure Ω ↦
      densityPenalty h (p.1 : Measure Ω) (p.2 : Measure Ω) := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.3 The specialization to pairs of probability measures. -/
theorem lowerSemicontinuous_densityPenalty_probabilityMeasure {Ω : Type*} [TopologicalSpace Ω]
    [TopologicalSpace.PseudoMetrizableSpace Ω] [MeasurableSpace Ω] [BorelSpace Ω] :
    LowerSemicontinuous fun p : ProbabilityMeasure Ω × ProbabilityMeasure Ω ↦
      densityPenalty h (p.1 : Measure Ω) (p.2 : Measure Ω) := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.3 Behaviour under images: `densityPenalty h (π.map T) (P.map T) ≤ densityPenalty h π P`. -/
theorem densityPenalty_map_le {T : Ω → Z} (hT : Measurable T) (π P : Measure Ω)
    [IsFiniteMeasure π] [IsFiniteMeasure P] :
    densityPenalty h (π.map T) (P.map T) ≤ densityPenalty h π P := by
  sorry

include hconv hcont h1 hnn hsl in
/-- 0.3 Equality for images when `π ≪ P` with `dπ/dP = ρ ∘ T` `P`-almost everywhere for a
measurable `ρ`, in which case `π.map T = (P.map T).withDensity ρ`. -/
theorem densityPenalty_map_eq {T : Ω → Z} (hT : Measurable T) (π P : Measure Ω)
    [IsFiniteMeasure π] [IsFiniteMeasure P] (hπ : π ≪ P) {ρ : Z → ℝ≥0∞} (hρ : Measurable ρ)
    (hd : π.rnDeriv P =ᵐ[P] ρ ∘ T) :
    π.map T = (P.map T).withDensity ρ ∧
      densityPenalty h (π.map T) (P.map T) = densityPenalty h π P := by
  sorry

end Layer0

end TauCetiRoadmap.RegularizedOptimalTransport
