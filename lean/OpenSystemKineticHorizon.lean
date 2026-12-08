/-
Open-System Mother Object: N-State Resolvent Well-Posedness, Directed Vertex-Cut Horizon,
Network Composition & Feedback Stability, OFF/ON Duality, and Two-Threshold Fate Boundaries
===========================================================================================
Machine-checked Lean 4 formalization (Mathlib v4.16.0, 0 errors, 0 warnings,
0 `sorry`, 0 custom axioms) of the driven-dissipative open-system control operator:

  A(c) = γ S_tot * a^T (γ I - W_conf(c) + R_drug(c; E_mach))^{-1} p,   A(c) ≶ A_crit
  (equivalently s_syn = γ S_tot so that W_conf = R_drug = 0 yields A = S_tot * a^T p).

Symbol alignment with Layer 1 (`paper_prl/main.tex`, `feat/prl-submission-v3`):
  * Drug concentration is denoted `c ≥ 0` (eliminating collision with Layer 1 modality
    index `D ∈ {OFF, ON}` and PROTAC `D_max`, `K_D`).
  * `Da_cov = k_inact / γ` and `Da_deg = k_deg / γ` distinguish covalent vs catalytic
    Damköhler numbers.

Strict Occam discipline: ONLY the 9 irreducible structural theorems (Theorems 0–8) plus
Corollary 6a (`rank1_cut_drop_and_universal_submodularity`) backing Eq. (1),
general `N`-state directed-graph vertex-cut horizons, network composition/feedback/sensitivity
laws, and empirical cross-family kill-tests (`KRAS_KINETIC_HORIZON_AUDIT.md`,
`BTK_TPD_EXTRAPOLATION_AUDIT.md`, `layer1_layer2_pullback_audit.py`):

  0. `open_system_matrix_resolvent_wellposed`:
     Direct `N`-state matrix-operator formalization of Eq. (1):
     `M = γ • 1 - W_conf + Matrix.diagonal r_drug` for any finite state space `ι`,
     basal turnover `γ > 0`, column-conservative Markov generator `W_conf`, and
     nonnegative diagonal clearance `r_drug ≥ 0`. Proves:
     (1) Exact `L^1` coercive resolvent bound `γ ∑ |x_j| ≤ ∑ (γ + r_j)|x_j| ≤ ∑ |(M x)_i|`;
     (2) Strict invertibility (`IsUnit M`, `M.det ≠ 0`) and unique steady-state solution
         `∀ b, ∃! x, M *ᵥ x = b`;
     (3) M-matrix inverse-positivity (`b ≥ 0 → x ≥ 0`);
     (4) Exact mass-balance conservation `∑ (γ + r_j) x_j = ∑ b_i` and total pool bound
         `∑ x_j ≤ (∑ b_i) / γ` (equality when `r_drug = 0`);
     (5) Automatic dark-block injectivity for any uncoupled subspace `Sᶜ` (directly
         discharging the uniqueness hypothesis of Theorem 4).

  1. `open_system_resolvent_exact_horizon`:
     Exact Schur-complement solution of the 3-state open-system steady-state master
     equation (active `O`, inactive `C`, drug-bound `B`, turnover `γ`, reversible or
     covalent `k_inact`). Proves exact hyperbolic collapse onto the Pre-Contact
     Kinetic Horizon `H_kin = γ p_O / (γ + k_-)`, universal strict lower bound for
     every finite concentration `c ≥ 0`, exact `c → ∞` limit (`Filter.Tendsto`),
     exact fixed-`K_eff` covalent scaling `1 + k_inact / γ`, and exact fixed-`(k_on, k_off)`
     covalent gain `(γ + k_off)(γ + k_inact) / (γ(γ + k_off + k_inact)) > 1` (when
     `k_off > 0, k_inact > 0`) leaving `H_kin` strictly invariant.

  2. `finite_time_horizon_flow_and_scale_monotonicity`:
     Exact ODE solution (`HasDerivAt`) of the saturating (`c → ∞`) open-system flow
     `u(t) = H_kin + (u₀ - H_kin) exp(-(γ + k_-) t)`. Proves finite-time transient
     decay (`T ≪ 1/γ` for a single tracked observable, e.g. CLL `BID/QD` dosing-interval
     occupancy rebound or `5 h` BET endpoints; note `2 h` GTP and `5 d` viability are
     distinct assays and not one `u(t)` trajectory), `t → ∞` convergence (`Filter.Tendsto`),
     nonzero de novo birth floor even at `k_- = 0` after pre-existing pool clearance
     `e^{-γ t} → 0`, and strict antitonicity of `H_kin` in `k_-` (quantifying the
     composite live-cell vs bare in vitro scale boundary: `37°C`, canonical GAPs,
     `RGS3`, and assay context).

  3. `two_axis_orthogonality_and_off_on_duality`:
     Exact two-axis separation (`k_- ↓` lifts both floor and `IC50` and cannot be
     rescued by `k_+ → 0`; `k_+ ↑` increases `IC50` linearly while leaving `H_kin`
     strictly invariant), exact `SHP2i` SOS1-coupling leverage ratio (`Q61H` decoupling),
     exact 3-state ON-state steady-state derivation (`O/S_tot = activeFracON`,
     `activeFracON(IC50_ON) = O_0 / 2`), exact OFF ↔ ON duality (`IC50_OFF ∝ 1 + k_+ / (γ + k_-)`
     vs `IC50_ON ∝ 1 + k_- / (γ + k_+)`) proving the strict hyper-exchange sign inversion
     (`BI-2865` vs `RMC-7977`), and the pharmacological-GAP twist (`Δk_-(c) > 0` at `c > 0`
     strictly lowers `O_ON(c)`; note `RMC-7977` accelerates purified `G12D` `26.8×` in vitro
     vs `1.65×` live-cell `k_cell`, and retains `8.3%` [`G12D`] / `19.6%` [`Q61L`] signal at
     `10 μM` — real ON glues are not ideal `H = 0` cuts).

  4. `matrix_dark_channel_invariance_and_pathway_horizon`:
     Direct linear-algebraic invariance on the general `N`-state mother operator
     `(M + R(c)) x = b`: any uncoupled dark subspace `U = Sᶜ` (`R` supported on `S`,
     no incoming coupling from `S` into `U`) satisfies a `c`-invariant subsystem.
     Yields the exact total pathway horizon decomposition
     `A_path(c) ≥ H_intra + H_dark`, exact `c → ∞` limit, and single-target blindness
     (empirical analogues: nonlinear MAPK cascade `p-ERK` via `HRAS/NRAS` paralogs
     outside single-KRAS `a^T x`, and the `31.2%` empirical OLS intercept in `WEE1 → pCDK1`,
     where candidate `PKMYT1` attribution requires direct perturbation).

  5. `two_threshold_cell_fate_dichotomy_and_persister_trap`:
     Exact three-phase trichotomy under ordered biological thresholds
     `0 < A_crit_death < A_crit_prolif` (uncontrollable proliferation / reversible
     cytostatic persister trap / irreversible eradication), exact eradication iff
     `H_tot' < A_death'` with necessity split from the persister trap into Left-Hand
     horizon collapse (`H_tot' < A_death`) OR Right-Hand death-threshold elevation
     (`A_death < A_death'`, sufficient at unchanged `A(c)` once `H_tot < A_death'`;
     preclinical `eIF4Ai` via `MCL1/BCL-xL`; qualitatively illustrated in 3-arm Phase 3
     `FLAIR`, noting `uMRD` is a disease-burden endpoint rather than `A(c)`, with `FCR`
     comparator, MRD-guided stopping, and `8/4/3` sudden deaths), and finite-time
     non-extinction under cytostasis (`CDK4/6i`).

  6. `directed_vertex_cut_horizon_iff_and_bounds`:
     General `N`-state Directed Vertex-Cut Horizon Theorem on ANY finite Markov network
     `(ι, γ, W, b, a, κ)` with targeted support `S = {j | κ j > 0}`:
     (1) Universal lower bound `H^∞(S) ≤ A(c)` for all `c ≥ 0`, exact clearance `x_k(c) → 0`
         on `S`, and exact `c → ∞` Schur projection limit `A(c) → H^∞(S) = a_U^T M_UU⁻¹ b_U`;
     (2) Exact escape-path Green's-function walk-gain lower bound along every walk in `Sᶜ`
         (destination-normalized factors `W_{v_{k+1},v_k} / (γ - W_{v_{k+1},v_{k+1}})`,
         which may exceed `1` individually and are not Markov branching probabilities);
     (3) Exact graph-theoretic iff theorem: `H^∞(S) = 0 ↔ IsDirectedVertexCut W b a S`;
     (4) Target-set combination monotonicity (`S₁ ⊆ S₂ → H^∞(S₂) ≤ H^∞(S₁)`);
     (5) Finite-rate sink ceiling floor (`r_j ≤ r_max → A ≥ a_u b_u / (γ - W_uu + r_max)`,
         structural proof that bounded clearance prevents an exact `H = 0` cut, Boundary 4).

  6a. `rank1_cut_drop_and_universal_submodularity` (Corollary of Theorem 6, strictly for
      linear nonnegative state readouts `A(c) = a^T x(c)` at fixed `W`):
      Directly from the Eq. (1) M-matrix hypotheses `(γ > 0, W column-conservative, b ≥ 0,
      a ≥ 0)` with zero extra assumptions:
      (1) Automatic entrywise nonnegativity `G ≥ 0` and strict diagonal bound
          `0 < 1 / (γ - W_{vv}) ≤ G_{vv}` for `G = M_UU⁻¹`;
      (2) Exact rank-1 Schur cut-drop `H^∞(S) - H^∞(S ∪ {v}) = (h_v^(S) * x_v^(S)) / G_{vv} ≥ 0`
          with exact algebraic and directed-walk redundancy iff (vanishing iff no positive-rate
          directed walk in `Sᶜ` connects `supp(b) → v → supp(a)`);
      (3) Strict positivity of the `2 × 2` principal minor `D = G₁₁ G₂₂ - G₁₂ G₂₁ > 0`, exact
          joint 2-cut drop, and exact primal & dual 2-cut synergy formulas
          `Σ_S(v₁, v₂) = -(G₁₂ h₁ x₂^(S₁) + G₂₁ h₂ x₁^(S₂)) / D`;
      (4) Universal 2-cut submodularity / no linear superadditivity (`Σ_S(v₁, v₂) ≤ 0`, i.e.,
          `Δ₁₂ ≤ Δ₁ + Δ₂`) on linear nonnegative readouts `a^T x`;
      (5) Exact additivity & strict-redundancy criteria, including automatic exact additivity
          (`Σ_S(v₁, v₂) = 0`) whenever `v₁` and `v₂` are mutually unreachable in `Sᶜ`
          (parallel disjoint blocks AND acyclic bypass diamonds).

  7. `network_composition_feedback_and_sensitivity_laws`:
     Exact structural laws for multi-stage network composition, linear synthesis feedback,
     and dimensionless Damköhler sensitivity:
     (1) Arbitrary-depth `(n + 1)`-stage unidirectional series cascade exact Green's function,
         pure upstream multiplicative attenuation, and strict downstream synthesis bypass;
     (2) General block-parallel decomposition across `κ` decoupled channels: exact horizon
         additivity `H^∞(S) = ∑_ℓ H_ℓ^∞(S_ℓ)` and all-channel vertex-cut bottleneck iff;
     (3) General `N`-state linear synthesis feedback `M_F = M - F` under subcritical column
         margin `∑_i F_ij ≤ θ (γ + r_j)` (`0 ≤ θ < 1`): exact operator reduction to Theorem 0,
         `(1 - θ)` `L^1` coercivity, invertibility, M-matrix positivity, elementwise
         amplification `x₀ ≤ x_F`, plus exact scalar blowup factor `1 / (1 - f/(γ + k_-))`
         and non-existence of any nonnegative steady state at the linear synthesis-feedback
         stability cutoff `f ≥ γ + k_-` (distinct from Table I's genotype-to-rate epistasis
         boundary `B5`);
     (4) Exact `HasDerivAt` separation (in `Da` and `y = ln Da`) for the scalar 1-channel
         hyperbolic floor family `h(Da) = p_O / (1 + Da)` between strictly increasing
         logarithmic elasticity `ε(Da) = Da / (1 + Da)` (`ε(1) = 1/2`, NOT peaked) and
         strictly unimodal semi-relative sensitivity `S_semi(Da) = p_O Da / (1 + Da)^2 ≤ p_O/4`
         with unique global peak iff `Da = 1`.

  8. `finite_rate_resolvent_dissipation_and_poisson_cme`:
     Finite-rate `N`-state resolvent submodularity, shifted-harmonic parallel-sink ordering
     chain, mass-balance clearance dissipation bounds, and exact `N`-state monomolecular
     Chemical Master Equation (CME) product-Poisson persistence law:
     (1) Exact finite-rate 2-sink resolvent operator identity
         `G₀ - G₁ - G₂ + G₁₂ = G₀ (R₁ G₁ R₂ + R₂ G₂ R₁) G₁₂ ≥ 0`, universal finite-rate
         linear subadditivity `Σ(r₁, r₂) ≤ 0` for any `r₁, r₂ ≥ 0`, and midpoint convexity;
     (2) Exact `N`-state single-vertex Sherman-Morrison hyperbolic law
         `A(r₀ + r e_s) = H_s + (A₀ - H_s) / (1 + r G₀_{ss})` and exact four-step ordering
         chain `u₁ + u₂ - 1 < u₁ u₂ < (u₁⁻¹ + u₂⁻¹ - 1)⁻¹ ≤ u₁₂(H_s) < min(u₁, u₂)` with
         strict inequality `(u₁⁻¹ + u₂⁻¹ - 1)⁻¹ < u₁₂(H_s) ↔ 0 < H_s`;
     (3) Exact mass-balance clearance current `J_clear = ∑ r_j x_j = s_syn - γ ∑ x_j` and
         active-birth vertex minimum clearance rate `r_u ≥ γ (1/ε - 1) - (-W_{uu})`;
     (4) Exact `N`-state monomolecular CME stationarity `cmeOp γ W r b (poissonProb x) n = 0`
         for every copy-number state `n : ι → ℕ` whenever `M x = b`, and exact active-set
         stochastic persistence bound `1 - exp(-A(c)) ≥ 1 - exp(-H^∞(S))`, converging to
         `1 - exp(-H^∞(S))` as `c → ∞` and vanishing iff `S` is a directed vertex cut.
-/

import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Order.Filter.AtTopBot.Field
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic

namespace OpenSystemKineticHorizon

open BigOperators Finset Filter Topology Matrix

/-! ### Theorem 0: General `N`-State Eq. (1) Matrix Operator Well-Posedness & M-Matrix Positivity -/

/-- The general `N`-state open-system resolvent matrix in Eq. (1):
    `M = γ I - W_conf + diag(r_drug)`. -/
def motherOperator {ι : Type*} [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (r : ι → ℝ) : Matrix ι ι ℝ :=
  γ • (1 : Matrix ι ι ℝ) - W + Matrix.diagonal r

private lemma motherOperator_diag {ι : Type*} [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (r : ι → ℝ) (i : ι) :
    motherOperator γ W r i i = γ - W i i + r i := by
  simp [motherOperator]

private lemma motherOperator_off_diag {ι : Type*} [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (r : ι → ℝ) {i j : ι} (h : i ≠ j) :
    motherOperator γ W r i j = -W i j := by
  simp [motherOperator, Matrix.one_apply_ne h, Matrix.diagonal_apply_ne _ h]

private lemma sum_erase_eq_sum_ite {ι : Type*} [DecidableEq ι] (s : Finset ι) {a : ι}
    (ha : a ∈ s) (g : ι → ℝ) :
    ∑ j ∈ s.erase a, g j = ∑ j ∈ s, if j = a then 0 else g j := by
  rw [← Finset.add_sum_erase _ _ ha, if_pos rfl, zero_add]
  exact Finset.sum_congr rfl (fun j hj => (if_neg (Finset.ne_of_mem_erase hj)).symm)

/-- **Theorem 0 (General `N`-State Eq. (1) Matrix Resolvent Well-Posedness, `L^1` Coercivity,
M-Matrix Positivity, Exact Mass Conservation & Automatic Dark-Block Nonsingularity)**.
For any finite state space `ι`, basal turnover `γ > 0`, column-conservative continuous-time
Markov generator `W` (off-diagonal rates `W i j ≥ 0` for `i ≠ j` and column sums
`∑ i, W i j = 0`), and nonnegative diagonal drug clearance `r j ≥ 0`, let
`M = γ I - W + diag(r)` be the Eq. (1) operator matrix. Then:
  (1) **Exact `L^1` coercive resolvent bound**: For every `x : ι → ℝ`,
      `γ * ∑ j, |x j| ≤ ∑ j, (γ + r j) * |x j| ≤ ∑ i, |(M *ᵥ x) i|`
      (equivalently `‖M⁻¹‖_{1→1} ≤ 1 / γ`, uniformly over all Markov generators `W` and `r ≥ 0`).
  (2) **Strict invertibility & unique steady-state resolvent**:
      `IsUnit M`, `M.det ≠ 0`, and `∀ b, ∃! x, M *ᵥ x = b` (uniquely `x = M⁻¹ *ᵥ b`).
  (3) **M-matrix inverse-positivity**: Any nonnegative synthesis source `b ≥ 0` produces a
      nonnegative steady-state molecular distribution `x ≥ 0`.
  (4) **Exact mass balance & total pool bound**: Whenever `b ≥ 0` and `M *ᵥ x = b`,
      `∑ j, (γ + r j) * x j = ∑ i, b i` and `∑ j, x j ≤ (∑ i, b i) / γ`
      (with equality when `r = 0`).
  (5) **Automatic dark-block injectivity**: For ANY subset `S : Finset ι`, the principal
      dark subblock `M` restricted to `Sᶜ` is automatically injective (discharging the
      uniqueness hypothesis of Theorem 4 for every open Markov mother operator). -/
theorem open_system_matrix_resolvent_wellposed
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {r : ι → ℝ}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hr : ∀ j, 0 ≤ r j) :
    let M := motherOperator γ W r
    -- (1) Exact L^1 coercive resolvent bound
    (∀ x : ι → ℝ,
      γ * ∑ j, |x j| ≤ ∑ j, (γ + r j) * |x j| ∧
      ∑ j, (γ + r j) * |x j| ≤ ∑ i, |(M *ᵥ x) i|) ∧
    -- (2) Matrix invertibility, nonzero determinant, and unique steady-state resolvent
    IsUnit M ∧ M.det ≠ 0 ∧ (∀ b : ι → ℝ, ∃! x : ι → ℝ, M *ᵥ x = b) ∧
    -- (3) M-matrix inverse-positivity (b ≥ 0 → x ≥ 0)
    (∀ b x : ι → ℝ, (∀ i, 0 ≤ b i) → M *ᵥ x = b → ∀ j, 0 ≤ x j) ∧
    -- (4) Exact steady-state mass balance and total pool bound
    (∀ b x : ι → ℝ, (∀ i, 0 ≤ b i) → M *ᵥ x = b →
      (∑ j, (γ + r j) * x j = ∑ i, b i) ∧
      (∑ j, x j ≤ (∑ i, b i) / γ)) ∧
    -- (5) Automatic dark-block injectivity on Sᶜ (discharges Theorem 4)
    (∀ (S : Finset ι) (v : ι → ℝ),
      (∀ i, i ∉ S → ∑ j ∈ Sᶜ, M i j * v j = 0) → ∀ j, j ∉ S → v j = 0) := by
  intro M
  have hMd : ∀ i, M i i = γ - W i i + r i := motherOperator_diag γ W r
  have hMo : ∀ {i j}, i ≠ j → M i j = -W i j := fun h => motherOperator_off_diag γ W r h
  -- Column sum identity: ∑_{i ≠ j} W i j = -W j j, hence M j j ≥ γ + r j > 0
  have hneg_diag : ∀ j, -W j j = ∑ i ∈ Finset.univ.erase j, W i j := by
    intro j
    have h0 := hW_col j
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j)] at h0
    linarith
  have hM_diag_pos : ∀ j, 0 < M j j := by
    intro j
    have hsum_nonneg : 0 ≤ ∑ i ∈ Finset.univ.erase j, W i j :=
      Finset.sum_nonneg (fun i hi => hW_off i j (Finset.ne_of_mem_erase hi))
    have h1 := hMd j
    have h2 := hneg_diag j
    have hrj := hr j
    linarith
  have hM_col_sum : ∀ j, ∑ i, M i j = γ + r j := by
    intro j
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j)]
    have hoff : ∑ i ∈ Finset.univ.erase j, M i j = -∑ i ∈ Finset.univ.erase j, W i j := by
      rw [← Finset.sum_neg_distrib]
      apply Finset.sum_congr rfl
      intro i hi
      exact hMo (Finset.ne_of_mem_erase hi)
    rw [hMd j, hoff, ← hneg_diag j]
    ring
  have hM_off_abs : ∀ j, ∑ i ∈ Finset.univ.erase j, |M i j| = -W j j := by
    intro j
    rw [hneg_diag j]
    apply Finset.sum_congr rfl
    intro i hi
    have hne : i ≠ j := Finset.ne_of_mem_erase hi
    rw [hMo hne, abs_neg, abs_of_nonneg (hW_off i j hne)]
  -- Core L^1 bound: γ ∑ |x_j| ≤ ∑ (γ + r_j) |x_j| ≤ ∑ |(M x)_i|
  have hL1 : ∀ x : ι → ℝ,
      γ * ∑ j, |x j| ≤ ∑ j, (γ + r j) * |x j| ∧
      ∑ j, (γ + r j) * |x j| ≤ ∑ i, |(M *ᵥ x) i| := by
    intro x
    constructor
    · rw [Finset.mul_sum]
      apply Finset.sum_le_sum
      intro j _
      have hrj := hr j
      have hxj : 0 ≤ |x j| := abs_nonneg _
      nlinarith
    · -- Per-row reverse triangle inequality: |(Mx)_i| ≥ M_ii |x_i| - ∑_{j ≠ i} |M_ij| |x_j|
      have hrow : ∀ i, M i i * |x i| - ∑ j ∈ Finset.univ.erase i, |M i j| * |x j| ≤
          |(M *ᵥ x) i| := by
        intro i
        have hmul : (M *ᵥ x) i = M i i * x i + ∑ j ∈ Finset.univ.erase i, M i j * x j := by
          simp only [Matrix.mulVec, dotProduct]
          rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
        have htri : |M i i * x i| - |∑ j ∈ Finset.univ.erase i, M i j * x j| ≤
            |(M *ᵥ x) i| := by
          rw [hmul]
          have h1 := abs_sub_abs_le_abs_sub (M i i * x i) (-(∑ j ∈ Finset.univ.erase i, M i j * x j))
          simpa only [sub_neg_eq_add, abs_neg] using h1
        have hdiag_abs : |M i i * x i| = M i i * |x i| := by
          rw [abs_mul, abs_of_pos (hM_diag_pos i)]
        have hsum_abs : |∑ j ∈ Finset.univ.erase i, M i j * x j| ≤
            ∑ j ∈ Finset.univ.erase i, |M i j| * |x j| := by
          calc |∑ j ∈ Finset.univ.erase i, M i j * x j|
              ≤ ∑ j ∈ Finset.univ.erase i, |M i j * x j| := Finset.abs_sum_le_sum_abs _ _
            _ = ∑ j ∈ Finset.univ.erase i, |M i j| * |x j| := by
                apply Finset.sum_congr rfl; intro j _; exact abs_mul _ _
        linarith
      have hsum_row := Finset.sum_le_sum (fun i (_ : i ∈ Finset.univ) => hrow i)
      rw [Finset.sum_sub_distrib] at hsum_row
      have hswap :
          (∑ i : ι, ∑ j ∈ Finset.univ.erase i, |M i j| * |x j|) =
          (∑ j : ι, (∑ i ∈ Finset.univ.erase j, |M i j|) * |x j|) := by
        have h1 : ∀ i : ι,
            ∑ j ∈ Finset.univ.erase i, |M i j| * |x j| =
            ∑ j : ι, if j = i then 0 else |M i j| * |x j| :=
          fun i => sum_erase_eq_sum_ite Finset.univ (Finset.mem_univ i) (fun j => |M i j| * |x j|)
        have h2 : ∀ j : ι,
            (∑ i ∈ Finset.univ.erase j, |M i j|) * |x j| =
            ∑ i : ι, if j = i then 0 else |M i j| * |x j| := by
          intro j
          rw [Finset.sum_mul, sum_erase_eq_sum_ite Finset.univ (Finset.mem_univ j)]
          apply Finset.sum_congr rfl
          intro i _
          by_cases hji : j = i
          · simp [hji]
          · have hij : i ≠ j := Ne.symm hji
            simp [hji, hij]
        simp_rw [h1, h2]
        exact Finset.sum_comm
      rw [hswap, ← Finset.sum_sub_distrib] at hsum_row
      have heq_lhs :
          ∑ j : ι, (M j j * |x j| - (∑ i ∈ Finset.univ.erase j, |M i j|) * |x j|) =
          ∑ j : ι, (γ + r j) * |x j| := by
        apply Finset.sum_congr rfl
        intro j _
        rw [hMd j, hM_off_abs j]
        ring
      rw [heq_lhs] at hsum_row
      exact hsum_row
  -- Injectivity of M.mulVec from L^1 coercivity
  have hInj : Function.Injective M.mulVec := by
    intro x₁ x₂ heq
    have hdiff : M *ᵥ (x₁ - x₂) = 0 := by
      rw [Matrix.mulVec_sub, heq, sub_self]
    have ⟨hb1, hb2⟩ := hL1 (x₁ - x₂)
    rw [hdiff] at hb2
    simp only [Pi.zero_apply, abs_zero, Finset.sum_const_zero] at hb2
    have hsum_le : ∑ j, |(x₁ - x₂) j| ≤ 0 := by nlinarith
    have hsum_ge : 0 ≤ ∑ j, |(x₁ - x₂) j| := Finset.sum_nonneg (fun j _ => abs_nonneg _)
    have hsum_eq : ∑ j, |(x₁ - x₂) j| = 0 := le_antisymm hsum_le hsum_ge
    have hall : ∀ j ∈ Finset.univ, |(x₁ - x₂) j| = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => abs_nonneg _)).mp hsum_eq
    funext j
    have hj := abs_eq_zero.mp (hall j (Finset.mem_univ j))
    exact sub_eq_zero.mp hj
  have hUnit : IsUnit M := (Matrix.mulVec_injective_iff_isUnit (A := M)).mp hInj
  have hDetUnit : IsUnit M.det := (Matrix.isUnit_iff_isUnit_det M).mp hUnit
  have hDetNe : M.det ≠ 0 := isUnit_iff_ne_zero.mp hDetUnit
  -- Unique steady-state solution via M⁻¹
  have hUnique : ∀ b : ι → ℝ, ∃! x : ι → ℝ, M *ᵥ x = b := by
    intro b
    refine ⟨M⁻¹ *ᵥ b, ?_, ?_⟩
    · dsimp only
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv M hDetUnit, Matrix.one_mulVec]
    · intro x hx
      apply hInj
      rw [hx, Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv M hDetUnit, Matrix.one_mulVec]
  -- M-matrix inverse-positivity: b ≥ 0 ∧ M x = b → x ≥ 0
  have hPos : ∀ b x : ι → ℝ, (∀ i, 0 ≤ b i) → M *ᵥ x = b → ∀ j, 0 ≤ x j := by
    intro b x hb hx
    let N : Finset ι := Finset.univ.filter (fun i => x i < 0)
    have hN_nonneg : 0 ≤ ∑ i ∈ N, (M *ᵥ x) i := by
      rw [hx]
      exact Finset.sum_nonneg (fun i _ => hb i)
    have hN_swap :
        ∑ i ∈ N, (M *ᵥ x) i =
        (∑ j ∈ N, (∑ i ∈ N, M i j) * x j) +
        (∑ j ∈ Nᶜ, (∑ i ∈ N, M i j) * x j) := by
      have h1 : ∑ i ∈ N, (M *ᵥ x) i = ∑ j : ι, (∑ i ∈ N, M i j) * x j := by
        simp only [Matrix.mulVec, dotProduct]
        rw [Finset.sum_comm]
        apply Finset.sum_congr rfl
        intro j _
        rw [Finset.sum_mul]
      rw [h1, ← Finset.sum_add_sum_compl N]
    have hCompl_le : ∑ j ∈ Nᶜ, (∑ i ∈ N, M i j) * x j ≤ 0 := by
      apply Finset.sum_nonpos
      intro j hj
      have hxj : 0 ≤ x j := by
        have hnot : ¬ (x j < 0) := by
          intro hlt
          exact (Finset.mem_compl.mp hj) (Finset.mem_filter.mpr ⟨Finset.mem_univ j, hlt⟩)
        linarith
      have hcol_le : ∑ i ∈ N, M i j ≤ 0 := by
        apply Finset.sum_nonpos
        intro i hi
        have hne : i ≠ j := by
          intro heq
          subst heq
          exact (Finset.mem_compl.mp hj) hi
        rw [hMo hne]
        linarith [hW_off i j hne]
      exact mul_nonpos_of_nonpos_of_nonneg hcol_le hxj
    have hN_le : ∑ j ∈ N, (∑ i ∈ N, M i j) * x j ≤ γ * ∑ j ∈ N, x j := by
      rw [Finset.mul_sum]
      apply Finset.sum_le_sum
      intro j hj
      have hxj_neg : x j < 0 := (Finset.mem_filter.mp hj).2
      have hcol_ge : γ ≤ ∑ i ∈ N, M i j := by
        have htot := hM_col_sum j
        rw [← Finset.sum_add_sum_compl N] at htot
        have hrest_le : ∑ i ∈ Nᶜ, M i j ≤ 0 := by
          apply Finset.sum_nonpos
          intro i hi
          have hne : i ≠ j := by
            intro heq
            subst heq
            exact (Finset.mem_compl.mp hi) hj
          rw [hMo hne]
          linarith [hW_off i j hne]
        have hrj := hr j
        linarith
      nlinarith
    have hsum_neg_ge : 0 ≤ ∑ j ∈ N, x j := by nlinarith
    intro j
    by_contra hlt
    push_neg at hlt
    have hjN : j ∈ N := Finset.mem_filter.mpr ⟨Finset.mem_univ j, hlt⟩
    have hstrict : ∑ k ∈ N, x k < 0 := by
      rw [← Finset.add_sum_erase _ _ hjN]
      have hrest : ∑ k ∈ N.erase j, x k ≤ 0 :=
        Finset.sum_nonpos (fun k hk => le_of_lt (Finset.mem_filter.mp (Finset.mem_of_mem_erase hk)).2)
      linarith
    linarith
  -- Mass balance & total pool bound
  have hMass : ∀ b x : ι → ℝ, (∀ i, 0 ≤ b i) → M *ᵥ x = b →
      (∑ j, (γ + r j) * x j = ∑ i, b i) ∧ (∑ j, x j ≤ (∑ i, b i) / γ) := by
    intro b x hb hx
    have hbal : ∑ j, (γ + r j) * x j = ∑ i, b i := by
      rw [← hx]
      simp only [Matrix.mulVec, dotProduct]
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro j _
      rw [← Finset.sum_mul, hM_col_sum j]
    refine ⟨hbal, ?_⟩
    have hx_nonneg := hPos b x hb hx
    have hle : γ * ∑ j, x j ≤ ∑ j, (γ + r j) * x j := by
      rw [Finset.mul_sum]
      apply Finset.sum_le_sum
      intro j _
      have hrj := hr j
      have hxj := hx_nonneg j
      nlinarith
    rw [hbal] at hle
    exact (le_div_iff₀ hγ).mpr (by linarith)
  -- Automatic dark-block injectivity on Sᶜ (for ANY S : Finset ι)
  have hDarkInj : ∀ (S : Finset ι) (v : ι → ℝ),
      (∀ i, i ∉ S → ∑ j ∈ Sᶜ, M i j * v j = 0) → ∀ j, j ∉ S → v j = 0 := by
    intro S v hDark
    have hU_le : γ * ∑ j ∈ Sᶜ, |v j| ≤ 0 := by
      have hrowU : ∀ i ∈ Sᶜ,
          M i i * |v i| - ∑ j ∈ Sᶜ.erase i, |M i j| * |v j| ≤ 0 := by
        intro i hi
        have hzero : ∑ j ∈ Sᶜ, M i j * v j = 0 := hDark i (Finset.mem_compl.mp hi)
        rw [← Finset.add_sum_erase _ _ hi] at hzero
        have heq : M i i * v i = -(∑ j ∈ Sᶜ.erase i, M i j * v j) := by linarith
        have habs : M i i * |v i| ≤ ∑ j ∈ Sᶜ.erase i, |M i j| * |v j| := by
          calc M i i * |v i| = |M i i * v i| := by
                rw [abs_mul, abs_of_pos (hM_diag_pos i)]
            _ = |∑ j ∈ Sᶜ.erase i, M i j * v j| := by rw [heq, abs_neg]
            _ ≤ ∑ j ∈ Sᶜ.erase i, |M i j * v j| := Finset.abs_sum_le_sum_abs _ _
            _ = ∑ j ∈ Sᶜ.erase i, |M i j| * |v j| := by
                apply Finset.sum_congr rfl; intro j _; exact abs_mul _ _
        linarith
      have hsumU := Finset.sum_le_sum hrowU
      rw [Finset.sum_sub_distrib, Finset.sum_const_zero] at hsumU
      have hswapU :
          (∑ i ∈ Sᶜ, ∑ j ∈ Sᶜ.erase i, |M i j| * |v j|) =
          (∑ j ∈ Sᶜ, (∑ i ∈ Sᶜ.erase j, |M i j|) * |v j|) := by
        have h1 : ∀ i ∈ Sᶜ,
            ∑ j ∈ Sᶜ.erase i, |M i j| * |v j| =
            ∑ j ∈ Sᶜ, if j = i then 0 else |M i j| * |v j| :=
          fun i hi => sum_erase_eq_sum_ite Sᶜ hi (fun j => |M i j| * |v j|)
        have h2 : ∀ j ∈ Sᶜ,
            (∑ i ∈ Sᶜ.erase j, |M i j|) * |v j| =
            ∑ i ∈ Sᶜ, if j = i then 0 else |M i j| * |v j| := by
          intro j hj
          rw [Finset.sum_mul, sum_erase_eq_sum_ite Sᶜ hj]
          apply Finset.sum_congr rfl
          intro i _
          by_cases hji : j = i
          · simp [hji]
          · have hij : i ≠ j := Ne.symm hji
            simp [hji, hij]
        rw [Finset.sum_congr rfl h1, Finset.sum_comm]
        exact Finset.sum_congr rfl (fun j hj => (h2 j hj).symm)
      rw [hswapU, ← Finset.sum_sub_distrib] at hsumU
      have hdomU : γ * ∑ j ∈ Sᶜ, |v j| ≤
          ∑ j ∈ Sᶜ, (M j j * |v j| - (∑ i ∈ Sᶜ.erase j, |M i j|) * |v j|) := by
        rw [Finset.mul_sum]
        apply Finset.sum_le_sum
        intro j _
        have hsub : ∑ i ∈ Sᶜ.erase j, |M i j| ≤ ∑ i ∈ Finset.univ.erase j, |M i j| :=
          Finset.sum_le_sum_of_subset_of_nonneg
            (Finset.erase_subset_erase j (Finset.subset_univ Sᶜ))
            (fun i _ _ => abs_nonneg _)
        rw [hM_off_abs j] at hsub
        have hMjj := hMd j
        have hrj := hr j
        have hvj : 0 ≤ |v j| := abs_nonneg _
        nlinarith
      linarith
    have hsum_eq : ∑ j ∈ Sᶜ, |v j| = 0 :=
      le_antisymm (by nlinarith) (Finset.sum_nonneg (fun j _ => abs_nonneg _))
    have hall := (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => abs_nonneg _)).mp hsum_eq
    intro j hj
    exact abs_eq_zero.mp (hall j (Finset.mem_compl.mpr hj))
  exact ⟨hL1, hUnit, hDetNe, hUnique, hPos, hMass, hDarkInj⟩

/-! ### Core Definitions of the Reduced Mother Object -/

/-- Effective steady-state drug clearance rate on the trapped state:
    `r_drug(c) = k_on * c * (γ + k_inact) / (γ + k_off + k_inact)`.
    Unifies reversible (`k_inact = 0`), slow-off, and covalent irreversible (`k_inact > 0`)
    inhibitors with zero rapid-equilibrium approximation. -/
noncomputable def rDrug (γ k_on k_off k_inact c : ℝ) : ℝ :=
  k_on * c * (γ + k_inact) / (γ + k_off + k_inact)

/-- Exact steady-state effective dissociation constant `K_eff = (γ + k_off + k_inact) / k_on`. -/
noncomputable def kEff (γ k_on k_off k_inact : ℝ) : ℝ :=
  (γ + k_off + k_inact) / k_on

/-- Steady-state Pre-Contact Kinetic Horizon `H_kin^ss = γ p_O / (γ + k_-) = p_O / (1 + k_- / γ)`. -/
noncomputable def horizonSS (γ p_O k_minus : ℝ) : ℝ :=
  γ * p_O / (γ + k_minus)

/-- Drug-free open-system active fraction `O₀ = (γ p_O + k_+) / (γ + k_- + k_+)`. -/
noncomputable def openFrac0 (γ p_O k_minus k_plus : ℝ) : ℝ :=
  (γ * p_O + k_plus) / (γ + k_minus + k_plus)

/-- Exact OFF-state apparent `IC50`:
    `IC50_OFF = (K_eff / (1 + k_inact / γ)) * (1 + k_+ / (γ + k_-))`. -/
noncomputable def ic50OFF (γ k_minus k_plus K_eff k_inact : ℝ) : ℝ :=
  (K_eff / (1 + k_inact / γ)) * (1 + k_plus / (γ + k_minus))

/-- Exact OFF-state steady-state active fraction `O_ss(c) / S_tot`. -/
noncomputable def activeFracOFF (γ p_O k_minus k_plus K_eff k_inact c : ℝ) : ℝ :=
  let H := horizonSS γ p_O k_minus
  let O0 := openFrac0 γ p_O k_minus k_plus
  let ic := ic50OFF γ k_minus k_plus K_eff k_inact
  H + (O0 - H) * (ic / (ic + c))

/-- Exact ON-state apparent `IC50` (dual to `ic50OFF` under `(k_+, k_-) ↔ (k_-, k_+)`):
    `IC50_ON = (K_eff / (1 + k_inact / γ)) * (1 + k_- / (γ + k_+))`. -/
noncomputable def ic50ON (γ k_minus k_plus K_eff k_inact : ℝ) : ℝ :=
  (K_eff / (1 + k_inact / γ)) * (1 + k_minus / (γ + k_plus))

/-- Exact ON-state steady-state active fraction with optional drug-induced
    pharmacological GAP catalysis `Δk_minus ≥ 0` (Boundary 4: `RMC-7977` on `G12D`). -/
noncomputable def activeFracON
    (γ p_O k_minus k_plus K_eff k_inact Δk_minus c : ℝ) : ℝ :=
  (γ * p_O + k_plus) /
    ((γ + k_minus + Δk_minus + k_plus) +
      (1 + k_plus / γ) * ((γ + k_inact) * c / K_eff))

/-- Exact saturating (`c → ∞`) finite-time active-fraction trajectory `u(t) = O_∞(t) / S_tot`. -/
noncomputable def finiteTimeHorizonFlow (γ p_O k_minus u0 t : ℝ) : ℝ :=
  let H := horizonSS γ p_O k_minus
  H + (u0 - H) * Real.exp (-(γ + k_minus) * t)

/-! ### Theorem 1: Exact Open-System Schur Resolvent & Pre-Contact Kinetic Horizon -/

private lemma rDrug_mul_ic50OFF
    {γ k_minus k_plus k_on k_off k_inact c : ℝ}
    (hγ : 0 < γ) (hkm : 0 ≤ k_minus) (hkon : 0 < k_on)
    (hkoff : 0 ≤ k_off) (hkinact : 0 ≤ k_inact) :
    (γ + k_minus) * rDrug γ k_on k_off k_inact c *
      ic50OFF γ k_minus k_plus (kEff γ k_on k_off k_inact) k_inact =
    γ * (γ + k_minus + k_plus) * c := by
  unfold rDrug ic50OFF kEff
  have hγ0 : γ ≠ 0 := ne_of_gt hγ
  have hkon0 : k_on ≠ 0 := ne_of_gt hkon
  have hdm0 : γ + k_minus ≠ 0 := ne_of_gt (by linarith)
  have hdb0 : γ + k_off + k_inact ≠ 0 := ne_of_gt (by linarith)
  have hgk0 : γ + k_inact ≠ 0 := ne_of_gt (by linarith)
  have h1 : 1 + k_inact / γ = (γ + k_inact) / γ := by field_simp
  have h2 : 1 + k_plus / (γ + k_minus) = (γ + k_minus + k_plus) / (γ + k_minus) := by
    field_simp
  rw [h1, h2]
  field_simp
  ring

private lemma schur_hyperbolic_eq
    {γ p_O k_minus k_plus r : ℝ}
    (hdm : γ + k_minus ≠ 0) (hdt : γ + k_minus + k_plus ≠ 0)
    (hAB : γ * (γ + k_minus + k_plus) + (γ + k_minus) * r ≠ 0) :
    (γ * (γ * p_O + k_plus) + γ * p_O * r) /
      (γ * (γ + k_minus + k_plus) + (γ + k_minus) * r) =
    γ * p_O / (γ + k_minus) +
      (k_plus * (γ * (1 - p_O) + k_minus) / ((γ + k_minus + k_plus) * (γ + k_minus))) *
        (γ * (γ + k_minus + k_plus) /
          (γ * (γ + k_minus + k_plus) + (γ + k_minus) * r)) := by
  field_simp
  ring

private lemma covalent_fixed_koff_ratio
    {γ k_minus k_plus k_on k_off k_inact : ℝ}
    (hγ : 0 < γ) (hkm : 0 ≤ k_minus) (hkp : 0 ≤ k_plus)
    (hkon : 0 < k_on) (hkoff : 0 ≤ k_off) (hkinact : 0 ≤ k_inact) :
    ic50OFF γ k_minus k_plus (kEff γ k_on k_off 0) 0 /
      ic50OFF γ k_minus k_plus (kEff γ k_on k_off k_inact) k_inact =
    (γ + k_off) * (γ + k_inact) / (γ * (γ + k_off + k_inact)) := by
  unfold ic50OFF
  have hfac0 : 1 + k_plus / (γ + k_minus) ≠ 0 := ne_of_gt (by positivity)
  rw [mul_div_mul_right _ _ hfac0]
  simp only [zero_div, add_zero, div_one]
  unfold kEff
  simp only [add_zero]
  have hγ0 : γ ≠ 0 := ne_of_gt hγ
  have hkon0 : k_on ≠ 0 := ne_of_gt hkon
  have hdb0 : γ + k_off + k_inact ≠ 0 := ne_of_gt (by linarith)
  have hgk0 : γ + k_inact ≠ 0 := ne_of_gt (by linarith)
  have h1 : 1 + k_inact / γ = (γ + k_inact) / γ := by field_simp
  rw [h1]
  field_simp
  ring

/-- **Theorem 1 (Open-System Resolvent, Pre-Contact Kinetic Horizon & Covalent Amplification)**.
For any open 3-state target (`O` active, `C` inactive, `B` drug-bound) with synthesis `s > 0`,
turnover `γ > 0`, birth fractions `p_O + p_C = 1`, cellular cycling rates `k_-, k_+ ≥ 0`,
binding/inactivation rates `k_on > 0, k_off ≥ 0, k_inact ≥ 0`, and concentration `c ≥ 0`:
  (1) Any steady-state solution `(O, C, B)` of the exact 3-state open master equation
      satisfies `O / (s / γ) = activeFracOFF γ p_O k_- k_+ K_eff k_inact c` identically
      (zero rapid-equilibrium approximation).
  (2) Universal lower bound: `activeFracOFF ≥ H_kin^ss` for EVERY finite concentration `c ≥ 0`,
      strictly (`>`) whenever `k_+ > 0` and `γ p_C + k_- > 0`.
  (3) Exact asymptotic floor: `activeFracOFF(c) → H_kin^ss` as `c → ∞`.
  (4) Exact covalent potency gain (both at fixed `K_eff`, giving factor `1 + k_inact / γ`,
      AND at fixed microscopic `(k_on, k_off)` with `k_off > 0`, giving the exact ratio
      `(γ + k_off)(γ + k_inact) / (γ (γ + k_off + k_inact)) > 1`, reducing to
      `1 + k_inact / γ` in the rapid-equilibrium limit `k_off ≫ k_inact`), while leaving
      the saturating horizon `H_kin^ss` strictly invariant. -/
theorem open_system_resolvent_exact_horizon
    {s γ p_O p_C k_minus k_plus k_on k_off k_inact : ℝ}
    (hs : 0 < s) (hγ : 0 < γ)
    (hpC : 0 ≤ p_C) (hp_sum : p_O + p_C = 1)
    (hkm : 0 ≤ k_minus) (hkp : 0 ≤ k_plus)
    (hkon : 0 < k_on) (hkoff : 0 ≤ k_off) (hkinact : 0 ≤ k_inact) :
    let K_eff := kEff γ k_on k_off k_inact
    let H := horizonSS γ p_O k_minus
    -- (1) Exact 3-state master equation Schur reduction
    (∀ c O C B : ℝ, 0 ≤ c →
      s * p_O - (γ + k_minus) * O + k_plus * C = 0 →
      s * p_C + k_minus * O - (γ + k_plus + k_on * c) * C + k_off * B = 0 →
      k_on * c * C - (γ + k_off + k_inact) * B = 0 →
      O / (s / γ) = activeFracOFF γ p_O k_minus k_plus K_eff k_inact c) ∧
    -- (2) Universal lower bound for every finite concentration c ≥ 0
    (∀ c : ℝ, 0 ≤ c → H ≤ activeFracOFF γ p_O k_minus k_plus K_eff k_inact c) ∧
    (0 < k_plus → 0 < γ * p_C + k_minus →
      ∀ c : ℝ, 0 ≤ c → H < activeFracOFF γ p_O k_minus k_plus K_eff k_inact c) ∧
    -- (3) Exact asymptotic limit as c → ∞
    Tendsto (fun c => activeFracOFF γ p_O k_minus k_plus K_eff k_inact c)
      atTop (𝓝 H) ∧
    -- (4a) Fixed-K_eff covalent factor 1 + Da_cov
    (0 < k_inact →
      ic50OFF γ k_minus k_plus K_eff k_inact =
        ic50OFF γ k_minus k_plus K_eff 0 / (1 + k_inact / γ) ∧
      ic50OFF γ k_minus k_plus K_eff k_inact < ic50OFF γ k_minus k_plus K_eff 0) ∧
    -- (4b) Fixed-(k_on, k_off) covalent gain (C481 vs C481S exact ratio)
    (0 < k_off → 0 < k_inact →
      ic50OFF γ k_minus k_plus (kEff γ k_on k_off 0) 0 /
        ic50OFF γ k_minus k_plus K_eff k_inact =
        (γ + k_off) * (γ + k_inact) / (γ * (γ + k_off + k_inact)) ∧
      ic50OFF γ k_minus k_plus K_eff k_inact <
        ic50OFF γ k_minus k_plus (kEff γ k_on k_off 0) 0) := by
  intro K_eff H
  have hden1 : 0 < γ + k_minus := by linarith
  have hden2 : 0 < γ + k_minus + k_plus := by linarith
  have hdenB : 0 < γ + k_off + k_inact := by linarith
  have hKeff : 0 < K_eff := div_pos hdenB hkon
  have heta : 0 < 1 + k_inact / γ := by positivity
  have hic_pos : 0 < ic50OFF γ k_minus k_plus K_eff k_inact := by
    unfold ic50OFF
    have h1 : 0 < K_eff / (1 + k_inact / γ) := div_pos hKeff heta
    have h2 : 0 < 1 + k_plus / (γ + k_minus) := by positivity
    exact mul_pos h1 h2
  have hdiff : openFrac0 γ p_O k_minus k_plus - H =
      k_plus * (γ * p_C + k_minus) / ((γ + k_minus + k_plus) * (γ + k_minus)) := by
    dsimp only [H]
    unfold openFrac0 horizonSS
    have hpC_eq : p_C = 1 - p_O := by linarith
    rw [hpC_eq]
    field_simp
    ring
  have hdiff_nonneg : 0 ≤ openFrac0 γ p_O k_minus k_plus - H := by
    rw [hdiff]
    positivity
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- (1) Exact 3-state steady-state Schur complement
    intro c O C B hc hEqO hEqC hEqB
    have hB : B = k_on * c * C / (γ + k_off + k_inact) := by
      field_simp
      linarith
    have hEqC' : s * p_C + k_minus * O =
        (γ + k_plus + rDrug γ k_on k_off k_inact c) * C := by
      rw [hB] at hEqC
      unfold rDrug
      have htmp : (γ + k_off + k_inact) *
          (s * p_C + k_minus * O - (γ + k_plus + k_on * c) * C +
            k_off * (k_on * c * C / (γ + k_off + k_inact))) = 0 := by
        rw [hEqC, mul_zero]
      field_simp at htmp ⊢
      linarith
    have hDet_pos : 0 < γ * (γ + k_minus + k_plus) +
        (γ + k_minus) * rDrug γ k_on k_off k_inact c := by
      have hr : 0 ≤ rDrug γ k_on k_off k_inact c := by
        unfold rDrug; positivity
      nlinarith
    have hO_eq :
        (γ * (γ + k_minus + k_plus) +
          (γ + k_minus) * rDrug γ k_on k_off k_inact c) * O =
        s * ((γ * p_O + k_plus) + p_O * rDrug γ k_on k_off k_inact c) := by
      have h1 : (γ + k_minus) * O - s * p_O = k_plus * C := by linarith
      have h2 : (γ + k_plus + rDrug γ k_on k_off k_inact c) * (k_plus * C) =
          k_plus * (s * p_C + k_minus * O) := by
        rw [hEqC']; ring
      rw [← h1] at h2
      have hpC_eq : p_C = 1 - p_O := by linarith
      rw [hpC_eq] at h2
      linarith
    have hO_div : O / (s / γ) =
        (γ * (γ * p_O + k_plus) + γ * p_O * rDrug γ k_on k_off k_inact c) /
        (γ * (γ + k_minus + k_plus) +
          (γ + k_minus) * rDrug γ k_on k_off k_inact c) := by
      have hs0 : s ≠ 0 := ne_of_gt hs
      have hDet0 : γ * (γ + k_minus + k_plus) +
          (γ + k_minus) * rDrug γ k_on k_off k_inact c ≠ 0 := ne_of_gt hDet_pos
      rw [div_div_eq_mul_div, div_eq_div_iff hs0 hDet0]
      nlinarith
    rw [hO_div]
    have hBic : (γ + k_minus) * rDrug γ k_on k_off k_inact c *
        ic50OFF γ k_minus k_plus K_eff k_inact =
        γ * (γ + k_minus + k_plus) * c :=
      rDrug_mul_ic50OFF hγ hkm hkon hkoff hkinact
    have hicc_pos : 0 < ic50OFF γ k_minus k_plus K_eff k_inact + c := by linarith
    have hfrac_eq :
        ic50OFF γ k_minus k_plus K_eff k_inact /
          (ic50OFF γ k_minus k_plus K_eff k_inact + c) =
        γ * (γ + k_minus + k_plus) /
          (γ * (γ + k_minus + k_plus) +
            (γ + k_minus) * rDrug γ k_on k_off k_inact c) := by
      rw [div_eq_div_iff (ne_of_gt hicc_pos) (ne_of_gt hDet_pos)]
      linarith
    change (γ * (γ * p_O + k_plus) + γ * p_O * rDrug γ k_on k_off k_inact c) /
        (γ * (γ + k_minus + k_plus) +
          (γ + k_minus) * rDrug γ k_on k_off k_inact c) =
      H + (openFrac0 γ p_O k_minus k_plus - H) *
        (ic50OFF γ k_minus k_plus K_eff k_inact /
          (ic50OFF γ k_minus k_plus K_eff k_inact + c))
    rw [hfrac_eq, hdiff]
    have hpC_eq : p_C = 1 - p_O := by linarith
    rw [hpC_eq]
    exact schur_hyperbolic_eq (ne_of_gt hden1) (ne_of_gt hden2) (ne_of_gt hDet_pos)
  · -- (2a) Universal non-strict lower bound
    intro c hc
    have hfrac : 0 ≤ ic50OFF γ k_minus k_plus K_eff k_inact /
        (ic50OFF γ k_minus k_plus K_eff k_inact + c) :=
      div_nonneg (le_of_lt hic_pos) (by linarith)
    exact le_add_of_nonneg_right (mul_nonneg hdiff_nonneg hfrac)
  · -- (2b) Universal strict lower bound when k_+ > 0 and γ p_C + k_- > 0
    intro hkp_pos hcycle c hc
    have hdiff_pos : 0 < openFrac0 γ p_O k_minus k_plus - H := by
      rw [hdiff]
      positivity
    have hfrac_pos : 0 < ic50OFF γ k_minus k_plus K_eff k_inact /
        (ic50OFF γ k_minus k_plus K_eff k_inact + c) :=
      div_pos hic_pos (by linarith)
    exact lt_add_of_pos_right H (mul_pos hdiff_pos hfrac_pos)
  · -- (3) Exact asymptotic limit as c → ∞
    have h_inv : Tendsto (fun c : ℝ => ic50OFF γ k_minus k_plus K_eff k_inact /
        (ic50OFF γ k_minus k_plus K_eff k_inact + c)) atTop (𝓝 0) := by
      apply Tendsto.div_atTop tendsto_const_nhds
      exact tendsto_atTop_add_const_left atTop _ tendsto_id
    have h_lim := (tendsto_const_nhds (x := H)).add
      ((tendsto_const_nhds (x := openFrac0 γ p_O k_minus k_plus - H)).mul h_inv)
    change Tendsto (fun c => H + (openFrac0 γ p_O k_minus k_plus - H) *
      (ic50OFF γ k_minus k_plus K_eff k_inact /
        (ic50OFF γ k_minus k_plus K_eff k_inact + c))) atTop (𝓝 H)
    simpa only [mul_zero, add_zero] using h_lim
  · -- (4a) Fixed-K_eff covalent potency scaling
    intro hkin_pos
    have h1_lt : 1 < 1 + k_inact / γ := by
      have : 0 < k_inact / γ := div_pos hkin_pos hγ
      linarith
    have heq : ic50OFF γ k_minus k_plus K_eff k_inact =
        ic50OFF γ k_minus k_plus K_eff 0 / (1 + k_inact / γ) := by
      unfold ic50OFF
      simp only [zero_div, add_zero, div_one]
      ring
    refine ⟨heq, ?_⟩
    rw [heq]
    have hic0_pos : 0 < ic50OFF γ k_minus k_plus K_eff 0 := by
      unfold ic50OFF
      simp only [zero_div, add_zero, div_one]
      exact mul_pos hKeff (by positivity)
    exact (div_lt_iff₀ heta).mpr (lt_mul_of_one_lt_right hic0_pos h1_lt)
  · -- (4b) Fixed-(k_on, k_off) covalent amplification ratio (C481 vs C481S)
    intro hkoff_pos hkin_pos
    have hratio :
        ic50OFF γ k_minus k_plus (kEff γ k_on k_off 0) 0 /
          ic50OFF γ k_minus k_plus K_eff k_inact =
        (γ + k_off) * (γ + k_inact) / (γ * (γ + k_off + k_inact)) :=
      covalent_fixed_koff_ratio hγ hkm hkp hkon hkoff hkinact
    refine ⟨hratio, ?_⟩
    have hgt1 : 1 < (γ + k_off) * (γ + k_inact) / (γ * (γ + k_off + k_inact)) := by
      have hden_pos : 0 < γ * (γ + k_off + k_inact) := mul_pos hγ hdenB
      have hprod : 0 < k_off * k_inact := mul_pos hkoff_pos hkin_pos
      have hdiff_id : (γ + k_off) * (γ + k_inact) - γ * (γ + k_off + k_inact) = k_off * k_inact := by
        ring
      rw [one_lt_div hden_pos]
      linarith
    rw [← hratio] at hgt1
    exact (one_lt_div hic_pos).mp hgt1

/-! ### Theorem 2: Exact Finite-Time Horizon ODE Flow & Cellular Scale Monotonicity -/

/-- **Theorem 2 (Finite-Time Horizon Flow, De Novo Birth Persistence & Composite Scale Monotonicity)**.
Under saturating OFF-state trapping (`C(t) ≡ 0`, `c → ∞`), the active fraction `u(t)` obeys:
  (1) Exact ODE: `u'(t) = γ p_O - (γ + k_-) u(t)` with `u(0) = u₀`.
  (2) Finite-time lower bound & monotone decay: when `u₀ > H_kin^ss`, `u(t)` is strictly
      decreasing on `[0, ∞)` and stays strictly above `H_kin^ss` for every finite `t ≥ 0`
      (for a single tracked observable across time `T`; distinct assays such as `2 h`
      KRAS-GTP and `5 d` viability are NOT identified as a single `u(t)` curve).
  (3) Steady-state limit `u(t) → H_kin^ss` as `t → ∞`; in particular, when `k_- = 0`,
      `u(t) → p_O > 0` even though the pre-existing pool `e^{-γ t} → 0` (non-zero
      de novo birth floor, where nascent `p_O ∈ (0, 1]` is distinct from drug-free
      steady occupancy `O₀`).
  (4) Cellular scale monotonicity (Boundary 1): if `p_O > 0` and `0 ≤ k_intr < k_cell`,
      then `H_kin^ss(k_cell) < H_kin^ss(k_intr)` — substituting bare purified in vitro
      hydrolysis rates strictly overestimates the live-cell horizon (composite
      `8.2×–158.8×` Cell/Intr gap from `37°C` catalysis, canonical GAPs `NF1/RASA1`,
      `RGS3`, and live-cell assay context). -/
theorem finite_time_horizon_flow_and_scale_monotonicity
    {γ p_O k_minus u0 : ℝ} (hγ : 0 < γ) (hkm : 0 ≤ k_minus) :
    let H := horizonSS γ p_O k_minus
    -- (1) Exact ODE and initial condition
    (finiteTimeHorizonFlow γ p_O k_minus u0 0 = u0) ∧
    (∀ t : ℝ, HasDerivAt (finiteTimeHorizonFlow γ p_O k_minus u0)
      (γ * p_O - (γ + k_minus) * finiteTimeHorizonFlow γ p_O k_minus u0 t) t) ∧
    -- (2) Finite-time strict decay and lower bound when u₀ > H_kin^ss
    (H < u0 → ∀ t₁ t₂ : ℝ, t₁ < t₂ →
      H < finiteTimeHorizonFlow γ p_O k_minus u0 t₂ ∧
      finiteTimeHorizonFlow γ p_O k_minus u0 t₂ <
        finiteTimeHorizonFlow γ p_O k_minus u0 t₁) ∧
    -- (3) Exact asymptotic limit t → ∞ (and k_- = 0 birth persistence)
    Tendsto (finiteTimeHorizonFlow γ p_O k_minus u0) atTop (𝓝 H) ∧
    (horizonSS γ p_O 0 = p_O) ∧
    -- (4) Strict antitonicity in k_- (composite in vitro vs live-cell scale gap)
    (0 < p_O → ∀ k_intr k_cell : ℝ, 0 ≤ k_intr → k_intr < k_cell →
      horizonSS γ p_O k_cell < horizonSS γ p_O k_intr) := by
  intro H
  have hrate : 0 < γ + k_minus := by linarith
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- (1a) Initial value u(0) = u₀
    unfold finiteTimeHorizonFlow
    simp
  · -- (1b) Exact derivative u'(t) = γ p_O - (γ + k_-) u(t)
    intro t
    have hlin : HasDerivAt (fun τ : ℝ => -(γ + k_minus) * τ) (-(γ + k_minus)) t := by
      have h := (hasDerivAt_id t).const_mul (-(γ + k_minus))
      simpa only [id_eq, mul_one] using h
    have hexp : HasDerivAt (fun τ : ℝ => Real.exp (-(γ + k_minus) * τ))
        (Real.exp (-(γ + k_minus) * t) * (-(γ + k_minus))) t := hlin.exp
    have hmul : HasDerivAt (fun τ : ℝ => (u0 - H) * Real.exp (-(γ + k_minus) * τ))
        ((u0 - H) * (Real.exp (-(γ + k_minus) * t) * (-(γ + k_minus)))) t :=
      hexp.const_mul (u0 - H)
    have hadd : HasDerivAt (finiteTimeHorizonFlow γ p_O k_minus u0)
        ((u0 - H) * (Real.exp (-(γ + k_minus) * t) * (-(γ + k_minus)))) t := by
      change HasDerivAt (fun τ : ℝ => H + (u0 - H) * Real.exp (-(γ + k_minus) * τ)) _ t
      exact hmul.const_add H
    convert hadd using 1
    unfold finiteTimeHorizonFlow horizonSS
    dsimp only [H, horizonSS]
    have hne : γ + k_minus ≠ 0 := ne_of_gt hrate
    field_simp
    ring
  · -- (2) Strict finite-time decay and strict lower bound
    intro hu0 t₁ t₂ ht
    unfold finiteTimeHorizonFlow
    dsimp only [H]
    have hexp_pos : 0 < Real.exp (-(γ + k_minus) * t₂) := Real.exp_pos _
    have hexp_lt : Real.exp (-(γ + k_minus) * t₂) < Real.exp (-(γ + k_minus) * t₁) := by
      apply Real.exp_lt_exp.mpr
      nlinarith
    constructor
    · nlinarith
    · nlinarith
  · -- (3a) Convergence to H_kin^ss as t → ∞
    have h_neg : Tendsto (fun t : ℝ => -(γ + k_minus) * t) atTop atBot := by
      have hpos : Tendsto (fun t : ℝ => (γ + k_minus) * t) atTop atTop :=
        Tendsto.const_mul_atTop hrate tendsto_id
      exact (tendsto_neg_atTop_atBot.comp hpos).congr (fun t => by dsimp; ring)
    have h_exp : Tendsto (fun t : ℝ => Real.exp (-(γ + k_minus) * t)) atTop (𝓝 0) :=
      Real.tendsto_exp_atBot.comp h_neg
    have h_lim := (tendsto_const_nhds (x := H)).add
      ((tendsto_const_nhds (x := u0 - H)).mul h_exp)
    change Tendsto (fun t : ℝ => H + (u0 - H) * Real.exp (-(γ + k_minus) * t)) atTop (𝓝 H)
    simpa only [mul_zero, add_zero] using h_lim
  · -- (3b) At k_- = 0, H_kin^ss = p_O
    unfold horizonSS
    have hγ0 : γ ≠ 0 := ne_of_gt hγ
    field_simp
  · -- (4) Strict antitonicity in k_-
    intro hpO k_intr k_cell hki hlt
    unfold horizonSS
    have hd1 : 0 < γ + k_intr := by linarith
    have hd2 : 0 < γ + k_cell := by linarith
    have hgp : 0 < γ * p_O := mul_pos hγ hpO
    rw [div_lt_div_iff₀ hd2 hd1]
    nlinarith

/-! ### Theorem 3: Two-Axis Orthogonality, SHP2i Decoupling & OFF ↔ ON Duality -/

/-- **Theorem 3 (Two-Axis Escape Separation, `SHP2i` Boundary, OFF ↔ ON Sign Flip,
and Pharmacological-GAP Twist)**.
For `γ > 0`, `K_eff > 0`, `k_inact ≥ 0`:
  (1) **Axis 2 (`k_+ ↑` at fixed `k_-`)**: Strictly increases `IC50_OFF` linearly while
      leaving `H_kin^ss` strictly invariant (hyper-exchange right-shifts `IC50` without
      creating an uninhibitable floor: `Kim Fig. 3c`, `Kohsaka 5d`).
  (2) **Axis 1 (`k_- ↓` unrescuable by `k_+ → 0`)**: Lowering `k_+` all the way to `0`
      collapses `activeFracOFF` identically to `H_kin^ss`, which remains strictly positive
      whenever `p_O > 0` (`CALU6 Q61K` stays refractory after 5 d in `0% FBS`).
  (3) **`SHP2i` SOS1-coupling boundary**: Writing `k_+ = k_intr + k_sos`, deleting
      `k_sos → 0` lowers `IC50_OFF` by exact factor `(γ + k_- + k_intr)/(γ + k_- + k_intr + k_sos)`,
      which is `< 1` iff `k_sos > 0` (`Q61H` has `k_sos ≈ 0`, hence `SHP2i`-decoupled).
  (4) **Exact 3-State ON-State Derivation, OFF ↔ ON Duality & Hyper-Exchange Sign Inversion**:
      - Every solution `(O, C, B)` of the 3-state ON-state open-system steady-state master
        equation (drug binding `O` at `k_on c`, unbinding at `k_off`, clearing at `k_inact`,
        optional catalytic hydrolysis increment `Δk_- ≥ 0`) satisfies `O / S_tot = activeFracON`,
        and at `Δk_- = 0`, `activeFracON(ic50ON) = openFrac0 / 2`.
      - For `k_- > 0` and `0 ≤ k_+ < k_+'`:
        `IC50_OFF(k_+) < IC50_OFF(k_+')` (resistance), whereas
        `IC50_ON(k_+') < IC50_ON(k_+)` (hypersensitivity: `BI-2865` vs `RMC-7977` sign flip!),
        and `activeFracON → 0` as `c → ∞` in the ideal infinite-drive limit (empirically,
        real reversible ON glues such as `RMC-7977` at `10 μM` still retain `8.3%` on `G12D`
        [`~2,560× IC50`] and `19.6%` on `Q61L` — Boundary 4).
  (5) **Pharmacological-GAP Twist (Boundary 4)**: At any positive drug concentration `c > 0`,
      an ON-state glue that accelerates hydrolysis by `Δk_-(c) > 0` strictly reduces
      `activeFracON` relative to `Δk_- = 0` (`RMC-7977` on `G12D`: `26.8×` purified `k_intr`,
      `1.65×` live-cell `k_cell`; `A59G` catalytic knockout, `Lito 2024 Fig. 5d`). -/
theorem two_axis_orthogonality_and_off_on_duality
    {γ p_O k_minus K_eff k_inact : ℝ}
    (hγ : 0 < γ) (hpO : 0 < p_O) (hkm : 0 ≤ k_minus)
    (hKeff : 0 < K_eff) (hkinact : 0 ≤ k_inact) :
    -- (1) Axis 2: k_+ ↑ raises IC50_OFF strictly, preserves H_kin^ss identically
    (∀ k1 k2 : ℝ, k1 < k2 →
      ic50OFF γ k_minus k1 K_eff k_inact < ic50OFF γ k_minus k2 K_eff k_inact) ∧
    -- (2) Axis 1 unrescuable by k_+ → 0
    (∀ c : ℝ,
      activeFracOFF γ p_O k_minus 0 K_eff k_inact c = horizonSS γ p_O k_minus ∧
      0 < horizonSS γ p_O k_minus) ∧
    -- (3) Exact SHP2i SOS1-decoupling ratio
    (∀ k_intr k_sos : ℝ, 0 ≤ k_intr → 0 ≤ k_sos →
      ic50OFF γ k_minus k_intr K_eff k_inact /
        ic50OFF γ k_minus (k_intr + k_sos) K_eff k_inact =
        (γ + k_minus + k_intr) / (γ + k_minus + k_intr + k_sos) ∧
      (ic50OFF γ k_minus k_intr K_eff k_inact <
        ic50OFF γ k_minus (k_intr + k_sos) K_eff k_inact ↔ 0 < k_sos)) ∧
    -- (4a) Exact 3-state ON-state steady-state master equation derivation & half-max IC50_ON
    (∀ k_plus Δkm k_on k_off c S_tot O C B : ℝ,
      0 ≤ k_plus → 0 ≤ Δkm → 0 < k_on → 0 ≤ k_off → 0 ≤ c → 0 < S_tot →
      (γ + k_off + k_inact) * B = k_on * c * O →
      (γ + k_plus) * C - (k_minus + Δkm) * O = γ * S_tot * (1 - p_O) →
      (γ + k_minus + Δkm + k_on * c) * O - k_plus * C - k_off * B = γ * S_tot * p_O →
      O / S_tot = activeFracON γ p_O k_minus k_plus (kEff γ k_on k_off k_inact) k_inact Δkm c) ∧
    (∀ k_plus : ℝ, 0 ≤ k_plus →
      activeFracON γ p_O k_minus k_plus K_eff k_inact 0
        (ic50ON γ k_minus k_plus K_eff k_inact) =
      openFrac0 γ p_O k_minus k_plus / 2) ∧
    -- (4b) Exact OFF ↔ ON sign inversion on k_+ ↑ and zero ON-state horizon
    (0 < k_minus → ∀ k1 k2 : ℝ, 0 ≤ k1 → k1 < k2 →
      ic50OFF γ k_minus k1 K_eff k_inact < ic50OFF γ k_minus k2 K_eff k_inact ∧
      ic50ON γ k_minus k2 K_eff k_inact < ic50ON γ k_minus k1 K_eff k_inact) ∧
    (∀ k_plus Δkm : ℝ, 0 ≤ k_plus →
      Tendsto (fun c => activeFracON γ p_O k_minus k_plus K_eff k_inact Δkm c)
        atTop (𝓝 0)) ∧
    -- (5) Pharmacological-GAP twist (RMC-7977 G12D vs G12D/A59G) at positive drug c > 0
    (∀ k_plus Δkm c : ℝ, 0 ≤ k_plus → 0 < Δkm → 0 < c →
      activeFracON γ p_O k_minus k_plus K_eff k_inact Δkm c <
        activeFracON γ p_O k_minus k_plus K_eff k_inact 0 c) := by
  have hdenm : 0 < γ + k_minus := by linarith
  have heta : 0 < 1 + k_inact / γ := by positivity
  have hpref : 0 < K_eff / (1 + k_inact / γ) := div_pos hKeff heta
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- (1) Strict monotonicity of IC50_OFF in k_+
    intro k1 k2 hlt
    unfold ic50OFF
    have hdiv : k1 / (γ + k_minus) < k2 / (γ + k_minus) :=
      div_lt_div_of_pos_right hlt hdenm
    exact mul_lt_mul_of_pos_left (by linarith) hpref
  · -- (2) At k_+ = 0, activeFracOFF = H_kin^ss > 0 for all c
    intro c
    constructor
    · unfold activeFracOFF openFrac0 horizonSS
      simp only [add_zero, sub_self, zero_mul]
    · unfold horizonSS
      exact div_pos (mul_pos hγ hpO) hdenm
  · -- (3) SHP2i SOS1-coupling ratio and iff criterion
    intro k_intr k_sos hki hks
    have hnum_pos : 0 < γ + k_minus + k_intr := by linarith
    have hden_pos : 0 < γ + k_minus + k_intr + k_sos := by linarith
    have hratio : ic50OFF γ k_minus k_intr K_eff k_inact /
        ic50OFF γ k_minus (k_intr + k_sos) K_eff k_inact =
        (γ + k_minus + k_intr) / (γ + k_minus + k_intr + k_sos) := by
      unfold ic50OFF
      have hpref0 : K_eff / (1 + k_inact / γ) ≠ 0 := ne_of_gt hpref
      have hdm0 : γ + k_minus ≠ 0 := ne_of_gt hdenm
      have hden0 : γ + k_minus + k_intr + k_sos ≠ 0 := ne_of_gt hden_pos
      field_simp
      ring
    refine ⟨hratio, ?_⟩
    constructor
    · intro hlt
      by_contra hle
      have hks0 : k_sos = 0 := le_antisymm (not_lt.mp hle) hks
      subst hks0
      simp at hlt
    · intro hks_pos
      unfold ic50OFF
      have hdiv : k_intr / (γ + k_minus) < (k_intr + k_sos) / (γ + k_minus) :=
        div_lt_div_of_pos_right (by linarith) hdenm
      exact mul_lt_mul_of_pos_left (by linarith) hpref
  · -- (4a-i) Exact 3-state ON-state steady-state master equation derivation
    intro k_plus Δkm k_on k_off c S_tot O C B hkp hΔ hkon hkoff hc hS hEqB hEqC hEqO
    have hBden : 0 < γ + k_off + k_inact := by linarith
    have hCden : 0 < γ + k_plus := by linarith
    have hElim :
        (γ * (γ + k_minus + Δkm + k_plus) * (γ + k_off + k_inact) +
          (γ + k_plus) * (γ + k_inact) * k_on * c) * O =
        γ * S_tot * (γ * p_O + k_plus) * (γ + k_off + k_inact) := by
      linear_combination
        (γ + k_plus) * (γ + k_off + k_inact) * hEqO +
        k_plus * (γ + k_off + k_inact) * hEqC +
        k_off * (γ + k_plus) * hEqB
    have hD_pos : 0 < γ * (γ + k_minus + Δkm + k_plus) * (γ + k_off + k_inact) +
        (γ + k_plus) * (γ + k_inact) * k_on * c := by positivity
    have hO_sol : O / S_tot =
        (γ * (γ * p_O + k_plus) * (γ + k_off + k_inact)) /
          (γ * (γ + k_minus + Δkm + k_plus) * (γ + k_off + k_inact) +
            (γ + k_plus) * (γ + k_inact) * k_on * c) := by
      rw [div_eq_div_iff (ne_of_gt hS) (ne_of_gt hD_pos)]
      linear_combination hElim
    rw [hO_sol]
    unfold activeFracON kEff
    have hγ0 : γ ≠ 0 := ne_of_gt hγ
    have hkon0 : k_on ≠ 0 := ne_of_gt hkon
    have hBd0 : γ + k_off + k_inact ≠ 0 := ne_of_gt hBden
    field_simp
    ring
  · -- (4a-ii) Exact half-max property activeFracON(IC50_ON) = O_0 / 2
    intro k_plus hkp
    unfold activeFracON ic50ON openFrac0
    have hγ0 : γ ≠ 0 := ne_of_gt hγ
    have hKeff0 : K_eff ≠ 0 := ne_of_gt hKeff
    have hgk0 : γ + k_inact ≠ 0 := ne_of_gt (by linarith)
    have hgp0 : γ + k_plus ≠ 0 := ne_of_gt (by linarith)
    have htot0 : γ + k_minus + k_plus ≠ 0 := ne_of_gt (by linarith)
    have heta0 : 1 + k_inact / γ ≠ 0 := ne_of_gt heta
    field_simp
    ring
  · -- (4b-i) OFF ↔ ON sign inversion on k_+ ↑
    intro hkm_pos k1 k2 hk1 hlt
    constructor
    · unfold ic50OFF
      have hdiv : k1 / (γ + k_minus) < k2 / (γ + k_minus) :=
        div_lt_div_of_pos_right hlt hdenm
      exact mul_lt_mul_of_pos_left (by linarith) hpref
    · unfold ic50ON
      have hd1 : 0 < γ + k1 := by linarith
      have hd2 : 0 < γ + k2 := by linarith
      have hdiv : k_minus / (γ + k2) < k_minus / (γ + k1) := by
        rw [div_lt_div_iff₀ hd2 hd1]
        nlinarith
      exact mul_lt_mul_of_pos_left (by linarith) hpref
  · -- (4b-ii) Zero ON-state horizon as c → ∞
    intro k_plus Δkm hkp
    unfold activeFracON
    apply Tendsto.div_atTop tendsto_const_nhds
    have hslope : 0 < (1 + k_plus / γ) * ((γ + k_inact) / K_eff) := by positivity
    have hlin : Tendsto (fun c : ℝ =>
        (γ + k_minus + Δkm + k_plus) +
          ((1 + k_plus / γ) * ((γ + k_inact) / K_eff)) * c) atTop atTop :=
      tendsto_atTop_add_const_left atTop _ (Tendsto.const_mul_atTop hslope tendsto_id)
    refine hlin.congr (fun c => ?_)
    ring
  · -- (5) Pharmacological-GAP twist: Δk_- > 0 strictly reduces activeFracON at c > 0
    intro k_plus Δkm c hkp hΔ hc
    unfold activeFracON
    have hnum : 0 < γ * p_O + k_plus := by positivity
    have hd0 : 0 < (γ + k_minus + 0 + k_plus) +
        (1 + k_plus / γ) * ((γ + k_inact) * c / K_eff) := by positivity
    have hd1 : 0 < (γ + k_minus + Δkm + k_plus) +
        (1 + k_plus / γ) * ((γ + k_inact) * c / K_eff) := by positivity
    rw [div_lt_div_iff₀ hd1 hd0]
    nlinarith

/-! ### Theorem 4: General `N`-State Matrix Dark-Channel Invariance & Pathway Horizon -/

/-- **Theorem 4 (General `N`-State Dark-Channel Invariance & Single-Target Blindness)**.
Let `ι` be any finite set of molecular states/isoform channels partitioned into drugged
channels `S ⊆ ι` and undrugged parallel channels `U = Sᶜ` (Boundary 3 empirical analogues:
paralogous `HRAS/NRAS`, candidate `PKMYT1`, downstream BCR bypass `PLCG2` — distinct from
apoptotic threshold modifiers like `TP53`).
  (1) **Exact Linear-Algebraic Dark-Subspace Invariance**: For any operator equation
      `∑_j (M i j + R c i j) x(c, j) = b i` where the drug operator `R c` vanishes on
      dark rows (`i ∉ S`) and `M` has zero incoming coupling from `S` into `U`
      (`i ∉ S, j ∈ S → M i j = 0`), the dark-channel subvector obeys the exact
      `c`-independent system `∑_{j ∉ S} M i j * x(c, j) = b i` for all `i ∉ S`.
      In particular, if the dark block is uniquely solvable (automatically guaranteed for
      every Markov mother operator by Theorem 0 part 5!), then `x(c, j)` is identically
      constant in `c` for every `j ∉ S`.
  (2) **Total Pathway Horizon Decomposition & Single-Target Blindness**:
      For any nonnegative readout weights `a_i ≥ 0`, if each drugged channel `i ∈ S`
      obeys `x_i(c) ≥ H_i` with `x_i(c) → H_i` (`c → ∞`), while each dark channel `j ∉ S`
      stays fixed at `x_j(c) = x_j^dark ≥ 0`, then total pathway output
      `A_path(c) = ∑_i a_i x_i(c)` satisfies
      `A_path(c) ≥ H_intra + H_dark` for ALL `c ≥ 0`, converges to `H_intra + H_dark`
      as `c → ∞`, and can never fall below `A_crit` whenever a single undrugged
      channel satisfies `a_j * x_j^dark ≥ A_crit` — even if every drugged channel
      collapses to `0` (qualitative empirical analogue in `Kim Fig. 4a`: WT `KRAS-GTP = 2.29%`
      while nonlinear MAPK cascade readout `p-ERK = 63.6%` via separate `HRAS/NRAS` paralogs,
      not a linear single-KRAS projection `a^T x`). -/
theorem matrix_dark_channel_invariance_and_pathway_horizon
    {ι : Type*} [Fintype ι] [DecidableEq ι] (S : Finset ι) :
    -- (1) Exact linear-algebraic dark-subspace invariance on the N-state mother operator
    (∀ (M : ι → ι → ℝ) (R : ℝ → ι → ι → ℝ) (b : ι → ℝ) (x : ℝ → ι → ℝ),
      (∀ c i, i ∉ S → ∀ j, R c i j = 0) →
      (∀ i, i ∉ S → ∀ j, j ∈ S → M i j = 0) →
      (∀ c i, ∑ j, (M i j + R c i j) * x c j = b i) →
      -- Restricted dark-block equation is independent of c
      (∀ c i, i ∉ S → ∑ j ∈ Sᶜ, M i j * x c j = b i) ∧
      -- If the dark block has unique solution (injective), x(c, j) is c-invariant on Sᶜ
      ((∀ v : ι → ℝ, (∀ i, i ∉ S → ∑ j ∈ Sᶜ, M i j * v j = 0) → ∀ j, j ∉ S → v j = 0) →
        ∀ c₁ c₂ j, j ∉ S → x c₁ j = x c₂ j)) ∧
    -- (2) Pathway horizon decomposition, exact limit & single-target blindness
    (∀ (a H_intra_vec x_dark : ι → ℝ) (x : ℝ → ι → ℝ),
      (∀ i, 0 ≤ a i) →
      (∀ j, j ∉ S → 0 ≤ x_dark j) →
      (∀ c i, 0 ≤ c → i ∈ S → H_intra_vec i ≤ x c i) →
      (∀ i, i ∈ S → Tendsto (fun c => x c i) atTop (𝓝 (H_intra_vec i))) →
      (∀ c j, j ∉ S → x c j = x_dark j) →
      let A_path : ℝ → ℝ := fun c => ∑ i, a i * x c i
      let H_intra : ℝ := ∑ i ∈ S, a i * H_intra_vec i
      let H_dark : ℝ := ∑ j ∈ Sᶜ, a j * x_dark j
      (∀ c : ℝ, 0 ≤ c → H_intra + H_dark ≤ A_path c) ∧
      Tendsto A_path atTop (𝓝 (H_intra + H_dark)) ∧
      (∀ A_crit : ℝ, (∀ i, i ∈ S → 0 ≤ H_intra_vec i) →
        (∃ j, j ∉ S ∧ A_crit ≤ a j * x_dark j) →
        ∀ c : ℝ, 0 ≤ c → A_crit ≤ A_path c)) := by
  constructor
  · -- (1) Matrix dark-subspace invariance
    intro M R b x hR_zero hM_decoupled hSys
    have hDarkEq : ∀ c i, i ∉ S → ∑ j ∈ Sᶜ, M i j * x c j = b i := by
      intro c i hi
      have h1 := hSys c i
      rw [← Finset.sum_add_sum_compl S] at h1
      have hS_zero : ∑ j ∈ S, (M i j + R c i j) * x c j = 0 := by
        apply Finset.sum_eq_zero
        intro j hj
        rw [hM_decoupled i hi j hj, hR_zero c i hi j]
        ring
      have hU_eq : ∑ j ∈ Sᶜ, (M i j + R c i j) * x c j =
          ∑ j ∈ Sᶜ, M i j * x c j := by
        apply Finset.sum_congr rfl
        intro j _
        rw [hR_zero c i hi j, add_zero]
      rw [hS_zero, zero_add, hU_eq] at h1
      exact h1
    refine ⟨hDarkEq, ?_⟩
    intro hInj c₁ c₂ j hj
    have hdiff_zero : ∀ i, i ∉ S → ∑ k ∈ Sᶜ, M i k * (x c₁ k - x c₂ k) = 0 := by
      intro i hi
      have hsub : ∑ k ∈ Sᶜ, M i k * (x c₁ k - x c₂ k) =
          (∑ k ∈ Sᶜ, M i k * x c₁ k) - (∑ k ∈ Sᶜ, M i k * x c₂ k) := by
        rw [← Finset.sum_sub_distrib]
        apply Finset.sum_congr rfl
        intro k _
        ring
      rw [hsub, hDarkEq c₁ i hi, hDarkEq c₂ i hi, sub_self]
    have hv := hInj (fun k => x c₁ k - x c₂ k) hdiff_zero j hj
    dsimp only at hv
    linarith
  · -- (2) Total pathway horizon decomposition & single-target blindness
    intro a H_intra_vec x_dark x ha hx_dark hx_lb hx_lim hx_const
    intro A_path H_intra H_dark
    have hsplit : ∀ c, A_path c = (∑ i ∈ S, a i * x c i) + H_dark := by
      intro c
      dsimp only [A_path, H_dark]
      rw [← Finset.sum_add_sum_compl S]
      congr 1
      apply Finset.sum_congr rfl
      intro j hj
      rw [hx_const c j (Finset.mem_compl.mp hj)]
    refine ⟨?_, ?_, ?_⟩
    · -- Lower bound H_intra + H_dark ≤ A_path(c)
      intro c hc
      rw [hsplit c]
      have hS_le : H_intra ≤ ∑ i ∈ S, a i * x c i := by
        dsimp only [H_intra]
        apply Finset.sum_le_sum
        intro i hi
        exact mul_le_mul_of_nonneg_left (hx_lb c i hc hi) (ha i)
      linarith
    · -- Exact limit A_path(c) → H_intra + H_dark
      have hS_lim : Tendsto (fun c => ∑ i ∈ S, a i * x c i) atTop (𝓝 H_intra) := by
        dsimp only [H_intra]
        exact tendsto_finset_sum S (fun i hi =>
          (tendsto_const_nhds (x := a i)).mul (hx_lim i hi))
      have htot := hS_lim.add (tendsto_const_nhds (x := H_dark))
      refine htot.congr (fun c => (hsplit c).symm)
    · -- Single-target blindness: one dark channel ≥ A_crit blocks eradication at all c ≥ 0
      intro A_crit hH_nonneg ⟨j, hj, hcrit_j⟩ c hc
      have hH_intra_nonneg : 0 ≤ H_intra := by
        dsimp only [H_intra]
        exact Finset.sum_nonneg (fun i hi => mul_nonneg (ha i) (hH_nonneg i hi))
      have hj_le_dark : a j * x_dark j ≤ H_dark := by
        dsimp only [H_dark]
        exact Finset.single_le_sum
          (fun k hk => mul_nonneg (ha k) (hx_dark k (Finset.mem_compl.mp hk)))
          (Finset.mem_compl.mpr hj)
      have hlb : H_intra + H_dark ≤ A_path c := by
        rw [hsplit c]
        have hS_le : H_intra ≤ ∑ i ∈ S, a i * x c i := by
          dsimp only [H_intra]
          apply Finset.sum_le_sum
          intro i hi
          exact mul_le_mul_of_nonneg_left (hx_lb c i hc hi) (ha i)
        linarith
      linarith

/-! ### Theorem 5: Two-Threshold Cell-Fate Dichotomy & Finite-Time Persister Trap -/

/-- Universal hyperbolic dose-response law for any total horizon `H_tot`, baseline `A₀`,
    and apparent potency `IC50 > 0`: `A(c) = H_tot + (A₀ - H_tot) * IC50 / (IC50 + c)`. -/
noncomputable def hyperbolicActivity (H_tot A0 IC50 c : ℝ) : ℝ :=
  H_tot + (A0 - H_tot) * (IC50 / (IC50 + c))

/-- **Theorem 5 (Two-Threshold Cell-Fate Trichotomy, Right-Hand Threshold Escape,
and Finite-Time Persister Non-Extinction)**.
Because biological organisms exist for finite time and separate reversible growth arrest
from irreversible cell death by strictly ordered thresholds `0 < A_death < A_prolif`
(Boundary 6), for any hyperbolic target response with `H_tot < A₀` and `IC50 > 0`:
  (1) **Uncontrollable Proliferation (`A_prolif ≤ H_tot`)**:
      For EVERY finite concentration `c ≥ 0`, `A(c) > A_prolif` (`G12R/Q61K/L/R`, `G12C/A59G`).
  (2) **Reversible Persister / Cytostasis Trap (`A_death ≤ H_tot < A_prolif`)**:
      There exists a finite cytostatic concentration `c_prolif ≥ 0` making `A(c) < A_prolif`
      for all `c > c_prolif`, YET `A(c) > A_death` for EVERY finite concentration `c ≥ 0`
      (dose escalation alone can NEVER cross `A_death`).
  (3) **Irreversible Eradication (`H_tot < A_death`)**:
      There exists an exact finite lethal concentration `c_death ≥ 0` such that `A(c) < A_death`
      for all `c > c_death`.
  (4) **Exact Eradication Criterion & Escape Split from the Persister Trap**:
      - For any modified hyperbolic system `(H_tot', A0', IC50', A_death')` with `H_tot' < A0'`
        and `0 < IC50'`, finite-dose eradication exists (`∃ c ≥ 0, A'(c) < A_death'`) IF AND ONLY
        IF `H_tot' < A_death'`.
      - Starting from a persister trap (`A_death ≤ H_tot`), achieving eradication therefore
        *requires* either Left-Hand horizon collapse (`H_tot' < A_death`) OR Right-Hand death-
        threshold elevation (`A_death < A_death'`).
      - Conversely, elevating `A_death'` strictly above `H_tot` (`H_tot < A_death'`) is
        *sufficient* to guarantee finite-dose eradication at UNCHANGED target activity `A'(c) = A(c)`
        (preclinical `eIF4Ai` depleting `MCL1/BCL-xL`; qualitatively illustrated in 3-arm Phase 3
        `FLAIR` [`Ibr` / `FCR` / MRD-guided `Ibr+Ven`], noting clinical `uMRD` is a disease-burden
        endpoint rather than `A(c)`, with MRD-guided cessation and `8/4/3` sudden cardiac deaths).
  (5) **Finite-Time Persister Survival (`CDK4/6i` Boundary)**:
      Over any finite duration `T ≥ 0`, if a cytostatic drug only holds net growth rate
      `g ≥ 0` (at best `g = 0` dormancy), then tumor burden `N₀ exp(g T) ≥ N₀ > 0` never
      decays. -/
theorem two_threshold_cell_fate_dichotomy_and_persister_trap
    {H_tot A0 IC50 A_death A_prolif : ℝ}
    (hHA : H_tot < A0) (hIC : 0 < IC50)
    (hOrd : A_death < A_prolif) :
    -- (1) Uncontrollable proliferation phase
    (A_prolif ≤ H_tot → ∀ c : ℝ, 0 ≤ c →
      A_prolif < hyperbolicActivity H_tot A0 IC50 c) ∧
    -- (2) Reversible persister / cytostasis trap
    (A_death ≤ H_tot → H_tot < A_prolif →
      (∃ c_prolif : ℝ, 0 ≤ c_prolif ∧
        ∀ c : ℝ, c_prolif < c → hyperbolicActivity H_tot A0 IC50 c < A_prolif) ∧
      (∀ c : ℝ, 0 ≤ c → A_death < hyperbolicActivity H_tot A0 IC50 c)) ∧
    -- (3) Irreversible eradication phase & strict cytostatic-to-lethal dose gap
    (H_tot < A_death →
      (∃ c_death : ℝ, 0 ≤ c_death ∧
        ∀ c : ℝ, c_death < c → hyperbolicActivity H_tot A0 IC50 c < A_death) ∧
      (IC50 * ((A0 - H_tot) / (A_prolif - H_tot) - 1) <
        IC50 * ((A0 - H_tot) / (A_death - H_tot) - 1))) ∧
    -- (4) Exact iff eradication criterion, persister-trap necessity split & Right-Hand sufficiency
    ((∀ H_tot' A0' IC50' A_death' : ℝ,
        H_tot' < A0' → 0 < IC50' →
        ((∃ c : ℝ, 0 ≤ c ∧ hyperbolicActivity H_tot' A0' IC50' c < A_death') ↔
          H_tot' < A_death')) ∧
      (A_death ≤ H_tot →
        (∀ H_tot' A0' IC50' A_death' c : ℝ,
          H_tot' < A0' → 0 < IC50' → 0 ≤ c →
          hyperbolicActivity H_tot' A0' IC50' c < A_death' →
          H_tot' < A_death ∨ A_death < A_death') ∧
        (∀ A_death' : ℝ, H_tot < A_death' →
          A_death < A_death' ∧
          ∃ c : ℝ, 0 ≤ c ∧ hyperbolicActivity H_tot A0 IC50 c < A_death'))) ∧
    -- (5) Finite-time non-extinction under cytostasis (g ≥ 0)
    (∀ N0 g T : ℝ, 0 < N0 → 0 ≤ g → 0 ≤ T → N0 ≤ N0 * Real.exp (g * T)) := by
  have hcross_gen : ∀ H' A' I' θ : ℝ, H' < A' → 0 < I' → H' < θ →
      ∃ c_θ : ℝ, 0 ≤ c_θ ∧
        ∀ c : ℝ, c_θ < c → hyperbolicActivity H' A' I' c < θ := by
    intro H' A' I' θ hHA' hI' hθ
    refine ⟨max 0 (I' * ((A' - H') / (θ - H') - 1)), le_max_left _ _, ?_⟩
    intro c hc
    have hc_pos : 0 < I' + c := by
      have : 0 ≤ c := le_trans (le_max_left _ _) (le_of_lt hc)
      linarith
    have hc_gt : I' * ((A' - H') / (θ - H') - 1) < c :=
      lt_of_le_of_lt (le_max_right _ _) hc
    have hθH : 0 < θ - H' := by linarith
    unfold hyperbolicActivity
    have h1 : (A' - H') * I' < (θ - H') * (I' + c) := by
      have h2 : I' * (A' - H') / (θ - H') < I' + c := by
        have : I' * ((A' - H') / (θ - H') - 1) =
            I' * (A' - H') / (θ - H') - I' := by ring
        linarith
      have h3 := (div_lt_iff₀ hθH).mp h2
      linarith
    have h4 : (A' - H') * (I' / (I' + c)) < θ - H' := by
      rw [mul_div_assoc', div_lt_iff₀ hc_pos]
      linarith
    linarith
  have hstrict_lb : ∀ H' A' I' c : ℝ, H' < A' → 0 < I' → 0 ≤ c →
      H' < hyperbolicActivity H' A' I' c := by
    intro H' A' I' c h1 h2 h3
    unfold hyperbolicActivity
    have hpos : 0 < (A' - H') * (I' / (I' + c)) :=
      mul_pos (by linarith) (div_pos h2 (by linarith))
    linarith
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · -- (1) Uncontrollable proliferation
    intro hle c hc
    exact lt_of_le_of_lt hle (hstrict_lb H_tot A0 IC50 c hHA hIC hc)
  · -- (2) Reversible persister / cytostasis trap
    intro hAdH hHAp
    exact ⟨hcross_gen H_tot A0 IC50 A_prolif hHA hIC hHAp, fun c hc =>
      lt_of_le_of_lt hAdH (hstrict_lb H_tot A0 IC50 c hHA hIC hc)⟩
  · -- (3) Irreversible eradication & strict cytostatic-to-lethal dose gap
    intro hHAd
    refine ⟨hcross_gen H_tot A0 IC50 A_death hHA hIC hHAd, ?_⟩
    have hd1 : 0 < A_death - H_tot := by linarith
    have hd2 : 0 < A_prolif - H_tot := by linarith
    have hnum : 0 < A0 - H_tot := by linarith
    have hdiv : (A0 - H_tot) / (A_prolif - H_tot) < (A0 - H_tot) / (A_death - H_tot) := by
      rw [div_lt_div_iff₀ hd2 hd1]
      nlinarith
    exact mul_lt_mul_of_pos_left (by linarith) hIC
  · -- (4) Exact iff eradication criterion, persister-trap necessity split & Right-Hand sufficiency
    refine ⟨?_, ?_⟩
    · intro H_tot' A0' IC50' A_death' hHA' hIC'
      constructor
      · rintro ⟨c, hc, hlt⟩
        exact lt_trans (hstrict_lb H_tot' A0' IC50' c hHA' hIC' hc) hlt
      · intro hlt
        rcases hcross_gen H_tot' A0' IC50' A_death' hHA' hIC' hlt with ⟨c0, hc0, hfa⟩
        exact ⟨c0 + 1, by linarith, hfa (c0 + 1) (by linarith)⟩
    · intro hAdH
      refine ⟨?_, ?_⟩
      · intro H_tot' A0' IC50' A_death' c hHA' hIC' hc hlt
        have hlb' := hstrict_lb H_tot' A0' IC50' c hHA' hIC' hc
        by_cases h : H_tot' < A_death
        · exact Or.inl h
        · exact Or.inr (by linarith)
      · intro A_death' hHAd'
        refine ⟨by linarith, ?_⟩
        rcases hcross_gen H_tot A0 IC50 A_death' hHA hIC hHAd' with ⟨c0, hc0, hfa⟩
        exact ⟨c0 + 1, by linarith, hfa (c0 + 1) (by linarith)⟩
  · -- (5) Finite-time non-extinction under cytostasis
    intro N0 g T hN0 hg hT
    have h1 : (1 : ℝ) ≤ Real.exp (g * T) := Real.one_le_exp (mul_nonneg hg hT)
    nlinarith

/-! ### Theorem 6: General `N`-State Directed Vertex-Cut Horizon Theorem & Escape-Path Bounds -/

/-- Restricted Markov generator on the untargeted state complement `Sᶜ`, with diagonal adjusted
    to stay column-conservative inside `Sᶜ` while outgoing transitions into `S` are collected in
    `leakRate`. -/
noncomputable def subGenerator {ι : Type*} [Fintype ι] [DecidableEq ι]
    (W : Matrix ι ι ℝ) (S : Finset ι) : Matrix ↥(Sᶜ) ↥(Sᶜ) ℝ :=
  fun i j => if i = j then -(∑ k ∈ Finset.univ.erase j, W k.1 j.1) else W i.1 j.1

/-- Total exit transition rate from an untargeted state `j ∈ Sᶜ` directly into the targeted
    drug-sink set `S`. -/
noncomputable def leakRate {ι : Type*} [Fintype ι] [DecidableEq ι]
    (W : Matrix ι ι ℝ) (S : Finset ι) (j : ↥(Sᶜ)) : ℝ :=
  ∑ k ∈ S, W k j.1

/-- Truncated untargeted resolvent submatrix `M_UU = (γ I - W)_{Sᶜ, Sᶜ}`. -/
noncomputable def truncatedOperator {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (S : Finset ι) : Matrix ↥(Sᶜ) ↥(Sᶜ) ℝ :=
  fun i j => (γ • (1 : Matrix ι ι ℝ) - W) i.1 j.1

/-- Exact `c → ∞` saturating steady-state distribution on the untargeted complement `Sᶜ`:
    `x_U^∞ = M_UU⁻¹ b_U`. -/
noncomputable def truncatedSteadyState {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (b : ι → ℝ) (S : Finset ι) : ↥(Sᶜ) → ℝ :=
  (truncatedOperator γ W S)⁻¹ *ᵥ (fun i : ↥(Sᶜ) => b i.1)

/-- Exact general `N`-state saturating kinetic horizon on untargeted complement `Sᶜ`:
    `H^∞(S) = a_U^T M_UU⁻¹ b_U`. -/
noncomputable def truncatedHorizon {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (b a : ι → ℝ) (S : Finset ι) : ℝ :=
  ∑ i : ↥(Sᶜ), a i.1 * truncatedSteadyState γ W b S i

/-- Directed walk in the Markov transition graph of `W` starting at `u` and following vertices
    `vs`, staying entirely inside `Sᶜ` with strictly positive off-diagonal transition rates
    `W v_next v_cur > 0`. -/
def ValidUntargetedPath {ι : Type*} (W : Matrix ι ι ℝ) (S : Finset ι) : ι → List ι → Prop
  | u, [] => u ∉ S
  | u, v :: vs => u ∉ S ∧ v ≠ u ∧ 0 < W v u ∧ ValidUntargetedPath W S v vs

/-- Terminal vertex of a directed walk `(u, vs)`. -/
def pathEnd {ι : Type*} : ι → List ι → ι
  | u, [] => u
  | _, v :: vs => pathEnd v vs

/-- Dimensionless destination-normalized Green's-function walk gain
    `∏ W(v_{k+1}, v_k) / (γ - W(v_{k+1}, v_{k+1}))` along the directed walk `(u, vs)`.
    Each individual factor can exceed `1` and is NOT a Markov branching probability;
    multiplied by `1 / (γ - W u u)`, the full product rearranges to source-normalized
    branching probabilities times terminal residence time `1 / (γ - W(v_m, v_m))`. -/
noncomputable def pathWalkGain {ι : Type*} (γ : ℝ) (W : Matrix ι ι ℝ) : ι → List ι → ℝ
  | _, [] => 1
  | u, v :: vs => (W v u / (γ - W v v)) * pathWalkGain γ W v vs

/-- State `w` is reachable from `u` inside `G \ S` via a directed walk of strictly positive
    transitions (`u = w ∈ Sᶜ` is the length-0 walk). -/
def UntargetedReachable {ι : Type*} (W : Matrix ι ι ℝ) (S : Finset ι) (u w : ι) : Prop :=
  ∃ vs : List ι, ValidUntargetedPath W S u vs ∧ pathEnd u vs = w

/-- Graph-theoretic directed `(supp b → supp a)` vertex-cut predicate:
    no directed walk inside `Sᶜ` connects any synthesis state (`b u > 0`) to any active readout
    state (`a w > 0`). In particular, any active birth state (`b u > 0 ∧ a u > 0`) must lie in `S`. -/
def IsDirectedVertexCut {ι : Type*} (W : Matrix ι ι ℝ) (b a : ι → ℝ) (S : Finset ι) : Prop :=
  ∀ u w : ι, 0 < b u → 0 < a w → ¬ UntargetedReachable W S u w

private lemma validPath_start_not_mem {ι : Type*} {W : Matrix ι ι ℝ} {S : Finset ι}
    {u : ι} {vs : List ι} (hp : ValidUntargetedPath W S u vs) : u ∉ S := by
  cases vs with
  | nil => exact hp
  | cons v vs' => exact hp.1

private lemma validPath_end_not_mem {ι : Type*} {W : Matrix ι ι ℝ} {S : Finset ι}
    {u : ι} {vs : List ι} (hp : ValidUntargetedPath W S u vs) : pathEnd u vs ∉ S := by
  induction vs generalizing u with
  | nil => exact hp
  | cons v vs' ih => exact ih hp.2.2.2

private lemma validPath_append_step {ι : Type*} {W : Matrix ι ι ℝ} {S : Finset ι}
    {u w : ι} {vs : List ι}
    (hp : ValidUntargetedPath W S u vs) (hw : w ∉ S)
    (hne : w ≠ pathEnd u vs) (hpos : 0 < W w (pathEnd u vs)) :
    ValidUntargetedPath W S u (vs ++ [w]) ∧ pathEnd u (vs ++ [w]) = w := by
  induction vs generalizing u with
  | nil =>
    exact ⟨⟨hp, hne, hpos, hw⟩, rfl⟩
  | cons v vs' ih =>
    rcases hp with ⟨hu, hvu, hWvu, hp'⟩
    rcases ih hp' hne hpos with ⟨hvalid, hend⟩
    exact ⟨⟨hu, hvu, hWvu, hvalid⟩, hend⟩

private lemma untargetedReachable_step {ι : Type*} {W : Matrix ι ι ℝ} {S : Finset ι}
    {u v w : ι} (huv : UntargetedReachable W S u v)
    (hw : w ∉ S) (hne : w ≠ v) (hpos : 0 < W w v) :
    UntargetedReachable W S u w := by
  rcases huv with ⟨vs, hvalid, hend⟩
  subst hend
  exact ⟨vs ++ [w], validPath_append_step hvalid hw hne hpos⟩

private lemma truncatedOperator_eq_motherOperator
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {S : Finset ι}
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0) :
    truncatedOperator γ W S = motherOperator γ (subGenerator W S) (leakRate W S) ∧
    (∀ i j : ↥(Sᶜ), i ≠ j → 0 ≤ subGenerator W S i j) ∧
    (∀ j : ↥(Sᶜ), ∑ i : ↥(Sᶜ), subGenerator W S i j = 0) ∧
    (∀ j : ↥(Sᶜ), 0 ≤ leakRate W S j) := by
  have hsub_off : ∀ i j : ↥(Sᶜ), i ≠ j → 0 ≤ subGenerator W S i j := by
    intro i j hij
    simp only [subGenerator, if_neg hij]
    exact hW_off i.1 j.1 (fun heq => hij (Subtype.ext heq))
  have hsub_col : ∀ j : ↥(Sᶜ), ∑ i : ↥(Sᶜ), subGenerator W S i j = 0 := by
    intro j
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j)]
    simp only [subGenerator, ite_true]
    have hrest : ∑ i ∈ Finset.univ.erase j, (if i = j then -(∑ k ∈ Finset.univ.erase j, W k.1 j.1) else W i.1 j.1) =
        ∑ i ∈ Finset.univ.erase j, W i.1 j.1 := by
      apply Finset.sum_congr rfl
      intro i hi
      exact if_neg (Finset.ne_of_mem_erase hi)
    rw [hrest, neg_add_cancel]
  have hleak_nonneg : ∀ j : ↥(Sᶜ), 0 ≤ leakRate W S j := by
    intro j
    unfold leakRate
    apply Finset.sum_nonneg
    intro k hk
    have hne : k ≠ j.1 := by
      intro heq
      subst heq
      exact (Finset.mem_compl.mp j.2) hk
    exact hW_off k j.1 hne
  have heq_mat : truncatedOperator γ W S = motherOperator γ (subGenerator W S) (leakRate W S) := by
    ext i j
    by_cases hij : i = j
    · subst hij
      rw [motherOperator_diag]
      simp only [truncatedOperator, Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply_eq,
        smul_eq_mul, mul_one, subGenerator, ite_true, leakRate]
      have hcol := hW_col i.1
      rw [← Finset.sum_add_sum_compl S] at hcol
      have hSc : ∑ k ∈ Sᶜ, W k i.1 = ∑ k : ↥(Sᶜ), W k.1 i.1 :=
        (Finset.sum_coe_sort (s := Sᶜ) (fun k => W k i.1)).symm
      rw [hSc, ← Finset.add_sum_erase _ _ (Finset.mem_univ i)] at hcol
      linarith
    · rw [motherOperator_off_diag _ _ _ hij]
      have hne : i.1 ≠ j.1 := fun h => hij (Subtype.ext h)
      simp only [truncatedOperator, Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply_ne hne,
        smul_eq_mul, mul_zero, zero_sub, subGenerator, if_neg hij]
  exact ⟨heq_mat, hsub_off, hsub_col, hleak_nonneg⟩

private lemma truncatedSteadyState_props
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i) :
    let M_U := truncatedOperator γ W S
    let x_U := truncatedSteadyState γ W b S
    IsUnit M_U ∧
    M_U *ᵥ x_U = (fun i : ↥(Sᶜ) => b i.1) ∧
    (∀ j : ↥(Sᶜ), 0 ≤ x_U j) ∧
    (∀ (v : ↥(Sᶜ) → ℝ),
      γ * ∑ j : ↥(Sᶜ), |v j| ≤ ∑ i : ↥(Sᶜ), |(M_U *ᵥ v) i|) ∧
    (∀ (u : ↥(Sᶜ) → ℝ) (rhs : ↥(Sᶜ) → ℝ),
      (∀ i, 0 ≤ rhs i) → M_U *ᵥ u = rhs → ∀ j, 0 ≤ u j) ∧
    (∀ (R : Finset ↥(Sᶜ)) (v : ↥(Sᶜ) → ℝ),
      (∀ i, i ∉ R → ∑ j ∈ Rᶜ, M_U i j * v j = 0) → ∀ j, j ∉ R → v j = 0) := by
  intro M_U x_U
  rcases truncatedOperator_eq_motherOperator (γ := γ) (S := S) hW_off hW_col with
    ⟨hMeq, hsub_off, hsub_col, hleak_nn⟩
  have hwp := open_system_matrix_resolvent_wellposed hγ hsub_off hsub_col hleak_nn
  rcases hwp with ⟨hL1, hUnit, hDetNe, _hUnique, hPos, _hMass, hDarkInj⟩
  have hUnitU : IsUnit M_U := by dsimp only [M_U]; rwa [hMeq]
  have hDetUnit : IsUnit M_U.det := (Matrix.isUnit_iff_isUnit_det M_U).mp hUnitU
  have hEq : M_U *ᵥ x_U = (fun i : ↥(Sᶜ) => b i.1) := by
    dsimp only [x_U, truncatedSteadyState, M_U]
    rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv M_U hDetUnit, Matrix.one_mulVec]
  have hPosU : ∀ (u rhs : ↥(Sᶜ) → ℝ), (∀ i, 0 ≤ rhs i) → M_U *ᵥ u = rhs → ∀ j, 0 ≤ u j := by
    intro u rhs hrhs hu
    dsimp only [M_U] at hu
    rw [hMeq] at hu
    exact hPos rhs u hrhs hu
  have hx_nn : ∀ j : ↥(Sᶜ), 0 ≤ x_U j :=
    hPosU x_U (fun i => b i.1) (fun i => hb i.1) hEq
  have hL1U : ∀ v : ↥(Sᶜ) → ℝ, γ * ∑ j : ↥(Sᶜ), |v j| ≤ ∑ i : ↥(Sᶜ), |(M_U *ᵥ v) i| := by
    intro v
    dsimp only [M_U]
    rw [hMeq]
    exact le_trans (hL1 v).1 (hL1 v).2
  have hDarkU : ∀ (R : Finset ↥(Sᶜ)) (v : ↥(Sᶜ) → ℝ),
      (∀ i, i ∉ R → ∑ j ∈ Rᶜ, M_U i j * v j = 0) → ∀ j, j ∉ R → v j = 0 := by
    intro R v hv
    dsimp only [M_U] at hv
    rw [hMeq] at hv
    exact hDarkInj R v hv
  exact ⟨hUnitU, hEq, hx_nn, hL1U, hPosU, hDarkU⟩

private lemma exitRate_pos
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ}
    (hγ : 0 < γ) (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j) (hW_col : ∀ j, ∑ i, W i j = 0) (v : ι) :
    0 < γ - W v v := by
  have hcol := hW_col v
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ v)] at hcol
  have hrest : 0 ≤ ∑ i ∈ Finset.univ.erase v, W i v :=
    Finset.sum_nonneg (fun i hi => hW_off i v (Finset.ne_of_mem_erase hi))
  linarith

private lemma truncatedSteadyState_step_ge
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (u v : ↥(Sᶜ)) (hvu : v ≠ u) :
    (W v.1 u.1 / (γ - W v.1 v.1)) * truncatedSteadyState γ W b S u ≤
      truncatedSteadyState γ W b S v := by
  rcases truncatedSteadyState_props (S := S) hγ hW_off hW_col hb with
    ⟨_, hEq, hx_nn, _, _, _⟩
  have hrow := congrFun hEq v
  simp only [Matrix.mulVec, dotProduct] at hrow
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ v)] at hrow
  have hdiag : truncatedOperator γ W S v v = γ - W v.1 v.1 := by
    simp [truncatedOperator]
  have hoff : ∀ j ∈ Finset.univ.erase v, truncatedOperator γ W S v j = -W v.1 j.1 := by
    intro j hj
    have hne : v.1 ≠ j.1 := fun h => (Finset.ne_of_mem_erase hj).symm (Subtype.ext h)
    simp [truncatedOperator, Matrix.one_apply_ne hne]
  have hrest_eq : ∑ j ∈ Finset.univ.erase v, truncatedOperator γ W S v j * truncatedSteadyState γ W b S j =
      -(∑ j ∈ Finset.univ.erase v, W v.1 j.1 * truncatedSteadyState γ W b S j) := by
    rw [← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro j hj
    rw [hoff j hj]
    ring
  rw [hdiag, hrest_eq] at hrow
  have hu_mem : u ∈ Finset.univ.erase v := Finset.mem_erase.mpr ⟨hvu.symm, Finset.mem_univ u⟩
  have hsingle : W v.1 u.1 * truncatedSteadyState γ W b S u ≤
      ∑ j ∈ Finset.univ.erase v, W v.1 j.1 * truncatedSteadyState γ W b S j := by
    apply Finset.single_le_sum (f := fun j => W v.1 j.1 * truncatedSteadyState γ W b S j)
    · intro j hj
      have hne : v.1 ≠ j.1 := fun h => (Finset.ne_of_mem_erase hj).symm (Subtype.ext h)
      exact mul_nonneg (hW_off v.1 j.1 hne) (hx_nn j)
    · exact hu_mem
  have hbv : 0 ≤ b v.1 := hb v.1
  have hden : 0 < γ - W v.1 v.1 := exitRate_pos hγ hW_off hW_col v.1
  have hmul_le : W v.1 u.1 * truncatedSteadyState γ W b S u ≤
      (γ - W v.1 v.1) * truncatedSteadyState γ W b S v := by linarith
  rw [div_mul_eq_mul_div, div_le_iff₀ hden]
  linarith

private lemma truncatedSteadyState_birth_ge
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (u : ↥(Sᶜ)) :
    b u.1 / (γ - W u.1 u.1) ≤ truncatedSteadyState γ W b S u := by
  rcases truncatedSteadyState_props (S := S) hγ hW_off hW_col hb with
    ⟨_, hEq, hx_nn, _, _, _⟩
  have hrow := congrFun hEq u
  simp only [Matrix.mulVec, dotProduct] at hrow
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ u)] at hrow
  have hdiag : truncatedOperator γ W S u u = γ - W u.1 u.1 := by simp [truncatedOperator]
  have hrest_nonpos : ∑ j ∈ Finset.univ.erase u,
      truncatedOperator γ W S u j * truncatedSteadyState γ W b S j ≤ 0 := by
    apply Finset.sum_nonpos
    intro j hj
    have hne : u.1 ≠ j.1 := fun h => (Finset.ne_of_mem_erase hj).symm (Subtype.ext h)
    have hMij : truncatedOperator γ W S u j = -W u.1 j.1 := by
      simp [truncatedOperator, Matrix.one_apply_ne hne]
    rw [hMij]
    have hW := hW_off u.1 j.1 hne
    have hx := hx_nn j
    nlinarith
  have hden : 0 < γ - W u.1 u.1 := exitRate_pos hγ hW_off hW_col u.1
  rw [div_le_iff₀ hden]
  rw [hdiag] at hrow
  linarith

private lemma pathWalkGain_pos
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    {u : ι} {vs : List ι} (hp : ValidUntargetedPath W S u vs) :
    0 < pathWalkGain γ W u vs := by
  induction vs generalizing u with
  | nil =>
    simp [pathWalkGain]
  | cons v vs' ih =>
    rcases hp with ⟨_, _, hWpos, hp'⟩
    simp only [pathWalkGain]
    exact mul_pos (div_pos hWpos (exitRate_pos hγ hW_off hW_col v)) (ih hp')

private lemma truncatedSteadyState_path_ge
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    {u : ι} {vs : List ι} (hp : ValidUntargetedPath W S u vs) :
    truncatedSteadyState γ W b S ⟨u, Finset.mem_compl.mpr (validPath_start_not_mem hp)⟩ *
        pathWalkGain γ W u vs ≤
      truncatedSteadyState γ W b S ⟨pathEnd u vs, Finset.mem_compl.mpr (validPath_end_not_mem hp)⟩ := by
  induction vs generalizing u with
  | nil =>
    simp [pathWalkGain, pathEnd]
  | cons v vs' ih =>
    rcases hp with ⟨hu, hvu, hWvu, hp'⟩
    have hv : v ∉ S := validPath_start_not_mem hp'
    let u_sub : ↥(Sᶜ) := ⟨u, Finset.mem_compl.mpr hu⟩
    let v_sub : ↥(Sᶜ) := ⟨v, Finset.mem_compl.mpr hv⟩
    have hstep := truncatedSteadyState_step_ge (S := S) hγ hW_off hW_col hb u_sub v_sub
      (fun h => hvu (congrArg Subtype.val h))
    have htail := ih hp'
    have hprod_nn : 0 ≤ pathWalkGain γ W v vs' :=
      le_of_lt (pathWalkGain_pos hγ hW_off hW_col hp')
    calc truncatedSteadyState γ W b S u_sub * pathWalkGain γ W u (v :: vs')
        = ((W v u / (γ - W v v)) * truncatedSteadyState γ W b S u_sub) *
            pathWalkGain γ W v vs' := by
          simp only [pathWalkGain]; ring
      _ ≤ truncatedSteadyState γ W b S v_sub * pathWalkGain γ W v vs' :=
          mul_le_mul_of_nonneg_right hstep hprod_nn
      _ ≤ truncatedSteadyState γ W b S ⟨pathEnd v vs', Finset.mem_compl.mpr (validPath_end_not_mem hp')⟩ :=
          htail

/-- **Theorem 6 (General `N`-State Directed Vertex-Cut Horizon Theorem, Schur Projection Limit,
Escape-Path Walk-Gain Bound, Target-Set Monotonicity & Finite-Sink Ceiling Floor)**.
For ANY finite state space `ι`, basal turnover `γ > 0`, column-conservative Markov generator `W`,
nonnegative synthesis vector `b ≥ 0`, nonnegative readout vector `a ≥ 0`, and nonnegative drug-sink
susceptibility `κ ≥ 0` with targeted support `S = {j | κ j > 0}`:
  (1) **Universal Lower Bound & Exact `c → ∞` Schur Projection Limit**:
      For every finite concentration `c ≥ 0`, the unique steady-state solution `x(c)` of
      `(γ I - W + diag(c κ)) x(c) = b` satisfies `x_j(c) ≥ x_U^∞_j` on every untargeted state
      `j ∈ Sᶜ`, yielding the universal lower bound `H^∞(S) ≤ A(c)` for all `c ≥ 0`, exact clearance
      `x_k(c) → 0` on `S`, and exact saturating convergence `A(c) → H^∞(S) = a_U^T M_UU⁻¹ b_U`
      as `c → ∞`.
  (2) **Exact Escape-Path Green's-Function Walk-Gain Lower Bound**:
      For EVERY directed walk `u → v₁ → ⋯ → v_m` staying inside `Sᶜ` with positive Markov rates,
      `H^∞(S) ≥ a_{v_m} * (b_u / (γ - W_{uu})) * ∏ (W_{v_{k+1}, v_k} / (γ - W_{v_{k+1}, v_{k+1}}))`
      (strictly `> 0` whenever `b_u > 0` and `a_{v_m} > 0`). Each factor is a dimensionless
      destination-normalized Green's-function step gain (which may exceed `1` individually and
      is NOT a Markov branching probability; multiplied by `1 / (γ - W_{uu})`, the full product
      rearranges algebraically to source-normalized branching probabilities times terminal
      residence time `1 / (γ - W_{v_m, v_m})`).
  (3) **Exact Directed Vertex-Cut Necessary & Sufficient Condition**:
      `H^∞(S) = 0  ↔  IsDirectedVertexCut W b a S` — the saturating horizon vanishes IF AND ONLY IF
      `S` cuts every directed path in `G(W)` from `supp(b)` to `supp(a)` (including length-0 paths
      `supp(b) ∩ supp(a) ⊆ S`).
  (4) **Target-Set Combination Monotonicity**:
      Enlarging the targeted set (`S₁ ⊆ S₂`) monotonically lowers or preserves the saturating
      horizon: `H^∞(S₂) ≤ H^∞(S₁)`.
  (5) **Finite-Rate Sink Ceiling Floor (Boundary 4)**:
      Whenever drug clearance is bounded above (`0 ≤ r_j ≤ r_max`), any active birth state
      (`b_u > 0, a_u > 0`) enforces a strictly positive floor `A ≥ a_u * b_u / (γ - W_{uu} + r_max) > 0`
      even if `u` is directly targeted (a structural proof that bounded clearance prevents an
      exact `H = 0` cut, rather than a quantitative calculation of specific empirical residuals). -/
theorem directed_vertex_cut_horizon_iff_and_bounds
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b a κ : ι → ℝ}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (ha : ∀ i, 0 ≤ a i)
    (hκ : ∀ j, 0 ≤ κ j) :
    let S : Finset ι := Finset.univ.filter (fun j => 0 < κ j)
    let x : ℝ → ι → ℝ := fun c => (motherOperator γ W (fun j => c * κ j))⁻¹ *ᵥ b
    let A : ℝ → ℝ := fun c => ∑ i, a i * x c i
    let H_inf : ℝ := truncatedHorizon γ W b a S
    -- (1) Universal lower bound, targeted clearance, and exact c → ∞ limit A(c) → H^∞(S)
    (0 ≤ H_inf ∧
      (∀ c : ℝ, 0 ≤ c → H_inf ≤ A c) ∧
      (∀ k ∈ S, Tendsto (fun c => x c k) atTop (𝓝 0)) ∧
      Tendsto A atTop (𝓝 H_inf)) ∧
    -- (2) Exact escape-path Green's-function walk-gain lower bound for every walk in Sᶜ
    (∀ (u : ι) (vs : List ι), ValidUntargetedPath W S u vs →
      a (pathEnd u vs) * (b u / (γ - W u u)) * pathWalkGain γ W u vs ≤ H_inf) ∧
    -- (3) Exact Directed Vertex-Cut iff Theorem: H^∞(S) = 0 ↔ S cuts all (supp b → supp a) paths
    (H_inf = 0 ↔ IsDirectedVertexCut W b a S) ∧
    -- (4) Combination monotonicity: S₁ ⊆ S₂ → H^∞(S₂) ≤ H^∞(S₁)
    (∀ S₁ S₂ : Finset ι, S₁ ⊆ S₂ →
      truncatedHorizon γ W b a S₂ ≤ truncatedHorizon γ W b a S₁) ∧
    -- (5) Finite-rate sink ceiling floor (Boundary 4: bounded r ≤ r_max prevents H = 0)
    (∀ (r : ι → ℝ) (r_max : ℝ) (x_r : ι → ℝ),
      (∀ j, 0 ≤ r j) → (∀ j, r j ≤ r_max) →
      motherOperator γ W r *ᵥ x_r = b →
      ∀ u : ι, a u * (b u / (γ - W u u + r_max)) ≤ ∑ i, a i * x_r i) := by
  intro S x A H_inf
  rcases truncatedSteadyState_props (S := S) hγ hW_off hW_col hb with
    ⟨hUnitU, hEqU, hxU_nn, hL1U, hPosU, hDarkU⟩
  have hH_nn : 0 ≤ H_inf :=
    Finset.sum_nonneg (fun i _ => mul_nonneg (ha i.1) (hxU_nn i))
  -- Exact c-dependent steady-state properties via Theorem 0
  have hx_props : ∀ c : ℝ, 0 ≤ c →
      motherOperator γ W (fun j => c * κ j) *ᵥ x c = b ∧
      (∀ j, 0 ≤ x c j) ∧
      (∑ j, (γ + c * κ j) * x c j = ∑ i, b i) := by
    intro c hc
    have hr_c : ∀ j, 0 ≤ c * κ j := fun j => mul_nonneg hc (hκ j)
    have hwp := open_system_matrix_resolvent_wellposed hγ hW_off hW_col hr_c
    rcases hwp with ⟨_, hUnitC, _, _, hPosC, hMassC, _⟩
    have hDetUnitC : IsUnit (motherOperator γ W (fun j => c * κ j)).det :=
      (Matrix.isUnit_iff_isUnit_det _).mp hUnitC
    have hEqC : motherOperator γ W (fun j => c * κ j) *ᵥ x c = b := by
      dsimp only [x]
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ hDetUnitC, Matrix.one_mulVec]
    exact ⟨hEqC, hPosC b (x c) hb hEqC, (hMassC b (x c) hb hEqC).1⟩
  -- Key residual equation on Sᶜ: M_UU (x_U(c) - x_U^∞) = W_{U,S} x_S(c) ≥ 0
  have hResEq : ∀ c : ℝ, 0 ≤ c →
      truncatedOperator γ W S *ᵥ ((fun j : ↥(Sᶜ) => x c j.1) - truncatedSteadyState γ W b S) =
      fun i : ↥(Sᶜ) => ∑ k ∈ S, W i.1 k * x c k := by
    intro c hc
    rcases hx_props c hc with ⟨hEqC, _, _⟩
    ext i
    rw [Matrix.mulVec_sub, Pi.sub_apply, hEqU]
    have hrowC := congrFun hEqC i.1
    have hκi : κ i.1 = 0 := by
      have hnot : ¬ (0 < κ i.1) := by
        intro hlt
        exact (Finset.mem_compl.mp i.2) (Finset.mem_filter.mpr ⟨Finset.mem_univ i.1, hlt⟩)
      exact le_antisymm (not_lt.mp hnot) (hκ i.1)
    simp only [Matrix.mulVec, dotProduct] at hrowC ⊢
    rw [← Finset.sum_add_sum_compl S] at hrowC
    have hS_term : ∑ k ∈ S, motherOperator γ W (fun j => c * κ j) i.1 k * x c k =
        -(∑ k ∈ S, W i.1 k * x c k) := by
      rw [← Finset.sum_neg_distrib]
      apply Finset.sum_congr rfl
      intro k hk
      have hne : i.1 ≠ k := by
        intro heq; subst heq; exact (Finset.mem_compl.mp i.2) hk
      rw [motherOperator_off_diag _ _ _ hne]
      ring
    have hU_term : ∑ k ∈ Sᶜ, motherOperator γ W (fun j => c * κ j) i.1 k * x c k =
        ∑ j : ↥(Sᶜ), truncatedOperator γ W S i j * x c j.1 := by
      rw [← Finset.sum_coe_sort (s := Sᶜ)]
      apply Finset.sum_congr rfl
      intro j _
      by_cases hij : i = j
      · subst hij
        rw [motherOperator_diag]
        simp [truncatedOperator, hκi]
      · have hne : i.1 ≠ j.1 := fun h => hij (Subtype.ext h)
        rw [motherOperator_off_diag _ _ _ hne]
        simp [truncatedOperator, Matrix.one_apply_ne hne]
    rw [hS_term, hU_term] at hrowC
    linarith
  have hRes_nn : ∀ c : ℝ, 0 ≤ c → ∀ i : ↥(Sᶜ), 0 ≤ ∑ k ∈ S, W i.1 k * x c k := by
    intro c hc i
    rcases hx_props c hc with ⟨_, hx_nn, _⟩
    apply Finset.sum_nonneg
    intro k hk
    have hne : i.1 ≠ k := by
      intro heq; subst heq; exact (Finset.mem_compl.mp i.2) hk
    exact mul_nonneg (hW_off i.1 k hne) (hx_nn k)
  -- Elementwise monotonicity x(c) ≥ x_U^∞ on Sᶜ for ALL c ≥ 0
  have hx_ge_xU : ∀ c : ℝ, 0 ≤ c → ∀ j : ↥(Sᶜ),
      truncatedSteadyState γ W b S j ≤ x c j.1 := by
    intro c hc j
    have hdiff_nn := hPosU ((fun j : ↥(Sᶜ) => x c j.1) - truncatedSteadyState γ W b S)
      (fun i => ∑ k ∈ S, W i.1 k * x c k) (hRes_nn c hc) (hResEq c hc) j
    rw [Pi.sub_apply] at hdiff_nn
    linarith
  -- Universal lower bound H^∞(S) ≤ A(c) for ALL c ≥ 0
  have hA_ge_H : ∀ c : ℝ, 0 ≤ c → H_inf ≤ A c := by
    intro c hc
    rcases hx_props c hc with ⟨_, hx_nn, _⟩
    dsimp only [A, H_inf, truncatedHorizon]
    rw [← Finset.sum_add_sum_compl S]
    have hS_nn : 0 ≤ ∑ k ∈ S, a k * x c k :=
      Finset.sum_nonneg (fun k _ => mul_nonneg (ha k) (hx_nn k))
    have hU_le : ∑ j : ↥(Sᶜ), a j.1 * truncatedSteadyState γ W b S j ≤
        ∑ j ∈ Sᶜ, a j * x c j := by
      rw [← Finset.sum_coe_sort (s := Sᶜ)]
      apply Finset.sum_le_sum
      intro j _
      exact mul_le_mul_of_nonneg_left (hx_ge_xU c hc j) (ha j.1)
    linarith
  -- Exact clearance x_k(c) → 0 on targeted set S
  have hxS_lim : ∀ k ∈ S, Tendsto (fun c => x c k) atTop (𝓝 0) := by
    intro k hk
    have hκk : 0 < κ k := (Finset.mem_filter.mp hk).2
    have hupper : Tendsto (fun c : ℝ => (∑ i, b i) / (γ + c * κ k)) atTop (𝓝 0) := by
      apply Tendsto.div_atTop tendsto_const_nhds
      have hmul : Tendsto (fun c : ℝ => c * κ k) atTop atTop :=
        Tendsto.atTop_mul_const hκk tendsto_id
      exact tendsto_atTop_add_const_left atTop γ hmul
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hupper ?_ ?_
    · filter_upwards [eventually_ge_atTop (0 : ℝ)] with c hc
      exact (hx_props c hc).2.1 k
    · filter_upwards [eventually_ge_atTop (0 : ℝ)] with c hc
      rcases hx_props c hc with ⟨_, hx_nn, hbal⟩
      have hterm : (γ + c * κ k) * x c k ≤ ∑ j, (γ + c * κ j) * x c j := by
        apply Finset.single_le_sum (f := fun j => (γ + c * κ j) * x c j)
        · intro j _
          have hrj : 0 ≤ c * κ j := mul_nonneg hc (hκ j)
          exact mul_nonneg (by linarith) (hx_nn j)
        · exact Finset.mem_univ k
      rw [hbal] at hterm
      have hden : 0 < γ + c * κ k := by nlinarith
      exact (le_div_iff₀ hden).mpr (by linarith)
  -- Exact convergence x_j(c) → x_U^∞_j on Sᶜ via L^1 coercivity of M_UU
  have hxU_lim : ∀ j : ↥(Sᶜ), Tendsto (fun c => x c j.1) atTop (𝓝 (truncatedSteadyState γ W b S j)) := by
    intro j
    have hrhs_lim : Tendsto (fun c : ℝ => (∑ i : ↥(Sᶜ), ∑ k ∈ S, W i.1 k * x c k) / γ) atTop (𝓝 0) := by
      have hsum_lim : Tendsto (fun c : ℝ => ∑ i : ↥(Sᶜ), ∑ k ∈ S, W i.1 k * x c k) atTop (𝓝 0) := by
        have h0 : (0 : ℝ) = ∑ _i : ↥(Sᶜ), ∑ _k ∈ S, (0 : ℝ) := by simp
        rw [h0]
        refine tendsto_finset_sum Finset.univ (fun i _ => ?_)
        refine tendsto_finset_sum S (fun k hk => ?_)
        simpa only [mul_zero] using (tendsto_const_nhds (x := W i.1 k)).mul (hxS_lim k hk)
      simpa only [zero_div] using hsum_lim.div_const γ
    have hdiff_lim : Tendsto (fun c : ℝ => x c j.1 - truncatedSteadyState γ W b S j) atTop (𝓝 0) := by
      refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hrhs_lim ?_ ?_
      · filter_upwards [eventually_ge_atTop (0 : ℝ)] with c hc
        linarith [hx_ge_xU c hc j]
      · filter_upwards [eventually_ge_atTop (0 : ℝ)] with c hc
        let e : ↥(Sᶜ) → ℝ := (fun m : ↥(Sᶜ) => x c m.1) - truncatedSteadyState γ W b S
        have he_nn : ∀ m, 0 ≤ e m := fun m => by
          dsimp only [e]
          rw [Pi.sub_apply]
          linarith [hx_ge_xU c hc m]
        have hL1c := hL1U e
        rw [hResEq c hc] at hL1c
        have hrhs_abs : ∑ i : ↥(Sᶜ), |∑ k ∈ S, W i.1 k * x c k| =
            ∑ i : ↥(Sᶜ), ∑ k ∈ S, W i.1 k * x c k := by
          apply Finset.sum_congr rfl
          intro i _
          exact abs_of_nonneg (hRes_nn c hc i)
        rw [hrhs_abs] at hL1c
        have hsingle : |e j| ≤ ∑ m : ↥(Sᶜ), |e m| :=
          Finset.single_le_sum (fun m _ => abs_nonneg (e m)) (Finset.mem_univ j)
        have hej : |e j| = e j := abs_of_nonneg (he_nn j)
        rw [hej] at hsingle
        have hmul : γ * e j ≤ ∑ i : ↥(Sᶜ), ∑ k ∈ S, W i.1 k * x c k := by nlinarith
        dsimp only [e] at hmul
        rw [Pi.sub_apply] at hmul
        exact (le_div_iff₀ hγ).mpr (by linarith)
    have hadd := hdiff_lim.add (tendsto_const_nhds (x := truncatedSteadyState γ W b S j))
    simpa only [zero_add, sub_add_cancel] using hadd
  -- Exact convergence A(c) → H^∞(S)
  have hA_lim : Tendsto A atTop (𝓝 H_inf) := by
    have hsplit : ∀ c, A c = (∑ k ∈ S, a k * x c k) + (∑ j : ↥(Sᶜ), a j.1 * x c j.1) := by
      intro c
      dsimp only [A]
      rw [← Finset.sum_add_sum_compl S, ← Finset.sum_coe_sort (s := Sᶜ)]
    have hS_lim : Tendsto (fun c => ∑ k ∈ S, a k * x c k) atTop (𝓝 0) := by
      have h0 : (0 : ℝ) = ∑ _k ∈ S, (0 : ℝ) := by simp
      rw [h0]
      refine tendsto_finset_sum S (fun k hk => ?_)
      simpa only [mul_zero] using (tendsto_const_nhds (x := a k)).mul (hxS_lim k hk)
    have hU_lim : Tendsto (fun c => ∑ j : ↥(Sᶜ), a j.1 * x c j.1) atTop (𝓝 H_inf) := by
      dsimp only [H_inf, truncatedHorizon]
      refine tendsto_finset_sum Finset.univ (fun j _ => ?_)
      exact (tendsto_const_nhds (x := a j.1)).mul (hxU_lim j)
    have htot := hS_lim.add hU_lim
    rw [zero_add] at htot
    exact htot.congr (fun c => (hsplit c).symm)
  -- (2) Exact Escape-Path Green's-Function Walk-Gain Lower Bound
  have hPathBound : ∀ (u : ι) (vs : List ι), ValidUntargetedPath W S u vs →
      a (pathEnd u vs) * (b u / (γ - W u u)) * pathWalkGain γ W u vs ≤ H_inf := by
    intro u vs hp
    let u_sub : ↥(Sᶜ) := ⟨u, Finset.mem_compl.mpr (validPath_start_not_mem hp)⟩
    let w_sub : ↥(Sᶜ) := ⟨pathEnd u vs, Finset.mem_compl.mpr (validPath_end_not_mem hp)⟩
    have hbirth := truncatedSteadyState_birth_ge (S := S) hγ hW_off hW_col hb u_sub
    have hwalk := truncatedSteadyState_path_ge (S := S) hγ hW_off hW_col hb hp
    have hprod_nn : 0 ≤ pathWalkGain γ W u vs :=
      le_of_lt (pathWalkGain_pos hγ hW_off hW_col hp)
    have hxw : (b u / (γ - W u u)) * pathWalkGain γ W u vs ≤
        truncatedSteadyState γ W b S w_sub :=
      le_trans (mul_le_mul_of_nonneg_right hbirth hprod_nn) hwalk
    have hsingle : a w_sub.1 * truncatedSteadyState γ W b S w_sub ≤ H_inf :=
      Finset.single_le_sum (fun i _ => mul_nonneg (ha i.1) (hxU_nn i)) (Finset.mem_univ w_sub)
    have hmul := mul_le_mul_of_nonneg_left hxw (ha w_sub.1)
    calc a (pathEnd u vs) * (b u / (γ - W u u)) * pathWalkGain γ W u vs
        = a w_sub.1 * ((b u / (γ - W u u)) * pathWalkGain γ W u vs) := by ring
      _ ≤ a w_sub.1 * truncatedSteadyState γ W b S w_sub := hmul
      _ ≤ H_inf := hsingle
  -- (3) Exact Directed Vertex-Cut iff Theorem
  have hCutIff : H_inf = 0 ↔ IsDirectedVertexCut W b a S := by
    constructor
    · -- (⇒) Contrapositive via escape-path Green's-function walk-gain lower bound
      intro hH0 u w hbu haw ⟨vs, hp, hend⟩
      have hlb := hPathBound u vs hp
      rw [hend, hH0] at hlb
      have hpos1 : 0 < b u / (γ - W u u) := div_pos hbu (exitRate_pos hγ hW_off hW_col u)
      have hpos2 : 0 < pathWalkGain γ W u vs := pathWalkGain_pos hγ hW_off hW_col hp
      have hprod_pos : 0 < a w * (b u / (γ - W u u)) * pathWalkGain γ W u vs :=
        mul_pos (mul_pos haw hpos1) hpos2
      linarith
    · -- (⇐) Reachable-set decomposition + Theorem 0 dark-block injectivity on M_UU
      intro hcut
      classical
      let R : Finset ↥(Sᶜ) := Finset.univ.filter (fun v => ∃ u, 0 < b u ∧ UntargetedReachable W S u v.1)
      have hDarkZero : ∀ i : ↥(Sᶜ), i ∉ R →
          ∑ j ∈ Rᶜ, truncatedOperator γ W S i j * truncatedSteadyState γ W b S j = 0 := by
        intro i hiR
        have hbi0 : b i.1 = 0 := by
          by_contra hne
          have hpos : 0 < b i.1 := lt_of_le_of_ne (hb i.1) (Ne.symm hne)
          have hself : UntargetedReachable W S i.1 i.1 := ⟨[], Finset.mem_compl.mp i.2, rfl⟩
          exact hiR (Finset.mem_filter.mpr ⟨Finset.mem_univ i, ⟨i.1, hpos, hself⟩⟩)
        have hrow := congrFun hEqU i
        simp only [Matrix.mulVec, dotProduct] at hrow
        rw [hbi0, ← Finset.sum_add_sum_compl R] at hrow
        have hR_zero : ∑ j ∈ R, truncatedOperator γ W S i j * truncatedSteadyState γ W b S j = 0 := by
          apply Finset.sum_eq_zero
          intro j hjR
          have hij : i ≠ j := fun h => by subst h; exact hiR hjR
          have hne : i.1 ≠ j.1 := fun h => hij (Subtype.ext h)
          have hWij0 : W i.1 j.1 = 0 := by
            by_contra hWne
            have hWpos : 0 < W i.1 j.1 := lt_of_le_of_ne (hW_off i.1 j.1 hne) (Ne.symm hWne)
            rcases (Finset.mem_filter.mp hjR).2 with ⟨u, hbu, huv⟩
            have hui : UntargetedReachable W S u i.1 :=
              untargetedReachable_step huv (Finset.mem_compl.mp i.2) hne hWpos
            exact hiR (Finset.mem_filter.mpr ⟨Finset.mem_univ i, ⟨u, hbu, hui⟩⟩)
          have hMij : truncatedOperator γ W S i j = 0 := by
            simp [truncatedOperator, Matrix.one_apply_ne hne, hWij0]
          rw [hMij, zero_mul]
        rw [hR_zero, zero_add] at hrow
        exact hrow
      have hx_unreach : ∀ j : ↥(Sᶜ), j ∉ R → truncatedSteadyState γ W b S j = 0 :=
        hDarkU R (truncatedSteadyState γ W b S) hDarkZero
      dsimp only [H_inf, truncatedHorizon]
      apply Finset.sum_eq_zero
      intro j _
      by_cases hjR : j ∈ R
      · rcases (Finset.mem_filter.mp hjR).2 with ⟨u, hbu, huj⟩
        have haj0 : a j.1 = 0 := by
          by_contra hne
          have hpos : 0 < a j.1 := lt_of_le_of_ne (ha j.1) (Ne.symm hne)
          exact hcut u j.1 hbu hpos huj
        rw [haj0, zero_mul]
      · rw [hx_unreach j hjR, mul_zero]
  -- (4) Combination monotonicity: S₁ ⊆ S₂ → H^∞(S₂) ≤ H^∞(S₁)
  have hMono : ∀ S₁ S₂ : Finset ι, S₁ ⊆ S₂ →
      truncatedHorizon γ W b a S₂ ≤ truncatedHorizon γ W b a S₁ := by
    intro S₁ S₂ hsub
    rcases truncatedSteadyState_props (S := S₁) hγ hW_off hW_col hb with
      ⟨_, hEq1, hx1_nn, _, _, _⟩
    rcases truncatedSteadyState_props (S := S₂) hγ hW_off hW_col hb with
      ⟨_, hEq2, _, _, hPos2, _⟩
    have hU2_sub_U1 : S₂ᶜ ⊆ S₁ᶜ := Finset.compl_subset_compl.mpr hsub
    let x1_on_U2 : ↥(S₂ᶜ) → ℝ := fun j => truncatedSteadyState γ W b S₁ ⟨j.1, hU2_sub_U1 j.2⟩
    have hDiffEq : truncatedOperator γ W S₂ *ᵥ
        (x1_on_U2 - truncatedSteadyState γ W b S₂) =
        fun i : ↥(S₂ᶜ) =>
          ∑ k ∈ (Finset.univ.filter (fun m : ↥(S₁ᶜ) => m.1 ∈ S₂)),
            W i.1 k.1 * truncatedSteadyState γ W b S₁ k := by
      ext i
      rw [Matrix.mulVec_sub, Pi.sub_apply, hEq2]
      let i1 : ↥(S₁ᶜ) := ⟨i.1, hU2_sub_U1 i.2⟩
      have hrow1 := congrFun hEq1 i1
      simp only [Matrix.mulVec, dotProduct] at hrow1 ⊢
      let P : Finset ↥(S₁ᶜ) := Finset.univ.filter (fun m : ↥(S₁ᶜ) => m.1 ∈ S₂)
      rw [← Finset.sum_add_sum_compl P] at hrow1
      have hP_eq : ∑ k ∈ P, truncatedOperator γ W S₁ i1 k * truncatedSteadyState γ W b S₁ k =
          -(∑ k ∈ P, W i.1 k.1 * truncatedSteadyState γ W b S₁ k) := by
        rw [← Finset.sum_neg_distrib]
        apply Finset.sum_congr rfl
        intro k hkP
        have hkS2 : k.1 ∈ S₂ := (Finset.mem_filter.mp hkP).2
        have hne : i1.1 ≠ k.1 := by
          intro heq; rw [← heq] at hkS2; exact (Finset.mem_compl.mp i.2) hkS2
        simp only [truncatedOperator, Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply_ne hne,
          smul_eq_mul, mul_zero, zero_sub]
        ring
      have hPc_eq : ∑ k ∈ Pᶜ, truncatedOperator γ W S₁ i1 k * truncatedSteadyState γ W b S₁ k =
          ∑ j : ↥(S₂ᶜ), truncatedOperator γ W S₂ i j * x1_on_U2 j := by
        refine Finset.sum_bij (fun (k : ↥(S₁ᶜ)) (hk : k ∈ Pᶜ) =>
            (⟨k.1, Finset.mem_compl.mpr (fun hkS2 =>
              (Finset.mem_compl.mp hk) (Finset.mem_filter.mpr ⟨Finset.mem_univ k, hkS2⟩))⟩ : ↥(S₂ᶜ)))
          ?_ ?_ ?_ ?_
        · intro _ _; exact Finset.mem_univ _
        · intro k₁ _ k₂ _ heq
          dsimp only at heq
          exact Subtype.ext (Subtype.mk.inj heq)
        · intro j _
          refine ⟨⟨j.1, hU2_sub_U1 j.2⟩, ?_, by ext; rfl⟩
          rw [Finset.mem_compl, Finset.mem_filter]
          intro ⟨_, hjS2⟩
          exact (Finset.mem_compl.mp j.2) hjS2
        · intro k _
          rfl
      rw [hP_eq, hPc_eq] at hrow1
      linarith
    have hDiff_rhs_nn : ∀ i : ↥(S₂ᶜ),
        0 ≤ ∑ k ∈ (Finset.univ.filter (fun m : ↥(S₁ᶜ) => m.1 ∈ S₂)),
          W i.1 k.1 * truncatedSteadyState γ W b S₁ k := by
      intro i
      apply Finset.sum_nonneg
      intro k hk
      have hkS2 : k.1 ∈ S₂ := (Finset.mem_filter.mp hk).2
      have hne : i.1 ≠ k.1 := by
        intro heq; rw [← heq] at hkS2; exact (Finset.mem_compl.mp i.2) hkS2
      exact mul_nonneg (hW_off i.1 k.1 hne) (hx1_nn k)
    have hx2_le_x1 : ∀ j : ↥(S₂ᶜ), truncatedSteadyState γ W b S₂ j ≤ x1_on_U2 j := by
      intro j
      have hd := hPos2 _ _ hDiff_rhs_nn hDiffEq j
      rw [Pi.sub_apply] at hd
      linarith
    dsimp only [truncatedHorizon]
    have hsum_step1 : ∑ j : ↥(S₂ᶜ), a j.1 * truncatedSteadyState γ W b S₂ j ≤
        ∑ j : ↥(S₂ᶜ), a j.1 * x1_on_U2 j :=
      Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_left (hx2_le_x1 j) (ha j.1))
    let Q : Finset ↥(S₁ᶜ) := Finset.univ.filter (fun m : ↥(S₁ᶜ) => m.1 ∉ S₂)
    have hsum_step2 : ∑ j : ↥(S₂ᶜ), a j.1 * x1_on_U2 j =
        ∑ m ∈ Q, a m.1 * truncatedSteadyState γ W b S₁ m := by
      refine Finset.sum_bij (fun (j : ↥(S₂ᶜ)) _ => (⟨j.1, hU2_sub_U1 j.2⟩ : ↥(S₁ᶜ)))
        ?_ ?_ ?_ ?_
      · intro j _
        exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.mem_compl.mp j.2⟩
      · intro j₁ _ j₂ _ heq
        dsimp only at heq
        exact Subtype.ext (Subtype.mk.inj heq)
      · intro m hm
        have hm2 : m.1 ∉ S₂ := (Finset.mem_filter.mp hm).2
        exact ⟨⟨m.1, Finset.mem_compl.mpr hm2⟩, Finset.mem_univ _, by ext; rfl⟩
      · intro j _
        rfl
    have hsum_step3 : ∑ m ∈ Q, a m.1 * truncatedSteadyState γ W b S₁ m ≤
        ∑ m : ↥(S₁ᶜ), a m.1 * truncatedSteadyState γ W b S₁ m :=
      Finset.sum_le_univ_sum_of_nonneg (fun m => mul_nonneg (ha m.1) (hx1_nn m))
    linarith
  -- (5) Finite-rate sink ceiling floor (Boundary 4)
  have hCeiling : ∀ (r : ι → ℝ) (r_max : ℝ) (x_r : ι → ℝ),
      (∀ j, 0 ≤ r j) → (∀ j, r j ≤ r_max) →
      motherOperator γ W r *ᵥ x_r = b →
      ∀ u : ι, a u * (b u / (γ - W u u + r_max)) ≤ ∑ i, a i * x_r i := by
    intro r r_max x_r hr hr_le hEqr u
    have hwp := open_system_matrix_resolvent_wellposed hγ hW_off hW_col hr
    have hxr_nn : ∀ j, 0 ≤ x_r j := hwp.2.2.2.2.1 b x_r hb hEqr
    have hrow := congrFun hEqr u
    simp only [Matrix.mulVec, dotProduct] at hrow
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ u)] at hrow
    have hdiag := motherOperator_diag γ W r u
    have hrest_nonpos : ∑ j ∈ Finset.univ.erase u, motherOperator γ W r u j * x_r j ≤ 0 := by
      apply Finset.sum_nonpos
      intro j hj
      have hne : u ≠ j := (Finset.ne_of_mem_erase hj).symm
      rw [motherOperator_off_diag _ _ _ hne]
      have hW := hW_off u j hne
      have hx := hxr_nn j
      nlinarith
    have hden_u : 0 < γ - W u u + r u := by
      have := exitRate_pos hγ hW_off hW_col u
      have := hr u
      linarith
    have hden_max : 0 < γ - W u u + r_max := by linarith [hr_le u]
    have hbu_le : b u ≤ (γ - W u u + r_max) * x_r u := by
      have hxru := hxr_nn u
      have hru_le := hr_le u
      rw [hdiag] at hrow
      nlinarith
    have hxru_ge : b u / (γ - W u u + r_max) ≤ x_r u := (div_le_iff₀ hden_max).mpr (by linarith)
    have hsingle : a u * x_r u ≤ ∑ i, a i * x_r i :=
      Finset.single_le_sum (fun i _ => mul_nonneg (ha i) (hxr_nn i)) (Finset.mem_univ u)
    exact le_trans (mul_le_mul_of_nonneg_left hxru_ge (ha u)) hsingle
  exact ⟨⟨hH_nn, hA_ge_H, hxS_lim, hA_lim⟩, hPathBound, hCutIff, hMono, hCeiling⟩

/-! ### Theorem 7: Network Composition (Series / Parallel), Synthesis Feedback & Sensitivity Laws -/

/-- Forward multiplicative attenuation gain from stage `j` to the terminal stage `Fin.last n`
    along an `(n + 1)`-stage unidirectional series cascade with local clearance rates `D` and
    forward transfer rates `w`:
    `G(j) = ∏_{k = j}^{n - 1} (w_k / D_{k+1})`. -/
noncomputable def cascadeGain {n : ℕ} (D : Fin (n + 1) → ℝ) (w : Fin n → ℝ)
    (j : Fin (n + 1)) : ℝ :=
  ∏ k ∈ Finset.univ.filter (fun k : Fin n => j.val ≤ k.val), (w k / D k.succ)

/-- Restricted Markov generator on channel `ℓ : κ` (`{i : ι // comp i = ℓ}`) of a decoupled
    block-parallel open-system network. -/
def blockGen {ι κ : Type*} (comp : ι → κ) (W : Matrix ι ι ℝ) (ℓ : κ) :
    Matrix {i : ι // comp i = ℓ} {i : ι // comp i = ℓ} ℝ :=
  fun i j => W i.1 j.1

/-- Restricted drug-targeted subset inside channel `ℓ : κ`. -/
def blockTarget {ι κ : Type*} [Fintype ι] [DecidableEq ι] [DecidableEq κ]
    (comp : ι → κ) (S : Finset ι) (ℓ : κ) : Finset {i : ι // comp i = ℓ} :=
  Finset.univ.filter (fun i => i.1 ∈ S)

/-- Normalized kinetic horizon written as a function of the dimensionless Damköhler number
    `Da = k_- / γ`: `h(Da) = p_O / (1 + Da)`. -/
noncomputable def horizonOfDa (p_O Da : ℝ) : ℝ :=
  p_O / (1 + Da)

/-- Exact dimensionless logarithmic elasticity
    `ε(Da) = -d(ln H)/d(ln Da) = -(Da / H) * (dH/dDa) = Da / (1 + Da)`.
    Strictly increasing on `(0, ∞)` (crosses `1/2` at `Da = 1`, NOT peaked). -/
noncomputable def horizonElasticity (Da : ℝ) : ℝ :=
  Da / (1 + Da)

/-- Exact semi-relative logarithmic sensitivity
    `S_semi(Da) = -dH/d(ln Da) = -Da * (dH/dDa) = p_O * Da / (1 + Da)^2`.
    Strictly unimodal on `(0, ∞)` with unique global maximum `p_O / 4` at `Da = 1`. -/
noncomputable def horizonSemiRelativeSens (p_O Da : ℝ) : ℝ :=
  p_O * Da / (1 + Da) ^ 2

private lemma cascadeGain_last {n : ℕ} (D : Fin (n + 1) → ℝ) (w : Fin n → ℝ) :
    cascadeGain D w (Fin.last n) = 1 := by
  unfold cascadeGain
  have hemp : Finset.univ.filter (fun k : Fin n => (Fin.last n).val ≤ k.val) = ∅ :=
    Finset.filter_eq_empty_iff.mpr (fun k _ => by simp only [Fin.val_last]; exact not_le.mpr k.isLt)
  rw [hemp, Finset.prod_empty]

private lemma cascadeGain_zero {n : ℕ} (D : Fin (n + 1) → ℝ) (w : Fin n → ℝ) :
    cascadeGain D w 0 = ∏ k : Fin n, (w k / D k.succ) := by
  unfold cascadeGain
  have hall : Finset.univ.filter (fun k : Fin n => (0 : Fin (n + 1)).val ≤ k.val) = Finset.univ := by
    ext k
    simp
  rw [hall]

private lemma cascadeGain_castSucc {n : ℕ} (D : Fin (n + 2) → ℝ) (w : Fin (n + 1) → ℝ)
    (i : Fin (n + 1)) :
    cascadeGain D w i.castSucc =
      (w (Fin.last n) / D (Fin.last (n + 1))) *
        cascadeGain (fun m : Fin (n + 1) => D m.castSucc) (fun k : Fin n => w k.castSucc) i := by
  unfold cascadeGain
  let S : Finset (Fin (n + 1)) :=
    Finset.univ.filter (fun k : Fin (n + 1) => i.castSucc.val ≤ k.val)
  have hlast_mem : Fin.last n ∈ S := by
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩
    change i.val ≤ n
    exact Nat.le_of_lt_succ i.isLt
  rw [← Finset.mul_prod_erase S (fun k => w k / D k.succ) hlast_mem]
  have hsucc_last : (Fin.last n).succ = Fin.last (n + 1) := Fin.ext rfl
  rw [hsucc_last]
  congr 1
  refine Finset.prod_bij
    (fun (k : Fin (n + 1)) (hk : k ∈ S.erase (Fin.last n)) =>
      (⟨k.val, lt_of_le_of_ne (Nat.le_of_lt_succ k.isLt)
        (fun heq => (Finset.ne_of_mem_erase hk) (Fin.ext heq))⟩ : Fin n))
    ?_ ?_ ?_ ?_
  · intro k hk
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩
    exact (Finset.mem_filter.mp (Finset.mem_of_mem_erase hk)).2
  · intro k₁ _ k₂ _ heq
    exact Fin.ext (congrArg (Fin.val : Fin n → ℕ) heq)
  · intro m hm
    have hm_le : i.val ≤ m.val := (Finset.mem_filter.mp hm).2
    refine ⟨m.castSucc, Finset.mem_erase.mpr ⟨?_, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hm_le⟩⟩, ?_⟩
    · intro heq
      have hv : m.val = n := congrArg (Fin.val : Fin (n + 1) → ℕ) heq
      omega
    · exact Fin.ext rfl
  · intro k hk
    dsimp only
    have hcast : (⟨k.val, lt_of_le_of_ne (Nat.le_of_lt_succ k.isLt)
        (fun heq => (Finset.ne_of_mem_erase hk) (Fin.ext heq))⟩ : Fin n).castSucc = k :=
      Fin.ext rfl
    have hsucc : (⟨k.val, lt_of_le_of_ne (Nat.le_of_lt_succ k.isLt)
        (fun heq => (Finset.ne_of_mem_erase hk) (Fin.ext heq))⟩ : Fin n).succ.castSucc = k.succ :=
      Fin.ext rfl
    rw [hcast, hsucc]

private lemma cascade_greens_function :
    ∀ (n : ℕ) (D : Fin (n + 1) → ℝ) (w : Fin n → ℝ) (b x : Fin (n + 1) → ℝ),
      (∀ i, 0 < D i) →
      D 0 * x 0 = b 0 →
      (∀ k : Fin n, D k.succ * x k.succ = b k.succ + w k * x k.castSucc) →
      x (Fin.last n) = ∑ j : Fin (n + 1), (b j / D j) * cascadeGain D w j := by
  intro n
  induction n with
  | zero =>
    intro D w b x hD h0 _
    have hlast0 : (Fin.last 0 : Fin 1) = 0 := Fin.ext rfl
    rw [hlast0]
    have hsum : (∑ j : Fin 1, (b j / D j) * cascadeGain D w j) =
        (b 0 / D 0) * cascadeGain D w 0 := by
      have huniv : (Finset.univ : Finset (Fin 1)) = {0} := by
        ext j
        simp only [Finset.mem_univ, Finset.mem_singleton, true_iff]
        exact Fin.ext (Nat.lt_one_iff.mp j.isLt)
      rw [huniv, Finset.sum_singleton]
    rw [hsum, ← hlast0, cascadeGain_last, mul_one, hlast0]
    have hD0 : D 0 ≠ 0 := ne_of_gt (hD 0)
    exact eq_div_of_mul_eq hD0 (by linarith)
  | succ n ih =>
    intro D w b x hD h0 hstep
    let D' : Fin (n + 1) → ℝ := fun i => D i.castSucc
    let w' : Fin n → ℝ := fun k => w k.castSucc
    let b' : Fin (n + 1) → ℝ := fun i => b i.castSucc
    let x' : Fin (n + 1) → ℝ := fun i => x i.castSucc
    have h0' : D' 0 * x' 0 = b' 0 := by
      have hc0 : (0 : Fin (n + 1)).castSucc = (0 : Fin (n + 2)) := Fin.ext rfl
      simpa only [D', x', b', hc0] using h0
    have hstep' : ∀ k : Fin n, D' k.succ * x' k.succ = b' k.succ + w' k * x' k.castSucc := by
      intro k
      have hcs : k.succ.castSucc = k.castSucc.succ := Fin.ext rfl
      simpa only [D', w', b', x', hcs] using hstep k.castSucc
    have hprev : x (Fin.last n).castSucc =
        ∑ j : Fin (n + 1), (b j.castSucc / D j.castSucc) * cascadeGain D' w' j :=
      ih D' w' b' x' (fun i => hD i.castSucc) h0' hstep'
    have hlast_eq : D (Fin.last (n + 1)) * x (Fin.last (n + 1)) =
        b (Fin.last (n + 1)) + w (Fin.last n) * x (Fin.last n).castSucc := by
      have hsl : (Fin.last n).succ = Fin.last (n + 1) := Fin.ext rfl
      simpa only [hsl] using hstep (Fin.last n)
    have hx_last : x (Fin.last (n + 1)) =
        b (Fin.last (n + 1)) / D (Fin.last (n + 1)) +
          (w (Fin.last n) / D (Fin.last (n + 1))) * x (Fin.last n).castSucc := by
      have hDn : D (Fin.last (n + 1)) ≠ 0 := ne_of_gt (hD (Fin.last (n + 1)))
      field_simp
      linarith
    rw [hx_last, hprev, Finset.mul_sum]
    rw [← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ (Fin.last (n + 1)))]
    rw [cascadeGain_last, mul_one]
    congr 1
    refine Finset.sum_bij (fun (j : Fin (n + 1)) _ => j.castSucc) ?_ ?_ ?_ ?_
    · intro j _
      refine Finset.mem_erase.mpr ⟨?_, Finset.mem_univ _⟩
      intro heq
      have hv : j.val = n + 1 := congrArg (Fin.val : Fin (n + 2) → ℕ) heq
      omega
    · intro j₁ _ j₂ _ heq
      exact Fin.ext (congrArg (Fin.val : Fin (n + 2) → ℕ) heq)
    · intro j hj
      have hne : j ≠ Fin.last (n + 1) := Finset.ne_of_mem_erase hj
      have hlt : j.val < n + 1 :=
        lt_of_le_of_ne (Nat.le_of_lt_succ j.isLt) (fun heq => hne (Fin.ext heq))
      exact ⟨⟨j.val, hlt⟩, Finset.mem_univ _, Fin.ext rfl⟩
    · intro j _
      rw [cascadeGain_castSucc D w j]
      dsimp only [D', w']
      ring

/-- **Theorem 7 (Exact Network Composition Laws, General `N`-State Linear Synthesis Feedback,
and Exact Distinction Between Monotone Elasticity and Peaked Semi-Relative Sensitivity)**.
Establishes four exact structural laws governing how open-system horizons compose across
networks, destabilize under synthesis feedback, and respond to dimensionless Damköhler tuning:
  (1) **`N`-Stage Unidirectional Series Cascade (`Fin (n + 1)`)**:
      Exact Green's function `x_n = ∑_j (b_j / D_j) ∏_{k ≥ j} (w_k / D_{k+1})`, exact
      multiplicative series attenuation under pure upstream synthesis (`b_j = 0` for `j > 0`),
      and strict downstream synthesis bypass (`x_n ≥ (b_m / D_m) G(m) > 0`, independent of
      upstream clearance `D_0, …, D_{m-1}`).
  (2) **General Block-Parallel Decomposition & All-Channel Cut iff**:
      For any channel decomposition `comp : ι → κ` with zero cross-channel transitions, each
      block generator is column-conservative, the saturating horizon is strictly additive across
      channels (`H^∞(S) = ∑_ℓ H_ℓ^∞(S_ℓ)`), and `H^∞(S) = 0` holds IF AND ONLY IF every
      parallel channel simultaneously satisfies `H_ℓ^∞(S_ℓ) = 0` (equivalently, every channel is
      graph-theoretically vertex-cut).
  (3) **General `N`-State Linear Synthesis Feedback (`M_F = M - F`) & Scalar Blowup Cutoff**:
      For any nonnegative feedback matrix `F ≥ 0` obeying subcritical column margin
      `∑_i F_{ij} ≤ θ (γ + r_j)` (`0 ≤ θ < 1`), proves exact identity
      `M - F = motherOperator ((1 - θ) γ) W_eff r_eff`, yielding coercive `L^1` stability
      `(1 - θ) ∑ (γ + r_j)|x_j| ≤ ‖M_F x‖_1`, strict invertibility, M-matrix positivity,
      elementwise amplification `x_0 ≤ x_F`, plus the exact scalar amplification factor
      `1 / (1 - f / (γ + k_-))` and exact non-existence of any nonnegative steady state at the
      linear synthesis-feedback stability cutoff `f ≥ γ + k_-` (a distinct operator-stability
      boundary, separate from Table I's genotype-to-rate epistasis boundary `B5`).
  (4) **Exact Sensitivity Distinction (`HasDerivAt`) for the Scalar Floor Family**:
      For the scalar 1-channel hyperbolic floor family `h(Da) = p_O / (1 + Da)`, proves via
      exact calculus both in `Da` and in log-coordinate `y = ln Da` (`Da = e^y`) that the
      dimensionless logarithmic elasticity `ε(Da) = -d(ln H)/d(ln Da) = Da / (1 + Da)` is
      strictly increasing on `(0, ∞)` (crossing `1/2` at `Da = 1`, NOT peaked), whereas the
      semi-relative sensitivity `S_semi(Da) = -dH/d(ln Da) = p_O Da / (1 + Da)^2` is strictly
      unimodal on `(0, ∞)` with unique global maximum `p_O / 4` attained iff `Da = 1`. -/
theorem network_composition_feedback_and_sensitivity_laws
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ] :
    -- (1) Exact N-stage series cascade Green's function, upstream attenuation, & downstream bypass
    (∀ (n : ℕ) (D : Fin (n + 1) → ℝ) (w : Fin n → ℝ) (b x : Fin (n + 1) → ℝ),
      (∀ i, 0 < D i) → (∀ k, 0 ≤ w k) → (∀ i, 0 ≤ b i) →
      D 0 * x 0 = b 0 →
      (∀ k : Fin n, D k.succ * x k.succ = b k.succ + w k * x k.castSucc) →
      (x (Fin.last n) = ∑ j : Fin (n + 1), (b j / D j) * cascadeGain D w j) ∧
      ((∀ j : Fin (n + 1), j ≠ 0 → b j = 0) →
        x (Fin.last n) = (b 0 / D 0) * ∏ k : Fin n, (w k / D k.succ)) ∧
      (∀ m : Fin (n + 1),
        (b m / D m) * cascadeGain D w m ≤ x (Fin.last n) ∧
        (0 < b m → (∀ k : Fin n, m.val ≤ k.val → 0 < w k) →
          0 < (b m / D m) * cascadeGain D w m))) ∧
    -- (2) General block-parallel horizon additivity & all-channel cut iff
    (∀ (γ : ℝ) (W : Matrix ι ι ℝ) (b a : ι → ℝ) (S : Finset ι) (comp : ι → κ),
      0 < γ → (∀ i j, i ≠ j → 0 ≤ W i j) → (∀ j, ∑ i, W i j = 0) →
      (∀ i, 0 ≤ b i) → (∀ i, 0 ≤ a i) →
      (∀ i j, comp i ≠ comp j → W i j = 0) →
      (∀ ℓ : κ,
        (∀ i j, i ≠ j → 0 ≤ blockGen comp W ℓ i j) ∧
        (∀ j, ∑ i, blockGen comp W ℓ i j = 0)) ∧
      (truncatedHorizon γ W b a S =
        ∑ ℓ : κ, truncatedHorizon γ (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ)) ∧
      (truncatedHorizon γ W b a S = 0 ↔
        ∀ ℓ : κ, truncatedHorizon γ (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ) = 0) ∧
      (truncatedHorizon γ W b a S = 0 ↔
        ∀ ℓ : κ, IsDirectedVertexCut (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ))) ∧
    -- (3) General N-state linear synthesis feedback & scalar critical blowup cutoff
    ((∀ (γ θ : ℝ) (W F : Matrix ι ι ℝ) (r : ι → ℝ),
      0 < γ → 0 ≤ θ → θ < 1 →
      (∀ i j, i ≠ j → 0 ≤ W i j) → (∀ j, ∑ i, W i j = 0) →
      (∀ j, 0 ≤ r j) → (∀ i j, 0 ≤ F i j) →
      (∀ j, ∑ i, F i j ≤ θ * (γ + r j)) →
      let M := motherOperator γ W r
      let M_F := M - F
      (∀ x : ι → ℝ, (1 - θ) * ∑ j, (γ + r j) * |x j| ≤ ∑ i, |(M_F *ᵥ x) i|) ∧
      IsUnit M_F ∧ M_F.det ≠ 0 ∧ (∀ b : ι → ℝ, ∃! x : ι → ℝ, M_F *ᵥ x = b) ∧
      (∀ b x : ι → ℝ, (∀ i, 0 ≤ b i) → M_F *ᵥ x = b → ∀ j, 0 ≤ x j) ∧
      (∀ b x₀ x_F : ι → ℝ, (∀ i, 0 ≤ b i) → M *ᵥ x₀ = b → M_F *ᵥ x_F = b →
        ∀ j, x₀ j ≤ x_F j)) ∧
     (∀ (γ p_O k_minus f : ℝ), 0 < γ → 0 < p_O → 0 ≤ k_minus → 0 ≤ f →
      (f < γ + k_minus →
        γ * p_O / (γ + k_minus - f) = horizonSS γ p_O k_minus / (1 - f / (γ + k_minus)) ∧
        (0 < f → horizonSS γ p_O k_minus < γ * p_O / (γ + k_minus - f))) ∧
      (γ + k_minus ≤ f → ∀ u : ℝ, 0 ≤ u → (γ + k_minus - f) * u ≠ γ * p_O))) ∧
    -- (4) Exact sensitivity distinction for the scalar floor family h(Da) = p_O / (1 + Da)
    (∀ (p_O : ℝ), 0 < p_O →
      (∀ γ k_minus : ℝ, 0 < γ → 0 ≤ k_minus →
        horizonOfDa p_O (k_minus / γ) = horizonSS γ p_O k_minus) ∧
      (∀ Da : ℝ, 0 < Da →
        HasDerivAt (horizonOfDa p_O) (-(p_O / (1 + Da) ^ 2)) Da) ∧
      (∀ y : ℝ,
        HasDerivAt (fun τ : ℝ => horizonOfDa p_O (Real.exp τ))
          (-(horizonSemiRelativeSens p_O (Real.exp y))) y) ∧
      (∀ Da : ℝ, 0 < Da →
        -(Da / horizonOfDa p_O Da) * (-(p_O / (1 + Da) ^ 2)) = horizonElasticity Da ∧
        0 < horizonElasticity Da ∧ horizonElasticity Da < 1) ∧
      (horizonElasticity 1 = 1 / 2) ∧
      (∀ Da₁ Da₂ : ℝ, 0 < Da₁ → Da₁ < Da₂ →
        horizonElasticity Da₁ < horizonElasticity Da₂) ∧
      (∀ Da : ℝ, 0 < Da →
        -Da * (-(p_O / (1 + Da) ^ 2)) = horizonSemiRelativeSens p_O Da ∧
        horizonSemiRelativeSens p_O Da ≤ p_O / 4 ∧
        (horizonSemiRelativeSens p_O Da = p_O / 4 ↔ Da = 1)) ∧
      (∀ Da₁ Da₂ : ℝ, 0 < Da₁ → Da₁ < Da₂ → Da₂ ≤ 1 →
        horizonSemiRelativeSens p_O Da₁ < horizonSemiRelativeSens p_O Da₂) ∧
      (∀ Da₁ Da₂ : ℝ, 1 ≤ Da₁ → Da₁ < Da₂ →
        horizonSemiRelativeSens p_O Da₂ < horizonSemiRelativeSens p_O Da₁)) := by
  refine ⟨?_, ?_, ⟨?_, ?_⟩, ?_⟩
  · -- Part (1): N-stage unidirectional series cascade
    intro n D w b x hD hw hb h0 hstep
    have hG := cascade_greens_function n D w b x hD h0 hstep
    refine ⟨hG, ?_, ?_⟩
    · -- (1b) Pure upstream synthesis: exact multiplicative attenuation
      intro hup
      rw [hG, ← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ (0 : Fin (n + 1)))]
      have hrest : ∑ j ∈ Finset.univ.erase (0 : Fin (n + 1)), (b j / D j) * cascadeGain D w j = 0 := by
        apply Finset.sum_eq_zero
        intro j hj
        rw [hup j (Finset.ne_of_mem_erase hj), zero_div, zero_mul]
      rw [hrest, add_zero, cascadeGain_zero]
    · -- (1c) Downstream synthesis bypass lower bound
      intro m
      have hgain_nn : ∀ j : Fin (n + 1), 0 ≤ cascadeGain D w j := fun j =>
        Finset.prod_nonneg (fun k _ => div_nonneg (hw k) (le_of_lt (hD k.succ)))
      have hterm_nn : ∀ j : Fin (n + 1), 0 ≤ (b j / D j) * cascadeGain D w j := fun j =>
        mul_nonneg (div_nonneg (hb j) (le_of_lt (hD j))) (hgain_nn j)
      constructor
      · rw [hG]
        exact Finset.single_le_sum (fun j _ => hterm_nn j) (Finset.mem_univ m)
      · intro hbm hw_pos
        have hgain_pos : 0 < cascadeGain D w m := by
          unfold cascadeGain
          apply Finset.prod_pos
          intro k hk
          exact div_pos (hw_pos k (Finset.mem_filter.mp hk).2) (hD k.succ)
        exact mul_pos (div_pos hbm (hD m)) hgain_pos
  · -- Part (2): General block-parallel decomposition & all-channel cut iff
    intro γ W b a S comp hγ hW_off hW_col hb ha hDec
    have hblk_off : ∀ (ℓ : κ) (i j : {m : ι // comp m = ℓ}),
        i ≠ j → 0 ≤ blockGen comp W ℓ i j := by
      intro ℓ i j hij
      exact hW_off i.1 j.1 (fun h => hij (Subtype.ext h))
    have hblk_col : ∀ (ℓ : κ) (j : {m : ι // comp m = ℓ}),
        ∑ i : {m : ι // comp m = ℓ}, blockGen comp W ℓ i j = 0 := by
      intro ℓ j
      have htot := hW_col j.1
      let C : Finset ι := Finset.univ.filter (fun i => comp i = ℓ)
      rw [← Finset.sum_add_sum_compl C] at htot
      have hCc : ∑ i ∈ Cᶜ, W i j.1 = 0 := by
        apply Finset.sum_eq_zero
        intro i hi
        have hne : comp i ≠ ℓ := by
          intro heq
          exact (Finset.mem_compl.mp hi) (Finset.mem_filter.mpr ⟨Finset.mem_univ i, heq⟩)
        exact hDec i j.1 (by rw [j.2]; exact hne)
      have hC : ∑ i : {m : ι // comp m = ℓ}, blockGen comp W ℓ i j = ∑ i ∈ C, W i j.1 := by
        refine Finset.sum_bij (fun (i : {m : ι // comp m = ℓ}) _ => i.1) ?_ ?_ ?_ ?_
        · intro i _; exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, i.2⟩
        · intro i₁ _ i₂ _ heq; exact Subtype.ext heq
        · intro i hi; exact ⟨⟨i, (Finset.mem_filter.mp hi).2⟩, Finset.mem_univ _, rfl⟩
        · intro i _; rfl
      linarith
    rcases truncatedSteadyState_props (S := S) hγ hW_off hW_col hb with
      ⟨_, hEqU, _, _, _, _⟩
    have hH_blk_eq : ∀ ℓ : κ,
        truncatedHorizon γ (blockGen comp W ℓ) (fun i => b i.1) (fun i => a i.1)
          (blockTarget comp S ℓ) =
        ∑ k : ↥(Sᶜ), if comp k.1 = ℓ then a k.1 * truncatedSteadyState γ W b S k else 0 := by
      intro ℓ
      let S_ℓ : Finset {m : ι // comp m = ℓ} := blockTarget comp S ℓ
      have hnotS : ∀ j : ↥(S_ℓᶜ), j.1.1 ∈ Sᶜ := fun j =>
        Finset.mem_compl.mpr (fun h =>
          (Finset.mem_compl.mp j.2) (Finset.mem_filter.mpr ⟨Finset.mem_univ _, h⟩))
      let x_blk : ↥(S_ℓᶜ) → ℝ := fun j => truncatedSteadyState γ W b S ⟨j.1.1, hnotS j⟩
      rcases truncatedSteadyState_props (W := blockGen comp W ℓ) (b := fun i => b i.1)
          (S := S_ℓ) hγ (hblk_off ℓ) (hblk_col ℓ) (fun i => hb i.1) with
        ⟨hUnit_blk, _, _, _, _, _⟩
      have hEq_blk : truncatedOperator γ (blockGen comp W ℓ) S_ℓ *ᵥ x_blk =
          fun i : ↥(S_ℓᶜ) => b i.1.1 := by
        ext i
        let iU : ↥(Sᶜ) := ⟨i.1.1, hnotS i⟩
        have hrow := congrFun hEqU iU
        simp only [Matrix.mulVec, dotProduct] at hrow ⊢
        let C_U : Finset ↥(Sᶜ) := Finset.univ.filter (fun k : ↥(Sᶜ) => comp k.1 = ℓ)
        rw [← Finset.sum_add_sum_compl C_U] at hrow
        have hCUc : ∑ k ∈ C_Uᶜ, truncatedOperator γ W S iU k * truncatedSteadyState γ W b S k = 0 := by
          apply Finset.sum_eq_zero
          intro k hk
          have hne_c : comp i.1.1 ≠ comp k.1 := by
            rw [i.1.2]
            intro heq
            exact (Finset.mem_compl.mp hk) (Finset.mem_filter.mpr ⟨Finset.mem_univ k, heq.symm⟩)
          have hne : i.1.1 ≠ k.1 := fun h => hne_c (congrArg comp h)
          have hW0 : W i.1.1 k.1 = 0 := hDec i.1.1 k.1 hne_c
          have hM0 : truncatedOperator γ W S iU k = 0 := by
            simp [truncatedOperator, iU, Matrix.one_apply_ne hne, hW0]
          rw [hM0, zero_mul]
        have hCU : ∑ j : ↥(S_ℓᶜ), truncatedOperator γ (blockGen comp W ℓ) S_ℓ i j * x_blk j =
            ∑ k ∈ C_U, truncatedOperator γ W S iU k * truncatedSteadyState γ W b S k := by
          refine Finset.sum_bij (fun (j : ↥(S_ℓᶜ)) _ => (⟨j.1.1, hnotS j⟩ : ↥(Sᶜ))) ?_ ?_ ?_ ?_
          · intro j _
            exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, j.1.2⟩
          · intro j₁ _ j₂ _ heq
            dsimp only at heq
            exact Subtype.ext (Subtype.ext (Subtype.mk.inj heq))
          · intro k hk
            have hkℓ : comp k.1 = ℓ := (Finset.mem_filter.mp hk).2
            let v : {m : ι // comp m = ℓ} := ⟨k.1, hkℓ⟩
            have hv_not : v ∈ S_ℓᶜ := by
              rw [Finset.mem_compl]
              intro hvS
              exact (Finset.mem_compl.mp k.2) (Finset.mem_filter.mp hvS).2
            exact ⟨⟨v, hv_not⟩, Finset.mem_univ _, Subtype.ext rfl⟩
          · intro j _
            dsimp only [x_blk]
            congr 1
            by_cases hij : i.1.1 = j.1.1
            · have hij_sub : i.1 = j.1 := Subtype.ext hij
              simp [truncatedOperator, blockGen, iU, hij, hij_sub]
            · have hij_sub : i.1 ≠ j.1 := fun h => hij (congrArg Subtype.val h)
              simp [truncatedOperator, blockGen, iU, Matrix.one_apply_ne hij,
                Matrix.one_apply_ne hij_sub]
        linarith
      have hDetUnit_blk := (Matrix.isUnit_iff_isUnit_det _).mp hUnit_blk
      have hx_blk_eq : x_blk = truncatedSteadyState γ (blockGen comp W ℓ) (fun i => b i.1) S_ℓ := by
        calc x_blk
            = (1 : Matrix ↥(S_ℓᶜ) ↥(S_ℓᶜ) ℝ) *ᵥ x_blk := (Matrix.one_mulVec x_blk).symm
          _ = ((truncatedOperator γ (blockGen comp W ℓ) S_ℓ)⁻¹ *
                truncatedOperator γ (blockGen comp W ℓ) S_ℓ) *ᵥ x_blk := by
              rw [Matrix.nonsing_inv_mul _ hDetUnit_blk]
          _ = (truncatedOperator γ (blockGen comp W ℓ) S_ℓ)⁻¹ *ᵥ
                (truncatedOperator γ (blockGen comp W ℓ) S_ℓ *ᵥ x_blk) := (Matrix.mulVec_mulVec _ _ _).symm
          _ = truncatedSteadyState γ (blockGen comp W ℓ) (fun i => b i.1) S_ℓ := by
              rw [hEq_blk]; rfl
      dsimp only [truncatedHorizon]
      rw [← hx_blk_eq]
      rw [← Finset.sum_filter]
      refine Finset.sum_bij (fun (j : ↥(S_ℓᶜ)) _ => (⟨j.1.1, hnotS j⟩ : ↥(Sᶜ))) ?_ ?_ ?_ ?_
      · intro j _
        exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, j.1.2⟩
      · intro j₁ _ j₂ _ heq
        dsimp only at heq
        exact Subtype.ext (Subtype.ext (Subtype.mk.inj heq))
      · intro k hk
        have hkℓ : comp k.1 = ℓ := (Finset.mem_filter.mp hk).2
        let v : {m : ι // comp m = ℓ} := ⟨k.1, hkℓ⟩
        have hv_not : v ∈ S_ℓᶜ := by
          rw [Finset.mem_compl]
          intro hvS
          exact (Finset.mem_compl.mp k.2) (Finset.mem_filter.mp hvS).2
        exact ⟨⟨v, hv_not⟩, Finset.mem_univ _, Subtype.ext rfl⟩
      · intro j _
        rfl
    have hH_add : truncatedHorizon γ W b a S =
        ∑ ℓ : κ, truncatedHorizon γ (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ) := by
      have hrhs : (∑ ℓ : κ, truncatedHorizon γ (blockGen comp W ℓ)
            (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ)) =
          ∑ ℓ : κ, ∑ k : ↥(Sᶜ),
            if comp k.1 = ℓ then a k.1 * truncatedSteadyState γ W b S k else 0 :=
        Finset.sum_congr rfl (fun ℓ _ => hH_blk_eq ℓ)
      rw [hrhs, Finset.sum_comm]
      dsimp only [truncatedHorizon]
      apply Finset.sum_congr rfl
      intro k _
      simp [Finset.sum_ite_eq]
    have hH_blk_nn : ∀ ℓ : κ,
        0 ≤ truncatedHorizon γ (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ) := by
      intro ℓ
      rcases truncatedSteadyState_props (W := blockGen comp W ℓ) (b := fun i => b i.1)
          (S := blockTarget comp S ℓ) hγ (hblk_off ℓ) (hblk_col ℓ) (fun i => hb i.1) with
        ⟨_, _, hx_nn, _, _, _⟩
      exact Finset.sum_nonneg (fun j _ => mul_nonneg (ha j.1.1) (hx_nn j))
    have hCutAll : truncatedHorizon γ W b a S = 0 ↔
        ∀ ℓ : κ, truncatedHorizon γ (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ) = 0 := by
      rw [hH_add, Finset.sum_eq_zero_iff_of_nonneg (fun ℓ _ => hH_blk_nn ℓ)]
      simp only [Finset.mem_univ, true_implies]
    have hCutVert : truncatedHorizon γ W b a S = 0 ↔
        ∀ ℓ : κ, IsDirectedVertexCut (blockGen comp W ℓ)
          (fun i => b i.1) (fun i => a i.1) (blockTarget comp S ℓ) := by
      rw [hCutAll]
      refine forall_congr' (fun ℓ => ?_)
      let κ_ℓ : {m : ι // comp m = ℓ} → ℝ := fun i => if i ∈ blockTarget comp S ℓ then 1 else 0
      have hκ_ℓ : ∀ j, 0 ≤ κ_ℓ j := fun j => by dsimp only [κ_ℓ]; split_ifs <;> norm_num
      have hfilt : Finset.univ.filter (fun j => 0 < κ_ℓ j) = blockTarget comp S ℓ := by
        ext j
        simp only [Finset.mem_filter, Finset.mem_univ, true_and, κ_ℓ]
        split_ifs with hj
        · simp [hj]
        · simp [hj]
      have hthm6 := (directed_vertex_cut_horizon_iff_and_bounds hγ (hblk_off ℓ) (hblk_col ℓ)
        (fun i => hb i.1) (fun i => ha i.1) hκ_ℓ).2.2.1
      simpa only [hfilt] using hthm6
    exact ⟨fun ℓ => ⟨hblk_off ℓ, hblk_col ℓ⟩, hH_add, hCutAll, hCutVert⟩
  · -- Part (3a-c): General N-state linear synthesis feedback M_F = M - F
    intro γ θ W F r hγ hθ_nn hθ_lt hW_off hW_col hr hF hF_col M M_F
    let γ_min : ℝ := (1 - θ) * γ
    let W_eff : Matrix ι ι ℝ :=
      fun i j => if i = j then -(∑ k ∈ Finset.univ.erase j, (W k j + F k j)) else W i j + F i j
    let r_eff : ι → ℝ := fun j => (γ + r j - ∑ i, F i j) - (1 - θ) * γ
    have hγ_min : 0 < γ_min := mul_pos (by linarith) hγ
    have hWeff_off : ∀ i j, i ≠ j → 0 ≤ W_eff i j := by
      intro i j hij
      simp only [W_eff, if_neg hij]
      linarith [hW_off i j hij, hF i j]
    have hWeff_col : ∀ j, ∑ i, W_eff i j = 0 := by
      intro j
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j)]
      simp only [W_eff, ite_true]
      have hrest : ∑ i ∈ Finset.univ.erase j,
          (if i = j then -(∑ k ∈ Finset.univ.erase j, (W k j + F k j)) else W i j + F i j) =
          ∑ i ∈ Finset.univ.erase j, (W i j + F i j) := by
        apply Finset.sum_congr rfl
        intro i hi
        exact if_neg (Finset.ne_of_mem_erase hi)
      rw [hrest, neg_add_cancel]
    have hreff_nn : ∀ j, 0 ≤ r_eff j := by
      intro j
      dsimp only [r_eff]
      have hFc := hF_col j
      have hrj := hr j
      nlinarith
    have hMF_eq : M_F = motherOperator γ_min W_eff r_eff := by
      ext i j
      by_cases hij : i = j
      · subst hij
        dsimp only [M_F, M]
        rw [Matrix.sub_apply, motherOperator_diag, motherOperator_diag]
        simp only [W_eff, ite_true, γ_min, r_eff]
        have hWcol := hW_col i
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i)] at hWcol
        have hFsum : ∑ k, F k i = F i i + ∑ k ∈ Finset.univ.erase i, F k i :=
          (Finset.add_sum_erase Finset.univ (fun k => F k i) (Finset.mem_univ i)).symm
        rw [Finset.sum_add_distrib]
        linarith
      · dsimp only [M_F, M]
        rw [Matrix.sub_apply, motherOperator_off_diag _ _ _ hij, motherOperator_off_diag _ _ _ hij]
        simp only [W_eff, if_neg hij]
        ring
    have hwpF := open_system_matrix_resolvent_wellposed hγ_min hWeff_off hWeff_col hreff_nn
    rcases hwpF with ⟨hL1F, hUnitF, hDetNeF, hUniqueF, hPosF, _, _⟩
    have hwp0 := open_system_matrix_resolvent_wellposed hγ hW_off hW_col hr
    have hPos0 := hwp0.2.2.2.2.1
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
    · -- (3a) Coercive L^1 bound with (1 - θ) margin
      intro x
      have h1 := (hL1F x).2
      rw [← hMF_eq] at h1
      have h2 : (1 - θ) * ∑ j, (γ + r j) * |x j| ≤ ∑ j, (γ_min + r_eff j) * |x j| := by
        rw [Finset.mul_sum]
        apply Finset.sum_le_sum
        intro j _
        dsimp only [γ_min, r_eff]
        have hFc := hF_col j
        have hxj : 0 ≤ |x j| := abs_nonneg _
        nlinarith
      exact le_trans h2 h1
    · -- (3b) IsUnit M_F
      rwa [hMF_eq]
    · -- M_F.det ≠ 0
      rwa [hMF_eq]
    · -- Unique steady state
      intro b
      simpa only [hMF_eq] using hUniqueF b
    · -- M-matrix inverse-positivity
      intro b x hb hEq
      rw [hMF_eq] at hEq
      exact hPosF b x hb hEq
    · -- (3c) Elementwise feedback amplification: x₀ ≤ x_F
      intro b x₀ x_F hb hEq0 hEqF j
      have hxF_nn : ∀ k, 0 ≤ x_F k := by
        rw [hMF_eq] at hEqF
        exact hPosF b x_F hb hEqF
      have hFxF_nn : ∀ i, 0 ≤ (F *ᵥ x_F) i := fun i =>
        Finset.sum_nonneg (fun k _ => mul_nonneg (hF i k) (hxF_nn k))
      have hDiffEq : M *ᵥ (x_F - x₀) = F *ᵥ x_F := by
        ext i
        have hrow0 := congrFun hEq0 i
        have hrowF := congrFun hEqF i
        dsimp only [M_F] at hrowF
        simp only [Matrix.mulVec, dotProduct, Matrix.sub_apply, Pi.sub_apply] at hrow0 hrowF ⊢
        have hsub1 : (∑ k, (M i k - F i k) * x_F k) =
            (∑ k, M i k * x_F k) - (∑ k, F i k * x_F k) := by
          rw [← Finset.sum_sub_distrib]
          apply Finset.sum_congr rfl
          intro k _; ring
        have hsub2 : (∑ k, M i k * (x_F k - x₀ k)) =
            (∑ k, M i k * x_F k) - (∑ k, M i k * x₀ k) := by
          rw [← Finset.sum_sub_distrib]
          apply Finset.sum_congr rfl
          intro k _; ring
        linarith
      have hd := hPos0 (F *ᵥ x_F) (x_F - x₀) hFxF_nn hDiffEq j
      rw [Pi.sub_apply] at hd
      linarith
  · -- Part (3d): Scalar feedback amplification & critical blowup cutoff f ≥ γ + k_-
    intro γ p_O k_minus f hγ hpO hkm hf
    have hden0 : 0 < γ + k_minus := by linarith
    constructor
    · intro hlt
      have hdenf : 0 < γ + k_minus - f := by linarith
      have hratio : γ * p_O / (γ + k_minus - f) =
          horizonSS γ p_O k_minus / (1 - f / (γ + k_minus)) := by
        unfold horizonSS
        have h1 : γ + k_minus ≠ 0 := ne_of_gt hden0
        have h2 : γ + k_minus - f ≠ 0 := ne_of_gt hdenf
        have h3 : 1 - f / (γ + k_minus) ≠ 0 := by
          intro heq
          have : f / (γ + k_minus) = 1 := by linarith
          have : f = γ + k_minus := (div_eq_one_iff_eq h1).mp this
          linarith
        field_simp
      refine ⟨hratio, ?_⟩
      intro hf_pos
      unfold horizonSS
      have hnum : 0 < γ * p_O := mul_pos hγ hpO
      rw [div_lt_div_iff₀ hden0 hdenf]
      nlinarith
    · intro hge u hu heq
      have hnum : 0 < γ * p_O := mul_pos hγ hpO
      have hnonpos : (γ + k_minus - f) * u ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (by linarith) hu
      linarith
  · -- Part (4): Exact sensitivity distinction (monotone elasticity vs peaked semi-relative ridge)
    intro p_O hpO
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · -- (4a) Equivalence with horizonSS
      intro γ k_minus hγ hkm
      unfold horizonOfDa horizonSS
      have hγ0 : γ ≠ 0 := ne_of_gt hγ
      have hden : γ + k_minus ≠ 0 := ne_of_gt (by linarith)
      have hden2 : 1 + k_minus / γ ≠ 0 := ne_of_gt (by positivity)
      field_simp
      ring
    · -- (4b-i) Exact HasDerivAt wrt Da
      intro Da hDa
      have hden : HasDerivAt (fun x : ℝ => 1 + x) 1 Da := (hasDerivAt_id Da).const_add 1
      have hdiv := (hasDerivAt_const Da p_O).div hden (ne_of_gt (by linarith))
      convert hdiv using 1
      ring
    · -- (4b-ii) Exact HasDerivAt wrt log-Da coordinate y = ln Da
      intro y
      have hexp : HasDerivAt Real.exp (Real.exp y) y := Real.hasDerivAt_exp y
      have hden : HasDerivAt (fun τ : ℝ => 1 + Real.exp τ) (Real.exp y) y := hexp.const_add 1
      have hpos : 0 < 1 + Real.exp y := by positivity
      have hdiv := (hasDerivAt_const y p_O).div hden (ne_of_gt hpos)
      convert hdiv using 1
      unfold horizonSemiRelativeSens
      ring
    · -- (4c-i) Elasticity identity and bounds (0, 1)
      intro Da hDa
      have h1Da : 0 < 1 + Da := by linarith
      unfold horizonOfDa horizonElasticity
      refine ⟨?_, div_pos hDa h1Da, (div_lt_one h1Da).mpr (by linarith)⟩
      have hpO0 : p_O ≠ 0 := ne_of_gt hpO
      have h1Da0 : 1 + Da ≠ 0 := ne_of_gt h1Da
      field_simp
      ring
    · -- (4c-ii) Midpoint ε(1) = 1/2
      unfold horizonElasticity
      norm_num
    · -- (4c-iii) Strict monotonicity of elasticity on (0, ∞)
      intro Da₁ Da₂ h1 hlt
      unfold horizonElasticity
      rw [div_lt_div_iff₀ (by linarith) (by linarith)]
      nlinarith
    · -- (4d-i) Semi-relative sensitivity identity, ceiling p_O / 4, and unique peak iff Da = 1
      intro Da hDa
      have h1Da : 0 < 1 + Da := by linarith
      have hsq : 0 < (1 + Da) ^ 2 := pow_pos h1Da 2
      unfold horizonSemiRelativeSens
      refine ⟨by ring, ?_, ?_⟩
      · have hdiff : p_O / 4 - p_O * Da / (1 + Da) ^ 2 =
            p_O * (1 - Da) ^ 2 / (4 * (1 + Da) ^ 2) := by
          have hsq0 : (1 + Da) ^ 2 ≠ 0 := ne_of_gt hsq
          field_simp
          ring
        have hnn : 0 ≤ p_O * (1 - Da) ^ 2 / (4 * (1 + Da) ^ 2) := by positivity
        linarith
      · constructor
        · intro heq
          have hdiff : p_O * (1 - Da) ^ 2 / (4 * (1 + Da) ^ 2) = 0 := by
            have hsq0 : (1 + Da) ^ 2 ≠ 0 := ne_of_gt hsq
            have hid : p_O / 4 - p_O * Da / (1 + Da) ^ 2 =
                p_O * (1 - Da) ^ 2 / (4 * (1 + Da) ^ 2) := by
              field_simp; ring
            linarith
          have hden4 : 0 < 4 * (1 + Da) ^ 2 := by positivity
          have hnum0 : p_O * (1 - Da) ^ 2 = 0 :=
            (div_eq_zero_iff.mp hdiff).resolve_right (ne_of_gt hden4)
          have hsq0 : (1 - Da) ^ 2 = 0 := (mul_eq_zero.mp hnum0).resolve_left (ne_of_gt hpO)
          have h10 : 1 - Da = 0 := sq_eq_zero_iff.mp hsq0
          linarith
        · intro hDa1
          subst hDa1
          ring
    · -- (4d-ii) Strictly increasing on (0, 1]
      intro Da₁ Da₂ h1 hlt hle1
      unfold horizonSemiRelativeSens
      have hsq1 : 0 < (1 + Da₁) ^ 2 := pow_pos (by linarith) 2
      have hsq2 : 0 < (1 + Da₂) ^ 2 := pow_pos (by linarith) 2
      rw [div_lt_div_iff₀ hsq1 hsq2]
      have hfact : p_O * Da₂ * (1 + Da₁) ^ 2 - p_O * Da₁ * (1 + Da₂) ^ 2 =
          p_O * (Da₂ - Da₁) * (1 - Da₁ * Da₂) := by ring
      have hprod_lt : Da₁ * Da₂ < 1 := by nlinarith
      have hpos : 0 < p_O * (Da₂ - Da₁) * (1 - Da₁ * Da₂) :=
        mul_pos (mul_pos hpO (by linarith)) (by linarith)
      linarith
    · -- (4d-iii) Strictly decreasing on [1, ∞)
      intro Da₁ Da₂ hge1 hlt
      unfold horizonSemiRelativeSens
      have hsq1 : 0 < (1 + Da₁) ^ 2 := pow_pos (by linarith) 2
      have hsq2 : 0 < (1 + Da₂) ^ 2 := pow_pos (by linarith) 2
      rw [div_lt_div_iff₀ hsq2 hsq1]
      have hfact : p_O * Da₁ * (1 + Da₂) ^ 2 - p_O * Da₂ * (1 + Da₁) ^ 2 =
          p_O * (Da₂ - Da₁) * (Da₁ * Da₂ - 1) := by ring
      have hprod_gt : 1 < Da₁ * Da₂ := by nlinarith
      have hpos : 0 < p_O * (Da₂ - Da₁) * (Da₁ * Da₂ - 1) :=
        mul_pos (mul_pos hpO (by linarith)) (by linarith)
      linarith

/-! ### Corollary 6a: Rank-1 Schur Cut-Drop & Universal 2-Cut Submodularity (Linear Readouts `a^T x`)

**Strict Scope Note**:
This corollary governs **exclusively** linear nonnegative state readouts `A(c) = a^T x(c)` on
fixed-`W` open-system M-matrix operators (`M = γ I - W + diag(c κ)`). It does NOT cover
nonlinear downstream readouts (e.g., MAPK cascade `p-ERK`, multi-day cell viability, or clinical
`uMRD`), multiplicative Bliss null models, or state-dependent rewiring `W(x, c)` — indeed,
universal linear submodularity (`Σ_S(v₁, v₂) ≤ 0`) proves that genuine combination superadditivity
or synthetic lethality must arise outside Eq. (1) (such as via ordered fate thresholds **B6**). -/

/-- Dual sensitivity vector `h^(S) = (a_U^T M_UU⁻¹)^T` on the untargeted complement `Sᶜ`,
    measuring the linear output produced per unit steady flux injected into state `v ∈ Sᶜ`. -/
noncomputable def truncatedDualSens {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (a : ι → ℝ) (S : Finset ι) : ↥(Sᶜ) → ℝ :=
  (fun i : ↥(Sᶜ) => a i.1) ᵥ* (truncatedOperator γ W S)⁻¹

/-- Linear 2-cut synergy `Σ_S(v₁, v₂) = Δ₁₂ - (Δ₁ + Δ₂)`, where `Δ_F = H^∞(S) - H^∞(S ∪ F)`.
    By convention `Σ > 0` would represent linear superadditivity, `Σ = 0` exact linear additivity,
    and `Σ < 0` strict linear subadditivity / redundancy. -/
noncomputable def twoCutSynergy {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (b a : ι → ℝ) (S : Finset ι) (v₁ v₂ : ι) : ℝ :=
  (truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ (insert v₂ S))) -
  ((truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ S)) +
   (truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₂ S)))

private lemma isUnit_det_and_inv_eq_of_mul_eq_one {α : Type*} [Fintype α] [DecidableEq α]
    {A B : Matrix α α ℝ} (hAB : A * B = 1) :
    IsUnit A.det ∧ A⁻¹ = B := by
  have hdet_mul : A.det * B.det = 1 := by
    rw [← Matrix.det_mul, hAB, Matrix.det_one]
  have hunit : IsUnit A.det := isUnit_iff_exists_inv.mpr ⟨B.det, hdet_mul⟩
  refine ⟨hunit, ?_⟩
  calc
    A⁻¹ = A⁻¹ * 1 := (Matrix.mul_one _).symm
    _ = A⁻¹ * (A * B) := by rw [hAB]
    _ = (A⁻¹ * A) * B := (Matrix.mul_assoc _ _ _).symm
    _ = 1 * B := by rw [Matrix.nonsing_inv_mul A hunit]
    _ = B := Matrix.one_mul B

private lemma submatrix_mul_submatrix_equiv {α β : Type*}
    [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]
    (e : α ≃ β) (A B : Matrix β β ℝ) :
    A.submatrix e e * B.submatrix e e = (A * B).submatrix e e := by
  ext i j
  simp only [Matrix.mul_apply, Matrix.submatrix_apply]
  exact Equiv.sum_comp e (fun k => A (e i) k * B k (e j))

private lemma submatrix_inv_equiv {α β : Type*}
    [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]
    (e : α ≃ β) {A : Matrix β β ℝ} (hA : IsUnit A.det) :
    IsUnit (A.submatrix e e).det ∧ (A.submatrix e e)⁻¹ = A⁻¹.submatrix e e := by
  have hmul : A.submatrix e e * A⁻¹.submatrix e e = 1 := by
    rw [submatrix_mul_submatrix_equiv, Matrix.mul_nonsing_inv A hA]
    ext i j
    simp [Matrix.submatrix_apply, Matrix.one_apply, e.injective.eq_iff]
  exact isUnit_det_and_inv_eq_of_mul_eq_one hmul

private lemma dotProduct_submatrix_equiv {α β : Type*}
    [Fintype α] [Fintype β]
    (e : α ≃ β) (A : Matrix β β ℝ) (a b : β → ℝ) :
    dotProduct (a ∘ e) (A.submatrix e e *ᵥ (b ∘ e)) = dotProduct a (A *ᵥ b) := by
  simp only [dotProduct, Matrix.mulVec, Function.comp_apply, Matrix.submatrix_apply]
  have hinner : ∀ i : α,
      a (e i) * ∑ j : α, A (e i) (e j) * b (e j) =
      a (e i) * ∑ j : β, A (e i) j * b j := by
    intro i
    congr 1
    exact Equiv.sum_comp e (fun j => A (e i) j * b j)
  simp_rw [hinner]
  exact Equiv.sum_comp e (fun i => a i * ∑ j : β, A i j * b j)

private def puncturedMat {U : Type*} (M : Matrix U U ℝ) (v : U) :
    Matrix {u : U // u ≠ v} {u : U // u ≠ v} ℝ :=
  fun u w => M u.1 w.1

private def puncturedVec {U : Type*} (x : U → ℝ) (v : U) : {u : U // u ≠ v} → ℝ :=
  fun u => x u.1

private noncomputable def schurRank1Mat {U : Type*} (G : Matrix U U ℝ) (v : U) :
    Matrix {u : U // u ≠ v} {u : U // u ≠ v} ℝ :=
  fun u w => G u.1 w.1 - (G u.1 v * G v w.1) / G v v

private lemma sum_eq_add_sum_subtype_ne {U : Type*} [Fintype U] [DecidableEq U]
    (v : U) (f : U → ℝ) :
    ∑ u : U, f u = f v + ∑ u : {u : U // u ≠ v}, f u.1 := by
  rw [← Finset.add_sum_erase Finset.univ f (Finset.mem_univ v)]
  congr 1
  have hsub :
      ∑ u : {u : U // u ≠ v}, f u.1 =
      ∑ u ∈ Finset.univ.erase v, f u :=
    (Finset.sum_subtype (Finset.univ.erase v) (p := fun u : U => u ≠ v)
      (fun u => by simp [Finset.mem_erase]) f).symm
  rw [hsub]

private lemma puncturedMat_mul_schurRank1Mat
    {U : Type*} [Fintype U] [DecidableEq U]
    {M G : Matrix U U ℝ} {v : U}
    (hMG : M * G = 1) (hGvv : G v v ≠ 0) :
    puncturedMat M v * schurRank1Mat G v = 1 := by
  ext u w
  simp only [Matrix.mul_apply, puncturedMat, schurRank1Mat, Matrix.one_apply]
  have hsum_split :
      ∑ k : {k : U // k ≠ v}, M u.1 k.1 * (G k.1 w.1 - G k.1 v * G v w.1 / G v v) =
      (∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 w.1) -
      (∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 v) * (G v w.1 / G v v) := by
    calc
      ∑ k : {k : U // k ≠ v}, M u.1 k.1 * (G k.1 w.1 - G k.1 v * G v w.1 / G v v)
          = ∑ k : {k : U // k ≠ v},
              (M u.1 k.1 * G k.1 w.1 - (M u.1 k.1 * G k.1 v) * (G v w.1 / G v v)) := by
            apply Finset.sum_congr rfl
            intro k _
            ring
      _ = (∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 w.1) -
          ∑ k : {k : U // k ≠ v}, (M u.1 k.1 * G k.1 v) * (G v w.1 / G v v) :=
            Finset.sum_sub_distrib
      _ = (∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 w.1) -
          (∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 v) * (G v w.1 / G v v) := by
            rw [← Finset.sum_mul]
  have hMG_uw : ∑ k : U, M u.1 k * G k w.1 = if u = w then 1 else 0 := by
    have h1 := congrFun (congrFun hMG u.1) w.1
    simp only [Matrix.mul_apply, Matrix.one_apply] at h1
    rw [h1]
    by_cases huw : u = w
    · subst huw; simp
    · have hne : u.1 ≠ w.1 := fun h => huw (Subtype.ext h)
      simp [huw, hne]
  have hsub_uw :
      ∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 w.1 =
      (if u = w then 1 else 0) - M u.1 v * G v w.1 := by
    have hs := sum_eq_add_sum_subtype_ne v (fun k => M u.1 k * G k w.1)
    linarith
  have hMG_uv : ∑ k : U, M u.1 k * G k v = 0 := by
    have h1 := congrFun (congrFun hMG u.1) v
    simp only [Matrix.mul_apply, Matrix.one_apply, if_neg u.2] at h1
    exact h1
  have hsub_uv :
      ∑ k : {k : U // k ≠ v}, M u.1 k.1 * G k.1 v = -(M u.1 v * G v v) := by
    have hs := sum_eq_add_sum_subtype_ne v (fun k => M u.1 k * G k v)
    linarith
  rw [hsum_split, hsub_uw, hsub_uv]
  by_cases h : u = w <;> simp [h] <;> field_simp [hGvv] <;> ring

private lemma puncturedMat_inv_and_drop
    {U : Type*} [Fintype U] [DecidableEq U]
    {M : Matrix U U ℝ} (hM : IsUnit M.det)
    {v : U} (hGvv : M⁻¹ v v ≠ 0)
    (a b : U → ℝ) :
    let G := M⁻¹
    IsUnit (puncturedMat M v).det ∧
    (∀ u w : {u : U // u ≠ v},
      (puncturedMat M v)⁻¹ u w = G u.1 w.1 - (G u.1 v * G v w.1) / G v v) ∧
    dotProduct a (G *ᵥ b) -
      dotProduct (puncturedVec a v) ((puncturedMat M v)⁻¹ *ᵥ puncturedVec b v) =
      ((a ᵥ* G) v * (G *ᵥ b) v) / G v v := by
  intro G
  have hMG : M * G = 1 := Matrix.mul_nonsing_inv M hM
  have hmul : puncturedMat M v * schurRank1Mat G v = 1 :=
    puncturedMat_mul_schurRank1Mat hMG hGvv
  rcases isUnit_det_and_inv_eq_of_mul_eq_one hmul with ⟨hunit', hinv_mat⟩
  have hinv' : ∀ u w : {u : U // u ≠ v},
      (puncturedMat M v)⁻¹ u w = G u.1 w.1 - (G u.1 v * G v w.1) / G v v := by
    intro u w; rw [hinv_mat]; rfl
  refine ⟨hunit', hinv', ?_⟩
  let D : U → U → ℝ := fun u w => G u w - (G u v * G v w) / G v v
  have hD_row_v : ∀ w : U, D v w = 0 := by
    intro w
    change G v w - (G v v * G v w) / G v v = 0
    rw [mul_div_cancel_left₀ _ hGvv, sub_self]
  have hD_col_v : ∀ u : U, D u v = 0 := by
    intro u
    change G u v - (G u v * G v v) / G v v = 0
    rw [mul_div_cancel_right₀ _ hGvv, sub_self]
  have hquad_punctured :
      dotProduct (puncturedVec a v) ((puncturedMat M v)⁻¹ *ᵥ puncturedVec b v) =
      ∑ u : U, ∑ w : U, a u * D u w * b w := by
    have hinner : ∀ u : U,
        ∑ w : U, a u * D u w * b w =
        ∑ w : {w : U // w ≠ v}, a u * D u w.1 * b w.1 := by
      intro u
      rw [sum_eq_add_sum_subtype_ne v (fun w => a u * D u w * b w)]
      rw [hD_col_v u, mul_zero, zero_mul, zero_add]
    have houter :
        ∑ u : U, ∑ w : U, a u * D u w * b w =
        ∑ u : {u : U // u ≠ v}, ∑ w : {w : U // w ≠ v}, a u.1 * D u.1 w.1 * b w.1 := by
      rw [sum_eq_add_sum_subtype_ne v (fun u => ∑ w : U, a u * D u w * b w)]
      have hv0 : ∑ w : U, a v * D v w * b w = 0 := by
        apply Finset.sum_eq_zero
        intro w _
        rw [hD_row_v w, mul_zero, zero_mul]
      rw [hv0, zero_add]
      apply Finset.sum_congr rfl
      intro u _
      exact hinner u.1
    rw [houter]
    simp only [dotProduct, Matrix.mulVec, puncturedVec]
    apply Finset.sum_congr rfl
    intro u _
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro w _
    rw [hinv' u w]
    change a u.1 * ((G u.1 w.1 - G u.1 v * G v w.1 / G v v) * b w.1) =
           a u.1 * (G u.1 w.1 - G u.1 v * G v w.1 / G v v) * b w.1
    ring
  have hD_expand :
      ∑ u : U, ∑ w : U, a u * D u w * b w =
      dotProduct a (G *ᵥ b) -
        ((∑ u : U, a u * G u v) * (∑ w : U, G v w * b w)) / G v v := by
    have hstep1 :
        ∑ u : U, ∑ w : U, a u * D u w * b w =
        (∑ u : U, ∑ w : U, a u * G u w * b w) -
        ∑ u : U, ∑ w : U, (a u * G u v) * (G v w * b w) / G v v := by
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro u _
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro w _
      change a u * (G u w - G u v * G v w / G v v) * b w =
             a u * G u w * b w - a u * G u v * (G v w * b w) / G v v
      ring
    have hquad_full :
        ∑ u : U, ∑ w : U, a u * G u w * b w = dotProduct a (G *ᵥ b) := by
      simp only [dotProduct, Matrix.mulVec]
      apply Finset.sum_congr rfl
      intro u _
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro w _
      ring
    have hrank1 :
        ∑ u : U, ∑ w : U, (a u * G u v) * (G v w * b w) / G v v =
        ((∑ u : U, a u * G u v) * (∑ w : U, G v w * b w)) / G v v := by
      simp_rw [← Finset.sum_div, ← Finset.mul_sum, ← Finset.sum_mul]
    rw [hstep1, hquad_full, hrank1]
  have hvecMul : (a ᵥ* G) v = ∑ u : U, a u * G u v := by
    simp [Matrix.vecMul, dotProduct]
  have hmulVec : (G *ᵥ b) v = ∑ w : U, G v w * b w := by
    simp [Matrix.mulVec, dotProduct]
  rw [hquad_punctured, hD_expand, hvecMul, hmulVec]
  ring

private def complInsertEquiv {ι : Type*} [Fintype ι] [DecidableEq ι]
    (S : Finset ι) (v : ι) (hv : v ∉ S) :
    ↥((insert v S)ᶜ) ≃ {u : ↥(Sᶜ) // u ≠ ⟨v, Finset.mem_compl.mpr hv⟩} where
  toFun x :=
    ⟨⟨x.1, Finset.mem_compl.mpr (fun hx =>
        (Finset.mem_compl.mp x.2) (Finset.mem_insert_of_mem hx))⟩,
      fun h => (Finset.mem_compl.mp x.2) (by
        have hx : x.1 = v := congrArg Subtype.val h
        rw [hx]
        exact Finset.mem_insert_self v S)⟩
  invFun y :=
    ⟨y.1.1, Finset.mem_compl.mpr (fun hy => by
      rcases Finset.mem_insert.mp hy with heq | hS
      · exact y.2 (Subtype.ext heq)
      · exact Finset.mem_compl.mp y.1.2 hS)⟩
  left_inv x := Subtype.ext rfl
  right_inv y := Subtype.ext (Subtype.ext rfl)

private lemma not_mem_insert_of_ne_right {ι : Type*} [DecidableEq ι]
    {S : Finset ι} {v₁ v₂ : ι} (hv₂ : v₂ ∉ S) (hne : v₁ ≠ v₂) :
    v₂ ∉ insert v₁ S := by
  intro h
  rcases Finset.mem_insert.mp h with heq | hS
  · exact hne heq.symm
  · exact hv₂ hS

private lemma not_mem_insert_of_ne_left {ι : Type*} [DecidableEq ι]
    {S : Finset ι} {v₁ v₂ : ι} (hv₁ : v₁ ∉ S) (hne : v₁ ≠ v₂) :
    v₁ ∉ insert v₂ S :=
  not_mem_insert_of_ne_right hv₁ hne.symm

private def basisVec {ι : Type*} [DecidableEq ι] (v : ι) : ι → ℝ :=
  fun i => if i = v then 1 else 0

private lemma basisVec_nonneg {ι : Type*} [DecidableEq ι] (v : ι) (i : ι) :
    0 ≤ basisVec v i := by
  unfold basisVec; split_ifs <;> norm_num

private lemma truncatedSteadyState_single_eq_inv
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (S : Finset ι) (u w : ↥(Sᶜ)) :
    truncatedSteadyState γ W (basisVec w.1) S u =
      (truncatedOperator γ W S)⁻¹ u w := by
  unfold truncatedSteadyState basisVec
  simp only [Matrix.mulVec, dotProduct]
  have hsingle : ∀ j : ↥(Sᶜ),
      (truncatedOperator γ W S)⁻¹ u j * (if j.1 = w.1 then (1 : ℝ) else 0) =
      if j = w then (truncatedOperator γ W S)⁻¹ u w else 0 := by
    intro j
    by_cases h : j = w
    · subst h; simp
    · have hne : j.1 ≠ w.1 := fun heq => h (Subtype.ext heq)
      simp [h, hne]
  simp_rw [hsingle, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

private lemma truncatedSteadyState_eq_horizon_single
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (b : ι → ℝ) (S : Finset ι) (v : ↥(Sᶜ)) :
    truncatedSteadyState γ W b S v =
      truncatedHorizon γ W b (basisVec v.1) S := by
  unfold truncatedHorizon basisVec
  have hterm : ∀ i : ↥(Sᶜ),
      (if i.1 = v.1 then (1 : ℝ) else 0) * truncatedSteadyState γ W b S i =
      if i = v then truncatedSteadyState γ W b S v else 0 := by
    intro i
    by_cases h : i = v
    · subst h; simp
    · have hne : i.1 ≠ v.1 := fun heq => h (Subtype.ext heq)
      simp [h, hne]
  simp_rw [hterm, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

private lemma truncatedDualSens_eq_horizon_single
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (a : ι → ℝ) (S : Finset ι) (v : ↥(Sᶜ)) :
    truncatedDualSens γ W a S v =
      truncatedHorizon γ W (basisVec v.1) a S := by
  unfold truncatedDualSens truncatedHorizon
  simp only [Matrix.vecMul, dotProduct]
  apply Finset.sum_congr rfl
  intro i _
  rw [truncatedSteadyState_single_eq_inv]

private lemma truncatedOperator_inv_eq_horizon_single
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (S : Finset ι) (u w : ↥(Sᶜ)) :
    (truncatedOperator γ W S)⁻¹ u w =
      truncatedHorizon γ W (basisVec w.1) (basisVec u.1) S := by
  rw [← truncatedSteadyState_single_eq_inv, truncatedSteadyState_eq_horizon_single]

private lemma truncatedOperator_inv_pos_props
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0) :
    IsUnit (truncatedOperator γ W S).det ∧
    (∀ u w : ↥(Sᶜ), 0 ≤ (truncatedOperator γ W S)⁻¹ u w) ∧
    (∀ v : ↥(Sᶜ),
      0 < 1 / (γ - W v.1 v.1) ∧
      1 / (γ - W v.1 v.1) ≤ (truncatedOperator γ W S)⁻¹ v v) := by
  have h0_nn : ∀ i : ι, 0 ≤ (0 : ℝ) := fun _ => le_refl 0
  have hUnit := (truncatedSteadyState_props (b := fun _ => 0) (S := S) hγ hW_off hW_col h0_nn).1
  refine ⟨(Matrix.isUnit_iff_isUnit_det _).mp hUnit, ?_, ?_⟩
  · intro u w
    rw [← truncatedSteadyState_single_eq_inv]
    exact (truncatedSteadyState_props (b := basisVec w.1) (S := S)
      hγ hW_off hW_col (basisVec_nonneg w.1)).2.2.1 u
  · intro v
    have hpos : 0 < 1 / (γ - W v.1 v.1) :=
      div_pos one_pos (exitRate_pos hγ hW_off hW_col v.1)
    have hge : 1 / (γ - W v.1 v.1) ≤ (truncatedOperator γ W S)⁻¹ v v := by
      have hb := truncatedSteadyState_birth_ge (b := basisVec v.1) (S := S)
        hγ hW_off hW_col (basisVec_nonneg v.1) v
      have hbv : basisVec v.1 v.1 = 1 := by simp [basisVec]
      rw [hbv, truncatedSteadyState_single_eq_inv] at hb
      exact hb
    exact ⟨hpos, hge⟩

private lemma truncatedHorizon_eq_zero_iff_cut
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b a : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (ha : ∀ i, 0 ≤ a i) :
    truncatedHorizon γ W b a S = 0 ↔ IsDirectedVertexCut W b a S := by
  let κ : ι → ℝ := fun j => if j ∈ S then 1 else 0
  have hκ : ∀ j, 0 ≤ κ j := by
    intro j; dsimp only [κ]; split_ifs <;> norm_num
  have hS_eq : Finset.univ.filter (fun j => 0 < κ j) = S := by
    ext j
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, κ]
    by_cases hj : j ∈ S <;> simp [hj]
  have hthm := (directed_vertex_cut_horizon_iff_and_bounds hγ hW_off hW_col hb ha hκ).2.2.1
  change truncatedHorizon γ W b a (Finset.univ.filter (fun j => 0 < κ j)) = 0 ↔
    IsDirectedVertexCut W b a (Finset.univ.filter (fun j => 0 < κ j)) at hthm
  rw [hS_eq] at hthm
  exact hthm

private lemma truncatedSteadyState_eq_zero_iff
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (v : ↥(Sᶜ)) :
    truncatedSteadyState γ W b S v = 0 ↔
      ∀ u : ι, 0 < b u → ¬ UntargetedReachable W S u v.1 := by
  rw [truncatedSteadyState_eq_horizon_single,
      truncatedHorizon_eq_zero_iff_cut hγ hW_off hW_col hb (basisVec_nonneg v.1)]
  unfold IsDirectedVertexCut basisVec
  constructor
  · intro hcut u hbu
    exact hcut u v.1 hbu (by simp)
  · intro h u w hbu haw
    by_cases hw : w = v.1
    · subst hw; exact h u hbu
    · simp [hw] at haw

private lemma truncatedDualSens_eq_zero_iff
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {a : ι → ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (ha : ∀ i, 0 ≤ a i)
    (v : ↥(Sᶜ)) :
    truncatedDualSens γ W a S v = 0 ↔
      ∀ w : ι, 0 < a w → ¬ UntargetedReachable W S v.1 w := by
  rw [truncatedDualSens_eq_horizon_single,
      truncatedHorizon_eq_zero_iff_cut hγ hW_off hW_col (basisVec_nonneg v.1) ha]
  unfold IsDirectedVertexCut basisVec
  constructor
  · intro hcut w haw
    exact hcut v.1 w (by simp) haw
  · intro h u w hbu haw
    by_cases hu : u = v.1
    · subst hu; exact h w haw
    · simp [hu] at hbu

private lemma truncatedOperator_inv_eq_zero_iff
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {S : Finset ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (u w : ↥(Sᶜ)) :
    (truncatedOperator γ W S)⁻¹ u w = 0 ↔ ¬ UntargetedReachable W S w.1 u.1 := by
  rw [truncatedOperator_inv_eq_horizon_single,
      truncatedHorizon_eq_zero_iff_cut hγ hW_off hW_col
        (basisVec_nonneg w.1) (basisVec_nonneg u.1)]
  unfold IsDirectedVertexCut basisVec
  constructor
  · intro hcut
    exact hcut w.1 u.1 (by simp) (by simp)
  · intro hnr x y hbx hay
    by_cases hx : x = w.1
    · subst hx
      by_cases hy : y = u.1
      · subst hy; exact hnr
      · simp [hy] at hay
    · simp [hx] at hbx

private lemma truncatedOperator_rank1_insert
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b a : ι → ℝ} {S : Finset ι} {v : ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hv : v ∉ S) :
    let vU : ↥(Sᶜ) := ⟨v, Finset.mem_compl.mpr hv⟩
    let G := (truncatedOperator γ W S)⁻¹
    (∀ u w : ↥((insert v S)ᶜ),
      let u' : ↥(Sᶜ) := (complInsertEquiv S v hv u).1
      let w' : ↥(Sᶜ) := (complInsertEquiv S v hv w).1
      (truncatedOperator γ W (insert v S))⁻¹ u w = G u' w' - (G u' vU * G vU w') / G vU vU) ∧
    truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v S) =
      (truncatedDualSens γ W a S vU * truncatedSteadyState γ W b S vU) / G vU vU := by
  intro vU G
  rcases truncatedOperator_inv_pos_props (γ := γ) (W := W) (S := S) hγ hW_off hW_col with
    ⟨hdet, _, hdiag⟩
  have hGvv : G vU vU ≠ 0 := ne_of_gt (lt_of_lt_of_le (hdiag vU).1 (hdiag vU).2)
  let e := complInsertEquiv S v hv
  have hblk : truncatedOperator γ W (insert v S) =
      (puncturedMat (truncatedOperator γ W S) vU).submatrix e e := by
    ext u w; rfl
  rcases puncturedMat_inv_and_drop hdet hGvv (fun i : ↥(Sᶜ) => a i.1) (fun i : ↥(Sᶜ) => b i.1) with
    ⟨hunit', hinv', hdrop'⟩
  rcases submatrix_inv_equiv e hunit' with ⟨_, hinv_ins⟩
  have hinv_blk : (truncatedOperator γ W (insert v S))⁻¹ =
      (puncturedMat (truncatedOperator γ W S) vU)⁻¹.submatrix e e := by
    rw [hblk]; exact hinv_ins
  refine ⟨?_, ?_⟩
  · intro u w
    rw [hinv_blk, Matrix.submatrix_apply]
    exact hinv' (e u) (e w)
  · have hH_S : truncatedHorizon γ W b a S =
        dotProduct (fun i : ↥(Sᶜ) => a i.1) (G *ᵥ (fun i : ↥(Sᶜ) => b i.1)) := rfl
    have hH_ins : truncatedHorizon γ W b a (insert v S) =
        dotProduct (puncturedVec (fun i : ↥(Sᶜ) => a i.1) vU)
          ((puncturedMat (truncatedOperator γ W S) vU)⁻¹ *ᵥ
            puncturedVec (fun i : ↥(Sᶜ) => b i.1) vU) := by
      change dotProduct ((puncturedVec (fun i : ↥(Sᶜ) => a i.1) vU) ∘ e)
          ((truncatedOperator γ W (insert v S))⁻¹ *ᵥ
            ((puncturedVec (fun i : ↥(Sᶜ) => b i.1) vU) ∘ e)) = _
      rw [hinv_blk]
      exact dotProduct_submatrix_equiv e (puncturedMat (truncatedOperator γ W S) vU)⁻¹
        (puncturedVec (fun i : ↥(Sᶜ) => a i.1) vU)
        (puncturedVec (fun i : ↥(Sᶜ) => b i.1) vU)
    rw [hH_S, hH_ins]
    exact hdrop'

private lemma truncated_two_cut_updates
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b a : ι → ℝ} {S : Finset ι} {v₁ v₂ : ι}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hv₁ : v₁ ∉ S) (hv₂ : v₂ ∉ S) (hne : v₁ ≠ v₂) :
    let u₁ : ↥(Sᶜ) := ⟨v₁, Finset.mem_compl.mpr hv₁⟩
    let u₂ : ↥(Sᶜ) := ⟨v₂, Finset.mem_compl.mpr hv₂⟩
    let hv₂₁ : v₂ ∉ insert v₁ S := not_mem_insert_of_ne_right hv₂ hne
    let u₂' : ↥((insert v₁ S)ᶜ) := ⟨v₂, Finset.mem_compl.mpr hv₂₁⟩
    let G := (truncatedOperator γ W S)⁻¹
    let G₁ := (truncatedOperator γ W (insert v₁ S))⁻¹
    G₁ u₂' u₂' = (G u₁ u₁ * G u₂ u₂ - G u₁ u₂ * G u₂ u₁) / G u₁ u₁ ∧
    truncatedSteadyState γ W b (insert v₁ S) u₂' =
      truncatedSteadyState γ W b S u₂ -
        (G u₂ u₁ / G u₁ u₁) * truncatedSteadyState γ W b S u₁ ∧
    truncatedDualSens γ W a (insert v₁ S) u₂' =
      truncatedDualSens γ W a S u₂ -
        (G u₁ u₂ / G u₁ u₁) * truncatedDualSens γ W a S u₁ := by
  intro u₁ u₂ hv₂₁ u₂' G G₁
  rcases truncatedOperator_inv_pos_props (γ := γ) (W := W) (S := S) hγ hW_off hW_col with
    ⟨_, _, hdiag⟩
  have hG₁₁ : G u₁ u₁ ≠ 0 := ne_of_gt (lt_of_lt_of_le (hdiag u₁).1 (hdiag u₁).2)
  have hinv := (truncatedOperator_rank1_insert (γ := γ) (W := W) (b := b) (a := a)
    hγ hW_off hW_col hv₁).1
  let e := complInsertEquiv S v₁ hv₁
  have heu₂ : (e u₂').1 = u₂ := Subtype.ext rfl
  refine ⟨?_, ?_, ?_⟩
  · have hEntry := hinv u₂' u₂'
    change G₁ u₂' u₂' = G (e u₂').1 (e u₂').1 - (G (e u₂').1 u₁ * G u₁ (e u₂').1) / G u₁ u₁
      at hEntry
    rw [heu₂] at hEntry
    rw [hEntry]
    field_simp [hG₁₁]
    ring
  · let f : ↥(Sᶜ) → ℝ := fun w => (G u₂ w - (G u₂ u₁ * G u₁ w) / G u₁ u₁) * b w.1
    have hf_u₁ : f u₁ = 0 := by
      change (G u₂ u₁ - (G u₂ u₁ * G u₁ u₁) / G u₁ u₁) * b u₁.1 = 0
      rw [mul_div_cancel_right₀ _ hG₁₁, sub_self, zero_mul]
    have hlhs :
        truncatedSteadyState γ W b (insert v₁ S) u₂' = ∑ w : ↥((insert v₁ S)ᶜ), f (e w).1 := by
      simp only [truncatedSteadyState, Matrix.mulVec, dotProduct]
      apply Finset.sum_congr rfl
      intro w _
      have hEntry := hinv u₂' w
      change (truncatedOperator γ W (insert v₁ S))⁻¹ u₂' w =
        G (e u₂').1 (e w).1 - (G (e u₂').1 u₁ * G u₁ (e w).1) / G u₁ u₁ at hEntry
      rw [heu₂] at hEntry
      rw [hEntry]
      rfl
    have hsum_equiv :
        ∑ w : ↥((insert v₁ S)ᶜ), f (e w).1 = ∑ w : {w : ↥(Sᶜ) // w ≠ u₁}, f w.1 :=
      Equiv.sum_comp e (fun y : {w : ↥(Sᶜ) // w ≠ u₁} => f y.1)
    have hsum_full : ∑ w : {w : ↥(Sᶜ) // w ≠ u₁}, f w.1 = ∑ w : ↥(Sᶜ), f w := by
      have hs := sum_eq_add_sum_subtype_ne u₁ f
      rw [hf_u₁, zero_add] at hs
      exact hs.symm
    rw [hlhs, hsum_equiv, hsum_full]
    have hsplit :
        ∑ w : ↥(Sᶜ), f w =
        (∑ w : ↥(Sᶜ), G u₂ w * b w.1) -
        (G u₂ u₁ / G u₁ u₁) * ∑ w : ↥(Sᶜ), G u₁ w * b w.1 := by
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro w _
      change (G u₂ w - (G u₂ u₁ * G u₁ w) / G u₁ u₁) * b w.1 =
             G u₂ w * b w.1 - G u₂ u₁ / G u₁ u₁ * (G u₁ w * b w.1)
      ring
    rw [hsplit]
    rfl
  · let f : ↥(Sᶜ) → ℝ := fun u => a u.1 * (G u u₂ - (G u u₁ * G u₁ u₂) / G u₁ u₁)
    have hf_u₁ : f u₁ = 0 := by
      change a u₁.1 * (G u₁ u₂ - (G u₁ u₁ * G u₁ u₂) / G u₁ u₁) = 0
      rw [mul_div_cancel_left₀ _ hG₁₁, sub_self, mul_zero]
    have hlhs :
        truncatedDualSens γ W a (insert v₁ S) u₂' = ∑ u : ↥((insert v₁ S)ᶜ), f (e u).1 := by
      simp only [truncatedDualSens, Matrix.vecMul, dotProduct]
      apply Finset.sum_congr rfl
      intro u _
      have hEntry := hinv u u₂'
      change (truncatedOperator γ W (insert v₁ S))⁻¹ u u₂' =
        G (e u).1 (e u₂').1 - (G (e u).1 u₁ * G u₁ (e u₂').1) / G u₁ u₁ at hEntry
      rw [heu₂] at hEntry
      rw [hEntry]
      rfl
    have hsum_equiv :
        ∑ u : ↥((insert v₁ S)ᶜ), f (e u).1 = ∑ u : {u : ↥(Sᶜ) // u ≠ u₁}, f u.1 :=
      Equiv.sum_comp e (fun y : {u : ↥(Sᶜ) // u ≠ u₁} => f y.1)
    have hsum_full : ∑ u : {u : ↥(Sᶜ) // u ≠ u₁}, f u.1 = ∑ u : ↥(Sᶜ), f u := by
      have hs := sum_eq_add_sum_subtype_ne u₁ f
      rw [hf_u₁, zero_add] at hs
      exact hs.symm
    rw [hlhs, hsum_equiv, hsum_full]
    have hsplit :
        ∑ u : ↥(Sᶜ), f u =
        (∑ u : ↥(Sᶜ), a u.1 * G u u₂) -
        (G u₁ u₂ / G u₁ u₁) * ∑ u : ↥(Sᶜ), a u.1 * G u u₁ := by
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro u _
      change a u.1 * (G u u₂ - (G u u₁ * G u₁ u₂) / G u₁ u₁) =
             a u.1 * G u u₂ - G u₁ u₂ / G u₁ u₁ * (a u.1 * G u u₁)
      ring
    rw [hsplit]
    rfl

/-- **Corollary 6a (Exact Rank-1 Schur Cut-Drop, Directed-Walk Redundancy `iff`, and Universal
2-Cut Submodularity / No Linear Superadditivity for Linear Readouts `a^T x`)**.
Under ONLY the fixed-`W` open-system Eq. (1) hypotheses (`γ > 0`, column-conservative Markov
generator `W`, nonnegative synthesis `b ≥ 0`, and linear nonnegative readout `a ≥ 0` — with ZERO
extra assumptions on `G = M_UU⁻¹`):
  (1) **Automatic M-Matrix Green's-Function Positivity**: For every cut `S`, `G = M_UU⁻¹ ≥ 0`
      entrywise and `0 < 1 / (γ - W_{vv}) ≤ G_{vv}` on every untargeted vertex `v ∈ Sᶜ`.
  (2) **Exact Rank-1 Schur Cut-Drop & Directed-Walk Redundancy `iff`**: For every `v ∉ S`,
        `H^∞(S) - H^∞(S ∪ {v}) = (h_v^(S) * x_v^(S)) / G_{vv}^(S) ≥ 0`,
      vanishing iff `h_v^(S) = 0 ∨ x_v^(S) = 0`, iff NO positive-rate directed walk in `Sᶜ`
      connects `supp(b) → v → supp(a)` (note: directed walk, NOT merely simple path, because
      reversible side-loops `z ↔ v` off a main chain give `Δ_S(v) > 0`).
  (3) **Strict 2×2 Principal-Minor Positivity & Exact Joint/Synergy Formulas**: For any distinct
      `v₁, v₂ ∉ S`, `D = G₁₁ G₂₂ - G₁₂ G₂₁ > 0` automatically, the joint 2-cut drop obeys
        `Δ₁₂ = (G₂₂ h₁ x₁ + G₁₁ h₂ x₂ - G₁₂ h₁ x₂ - G₂₁ h₂ x₁) / D`,
      and the 2-cut linear synergy `Σ_S(v₁, v₂) = Δ₁₂ - (Δ₁ + Δ₂)` satisfies both exact
      primal and dual closed forms:
        `Σ_S(v₁, v₂) = -(G₁₂ h₁ x₂^(S₁) + G₂₁ h₂ x₁^(S₂)) / D`
        `            = -(G₁₂ h₁^(S₂) x₂ + G₂₁ h₂^(S₁) x₁) / D`.
  (4) **Universal 2-Cut Submodularity (No Linear Superadditivity)**:
        `Σ_S(v₁, v₂) ≤ 0` (equivalently `Δ₁₂ ≤ Δ₁ + Δ₂`) universally on fixed-`W` linear
      nonnegative readouts `A(c) = a^T x(c)`.
  (5) **Exact Additivity / Strict-Redundancy Criteria & Decoupled/Acyclic-Diamond Additivity**:
      `Σ_S(v₁, v₂) = 0` iff both cross-walk terms vanish, `Σ_S(v₁, v₂) < 0` iff at least one
      is strictly positive, and whenever `v₁` and `v₂` are mutually unreachable in `Sᶜ`
      (covering BOTH disjoint parallel blocks AND acyclic bypass diamonds `0 → {v₁, v₂} → 3`),
      `Σ_S(v₁, v₂) = 0` holds identically. -/
theorem rank1_cut_drop_and_universal_submodularity
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b a : ι → ℝ}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (ha : ∀ i, 0 ≤ a i) :
    -- (1) Automatic M-matrix Green's-function nonnegativity & strict diagonal lower bound
    (∀ (S : Finset ι),
      (∀ u w : ↥(Sᶜ), 0 ≤ (truncatedOperator γ W S)⁻¹ u w) ∧
      (∀ v : ↥(Sᶜ),
        0 < 1 / (γ - W v.1 v.1) ∧
        1 / (γ - W v.1 v.1) ≤ (truncatedOperator γ W S)⁻¹ v v)) ∧
    -- (2) Exact rank-1 Schur cut-drop & directed-walk redundancy iff
    (∀ (S : Finset ι) (v : ι) (hv : v ∉ S),
      let vU : ↥(Sᶜ) := ⟨v, Finset.mem_compl.mpr hv⟩
      let G := (truncatedOperator γ W S)⁻¹
      let h_v := truncatedDualSens γ W a S vU
      let x_v := truncatedSteadyState γ W b S vU
      truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v S) =
        (h_v * x_v) / G vU vU ∧
      0 ≤ (h_v * x_v) / G vU vU ∧
      (truncatedHorizon γ W b a (insert v S) = truncatedHorizon γ W b a S ↔
        (h_v = 0 ∨ x_v = 0)) ∧
      ((h_v = 0 ∨ x_v = 0) ↔
        ¬ ∃ u w : ι, 0 < b u ∧ 0 < a w ∧
          UntargetedReachable W S u v ∧ UntargetedReachable W S v w)) ∧
    -- (3)–(5) Exact 2-cut drop, primal/dual synergy formulas, universal submodularity & additivity
    (∀ (S : Finset ι) (v₁ v₂ : ι) (hv₁ : v₁ ∉ S) (hv₂ : v₂ ∉ S) (hne : v₁ ≠ v₂),
      let u₁ : ↥(Sᶜ) := ⟨v₁, Finset.mem_compl.mpr hv₁⟩
      let u₂ : ↥(Sᶜ) := ⟨v₂, Finset.mem_compl.mpr hv₂⟩
      let u₂' : ↥((insert v₁ S)ᶜ) := ⟨v₂, Finset.mem_compl.mpr (not_mem_insert_of_ne_right hv₂ hne)⟩
      let u₁' : ↥((insert v₂ S)ᶜ) := ⟨v₁, Finset.mem_compl.mpr (not_mem_insert_of_ne_left hv₁ hne)⟩
      let G := (truncatedOperator γ W S)⁻¹
      let D := G u₁ u₁ * G u₂ u₂ - G u₁ u₂ * G u₂ u₁
      let h₁ := truncatedDualSens γ W a S u₁
      let h₂ := truncatedDualSens γ W a S u₂
      let x₁ := truncatedSteadyState γ W b S u₁
      let x₂ := truncatedSteadyState γ W b S u₂
      let x₂_S₁ := truncatedSteadyState γ W b (insert v₁ S) u₂'
      let x₁_S₂ := truncatedSteadyState γ W b (insert v₂ S) u₁'
      let h₁_S₂ := truncatedDualSens γ W a (insert v₂ S) u₁'
      let h₂_S₁ := truncatedDualSens γ W a (insert v₁ S) u₂'
      0 < D ∧
      (truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ (insert v₂ S)) =
        (G u₂ u₂ * h₁ * x₁ + G u₁ u₁ * h₂ * x₂ - G u₁ u₂ * h₁ * x₂ - G u₂ u₁ * h₂ * x₁) / D) ∧
      (twoCutSynergy γ W b a S v₁ v₂ = -(G u₁ u₂ * h₁ * x₂_S₁ + G u₂ u₁ * h₂ * x₁_S₂) / D) ∧
      (twoCutSynergy γ W b a S v₁ v₂ = -(G u₁ u₂ * h₁_S₂ * x₂ + G u₂ u₁ * h₂_S₁ * x₁) / D) ∧
      twoCutSynergy γ W b a S v₁ v₂ ≤ 0 ∧
      (twoCutSynergy γ W b a S v₁ v₂ = 0 ↔
        (G u₁ u₂ * h₁ * x₂_S₁ = 0 ∧ G u₂ u₁ * h₂ * x₁_S₂ = 0)) ∧
      (twoCutSynergy γ W b a S v₁ v₂ < 0 ↔
        (0 < G u₁ u₂ * h₁ * x₂_S₁ ∨ 0 < G u₂ u₁ * h₂ * x₁_S₂)) ∧
      ((¬ UntargetedReachable W S v₁ v₂ ∧ ¬ UntargetedReachable W S v₂ v₁) →
        twoCutSynergy γ W b a S v₁ v₂ = 0)) := by
  refine ⟨?_, ?_, ?_⟩
  · -- (1) Automatic M-matrix Green's-function positivity & strict diagonal lower bound
    intro S
    rcases truncatedOperator_inv_pos_props (γ := γ) (W := W) (S := S) hγ hW_off hW_col with
      ⟨_, hG_nn, hdiag⟩
    exact ⟨hG_nn, hdiag⟩
  · -- (2) Exact rank-1 Schur cut-drop & directed-walk redundancy iff
    intro S v hv
    dsimp only
    let vU : ↥(Sᶜ) := ⟨v, Finset.mem_compl.mpr hv⟩
    let G := (truncatedOperator γ W S)⁻¹
    let h_v := truncatedDualSens γ W a S vU
    let x_v := truncatedSteadyState γ W b S vU
    rcases truncatedOperator_inv_pos_props (γ := γ) (W := W) (S := S) hγ hW_off hW_col with
      ⟨_, hG_nn, hdiag⟩
    have hGvv_pos : 0 < G vU vU := lt_of_lt_of_le (hdiag vU).1 (hdiag vU).2
    have hdrop : truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v S) =
        (h_v * x_v) / G vU vU :=
      (truncatedOperator_rank1_insert (γ := γ) (W := W) (b := b) (a := a)
        hγ hW_off hW_col hv).2
    have hh_nn : 0 ≤ h_v := by
      change 0 ≤ ∑ i : ↥(Sᶜ), a i.1 * G i vU
      exact Finset.sum_nonneg (fun i _ => mul_nonneg (ha i.1) (hG_nn i vU))
    have hx_nn : 0 ≤ x_v :=
      (truncatedSteadyState_props (S := S) hγ hW_off hW_col hb).2.2.1 vU
    have hdrop_nn : 0 ≤ (h_v * x_v) / G vU vU :=
      div_nonneg (mul_nonneg hh_nn hx_nn) (le_of_lt hGvv_pos)
    have hzero_iff :
        truncatedHorizon γ W b a (insert v S) = truncatedHorizon γ W b a S ↔
        (h_v = 0 ∨ x_v = 0) := by
      calc
        truncatedHorizon γ W b a (insert v S) = truncatedHorizon γ W b a S
            ↔ truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v S) = 0 := by
              constructor <;> intro h <;> linarith
        _ ↔ (h_v * x_v) / G vU vU = 0 := by rw [hdrop]
        _ ↔ h_v * x_v = 0 := by
              rw [div_eq_zero_iff]
              exact ⟨fun h => h.resolve_right (ne_of_gt hGvv_pos), fun h => Or.inl h⟩
        _ ↔ h_v = 0 ∨ x_v = 0 := mul_eq_zero
    have hwalk_iff :
        (h_v = 0 ∨ x_v = 0) ↔
        ¬ ∃ u w : ι, 0 < b u ∧ 0 < a w ∧
          UntargetedReachable W S u v ∧ UntargetedReachable W S v w := by
      have hh0 := truncatedDualSens_eq_zero_iff (S := S) hγ hW_off hW_col ha vU
      have hx0 := truncatedSteadyState_eq_zero_iff (S := S) hγ hW_off hW_col hb vU
      constructor
      · rintro (hh | hx) ⟨u, w, hbu, haw, huv, hvw⟩
        · exact (hh0.mp hh) w haw hvw
        · exact (hx0.mp hx) u hbu huv
      · intro hno
        by_cases hreach : ∃ u : ι, 0 < b u ∧ UntargetedReachable W S u v
        · left
          apply hh0.mpr
          intro w haw hvw
          rcases hreach with ⟨u, hbu, huv⟩
          exact hno ⟨u, w, hbu, haw, huv, hvw⟩
        · right
          apply hx0.mpr
          intro u hbu huv
          exact hreach ⟨u, hbu, huv⟩
    exact ⟨hdrop, hdrop_nn, hzero_iff, hwalk_iff⟩
  · -- (3)–(5) Exact 2-cut drop, synergy formulas, universal submodularity & additivity
    intro S v₁ v₂ hv₁ hv₂ hne
    dsimp only
    let u₁ : ↥(Sᶜ) := ⟨v₁, Finset.mem_compl.mpr hv₁⟩
    let u₂ : ↥(Sᶜ) := ⟨v₂, Finset.mem_compl.mpr hv₂⟩
    let hv₂₁ : v₂ ∉ insert v₁ S := not_mem_insert_of_ne_right hv₂ hne
    let hv₁₂ : v₁ ∉ insert v₂ S := not_mem_insert_of_ne_left hv₁ hne
    let u₂' : ↥((insert v₁ S)ᶜ) := ⟨v₂, Finset.mem_compl.mpr hv₂₁⟩
    let u₁' : ↥((insert v₂ S)ᶜ) := ⟨v₁, Finset.mem_compl.mpr hv₁₂⟩
    let G := (truncatedOperator γ W S)⁻¹
    let G₁ := (truncatedOperator γ W (insert v₁ S))⁻¹
    let D := G u₁ u₁ * G u₂ u₂ - G u₁ u₂ * G u₂ u₁
    let h₁ := truncatedDualSens γ W a S u₁
    let h₂ := truncatedDualSens γ W a S u₂
    let x₁ := truncatedSteadyState γ W b S u₁
    let x₂ := truncatedSteadyState γ W b S u₂
    let x₂_S₁ := truncatedSteadyState γ W b (insert v₁ S) u₂'
    let x₁_S₂ := truncatedSteadyState γ W b (insert v₂ S) u₁'
    let h₁_S₂ := truncatedDualSens γ W a (insert v₂ S) u₁'
    let h₂_S₁ := truncatedDualSens γ W a (insert v₁ S) u₂'
    rcases truncatedOperator_inv_pos_props (γ := γ) (W := W) (S := S) hγ hW_off hW_col with
      ⟨_, hG_nn, hdiag⟩
    rcases truncatedOperator_inv_pos_props (γ := γ) (W := W) (S := insert v₁ S)
      hγ hW_off hW_col with ⟨_, _, hdiag₁⟩
    have hG₁₁_pos : 0 < G u₁ u₁ := lt_of_lt_of_le (hdiag u₁).1 (hdiag u₁).2
    have hG₂₂_pos : 0 < G u₂ u₂ := lt_of_lt_of_le (hdiag u₂).1 (hdiag u₂).2
    have hG₁_22_pos : 0 < G₁ u₂' u₂' := lt_of_lt_of_le (hdiag₁ u₂').1 (hdiag₁ u₂').2
    have hG₁₁_ne : G u₁ u₁ ≠ 0 := ne_of_gt hG₁₁_pos
    have hG₂₂_ne : G u₂ u₂ ≠ 0 := ne_of_gt hG₂₂_pos
    rcases truncated_two_cut_updates (γ := γ) (W := W) (b := b) (a := a)
      hγ hW_off hW_col hv₁ hv₂ hne with ⟨hdet, hx₂_S₁, hh₂_S₁⟩
    rcases truncated_two_cut_updates (γ := γ) (W := W) (b := b) (a := a)
      hγ hW_off hW_col hv₂ hv₁ hne.symm with ⟨_, hx₁_S₂, hh₁_S₂⟩
    change G₁ u₂' u₂' = (G u₁ u₁ * G u₂ u₂ - G u₁ u₂ * G u₂ u₁) / G u₁ u₁ at hdet
    change x₂_S₁ = x₂ - (G u₂ u₁ / G u₁ u₁) * x₁ at hx₂_S₁
    change h₂_S₁ = h₂ - (G u₁ u₂ / G u₁ u₁) * h₁ at hh₂_S₁
    change x₁_S₂ = x₁ - (G u₁ u₂ / G u₂ u₂) * x₂ at hx₁_S₂
    change h₁_S₂ = h₁ - (G u₂ u₁ / G u₂ u₂) * h₂ at hh₁_S₂
    have hD_pos : 0 < D := by
      have hD_eq : D = G₁ u₂' u₂' * G u₁ u₁ := by
        change G u₁ u₁ * G u₂ u₂ - G u₁ u₂ * G u₂ u₁ = G₁ u₂' u₂' * G u₁ u₁
        rw [hdet, div_mul_cancel₀ _ hG₁₁_ne]
      rw [hD_eq]
      exact mul_pos hG₁_22_pos hG₁₁_pos
    have hD_ne : D ≠ 0 := ne_of_gt hD_pos
    have hdrop₁ : truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ S) =
        (h₁ * x₁) / G u₁ u₁ :=
      (truncatedOperator_rank1_insert (γ := γ) (W := W) (b := b) (a := a)
        hγ hW_off hW_col hv₁).2
    have hdrop₂ : truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₂ S) =
        (h₂ * x₂) / G u₂ u₂ :=
      (truncatedOperator_rank1_insert (γ := γ) (W := W) (b := b) (a := a)
        hγ hW_off hW_col hv₂).2
    have hdrop₁₂ :
        truncatedHorizon γ W b a (insert v₁ S) -
          truncatedHorizon γ W b a (insert v₂ (insert v₁ S)) =
        (h₂_S₁ * x₂_S₁) / G₁ u₂' u₂' :=
      (truncatedOperator_rank1_insert (γ := γ) (W := W) (b := b) (a := a)
        hγ hW_off hW_col hv₂₁).2
    have hjoint :
        truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ (insert v₂ S)) =
        (G u₂ u₂ * h₁ * x₁ + G u₁ u₁ * h₂ * x₂ - G u₁ u₂ * h₁ * x₂ - G u₂ u₁ * h₂ * x₁) / D := by
      have htel :
          truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ (insert v₂ S)) =
          (truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₁ S)) +
          (truncatedHorizon γ W b a (insert v₁ S) -
            truncatedHorizon γ W b a (insert v₂ (insert v₁ S))) := by
        rw [Finset.insert_comm v₁ v₂ S]
        ring
      rw [htel, hdrop₁, hdrop₁₂, hdet, hh₂_S₁, hx₂_S₁]
      dsimp only [D] at hD_ne ⊢
      field_simp [hG₁₁_ne, hD_ne]
      ring
    have hsyn_primal :
        twoCutSynergy γ W b a S v₁ v₂ =
        -(G u₁ u₂ * h₁ * x₂_S₁ + G u₂ u₁ * h₂ * x₁_S₂) / D := by
      have hsyn :
          twoCutSynergy γ W b a S v₁ v₂ =
          (truncatedHorizon γ W b a (insert v₁ S) -
            truncatedHorizon γ W b a (insert v₂ (insert v₁ S))) -
          (truncatedHorizon γ W b a S - truncatedHorizon γ W b a (insert v₂ S)) := by
        unfold twoCutSynergy
        rw [Finset.insert_comm v₁ v₂ S]
        ring
      rw [hsyn, hdrop₁₂, hdrop₂, hdet, hh₂_S₁, hx₂_S₁, hx₁_S₂]
      dsimp only [D] at hD_ne ⊢
      field_simp [hG₁₁_ne, hG₂₂_ne, hD_ne]
      ring
    have hsyn_dual :
        twoCutSynergy γ W b a S v₁ v₂ =
        -(G u₁ u₂ * h₁_S₂ * x₂ + G u₂ u₁ * h₂_S₁ * x₁) / D := by
      rw [hsyn_primal, hx₂_S₁, hx₁_S₂, hh₁_S₂, hh₂_S₁]
      dsimp only [D] at hD_ne ⊢
      field_simp [hG₁₁_ne, hG₂₂_ne, hD_ne]
      ring
    have hh₁_nn : 0 ≤ h₁ := by
      change 0 ≤ ∑ i : ↥(Sᶜ), a i.1 * G i u₁
      exact Finset.sum_nonneg (fun i _ => mul_nonneg (ha i.1) (hG_nn i u₁))
    have hh₂_nn : 0 ≤ h₂ := by
      change 0 ≤ ∑ i : ↥(Sᶜ), a i.1 * G i u₂
      exact Finset.sum_nonneg (fun i _ => mul_nonneg (ha i.1) (hG_nn i u₂))
    have hx₂_S₁_nn : 0 ≤ x₂_S₁ :=
      (truncatedSteadyState_props (S := insert v₁ S) hγ hW_off hW_col hb).2.2.1 u₂'
    have hx₁_S₂_nn : 0 ≤ x₁_S₂ :=
      (truncatedSteadyState_props (S := insert v₂ S) hγ hW_off hW_col hb).2.2.1 u₁'
    have hT₁_nn : 0 ≤ G u₁ u₂ * h₁ * x₂_S₁ :=
      mul_nonneg (mul_nonneg (hG_nn u₁ u₂) hh₁_nn) hx₂_S₁_nn
    have hT₂_nn : 0 ≤ G u₂ u₁ * h₂ * x₁_S₂ :=
      mul_nonneg (mul_nonneg (hG_nn u₂ u₁) hh₂_nn) hx₁_S₂_nn
    have hsubmod : twoCutSynergy γ W b a S v₁ v₂ ≤ 0 := by
      rw [hsyn_primal]
      exact div_nonpos_of_nonpos_of_nonneg (by linarith) (le_of_lt hD_pos)
    have hadd_iff :
        twoCutSynergy γ W b a S v₁ v₂ = 0 ↔
        (G u₁ u₂ * h₁ * x₂_S₁ = 0 ∧ G u₂ u₁ * h₂ * x₁_S₂ = 0) := by
      rw [hsyn_primal, div_eq_zero_iff]
      constructor
      · intro h
        have hneg : -(G u₁ u₂ * h₁ * x₂_S₁ + G u₂ u₁ * h₂ * x₁_S₂) = 0 :=
          h.resolve_right hD_ne
        exact ⟨by linarith, by linarith⟩
      · rintro ⟨h1, h2⟩
        left
        linarith
    have hstrict_iff :
        twoCutSynergy γ W b a S v₁ v₂ < 0 ↔
        (0 < G u₁ u₂ * h₁ * x₂_S₁ ∨ 0 < G u₂ u₁ * h₂ * x₁_S₂) := by
      constructor
      · intro hlt
        have hnot : ¬ (G u₁ u₂ * h₁ * x₂_S₁ = 0 ∧ G u₂ u₁ * h₂ * x₁_S₂ = 0) :=
          fun h => (ne_of_lt hlt) (hadd_iff.mpr h)
        by_cases h1 : G u₁ u₂ * h₁ * x₂_S₁ = 0
        · right
          exact lt_of_le_of_ne hT₂_nn (Ne.symm (fun h2 => hnot ⟨h1, h2⟩))
        · left
          exact lt_of_le_of_ne hT₁_nn (Ne.symm h1)
      · intro hor
        have hne0 : twoCutSynergy γ W b a S v₁ v₂ ≠ 0 := by
          intro h0
          rcases hadd_iff.mp h0 with ⟨h1, h2⟩
          rcases hor with hp1 | hp2 <;> linarith
        exact lt_of_le_of_ne hsubmod hne0
    have hdecoupled :
        (¬ UntargetedReachable W S v₁ v₂ ∧ ¬ UntargetedReachable W S v₂ v₁) →
        twoCutSynergy γ W b a S v₁ v₂ = 0 := by
      rintro ⟨hn12, hn21⟩
      have hG12_0 : G u₁ u₂ = 0 :=
        (truncatedOperator_inv_eq_zero_iff (S := S) hγ hW_off hW_col u₁ u₂).mpr hn21
      have hG21_0 : G u₂ u₁ = 0 :=
        (truncatedOperator_inv_eq_zero_iff (S := S) hγ hW_off hW_col u₂ u₁).mpr hn12
      rw [hadd_iff, hG12_0, hG21_0]
      simp
    exact ⟨hD_pos, hjoint, hsyn_primal, hsyn_dual, hsubmod, hadd_iff, hstrict_iff, hdecoupled⟩

/-! ### Theorem 8: Finite-Rate Resolvent Submodularity, Shifted-Harmonic Ordering, Clearance Dissipation & Exact CME Product-Poisson Persistence -/

/-- Direct linear steady-state readout `A(r) = a^T (γ I - W + diag(r))⁻¹ b` of Eq. (1). -/
noncomputable def resolventReadout {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (b a r : ι → ℝ) : ℝ :=
  dotProduct a ((motherOperator γ W r)⁻¹ *ᵥ b)

/-- Finite-rate 2-sink linear interaction `Σ(r₁, r₂) = Δ(r₁ + r₂) - (Δ(r₁) + Δ(r₂))`
    above baseline clearance `r₀`. -/
noncomputable def finiteRateSynergy {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (b a r₀ r₁ r₂ : ι → ℝ) : ℝ :=
  (resolventReadout γ W b a r₀ - resolventReadout γ W b a (r₀ + r₁ + r₂)) -
  ((resolventReadout γ W b a r₀ - resolventReadout γ W b a (r₀ + r₁)) +
   (resolventReadout γ W b a r₀ - resolventReadout γ W b a (r₀ + r₂)))

/-- Shifted-harmonic fraction `u(H, q) = H + (1 - H) / (1 + q)` produced by applying a
    single-vertex dimensionless clearance `q = r G_{ss}` above an uncut multi-state floor `H`. -/
noncomputable def shiftedHarmonicFrac (H q : ℝ) : ℝ :=
  H + (1 - H) / (1 + q)

/-- Unnormalized product-Poisson weight `w(n) = ∏_k x_k^{n_k} / n_k!` for the `N`-state
    monomolecular Chemical Master Equation (valid for all `x_k ≥ 0`, including `x_k = 0`). -/
noncomputable def poissonWeight {ι : Type*} [Fintype ι]
    (x : ι → ℝ) (n : ι → ℕ) : ℝ :=
  ∏ k : ι, (x k ^ n k / (Nat.factorial (n k) : ℝ))

/-- Normalized product-Poisson steady-state probability distribution
    `P(n) = exp(-∑_k x_k) * ∏_k (x_k^{n_k} / n_k!)`. -/
noncomputable def poissonProb {ι : Type*} [Fintype ι]
    (x : ι → ℝ) (n : ι → ℕ) : ℝ :=
  Real.exp (-(∑ k : ι, x k)) * poissonWeight x n

/-- Copy-number increment `n + e_i`. -/
def incState {ι : Type*} [DecidableEq ι] (n : ι → ℕ) (i : ι) : ι → ℕ :=
  Function.update n i (n i + 1)

/-- Copy-number decrement `n - e_i`. -/
def decState {ι : Type*} [DecidableEq ι] (n : ι → ℕ) (i : ι) : ι → ℕ :=
  Function.update n i (n i - 1)

/-- Copy-number transition precursor `n + e_j - e_i` (jumping `j → i` arrives at `n`). -/
def hopState {ι : Type*} [DecidableEq ι] (n : ι → ℕ) (j i : ι) : ι → ℕ :=
  Function.update (Function.update n j (n j + 1)) i (n i - 1)

/-- Exact monomolecular Chemical Master Equation generator `(ℒ_CME w)(n)` for the
    open `N`-state reaction network `(γ, W, r, b)` of Eq. (1). -/
noncomputable def cmeOp {ι : Type*} [Fintype ι] [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (r b : ι → ℝ) (w : (ι → ℕ) → ℝ) (n : ι → ℕ) : ℝ :=
  (∑ i : ι, b i * ((if 1 ≤ n i then w (decState n i) else 0) - w n)) +
  (∑ i : ι, (γ + r i) * (((n i + 1 : ℕ) : ℝ) * w (incState n i) - (n i : ℝ) * w n)) +
  (∑ i : ι, ∑ j ∈ Finset.univ.erase i,
    W i j * ((if 1 ≤ n i then ((n j + 1 : ℕ) : ℝ) * w (hopState n j i) else 0) -
             (n j : ℝ) * w n))

private lemma motherOperator_inv_nonneg
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {r : ι → ℝ}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hr : ∀ j, 0 ≤ r j) :
    IsUnit (motherOperator γ W r).det ∧
    (∀ i j : ι, 0 ≤ (motherOperator γ W r)⁻¹ i j) ∧
    (∀ s : ι,
      0 < 1 / (γ - W s s + r s) ∧
      1 / (γ - W s s + r s) ≤ (motherOperator γ W r)⁻¹ s s) := by
  have hw := open_system_matrix_resolvent_wellposed hγ hW_off hW_col hr
  have hUnit : IsUnit (motherOperator γ W r) := hw.2.1
  have hDet : IsUnit (motherOperator γ W r).det := (Matrix.isUnit_iff_isUnit_det _).mp hUnit
  have hPos := hw.2.2.2.2.1
  have hcol : ∀ j : ι, (motherOperator γ W r)⁻¹ *ᵥ basisVec j = fun i => (motherOperator γ W r)⁻¹ i j := by
    intro j
    funext i
    simp only [Matrix.mulVec, dotProduct, basisVec]
    have hterm : ∀ k : ι,
        (motherOperator γ W r)⁻¹ i k * (if k = j then (1 : ℝ) else 0) =
        if k = j then (motherOperator γ W r)⁻¹ i j else 0 := by
      intro k; split_ifs with h <;> simp [h]
    simp_rw [hterm, Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  have hInv_nn : ∀ i j : ι, 0 ≤ (motherOperator γ W r)⁻¹ i j := by
    intro i j
    have heq : (motherOperator γ W r) *ᵥ ((motherOperator γ W r)⁻¹ *ᵥ basisVec j) = basisVec j := by
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ hDet, Matrix.one_mulVec]
    have hnn := hPos (basisVec j) ((motherOperator γ W r)⁻¹ *ᵥ basisVec j) (basisVec_nonneg j) heq i
    rwa [hcol j] at hnn
  have hDiag : ∀ s : ι,
      0 < 1 / (γ - W s s + r s) ∧
      1 / (γ - W s s + r s) ≤ (motherOperator γ W r)⁻¹ s s := by
    intro s
    have hden_pos : 0 < γ - W s s + r s := by
      have hex := exitRate_pos hγ hW_off hW_col s
      have hrs := hr s
      linarith
    refine ⟨div_pos one_pos hden_pos, ?_⟩
    have heq : (motherOperator γ W r) *ᵥ ((motherOperator γ W r)⁻¹ *ᵥ basisVec s) = basisVec s := by
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ hDet, Matrix.one_mulVec]
    have hrow := congrFun heq s
    rw [hcol s] at hrow
    simp only [Matrix.mulVec, dotProduct, basisVec, if_true] at hrow
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ s)] at hrow
    have hdiag_eq : motherOperator γ W r s s = γ - W s s + r s := motherOperator_diag γ W r s
    have hoff_nonpos : ∑ j ∈ Finset.univ.erase s, motherOperator γ W r s j * (motherOperator γ W r)⁻¹ j s ≤ 0 := by
      apply Finset.sum_nonpos
      intro j hj
      have hne : s ≠ j := (Finset.ne_of_mem_erase hj).symm
      rw [motherOperator_off_diag γ W r hne]
      have hW_nn : 0 ≤ W s j := hW_off s j hne
      have hG_nn : 0 ≤ (motherOperator γ W r)⁻¹ j s := hInv_nn j s
      nlinarith
    rw [hdiag_eq] at hrow
    have hge1 : 1 ≤ (γ - W s s + r s) * (motherOperator γ W r)⁻¹ s s := by linarith
    exact (div_le_iff₀ hden_pos).mpr (by linarith)
  exact ⟨hDet, hInv_nn, hDiag⟩

private lemma matrix_mul_nonneg {ι : Type*} [Fintype ι]
    {A B : Matrix ι ι ℝ} (hA : ∀ i j, 0 ≤ A i j) (hB : ∀ i j, 0 ≤ B i j) :
    ∀ i j, 0 ≤ (A * B) i j := by
  intro i j
  simp only [Matrix.mul_apply]
  exact Finset.sum_nonneg (fun k _ => mul_nonneg (hA i k) (hB k j))

private lemma diagonal_nonneg {ι : Type*} [DecidableEq ι]
    {r : ι → ℝ} (hr : ∀ j, 0 ≤ r j) :
    ∀ i j, 0 ≤ Matrix.diagonal r i j := by
  intro i j
  by_cases h : i = j
  · subst h; simp [hr i]
  · simp [Matrix.diagonal_apply_ne _ h]

private lemma motherOperator_add_diag {ι : Type*} [DecidableEq ι]
    (γ : ℝ) (W : Matrix ι ι ℝ) (r₁ r₂ : ι → ℝ) :
    motherOperator γ W (r₁ + r₂) = motherOperator γ W r₁ + Matrix.diagonal r₂ := by
  ext i j
  by_cases h : i = j
  · subst h; simp [motherOperator, Pi.add_apply]; ring
  · simp [motherOperator, Matrix.one_apply_ne h, Matrix.diagonal_apply_ne _ h]

private lemma resolvent_diff_identity {ι : Type*} [Fintype ι] [DecidableEq ι]
    {M₀ M₁ D : Matrix ι ι ℝ}
    (h0 : IsUnit M₀.det) (h1 : IsUnit M₁.det)
    (hdiff : M₁ = M₀ + D) :
    M₀⁻¹ - M₁⁻¹ = M₀⁻¹ * D * M₁⁻¹ := by
  have hstep : M₀⁻¹ * (M₁ - M₀) * M₁⁻¹ = M₀⁻¹ - M₁⁻¹ := by
    rw [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc,
        Matrix.mul_nonsing_inv M₁ h1, Matrix.mul_one,
        Matrix.nonsing_inv_mul M₀ h0, Matrix.one_mul]
  rw [← hstep, hdiff, add_sub_cancel_left]

private lemma sherman_morrison_single_vertex
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {M₀ : Matrix ι ι ℝ} {s : ι} {r : ℝ}
    (h0 : IsUnit M₀.det)
    (hden : 1 + r * M₀⁻¹ s s ≠ 0) :
    let G₀ := M₀⁻¹
    let R_s : Matrix ι ι ℝ := Matrix.diagonal (fun j => if j = s then r else 0)
    let K : Matrix ι ι ℝ := Matrix.of (fun i j => G₀ i j - (r / (1 + r * G₀ s s)) * (G₀ i s * G₀ s j))
    (M₀ + R_s) * K = 1 := by
  intro G₀ R_s K
  have hMG : M₀ * G₀ = 1 := Matrix.mul_nonsing_inv M₀ h0
  ext i j
  simp only [Matrix.mul_apply, Matrix.add_apply, Matrix.of_apply, K, R_s]
  have h1 :
      ∑ k : ι, (M₀ i k + Matrix.diagonal (fun l => if l = s then r else 0) i k) *
        (G₀ k j - r / (1 + r * G₀ s s) * (G₀ k s * G₀ s j)) =
      (∑ k : ι, M₀ i k * G₀ k j) -
      (r / (1 + r * G₀ s s)) * (∑ k : ι, M₀ i k * G₀ k s) * G₀ s j +
      (if i = s then r * (G₀ s j - r / (1 + r * G₀ s s) * (G₀ s s * G₀ s j)) else 0) := by
    have hsplit : ∀ k : ι,
        (M₀ i k + Matrix.diagonal (fun l => if l = s then r else 0) i k) *
          (G₀ k j - r / (1 + r * G₀ s s) * (G₀ k s * G₀ s j)) =
        (M₀ i k * G₀ k j - (r / (1 + r * G₀ s s)) * (M₀ i k * G₀ k s) * G₀ s j) +
        Matrix.diagonal (fun l => if l = s then r else 0) i k *
          (G₀ k j - r / (1 + r * G₀ s s) * (G₀ k s * G₀ s j)) := by
      intro k; ring
    simp_rw [hsplit, Finset.sum_add_distrib, Finset.sum_sub_distrib]
    have hmid :
        ∑ k : ι, r / (1 + r * G₀ s s) * (M₀ i k * G₀ k s) * G₀ s j =
        r / (1 + r * G₀ s s) * (∑ k : ι, M₀ i k * G₀ k s) * G₀ s j := by
      rw [← Finset.sum_mul, ← Finset.mul_sum]
    have hdiag_sum :
        ∑ k : ι, Matrix.diagonal (fun l => if l = s then r else 0) i k *
          (G₀ k j - r / (1 + r * G₀ s s) * (G₀ k s * G₀ s j)) =
        if i = s then r * (G₀ s j - r / (1 + r * G₀ s s) * (G₀ s s * G₀ s j)) else 0 := by
      have hterm : ∀ k : ι,
          Matrix.diagonal (fun l => if l = s then r else 0) i k *
            (G₀ k j - r / (1 + r * G₀ s s) * (G₀ k s * G₀ s j)) =
          if k = i then
            (if i = s then r * (G₀ s j - r / (1 + r * G₀ s s) * (G₀ s s * G₀ s j)) else 0)
          else 0 := by
        intro k
        by_cases hki : k = i
        · subst hki
          by_cases his : k = s
          · subst his; simp
          · simp [his]
        · have hik : i ≠ k := Ne.symm hki
          simp [hki, Matrix.diagonal_apply_ne _ hik]
      simp_rw [hterm, Finset.sum_ite_eq', Finset.mem_univ, ite_true]
    rw [hmid, hdiag_sum]
  rw [h1]
  have hMG_ij : ∑ k : ι, M₀ i k * G₀ k j = (1 : Matrix ι ι ℝ) i j := by
    have := congrFun (congrFun hMG i) j
    simpa [Matrix.mul_apply] using this
  have hMG_is : ∑ k : ι, M₀ i k * G₀ k s = (1 : Matrix ι ι ℝ) i s := by
    have := congrFun (congrFun hMG i) s
    simpa [Matrix.mul_apply] using this
  rw [hMG_ij, hMG_is]
  by_cases his : i = s
  · subst his
    simp only [Matrix.one_apply_eq, if_true]
    field_simp [hden]
    ring
  · simp [Matrix.one_apply_ne his, his]

private lemma poissonWeight_inc {ι : Type*} [Fintype ι] [DecidableEq ι]
    (x : ι → ℝ) (n : ι → ℕ) (i : ι) :
    ((n i + 1 : ℕ) : ℝ) * poissonWeight x (incState n i) = x i * poissonWeight x n := by
  unfold poissonWeight incState
  rw [← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ i),
      ← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ i)]
  have hrest :
      ∏ k ∈ Finset.univ.erase i,
        (x k ^ Function.update n i (n i + 1) k / (Nat.factorial (Function.update n i (n i + 1) k) : ℝ)) =
      ∏ k ∈ Finset.univ.erase i, (x k ^ n k / (Nat.factorial (n k) : ℝ)) := by
    apply Finset.prod_congr rfl
    intro k hk
    rw [Function.update_of_ne (Finset.ne_of_mem_erase hk)]
  rw [hrest, Function.update_self]
  have hfac : ((Nat.factorial (n i + 1) : ℕ) : ℝ) = ((n i + 1 : ℕ) : ℝ) * (Nat.factorial (n i) : ℝ) := by
    rw [Nat.factorial_succ, Nat.cast_mul]
  have hpos : ((n i + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  rw [hfac, pow_succ]
  field_simp [hpos]
  ring

private lemma poissonWeight_dec {ι : Type*} [Fintype ι] [DecidableEq ι]
    (x : ι → ℝ) (n : ι → ℕ) (i : ι) (hni : 1 ≤ n i) :
    x i * poissonWeight x (decState n i) = (n i : ℝ) * poissonWeight x n := by
  have hinc : incState (decState n i) i = n := by
    funext k
    by_cases h : k = i
    · subst h
      simp only [incState, decState, Function.update_self]
      omega
    · simp [incState, decState, Function.update_of_ne h]
  have hstep := poissonWeight_inc x (decState n i) i
  rw [hinc] at hstep
  have hval : decState n i i + 1 = n i := by
    simp only [decState, Function.update_self]; omega
  rw [hval] at hstep
  exact hstep.symm

private lemma poissonWeight_hop {ι : Type*} [Fintype ι] [DecidableEq ι]
    (x : ι → ℝ) (n : ι → ℕ) {i j : ι} (hne : j ≠ i) :
    ((n j + 1 : ℕ) : ℝ) * poissonWeight x (hopState n j i) =
      x j * poissonWeight x (decState n i) := by
  have hcomm : hopState n j i = incState (decState n i) j := by
    funext k
    by_cases hki : k = i
    · subst hki
      simp [hopState, incState, decState, Function.update_self, Function.update_of_ne hne.symm]
    · by_cases hkj : k = j
      · subst hkj
        simp [hopState, incState, decState, Function.update_self, Function.update_of_ne hne]
      · simp [hopState, incState, decState, Function.update_of_ne hki, Function.update_of_ne hkj]
  rw [hcomm]
  have hval : decState n i j = n j := by
    simp [decState, Function.update_of_ne hne]
  have hstep := poissonWeight_inc x (decState n i) j
  simpa only [hval] using hstep

private lemma harmonic_comb_eq {u₁ u₂ : ℝ}
    (hu₁ : 0 < u₁) (hu₂ : 0 < u₂) :
    1 / (1 / u₁ + 1 / u₂ - 1) = u₁ * u₂ / (u₁ + u₂ - u₁ * u₂) := by
  have hsum : 1 / u₁ + 1 / u₂ - 1 = (u₁ + u₂ - u₁ * u₂) / (u₁ * u₂) := by
    field_simp [ne_of_gt hu₁, ne_of_gt hu₂]
    ring
  rw [hsum, one_div_div]

private lemma shifted_harmonic_four_step_chain
    {H q₁ q₂ : ℝ} (hH0 : 0 ≤ H) (hH1 : H < 1) (hq₁ : 0 < q₁) (hq₂ : 0 < q₂) :
    let u₁ := shiftedHarmonicFrac H q₁
    let u₂ := shiftedHarmonicFrac H q₂
    let u₁₂ := shiftedHarmonicFrac H (q₁ + q₂)
    let u_harm := 1 / (1 / u₁ + 1 / u₂ - 1)
    u₁ + u₂ - 1 < u₁ * u₂ ∧
    u₁ * u₂ < u_harm ∧
    u_harm ≤ u₁₂ ∧
    (u_harm < u₁₂ ↔ 0 < H) ∧
    (u_harm = u₁₂ ↔ H = 0) ∧
    u₁₂ < min u₁ u₂ := by
  dsimp only [shiftedHarmonicFrac]
  have h1mH : 0 < 1 - H := by linarith
  have h1q1 : 0 < 1 + q₁ := by linarith
  have h1q2 : 0 < 1 + q₂ := by linarith
  have h1q12 : 0 < 1 + (q₁ + q₂) := by linarith
  set u₁ := H + (1 - H) / (1 + q₁)
  set u₂ := H + (1 - H) / (1 + q₂)
  set u₁₂ := H + (1 - H) / (1 + (q₁ + q₂))
  have hu₁_eq : u₁ = (1 + H * q₁) / (1 + q₁) := by
    dsimp only [u₁]; field_simp [ne_of_gt h1q1]; ring
  have hu₂_eq : u₂ = (1 + H * q₂) / (1 + q₂) := by
    dsimp only [u₂]; field_simp [ne_of_gt h1q2]; ring
  have hu₁₂_eq : u₁₂ = (1 + H * (q₁ + q₂)) / (1 + q₁ + q₂) := by
    dsimp only [u₁₂]; field_simp [ne_of_gt h1q12]; ring
  have hu₁_pos : 0 < u₁ := by rw [hu₁_eq]; positivity
  have hu₂_pos : 0 < u₂ := by rw [hu₂_eq]; positivity
  have hu₁_lt1 : u₁ < 1 := by rw [hu₁_eq, div_lt_one h1q1]; nlinarith
  have hu₂_lt1 : u₂ < 1 := by rw [hu₂_eq, div_lt_one h1q2]; nlinarith
  have hden_h : 0 < u₁ + u₂ - u₁ * u₂ := by nlinarith
  have hD0_pos : 0 < 1 + q₁ + q₂ + H * (2 - H) * q₁ * q₂ := by
    have h2mH : 0 < 2 - H := by linarith
    positivity
  have hrew : 1 / (1 / u₁ + 1 / u₂ - 1) = u₁ * u₂ / (u₁ + u₂ - u₁ * u₂) :=
    harmonic_comb_eq hu₁_pos hu₂_pos
  have hharm_eq :
      1 / (1 / u₁ + 1 / u₂ - 1) =
      (1 + H * q₁) * (1 + H * q₂) / (1 + q₁ + q₂ + H * (2 - H) * q₁ * q₂) := by
    rw [hrew, hu₁_eq, hu₂_eq]
    have hprod : ((1 + H * q₁) / (1 + q₁)) * ((1 + H * q₂) / (1 + q₂)) =
        ((1 + H * q₁) * (1 + H * q₂)) / ((1 + q₁) * (1 + q₂)) :=
      div_mul_div_comm (1 + H * q₁) (1 + q₁) (1 + H * q₂) (1 + q₂)
    have hden_eq :
        (1 + H * q₁) / (1 + q₁) + (1 + H * q₂) / (1 + q₂) -
          (1 + H * q₁) / (1 + q₁) * ((1 + H * q₂) / (1 + q₂)) =
        (1 + q₁ + q₂ + H * (2 - H) * q₁ * q₂) / ((1 + q₁) * (1 + q₂)) := by
      field_simp [ne_of_gt h1q1, ne_of_gt h1q2]
      ring
    rw [hden_eq, hprod, div_div_div_cancel_right₀ (ne_of_gt (mul_pos h1q1 h1q2))]
  have hstep1 : u₁ + u₂ - 1 < u₁ * u₂ := by
    have hprod : 0 < (1 - u₁) * (1 - u₂) := mul_pos (by linarith) (by linarith)
    nlinarith
  have hstep2 : u₁ * u₂ < 1 / (1 / u₁ + 1 / u₂ - 1) := by
    rw [hrew, lt_div_iff₀ hden_h]
    have hgap : u₁ + u₂ - u₁ * u₂ < 1 := by nlinarith
    nlinarith [mul_pos hu₁_pos hu₂_pos]
  have hgap_eq :
      u₁₂ - 1 / (1 / u₁ + 1 / u₂ - 1) =
      H * (1 - H) * q₁ * q₂ * (2 + H * (q₁ + q₂)) /
        ((1 + q₁ + q₂) * (1 + q₁ + q₂ + H * (2 - H) * q₁ * q₂)) := by
    rw [hu₁₂_eq, hharm_eq]
    field_simp [ne_of_gt (show 0 < 1 + q₁ + q₂ by linarith), ne_of_gt hD0_pos]
    ring
  have hden_gap_pos : 0 < (1 + q₁ + q₂) * (1 + q₁ + q₂ + H * (2 - H) * q₁ * q₂) :=
    mul_pos (by linarith) hD0_pos
  have hfac_pos : 0 < (1 - H) * q₁ * q₂ * (2 + H * (q₁ + q₂)) := by positivity
  have hnum_eq : H * (1 - H) * q₁ * q₂ * (2 + H * (q₁ + q₂)) =
      H * ((1 - H) * q₁ * q₂ * (2 + H * (q₁ + q₂))) := by ring
  have hstep3_le : 1 / (1 / u₁ + 1 / u₂ - 1) ≤ u₁₂ := by
    have hnn : 0 ≤ u₁₂ - 1 / (1 / u₁ + 1 / u₂ - 1) := by
      rw [hgap_eq, hnum_eq]
      exact div_nonneg (mul_nonneg hH0 (le_of_lt hfac_pos)) (le_of_lt hden_gap_pos)
    linarith
  have hstep3_lt : 1 / (1 / u₁ + 1 / u₂ - 1) < u₁₂ ↔ 0 < H := by
    constructor
    · intro hlt
      have hpos : 0 < u₁₂ - 1 / (1 / u₁ + 1 / u₂ - 1) := by linarith
      rw [hgap_eq, div_pos_iff_of_pos_right hden_gap_pos] at hpos
      by_contra hle
      have hH_eq : H = 0 := le_antisymm (not_lt.mp hle) hH0
      rw [hH_eq] at hpos
      simp at hpos
    · intro hH_pos
      have hpos : 0 < u₁₂ - 1 / (1 / u₁ + 1 / u₂ - 1) := by
        rw [hgap_eq, hnum_eq]
        exact div_pos (mul_pos hH_pos hfac_pos) hden_gap_pos
      linarith
  have hstep3_eq : 1 / (1 / u₁ + 1 / u₂ - 1) = u₁₂ ↔ H = 0 := by
    constructor
    · intro heq
      have hz : u₁₂ - 1 / (1 / u₁ + 1 / u₂ - 1) = 0 := by linarith
      rw [hgap_eq, hnum_eq, div_eq_zero_iff] at hz
      have hnum : H * ((1 - H) * q₁ * q₂ * (2 + H * (q₁ + q₂))) = 0 :=
        hz.resolve_right (ne_of_gt hden_gap_pos)
      exact (mul_eq_zero.mp hnum).resolve_right (ne_of_gt hfac_pos)
    · intro hH_eq
      have hz : u₁₂ - 1 / (1 / u₁ + 1 / u₂ - 1) = 0 := by rw [hgap_eq, hH_eq]; simp
      linarith
  have hstep4 : u₁₂ < min u₁ u₂ := by
    rw [lt_min_iff]
    constructor
    · dsimp only [u₁₂, u₁]
      have : (1 - H) / (1 + (q₁ + q₂)) < (1 - H) / (1 + q₁) :=
        div_lt_div_of_pos_left h1mH h1q1 (by linarith)
      linarith
    · dsimp only [u₁₂, u₂]
      have : (1 - H) / (1 + (q₁ + q₂)) < (1 - H) / (1 + q₂) :=
        div_lt_div_of_pos_left h1mH h1q2 (by linarith)
      linarith
  exact ⟨hstep1, hstep2, hstep3_le, hstep3_lt, hstep3_eq, hstep4⟩

/-- **Theorem 8 (Finite-Rate `N`-State Resolvent 2-Sink Subadditivity, Shifted-Harmonic
Ordering Chain, Mass-Balance Clearance Dissipation Bounds, and Exact `N`-State Monomolecular
CME Product-Poisson Persistence Law)**.
Under the exact fixed-`W` open-system Eq. (1) hypotheses (`γ > 0`, column-conservative
Markov generator `W`, nonnegative synthesis `b ≥ 0`, and nonnegative linear readout `a ≥ 0`):
  (1) **Exact Finite-Rate `N`-State 2-Sink Resolvent Identity, Subadditivity & Convexity**:
      For ANY baseline clearance `r₀ ≥ 0` and ANY two finite nonnegative sinks `r₁, r₂ ≥ 0`,
        `G₀ - G₁ - G₂ + G₁₂ = G₀ (R₁ G₁ R₂ + R₂ G₂ R₁) G₁₂ ≥ 0` entrywise,
        `Σ(r₁, r₂) = - (a ᵥ* G₀) ⬝ᵥ ((R₁ G₁ R₂ + R₂ G₂ R₁) *ᵥ (G₁₂ *ᵥ b)) ≤ 0`,
      and `A(r)` is midpoint-convex (`2 A(r₀ + r₁) ≤ A(r₀) + A(r₀ + 2 r₁)`).
  (2) **Exact `N`-State Single-Vertex Sherman-Morrison Law & Four-Step Ordering Chain**:
      Applying scalar rate `r ≥ 0` on vertex `s` yields
        `A(r₀ + r e_s) = A(r₀) - (r / (1 + r G₀_{ss})) h_s x_s`,
      and combining two parallel sinks `q₁, q₂ > 0` on a single targeted vertex with uncut
      fractional floor `H ∈ [0, 1)` obeys the universal four-step chain:
        `u₁ + u₂ - 1 < u₁ u₂ < (u₁⁻¹ + u₂⁻¹ - 1)⁻¹ ≤ u₁₂(H) < min(u₁, u₂)`,
      with `(u₁⁻¹ + u₂⁻¹ - 1)⁻¹ < u₁₂(H) ↔ 0 < H` (explaining why Bliss independence
      systematically under-predicts independent parallel clearance sinks and why positive
      saturating residuals diagnose a hidden uncut subpool `H > 0`).
  (3) **Exact Mass-Balance Clearance Current & Minimum Active-Birth Drive Bound**:
      `J_clear = ∑ r_j x_j = (∑ b_i) - γ ∑ x_j` (pool suppression to `≤ ε (∑ b_i / γ)` forces
      `J_clear ≥ (1 - ε) ∑ b_i` for every `W`), and driving an active synthesis vertex
      `b_u > 0` to `x_u ≤ ε (b_u / γ)` requires `r_u ≥ γ (1/ε - 1) - (-W_{uu})`.
  (4) **Exact `N`-State Monomolecular CME Product-Poisson Steady State & Extinction Law**:
      Whenever `M x = b`, `cmeOp γ W r b (poissonProb x) n = 0` holds identically for EVERY
      copy-number state `n : ι → ℕ`; for any active subset `𝒜 : Finset ι` (indicator readout
      `a_i = 1_{i ∈ 𝒜}`), the zero-copy probability is `∏_{i ∈ 𝒜} exp(-x_i) = exp(-A)` and
      the stochastic persistence probability `1 - exp(-A(c))` obeys
      `1 - exp(-H^∞(S)) ≤ 1 - exp(-A(c)) → 1 - exp(-H^∞(S))` as `c → ∞`, vanishing iff `S`
      is a directed `supp(b) → 𝒜` vertex cut. -/
theorem finite_rate_resolvent_dissipation_and_poisson_cme
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    {γ : ℝ} {W : Matrix ι ι ℝ} {b a : ι → ℝ}
    (hγ : 0 < γ)
    (hW_off : ∀ i j, i ≠ j → 0 ≤ W i j)
    (hW_col : ∀ j, ∑ i, W i j = 0)
    (hb : ∀ i, 0 ≤ b i)
    (ha : ∀ i, 0 ≤ a i) :
    -- (1) Exact finite-rate N-state 2-sink resolvent identity, universal subadditivity & convexity
    (∀ (r₀ r₁ r₂ : ι → ℝ),
      (∀ j, 0 ≤ r₀ j) → (∀ j, 0 ≤ r₁ j) → (∀ j, 0 ≤ r₂ j) →
      let G₀ := (motherOperator γ W r₀)⁻¹
      let G₁ := (motherOperator γ W (r₀ + r₁))⁻¹
      let G₂ := (motherOperator γ W (r₀ + r₂))⁻¹
      let G₁₂ := (motherOperator γ W (r₀ + r₁ + r₂))⁻¹
      let R₁ := Matrix.diagonal r₁
      let R₂ := Matrix.diagonal r₂
      (G₀ - G₁ = G₀ * R₁ * G₁) ∧
      (∀ i j, 0 ≤ (G₀ - G₁) i j) ∧
      (G₀ - G₁ - G₂ + G₁₂ = G₀ * (R₁ * G₁ * R₂ + R₂ * G₂ * R₁) * G₁₂) ∧
      (∀ i j, 0 ≤ (G₀ - G₁ - G₂ + G₁₂) i j) ∧
      (finiteRateSynergy γ W b a r₀ r₁ r₂ =
        -dotProduct (a ᵥ* G₀) ((R₁ * G₁ * R₂ + R₂ * G₂ * R₁) *ᵥ (G₁₂ *ᵥ b))) ∧
      (finiteRateSynergy γ W b a r₀ r₁ r₂ ≤ 0) ∧
      (2 * resolventReadout γ W b a (r₀ + r₁) ≤
        resolventReadout γ W b a r₀ + resolventReadout γ W b a (r₀ + r₁ + r₁))) ∧
    -- (2a) Exact N-state single-vertex finite-rate Sherman-Morrison hyperbolic law
    (∀ (r₀ : ι → ℝ) (s : ι) (r : ℝ),
      (∀ j, 0 ≤ r₀ j) → 0 ≤ r →
      let G₀ := (motherOperator γ W r₀)⁻¹
      let rs : ι → ℝ := fun j => if j = s then r else 0
      0 < 1 + r * G₀ s s ∧
      resolventReadout γ W b a (r₀ + rs) =
        resolventReadout γ W b a r₀ -
          (r / (1 + r * G₀ s s)) * ((a ᵥ* G₀) s * (G₀ *ᵥ b) s)) ∧
    -- (2b) Exact four-step ordering chain for parallel sinks with uncut floor H ∈ [0, 1)
    (∀ (H q₁ q₂ : ℝ),
      0 ≤ H → H < 1 → 0 < q₁ → 0 < q₂ →
      let u₁ := shiftedHarmonicFrac H q₁
      let u₂ := shiftedHarmonicFrac H q₂
      let u₁₂ := shiftedHarmonicFrac H (q₁ + q₂)
      let u_harm := 1 / (1 / u₁ + 1 / u₂ - 1)
      u₁ + u₂ - 1 < u₁ * u₂ ∧
      u₁ * u₂ < u_harm ∧
      u_harm ≤ u₁₂ ∧
      (u_harm < u₁₂ ↔ 0 < H) ∧
      (u_harm = u₁₂ ↔ H = 0) ∧
      u₁₂ < min u₁ u₂) ∧
    -- (3) Exact mass-balance clearance dissipation current & active-birth minimum drive bound
    (∀ (r x : ι → ℝ),
      (∀ j, 0 ≤ r j) → motherOperator γ W r *ᵥ x = b →
      (∑ j, r j * x j = (∑ i, b i) - γ * ∑ j, x j) ∧
      (∀ ε : ℝ, ∑ j, x j ≤ ε * ((∑ i, b i) / γ) →
        (1 - ε) * (∑ i, b i) ≤ ∑ j, r j * x j) ∧
      (∀ (u : ι) (ε : ℝ), 0 < b u → 0 < ε → x u ≤ ε * (b u / γ) →
        γ * (1 / ε - 1) - (-W u u) ≤ r u)) ∧
    -- (4) Exact N-state monomolecular CME product-Poisson stationarity & stochastic persistence law
    (∀ (r x : ι → ℝ),
      (∀ j, 0 ≤ r j) → motherOperator γ W r *ᵥ x = b →
      ∀ n : ι → ℕ, cmeOp γ W r b (poissonProb x) n = 0) ∧
    (∀ (κ : ι → ℝ) (𝒜 : Finset ι),
      (∀ j, 0 ≤ κ j) →
      let S := Finset.univ.filter (fun j => 0 < κ j)
      let a𝒜 : ι → ℝ := fun i => if i ∈ 𝒜 then 1 else 0
      let H := truncatedHorizon γ W b a𝒜 S
      let P_act : ℝ → ℝ := fun c => 1 - Real.exp (-(resolventReadout γ W b a𝒜 (fun j => c * κ j)))
      (∀ c : ℝ, 0 ≤ c →
        (∏ i ∈ 𝒜, Real.exp (-((motherOperator γ W (fun j => c * κ j))⁻¹ *ᵥ b) i)) =
          Real.exp (-(resolventReadout γ W b a𝒜 (fun j => c * κ j))) ∧
        1 - Real.exp (-H) ≤ P_act c) ∧
      Tendsto P_act atTop (𝓝 (1 - Real.exp (-H))) ∧
      (1 - Real.exp (-H) = 0 ↔ IsDirectedVertexCut W b a𝒜 S)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- (1) Exact finite-rate N-state 2-sink resolvent identity, subadditivity & convexity
    intro r₀ r₁ r₂ hr₀ hr₁ hr₂
    dsimp only
    have hr01 : ∀ j, 0 ≤ (r₀ + r₁) j := fun j => add_nonneg (hr₀ j) (hr₁ j)
    have hr02 : ∀ j, 0 ≤ (r₀ + r₂) j := fun j => add_nonneg (hr₀ j) (hr₂ j)
    have hr012 : ∀ j, 0 ≤ (r₀ + r₁ + r₂) j := fun j => add_nonneg (hr01 j) (hr₂ j)
    rcases motherOperator_inv_nonneg hγ hW_off hW_col hr₀ with ⟨hd₀, hG₀_nn, _⟩
    rcases motherOperator_inv_nonneg hγ hW_off hW_col hr01 with ⟨hd₁, hG₁_nn, _⟩
    rcases motherOperator_inv_nonneg hγ hW_off hW_col hr02 with ⟨hd₂, hG₂_nn, _⟩
    rcases motherOperator_inv_nonneg hγ hW_off hW_col hr012 with ⟨hd₁₂, hG₁₂_nn, _⟩
    set G₀ := (motherOperator γ W r₀)⁻¹
    set G₁ := (motherOperator γ W (r₀ + r₁))⁻¹
    set G₂ := (motherOperator γ W (r₀ + r₂))⁻¹
    set G₁₂ := (motherOperator γ W (r₀ + r₁ + r₂))⁻¹
    set R₁ := Matrix.diagonal r₁
    set R₂ := Matrix.diagonal r₂
    have h01 : G₀ - G₁ = G₀ * R₁ * G₁ :=
      resolvent_diff_identity hd₀ hd₁ (motherOperator_add_diag γ W r₀ r₁)
    have h02 : G₀ - G₂ = G₀ * R₂ * G₂ :=
      resolvent_diff_identity hd₀ hd₂ (motherOperator_add_diag γ W r₀ r₂)
    have h112 : G₁ - G₁₂ = G₁ * R₂ * G₁₂ :=
      resolvent_diff_identity hd₁ hd₁₂ (motherOperator_add_diag γ W (r₀ + r₁) r₂)
    have h212 : G₂ - G₁₂ = G₂ * R₁ * G₁₂ := by
      have hcomm : r₀ + r₁ + r₂ = (r₀ + r₂) + r₁ := by funext j; simp [Pi.add_apply]; ring
      have hM : motherOperator γ W (r₀ + r₁ + r₂) = motherOperator γ W (r₀ + r₂) + R₁ := by
        rw [hcomm]; exact motherOperator_add_diag γ W (r₀ + r₂) r₁
      exact resolvent_diff_identity hd₂ hd₁₂ hM
    have h012 : G₀ - G₁₂ = G₀ * (R₁ + R₂) * G₁₂ := by
      have hM : motherOperator γ W (r₀ + r₁ + r₂) = motherOperator γ W r₀ + (R₁ + R₂) := by
        rw [motherOperator_add_diag, motherOperator_add_diag, add_assoc]
      exact resolvent_diff_identity hd₀ hd₁₂ hM
    have h2sink : G₀ - G₁ - G₂ + G₁₂ = G₀ * (R₁ * G₁ * R₂ + R₂ * G₂ * R₁) * G₁₂ := by
      symm
      calc G₀ * (R₁ * G₁ * R₂ + R₂ * G₂ * R₁) * G₁₂
          = (G₀ * R₁ * G₁) * R₂ * G₁₂ + (G₀ * R₂ * G₂) * R₁ * G₁₂ := by
            simp only [Matrix.mul_add, Matrix.add_mul, Matrix.mul_assoc]
        _ = (G₀ - G₁) * R₂ * G₁₂ + (G₀ - G₂) * R₁ * G₁₂ := by rw [← h01, ← h02]
        _ = G₀ * (R₁ + R₂) * G₁₂ - G₁ * R₂ * G₁₂ - G₂ * R₁ * G₁₂ := by
            simp only [Matrix.sub_mul, Matrix.mul_add, Matrix.add_mul]
            abel
        _ = (G₀ - G₁₂) - (G₁ - G₁₂) - (G₂ - G₁₂) := by rw [← h012, ← h112, ← h212]
        _ = G₀ - G₁ - G₂ + G₁₂ := by abel
    have hR₁_nn := diagonal_nonneg hr₁
    have hR₂_nn := diagonal_nonneg hr₂
    have hdiff_nn : ∀ i j, 0 ≤ (G₀ - G₁) i j := by
      rw [h01]; exact matrix_mul_nonneg (matrix_mul_nonneg hG₀_nn hR₁_nn) hG₁_nn
    have hmid_nn : ∀ i j, 0 ≤ (R₁ * G₁ * R₂ + R₂ * G₂ * R₁) i j := by
      intro i j
      exact add_nonneg
        (matrix_mul_nonneg (matrix_mul_nonneg hR₁_nn hG₁_nn) hR₂_nn i j)
        (matrix_mul_nonneg (matrix_mul_nonneg hR₂_nn hG₂_nn) hR₁_nn i j)
    have h2sink_nn : ∀ i j, 0 ≤ (G₀ - G₁ - G₂ + G₁₂) i j := by
      rw [h2sink]; exact matrix_mul_nonneg (matrix_mul_nonneg hG₀_nn hmid_nn) hG₁₂_nn
    have hsyn_eq :
        finiteRateSynergy γ W b a r₀ r₁ r₂ =
        -dotProduct (a ᵥ* G₀) ((R₁ * G₁ * R₂ + R₂ * G₂ * R₁) *ᵥ (G₁₂ *ᵥ b)) := by
      have hlin :
          finiteRateSynergy γ W b a r₀ r₁ r₂ =
          -dotProduct a ((G₀ - G₁ - G₂ + G₁₂) *ᵥ b) := by
        unfold finiteRateSynergy resolventReadout
        simp only [Matrix.add_mulVec, Matrix.sub_mulVec, dotProduct_add, dotProduct_sub]
        ring
      rw [hlin, h2sink, Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
          Matrix.dotProduct_mulVec]
    have hsyn_le : finiteRateSynergy γ W b a r₀ r₁ r₂ ≤ 0 := by
      have hlin :
          finiteRateSynergy γ W b a r₀ r₁ r₂ =
          -dotProduct a ((G₀ - G₁ - G₂ + G₁₂) *ᵥ b) := by
        unfold finiteRateSynergy resolventReadout
        simp only [Matrix.add_mulVec, Matrix.sub_mulVec, dotProduct_add, dotProduct_sub]
        ring
      rw [hlin]
      have hquad : 0 ≤ dotProduct a ((G₀ - G₁ - G₂ + G₁₂) *ᵥ b) := by
        simp only [dotProduct, Matrix.mulVec]
        exact Finset.sum_nonneg (fun i _ =>
          mul_nonneg (ha i) (Finset.sum_nonneg (fun j _ => mul_nonneg (h2sink_nn i j) (hb j))))
      linarith
    have hconv :
        2 * resolventReadout γ W b a (r₀ + r₁) ≤
          resolventReadout γ W b a r₀ + resolventReadout γ W b a (r₀ + r₁ + r₁) := by
      have hself := h01
      have hr011 : ∀ j, 0 ≤ (r₀ + r₁ + r₁) j := fun j => add_nonneg (hr01 j) (hr₁ j)
      rcases motherOperator_inv_nonneg hγ hW_off hW_col hr011 with ⟨hd₁₁, hG₁₁_nn, _⟩
      set G₁₁ := (motherOperator γ W (r₀ + r₁ + r₁))⁻¹
      have h1_11 : G₁ - G₁₁ = G₁ * R₁ * G₁₁ :=
        resolvent_diff_identity hd₁ hd₁₁ (motherOperator_add_diag γ W (r₀ + r₁) r₁)
      have h0_11 : G₀ - G₁₁ = G₀ * (R₁ + R₁) * G₁₁ := by
        have hM : motherOperator γ W (r₀ + r₁ + r₁) = motherOperator γ W r₀ + (R₁ + R₁) := by
          rw [motherOperator_add_diag, motherOperator_add_diag, add_assoc]
        exact resolvent_diff_identity hd₀ hd₁₁ hM
      have h2self : G₀ - G₁ - G₁ + G₁₁ = G₀ * (R₁ * G₁ * R₁ + R₁ * G₁ * R₁) * G₁₁ := by
        symm
        calc G₀ * (R₁ * G₁ * R₁ + R₁ * G₁ * R₁) * G₁₁
            = (G₀ * R₁ * G₁) * R₁ * G₁₁ + (G₀ * R₁ * G₁) * R₁ * G₁₁ := by
              simp only [Matrix.mul_add, Matrix.add_mul, Matrix.mul_assoc]
          _ = (G₀ - G₁) * R₁ * G₁₁ + (G₀ - G₁) * R₁ * G₁₁ := by rw [← hself]
          _ = G₀ * (R₁ + R₁) * G₁₁ - G₁ * R₁ * G₁₁ - G₁ * R₁ * G₁₁ := by
              simp only [Matrix.sub_mul, Matrix.mul_add, Matrix.add_mul]
              abel
          _ = (G₀ - G₁₁) - (G₁ - G₁₁) - (G₁ - G₁₁) := by rw [← h0_11, ← h1_11]
          _ = G₀ - G₁ - G₁ + G₁₁ := by abel
      have hmid11_nn : ∀ i j, 0 ≤ (R₁ * G₁ * R₁ + R₁ * G₁ * R₁) i j := fun i j =>
        add_nonneg
          (matrix_mul_nonneg (matrix_mul_nonneg hR₁_nn hG₁_nn) hR₁_nn i j)
          (matrix_mul_nonneg (matrix_mul_nonneg hR₁_nn hG₁_nn) hR₁_nn i j)
      have h2self_nn : ∀ i j, 0 ≤ (G₀ - G₁ - G₁ + G₁₁) i j := by
        rw [h2self]; exact matrix_mul_nonneg (matrix_mul_nonneg hG₀_nn hmid11_nn) hG₁₁_nn
      have hquad : 0 ≤ dotProduct a ((G₀ - G₁ - G₁ + G₁₁) *ᵥ b) := by
        simp only [dotProduct, Matrix.mulVec]
        exact Finset.sum_nonneg (fun i _ =>
          mul_nonneg (ha i) (Finset.sum_nonneg (fun j _ => mul_nonneg (h2self_nn i j) (hb j))))
      unfold resolventReadout
      simp only [Matrix.add_mulVec, Matrix.sub_mulVec, dotProduct_add, dotProduct_sub] at hquad
      linarith
    exact ⟨h01, hdiff_nn, h2sink, h2sink_nn, hsyn_eq, hsyn_le, hconv⟩
  · -- (2a) Exact N-state single-vertex finite-rate Sherman-Morrison hyperbolic law
    intro r₀ s r hr₀ hr
    dsimp only
    set G₀ := (motherOperator γ W r₀)⁻¹
    set rs : ι → ℝ := fun j => if j = s then r else 0
    have hrs : ∀ j, 0 ≤ rs j := by
      intro j; dsimp only [rs]; split_ifs <;> linarith
    have hr0s : ∀ j, 0 ≤ (r₀ + rs) j := fun j => add_nonneg (hr₀ j) (hrs j)
    rcases motherOperator_inv_nonneg hγ hW_off hW_col hr₀ with ⟨hd₀, _, hdiag₀⟩
    rcases motherOperator_inv_nonneg hγ hW_off hW_col hr0s with ⟨hd_s, _, _⟩
    have hGss_pos : 0 < G₀ s s := lt_of_lt_of_le (hdiag₀ s).1 (hdiag₀ s).2
    have hden_pos : 0 < 1 + r * G₀ s s := by nlinarith
    refine ⟨hden_pos, ?_⟩
    set K : Matrix ι ι ℝ :=
      Matrix.of (fun i j => G₀ i j - (r / (1 + r * G₀ s s)) * (G₀ i s * G₀ s j))
    have hMK : motherOperator γ W (r₀ + rs) * K = 1 := by
      rw [motherOperator_add_diag]
      exact sherman_morrison_single_vertex hd₀ (ne_of_gt hden_pos)
    have hinv_eq : (motherOperator γ W (r₀ + rs))⁻¹ = K := by
      calc (motherOperator γ W (r₀ + rs))⁻¹
          = (motherOperator γ W (r₀ + rs))⁻¹ * 1 := (Matrix.mul_one _).symm
        _ = (motherOperator γ W (r₀ + rs))⁻¹ * (motherOperator γ W (r₀ + rs) * K) := by rw [hMK]
        _ = ((motherOperator γ W (r₀ + rs))⁻¹ * motherOperator γ W (r₀ + rs)) * K := by
            rw [Matrix.mul_assoc]
        _ = 1 * K := by rw [Matrix.nonsing_inv_mul _ hd_s]
        _ = K := Matrix.one_mul K
    unfold resolventReadout
    rw [hinv_eq]
    have hexpand :
        dotProduct a (K *ᵥ b) =
        dotProduct a (G₀ *ᵥ b) -
          (r / (1 + r * G₀ s s)) * ((a ᵥ* G₀) s * (G₀ *ᵥ b) s) := by
      simp only [dotProduct, Matrix.mulVec, Matrix.vecMul, Matrix.of_apply, K]
      have hinner : ∀ i : ι,
          a i * ∑ j : ι, (G₀ i j - r / (1 + r * G₀ s s) * (G₀ i s * G₀ s j)) * b j =
          a i * (∑ j : ι, G₀ i j * b j) -
          (r / (1 + r * G₀ s s)) * (a i * G₀ i s) * (∑ j : ι, G₀ s j * b j) := by
        intro i
        have hs1 :
            ∑ j : ι, (G₀ i j - r / (1 + r * G₀ s s) * (G₀ i s * G₀ s j)) * b j =
            (∑ j : ι, G₀ i j * b j) -
            (r / (1 + r * G₀ s s) * G₀ i s) * (∑ j : ι, G₀ s j * b j) := by
          rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
          apply Finset.sum_congr rfl; intro j _; ring
        rw [hs1]; ring
      simp_rw [hinner, Finset.sum_sub_distrib]
      have hfac :
          ∑ i : ι, r / (1 + r * G₀ s s) * (a i * G₀ i s) * ∑ j : ι, G₀ s j * b j =
          r / (1 + r * G₀ s s) * ((∑ i : ι, a i * G₀ i s) * ∑ j : ι, G₀ s j * b j) := by
        rw [← Finset.sum_mul, ← Finset.mul_sum, mul_assoc]
      rw [hfac]
    exact hexpand
  · -- (2b) Exact four-step ordering chain for parallel sinks with uncut floor H ∈ [0, 1)
    intro H q₁ q₂ hH0 hH1 hq₁ hq₂
    exact shifted_harmonic_four_step_chain hH0 hH1 hq₁ hq₂
  · -- (3) Exact mass-balance clearance dissipation current & active-birth minimum drive bound
    intro r x hr hx
    have hw := open_system_matrix_resolvent_wellposed hγ hW_off hW_col hr
    have hx_nn : ∀ j, 0 ≤ x j := hw.2.2.2.2.1 b x hb hx
    have hbal : ∑ j, (γ + r j) * x j = ∑ i, b i := (hw.2.2.2.2.2.1 b x hb hx).1
    have hJ : ∑ j, r j * x j = (∑ i, b i) - γ * ∑ j, x j := by
      have hsplit : ∑ j, (γ + r j) * x j = γ * (∑ j, x j) + ∑ j, r j * x j := by
        rw [Finset.mul_sum, ← Finset.sum_add_distrib]
        apply Finset.sum_congr rfl; intro j _; ring
      linarith
    refine ⟨hJ, ?_, ?_⟩
    · intro ε hpool
      have hmul : γ * ∑ j, x j ≤ ε * ∑ i, b i := by
        have h1 := (le_div_iff₀ hγ).mp (by
          calc (∑ j, x j) ≤ ε * ((∑ i, b i) / γ) := hpool
            _ = (ε * ∑ i, b i) / γ := by ring)
        linarith
      linarith
    · intro u ε hbu hε hxu
      have hrow := congrFun hx u
      simp only [Matrix.mulVec, dotProduct] at hrow
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ u)] at hrow
      rw [motherOperator_diag] at hrow
      have hoff_nonpos : ∑ j ∈ Finset.univ.erase u, motherOperator γ W r u j * x j ≤ 0 := by
        apply Finset.sum_nonpos
        intro j hj
        have hne : u ≠ j := (Finset.ne_of_mem_erase hj).symm
        rw [motherOperator_off_diag γ W r hne]
        have hW_nn := hW_off u j hne
        have hxj := hx_nn j
        nlinarith
      have hge_bu : b u ≤ (γ - W u u + r u) * x u := by linarith
      have hden_pos : 0 < γ - W u u + r u := by
        have hex := exitRate_pos hγ hW_off hW_col u
        have hru := hr u
        linarith
      have hxu_pos : 0 < x u := by
        by_contra hle
        have h0 : x u = 0 := le_antisymm (not_lt.mp hle) (hx_nn u)
        rw [h0, mul_zero] at hge_bu
        linarith
      have hmul_eps : γ * (1 / ε) * x u ≤ b u := by
        have h1 : γ * x u ≤ ε * b u := by
          have := (le_div_iff₀ hγ).mp (by
            calc x u ≤ ε * (b u / γ) := hxu
              _ = (ε * b u) / γ := by ring)
          linarith
        have h2 : γ * (1 / ε) * x u = (γ * x u) / ε := by ring
        rw [h2, div_le_iff₀ hε]
        linarith
      have hrate : γ * (1 / ε) ≤ γ - W u u + r u := by nlinarith
      linarith
  · -- (4a) Exact N-state monomolecular CME product-Poisson stationarity
    intro r x hr hx n
    have hw := open_system_matrix_resolvent_wellposed hγ hW_off hW_col hr
    have hbal : ∑ j, (γ + r j) * x j = ∑ i, b i := (hw.2.2.2.2.2.1 b x hb hx).1
    have hneg_diag : ∀ j, ∑ i ∈ Finset.univ.erase j, W i j = -W j j := by
      intro j
      have h0 := hW_col j
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j)] at h0
      linarith
    have hrow_bal : ∀ i : ι,
        b i + ∑ j ∈ Finset.univ.erase i, W i j * x j = (γ - W i i + r i) * x i := by
      intro i
      have hrow := congrFun hx i
      simp only [Matrix.mulVec, dotProduct] at hrow
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i), motherOperator_diag] at hrow
      have hoff : ∑ j ∈ Finset.univ.erase i, motherOperator γ W r i j * x j =
          -∑ j ∈ Finset.univ.erase i, W i j * x j := by
        rw [← Finset.sum_neg_distrib]
        apply Finset.sum_congr rfl
        intro j hj
        rw [motherOperator_off_diag γ W r (Finset.ne_of_mem_erase hj).symm]
        ring
      rw [hoff] at hrow
      linarith
    -- Factor out the constant normalization exp(-∑ x_k)
    have hscale :
        cmeOp γ W r b (poissonProb x) n =
        Real.exp (-(∑ k : ι, x k)) * cmeOp γ W r b (poissonWeight x) n := by
      unfold cmeOp poissonProb
      simp only [Finset.mul_sum, mul_add]
      congr 1
      · congr 1
        · apply Finset.sum_congr rfl
          intro i _
          split_ifs <;> ring
        · apply Finset.sum_congr rfl
          intro i _; ring
      · apply Finset.sum_congr rfl
        intro i _
        apply Finset.sum_congr rfl
        intro j _
        split_ifs <;> ring
    rw [hscale]
    suffices hzero : cmeOp γ W r b (poissonWeight x) n = 0 by
      rw [hzero, mul_zero]
    unfold cmeOp
    -- Simplify clearance incoming term using poissonWeight_inc
    have hclr :
        ∑ i : ι, (γ + r i) *
          (((n i + 1 : ℕ) : ℝ) * poissonWeight x (incState n i) -
           (n i : ℝ) * poissonWeight x n) =
        (∑ i : ι, (γ + r i) * x i) * poissonWeight x n -
        ∑ i : ι, (γ + r i) * (n i : ℝ) * poissonWeight x n := by
      have hterm : ∀ i : ι,
          (γ + r i) *
            (((n i + 1 : ℕ) : ℝ) * poissonWeight x (incState n i) -
             (n i : ℝ) * poissonWeight x n) =
          (γ + r i) * x i * poissonWeight x n - (γ + r i) * (n i : ℝ) * poissonWeight x n := by
        intro i
        rw [poissonWeight_inc x n i]
        ring
      simp_rw [hterm, Finset.sum_sub_distrib, ← Finset.sum_mul]
    -- Simplify synthesis term
    have hsyn :
        ∑ i : ι, b i * ((if 1 ≤ n i then poissonWeight x (decState n i) else 0) - poissonWeight x n) =
        (∑ i : ι, if 1 ≤ n i then b i * poissonWeight x (decState n i) else 0) -
        (∑ i : ι, b i) * poissonWeight x n := by
      have hterm : ∀ i : ι,
          b i * ((if 1 ≤ n i then poissonWeight x (decState n i) else 0) - poissonWeight x n) =
          (if 1 ≤ n i then b i * poissonWeight x (decState n i) else 0) - b i * poissonWeight x n := by
        intro i; split_ifs <;> ring
      simp_rw [hterm, Finset.sum_sub_distrib, ← Finset.sum_mul]
    -- Simplify internal Markov hopping terms (incoming + outgoing)
    have hhop_in :
        ∑ i : ι, ∑ j ∈ Finset.univ.erase i,
          W i j * (if 1 ≤ n i then ((n j + 1 : ℕ) : ℝ) * poissonWeight x (hopState n j i) else 0) =
        ∑ i : ι, if 1 ≤ n i then
          (∑ j ∈ Finset.univ.erase i, W i j * x j) * poissonWeight x (decState n i) else 0 := by
      apply Finset.sum_congr rfl
      intro i _
      by_cases hni : 1 ≤ n i
      · simp only [if_pos hni, Finset.sum_mul]
        apply Finset.sum_congr rfl
        intro j hj
        rw [poissonWeight_hop x n (Finset.ne_of_mem_erase hj)]
        ring
      · simp [hni]
    have hhop_out :
        ∑ i : ι, ∑ j ∈ Finset.univ.erase i, W i j * ((n j : ℝ) * poissonWeight x n) =
        ∑ j : ι, (-W j j) * (n j : ℝ) * poissonWeight x n := by
      have hswap :
          ∑ i : ι, ∑ j ∈ Finset.univ.erase i, W i j * ((n j : ℝ) * poissonWeight x n) =
          ∑ j : ι, ∑ i ∈ Finset.univ.erase j, W i j * ((n j : ℝ) * poissonWeight x n) := by
        have h1 : ∀ i : ι,
            ∑ j ∈ Finset.univ.erase i, W i j * ((n j : ℝ) * poissonWeight x n) =
            ∑ j : ι, if j = i then 0 else W i j * ((n j : ℝ) * poissonWeight x n) :=
          fun i => sum_erase_eq_sum_ite Finset.univ (Finset.mem_univ i)
            (fun j => W i j * ((n j : ℝ) * poissonWeight x n))
        have h2 : ∀ j : ι,
            ∑ i ∈ Finset.univ.erase j, W i j * ((n j : ℝ) * poissonWeight x n) =
            ∑ i : ι, if j = i then 0 else W i j * ((n j : ℝ) * poissonWeight x n) := by
          intro j
          rw [sum_erase_eq_sum_ite Finset.univ (Finset.mem_univ j)]
          apply Finset.sum_congr rfl
          intro i _
          by_cases hji : j = i
          · simp [hji]
          · have hij : i ≠ j := Ne.symm hji
            simp [hji, hij]
        simp_rw [h1, h2]
        exact Finset.sum_comm
      rw [hswap]
      apply Finset.sum_congr rfl
      intro j _
      rw [← Finset.sum_mul, hneg_diag j, mul_assoc]
    have hhop :
        ∑ i : ι, ∑ j ∈ Finset.univ.erase i,
          W i j * ((if 1 ≤ n i then ((n j + 1 : ℕ) : ℝ) * poissonWeight x (hopState n j i) else 0) -
                   (n j : ℝ) * poissonWeight x n) =
        (∑ i : ι, if 1 ≤ n i then
          (∑ j ∈ Finset.univ.erase i, W i j * x j) * poissonWeight x (decState n i) else 0) -
        ∑ i : ι, (-W i i) * (n i : ℝ) * poissonWeight x n := by
      have hsplit : ∀ i : ι,
          ∑ j ∈ Finset.univ.erase i,
            W i j * ((if 1 ≤ n i then ((n j + 1 : ℕ) : ℝ) * poissonWeight x (hopState n j i) else 0) -
                     (n j : ℝ) * poissonWeight x n) =
          (∑ j ∈ Finset.univ.erase i,
            W i j * (if 1 ≤ n i then ((n j + 1 : ℕ) : ℝ) * poissonWeight x (hopState n j i) else 0)) -
          (∑ j ∈ Finset.univ.erase i, W i j * ((n j : ℝ) * poissonWeight x n)) := by
        intro i
        rw [← Finset.sum_sub_distrib]
        apply Finset.sum_congr rfl; intro j _; ring
      simp_rw [hsplit, Finset.sum_sub_distrib]
      rw [hhop_in, hhop_out]
    -- Combine incoming synthesis + hopping at each i using row balance M x = b
    have hin_tot :
        (∑ i : ι, if 1 ≤ n i then b i * poissonWeight x (decState n i) else 0) +
        (∑ i : ι, if 1 ≤ n i then
          (∑ j ∈ Finset.univ.erase i, W i j * x j) * poissonWeight x (decState n i) else 0) =
        ∑ i : ι, (γ - W i i + r i) * (n i : ℝ) * poissonWeight x n := by
      rw [← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro i _
      by_cases hni : 1 ≤ n i
      · simp only [if_pos hni]
        have hcomb :
            b i * poissonWeight x (decState n i) +
              (∑ j ∈ Finset.univ.erase i, W i j * x j) * poissonWeight x (decState n i) =
            (b i + ∑ j ∈ Finset.univ.erase i, W i j * x j) * poissonWeight x (decState n i) := by
          ring
        rw [hcomb, hrow_bal i, mul_assoc, poissonWeight_dec x n i hni]
        ring
      · have hni0 : n i = 0 := by omega
        simp [hni, hni0]
    have hout_tot :
        (∑ i : ι, (γ + r i) * (n i : ℝ) * poissonWeight x n) +
        (∑ i : ι, (-W i i) * (n i : ℝ) * poissonWeight x n) =
        ∑ i : ι, (γ - W i i + r i) * (n i : ℝ) * poissonWeight x n := by
      rw [← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl; intro i _; ring
    rw [hsyn, hclr, hhop, hbal]
    linarith
  · -- (4b) Active-subset stochastic extinction & persistence bound
    intro κ 𝒜 hκ
    dsimp only
    set S := Finset.univ.filter (fun j => 0 < κ j)
    set a𝒜 : ι → ℝ := fun i => if i ∈ 𝒜 then 1 else 0
    have ha𝒜 : ∀ i, 0 ≤ a𝒜 i := by intro i; dsimp only [a𝒜]; split_ifs <;> norm_num
    have h6 := directed_vertex_cut_horizon_iff_and_bounds hγ hW_off hW_col hb ha𝒜 hκ
    set H := truncatedHorizon γ W b a𝒜 S
    refine ⟨?_, ?_, ?_⟩
    · intro c hc
      have hprod :
          (∏ i ∈ 𝒜, Real.exp (-((motherOperator γ W (fun j => c * κ j))⁻¹ *ᵥ b) i)) =
          Real.exp (-(resolventReadout γ W b a𝒜 (fun j => c * κ j))) := by
        rw [← Real.exp_sum]
        congr 1
        rw [Finset.sum_neg_distrib]
        congr 1
        unfold resolventReadout
        simp only [dotProduct, a𝒜]
        have hterm : ∀ i : ι,
            (if i ∈ 𝒜 then (1 : ℝ) else 0) *
              ((motherOperator γ W (fun j => c * κ j))⁻¹ *ᵥ b) i =
            if i ∈ 𝒜 then ((motherOperator γ W (fun j => c * κ j))⁻¹ *ᵥ b) i else 0 := by
          intro i; split_ifs <;> ring
        simp_rw [hterm, ← Finset.sum_filter, Finset.filter_mem_eq_inter, Finset.univ_inter]
      refine ⟨hprod, ?_⟩
      have hle : H ≤ resolventReadout γ W b a𝒜 (fun j => c * κ j) := h6.1.2.1 c hc
      have hexp_le :
          Real.exp (-(resolventReadout γ W b a𝒜 (fun j => c * κ j))) ≤ Real.exp (-H) :=
        Real.exp_le_exp.mpr (by linarith)
      linarith
    · have htend : Tendsto (fun c => resolventReadout γ W b a𝒜 (fun j => c * κ j)) atTop (𝓝 H) :=
        h6.1.2.2.2
      have hneg : Tendsto (fun c => -(resolventReadout γ W b a𝒜 (fun j => c * κ j))) atTop (𝓝 (-H)) :=
        htend.neg
      have hexp : Tendsto (fun c => Real.exp (-(resolventReadout γ W b a𝒜 (fun j => c * κ j))))
          atTop (𝓝 (Real.exp (-H))) :=
        Real.continuous_exp.continuousAt.tendsto.comp hneg
      exact tendsto_const_nhds.sub hexp
    · constructor
      · intro h0
        have heq1 : Real.exp (-H) = 1 := by linarith
        have hnegH : -H = 0 := Real.exp_injective (by rw [heq1, Real.exp_zero])
        have hH0 : H = 0 := by linarith
        exact h6.2.2.1.mp hH0
      · intro hcut
        have hH0 : H = 0 := h6.2.2.1.mpr hcut
        rw [hH0, neg_zero, Real.exp_zero, sub_self]

end OpenSystemKineticHorizon

/-! ### Kernel Axiom Audit (Theorems 0–8 + Corollary 6a) -/
#print axioms OpenSystemKineticHorizon.open_system_matrix_resolvent_wellposed
#print axioms OpenSystemKineticHorizon.open_system_resolvent_exact_horizon
#print axioms OpenSystemKineticHorizon.finite_time_horizon_flow_and_scale_monotonicity
#print axioms OpenSystemKineticHorizon.two_axis_orthogonality_and_off_on_duality
#print axioms OpenSystemKineticHorizon.matrix_dark_channel_invariance_and_pathway_horizon
#print axioms OpenSystemKineticHorizon.two_threshold_cell_fate_dichotomy_and_persister_trap
#print axioms OpenSystemKineticHorizon.directed_vertex_cut_horizon_iff_and_bounds
#print axioms OpenSystemKineticHorizon.rank1_cut_drop_and_universal_submodularity
#print axioms OpenSystemKineticHorizon.network_composition_feedback_and_sensitivity_laws
#print axioms OpenSystemKineticHorizon.finite_rate_resolvent_dissipation_and_poisson_cme

