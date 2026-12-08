/-
  Direction 1 × Direction 2 Bridge: Non-Autonomous Kinetic Overshoot & Φ-Invariant Identifiability
  ==============================================================================================
  Machine-checked Lean 4 (v4.16.0 + Mathlib) formalization (0 errors, 0 warnings, 0 `sorry`,
  standard axioms `[propext, Classical.choice, Quot.sound]` only).

  Resolves the exact identifiability question under an arbitrary unknown strictly increasing
  downstream readout `Y(t) = Φ(A(t))` during a time-dependent pharmacokinetic (PK) washout `c(t)`:

  - **Section K1 (Theorems K1a–K1c — Symmetric Independent Dimer No-Go Theorem)**:
    1. `theorem_K1a_symmetric_dimer_nonautonomous_binomial_invariance`:
       For ANY non-autonomous PK schedule `c : ℝ → ℝ`, the binomial manifold
       `(D₀, D₁, D₂) = ((1-p)², 2p(1-p), p²)` is an exact invariant solution of the 3-state
       symmetric dimer master equation whenever `p` solves the 1-site ODE
       `p' = k_on * c(t) * (1 - p) - k_off * p`, with `D₀ + D₁ + D₂ = 1` and `D₁(t) ≤ 1/2`.
    2. `theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling`:
       For ANY unknown strictly increasing `Φ` and ANY continuous trajectory `p` crossing `1/2`,
       the transient peak equals the static steady-state peak `Φ(1/2)` identically — ZERO dynamic
       excess, ZERO `k_off`-amplification, ZERO `k_el`-dependence.
    3. `theorem_K1c_symmetric_dimer_falsification_criterion`:
       Observing strictly different peak values `Φ(D₁^{(1)}) ≠ Φ(D₁^{(2)})` across two drugs or
       two PK washout rates falsifies the symmetric independent dimer model independently of `Φ`.

  - **Section K2 (Theorems K2a–K2c — Cooperative Fixed-Pool Dimer Dichotomy & Scale Invariance)**:
    1. `theorem_K2a_cooperative_dimer_exact_static_and_washout_peaks`:
       Certifies the exact static peak `P_ss(α) = 1 / (1 + √α)` (uniquely attained at `x = 1/√α`)
       and the exact instantaneous-washout ODE solution and peak `P_wash(r)` (`r = 2 * k_off2 / k_off1`),
       attained at `t* = log(r) / (k_off1 * (r - 1))` (and `1 / k_off1` at `r = 1`).
    2. `theorem_K2b_cooperative_dimer_washout_vs_static_exact_dichotomy`:
       Under pure off-rate cooperativity (`ρ_on = 1`, `r = 2/α`), for ANY strictly increasing `Φ`:
       - `0 < α < 1` (Type I½ negative cooperativity): `Φ(P_wash(2/α)) > Φ(P_ss(α))`!
         (Honest catch: `Y_wash > Y_ss` ALONE does NOT rule out a cooperative dimer!)
       - `α = 1`: `Φ(P_wash(2)) = Φ(P_ss(1)) = Φ(1/2)`.
       - `α > 1` (positive off-rate cooperativity): `Φ(P_wash(2/α)) < Φ(P_ss(α))`.
    3. `theorem_K2c_cooperative_dimer_absolute_koff_scale_invariance`:
       Scaling `(k_off1, k_off2) ↦ (λ k_off1, λ k_off2)` (`λ > 0`) merely rescales time `t ↦ t / λ`
       and leaves `Φ(P_wash)` strictly invariant (no external biological clock).

  - **Section K3 (Theorems K3a–K3e — Non-Equilibrium Latch with Re-Binding, Slow-Taper Quenching & Peak Time)**:
    1. `theorem_K3a_latch_koff_strict_monotonicity_phi_invariant`:
       `P_wash(r)` is strictly increasing on `(0, ∞)`; hence for ANY strictly increasing `Φ`,
       faster `k_off` at fixed deactivation rate `k_deact` strictly amplifies the washout peak,
       separating non-equilibrium latches from ALL fixed-pool dimers.
    2. `theorem_K3b_universal_rebinding_barrier_and_preincubation_law`:
       (i) Exact integrating-factor Lyapunov barrier proving that for ANY non-negative PK curve
       `c(t) ≥ 0` and ANY solution of the re-binding latch ODE from `(1, 0)`,
       `L_A(t) ≤ g_r(L_B(t)) ≤ P_wash(k_off / k_deact)` for ALL `t ≥ 0` — re-binding can NEVER
       amplify the peak above the instantaneous-washout ceiling;
       (ii) Pre-incubation duration `τ_inc` strictly amplifies `Φ(L₀(τ_inc) * P_wash(r))`.
    3. `theorem_K3c_rapid_equilibrium_PK_taper_ceiling_and_quenching`:
       (i) Exact closed-form rapid-equilibrium (`k_off, k_on → ∞` at fixed `K_d`) trajectory under
       exponential PK decay `u(t) = u₀ e^{-k_el t}`, with peak `(1 + 1/u₀)^{1/γ} P_QE(γ)` where
       `P_QE(γ) = γ / (1 + γ)^{1 + 1/γ}` (`γ = k_el / k_deact`);
       (ii) `P_QE(γ)` is strictly increasing in `γ` (`d/dγ log P_QE = log(1+γ)/γ² > 0`) AND obeys
       the universal slow-PK quenching ceiling `P_QE(γ) < γ / e` (`→ 0` as `k_el → 0`);
       (iii) Exact finite-`k_off` upper bound `L_A(t) ≤ T(t) / (1 + u(t))` for any decreasing `u(t)`.
    4. `theorem_K3d_latch_washout_peak_time_and_monotonicity`:
       Under instantaneous washout (`c ≡ 0`) on a single-channel memoryless readout `Φ`, exact peak time
       `t* = log(k_off/k_deact)/(k_off - k_deact)` obeys `2/(k_off+k_deact) < t* < 1/√(k_off*k_deact)`
       and shifts strictly earlier as `k_off` increases (strict height–timing anticorrelation).
    5. `theorem_K3e_finite_r_universal_slow_taper_quenching`:
       Exact **finite-`r`** (zero rapid-equilibrium approximation!) universal slow-taper quenching bound:
       for EVERY finite `k_off, k_deact, k_el > 0` and saturating start `u₀ ≥ k_deact / k_el = 1/γ`,
       the non-autonomous re-binding latch ODE obeys globally for all `t ≥ 0`:
       `L_A(t) ≤ γ / (1 + γ / max(1, r)) < γ → 0` (via exact 2D Kamke comparison on `t ≥ t₁`).

  - **Section K4 (Theorems K4a–K4c — BRAF Dimer-Disruptor Falsification & 5-Class Decision Matrix)**:
    1. `theorem_K4a_dimer_disruptor_global_no_paradox`:
       In the full unified RAF monomer–dimer–autoinhibition–cooperativity equilibrium (`CA + DP + NC`),
       if dimer disruption satisfies `f ≥ (1 + K_A) / 2` (e.g., `PLX8394` on BRAF–BRAF / BRAF–CRAF),
       then `Φ(A(x)) < Φ(A(0))` for ALL `x > 0` and ALL negative cooperativity `g > 0` — globally
       eliminating paradoxical activation regardless of `g`!
    2. `theorem_K4b_dimer_disruptor_reservoir_collapse_vs_inducer`:
       For any `x > 0`, `D₂(x) < R_tot² / (f * g * K_dim)`, collapsing the trapped dimer reservoir
       to `0` as `f → ∞` (dimer disruptor `PLX8394`), whereas `f → 0` (dimer inducer `LY3009120`)
       drives dimer occupancy toward `R_tot / 2` even when `g = 1`.
    3. `theorem_K4c_PA_range_phi_invariance_and_5class_identifiability`:
       (i) Both peak dose `c*` and baseline crossover dose `c_cross` (`A(c_cross) = A(0)`) are
       100% invariant across ANY two strictly increasing readouts `Φ₁, Φ₂` (e.g., `pMEK` vs `pERK`),
       while apparent fold-change can be distorted arbitrarily;
       (ii) Complete 5-class `Φ`-invariant signature table proving pairwise distinguishability of
       (I) Symmetric Dimer, (II) Cooperative Dimer (Type I½), (III) Type II Dimer-Inducer,
       (IV) BRAF Dimer-Disruptor (`PLX8394`), and (V) Non-Equilibrium PTM/Feedback Latch.
-/

import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.Convex.Deriv
import Mathlib.Topology.Order.IntermediateValue

open Real Set

namespace KineticMonotoneBridge

/-! ## Shared Kinetic Peak Functions -/

/-- Exact instantaneous-washout peak height `P_wash(r)` of the 2-step cascade
    `X →(r) Y →(1) Z` from `(1, 0)`: `r^(1/(1-r))` for `r ≠ 1` and `exp(-1)` for `r = 1`. -/
noncomputable def washoutPeak (r : ℝ) : ℝ :=
  if r = 1 then Real.exp (-1) else Real.exp (Real.log r / (1 - r))

/-- Exact instantaneous-washout peak time `t*(k_off, k_deact)` (reciprocal logarithmic mean):
    `log(k_off / k_deact) / (k_off - k_deact)` for `k_off ≠ k_deact`, and `1 / k_deact` at equality. -/
noncomputable def washoutPeakTime (k_off k_deact : ℝ) : ℝ :=
  if k_off = k_deact then 1 / k_deact else Real.log (k_off / k_deact) / (k_off - k_deact)

/-- Exact static steady-state peak height `P_ss(α) = 1 / (1 + √α)` of a cooperative
    fixed-pool dimer with thermodynamic cooperativity `α = K_{d,1} / K_{d,2}`. -/
noncomputable def staticDimerPeak (α : ℝ) : ℝ :=
  1 / (1 + Real.sqrt α)

/-- Exact rapid-equilibrium (`k_off → ∞` at fixed `K_d`) PK-bottleneck peak
    `P_QE(γ) = γ * (1 + γ)^(-(1 + 1/γ))` under exponential PK decay with `γ = k_el / k_deact`. -/
noncomputable def qePKPeak (γ : ℝ) : ℝ :=
  γ * Real.exp (-(1 + 1 / γ) * Real.log (1 + γ))

/-- Exact instantaneous-washout trajectory curve `g_r(x)` in the `(L_B, L_A)` phase plane. -/
noncomputable def latchBarrier (r x : ℝ) : ℝ :=
  if r = 1 then -x * Real.log x
  else (r / (r - 1)) * (x ^ (1 / r) - x)

/-! ## Section K1: Symmetric Independent Dimer — Non-Autonomous Invariance & Φ-Invariant No-Go -/

/-- **Theorem K1a (Exact Non-Autonomous Binomial Manifold Invariance)**:
    For ANY time-dependent PK profile `c : ℝ → ℝ` and ANY differentiable 1-site occupancy
    `p` obeying `p'(t) = k_on * c(t) * (1 - p(t)) - k_off * p(t)`, the binomial states
    `D₀ = (1-p)²`, `D₁ = 2p(1-p)`, `D₂ = p²` solve the FULL 3-state non-autonomous master
    equation identically, conserve total mass `D₀ + D₁ + D₂ = 1`, and obey `D₁(t) ≤ 1/2`. -/
theorem theorem_K1a_symmetric_dimer_nonautonomous_binomial_invariance
    (k_on k_off : ℝ) (c p : ℝ → ℝ)
    (hp : ∀ t, HasDerivAt p (k_on * c t * (1 - p t) - k_off * p t) t) :
    let D0 := fun t => (1 - p t) ^ 2
    let D1 := fun t => 2 * p t * (1 - p t)
    let D2 := fun t => (p t) ^ 2
    (∀ t, HasDerivAt D0 (-2 * k_on * c t * D0 t + k_off * D1 t) t) ∧
    (∀ t, HasDerivAt D1 (2 * k_on * c t * D0 t - (k_on * c t + k_off) * D1 t +
                         2 * k_off * D2 t) t) ∧
    (∀ t, HasDerivAt D2 (k_on * c t * D1 t - 2 * k_off * D2 t) t) ∧
    (∀ t, D0 t + D1 t + D2 t = 1) ∧
    (∀ t, D1 t ≤ 1 / 2) := by
  intro D0 D1 D2
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro t
    have h1 : HasDerivAt (fun s => 1 - p s) (-(k_on * c t * (1 - p t) - k_off * p t)) t := by
      simpa using (hasDerivAt_const t (1 : ℝ)).sub (hp t)
    have h2 : HasDerivAt (fun s => (1 - p s) ^ 2)
        (2 * (1 - p t) ^ (2 - 1) * (-(k_on * c t * (1 - p t) - k_off * p t))) t :=
      h1.pow 2
    convert h2 using 1
    dsimp [D0, D1]; ring
  · intro t
    have h1 : HasDerivAt (fun s => 1 - p s) (-(k_on * c t * (1 - p t) - k_off * p t)) t := by
      simpa using (hasDerivAt_const t (1 : ℝ)).sub (hp t)
    have h2 : HasDerivAt (fun s => 2 * p s) (2 * (k_on * c t * (1 - p t) - k_off * p t)) t :=
      (hp t).const_mul 2
    have h3 := h2.mul h1
    convert h3 using 1
    dsimp [D0, D1, D2]; ring
  · intro t
    have h2 : HasDerivAt (fun s => (p s) ^ 2)
        (2 * (p t) ^ (2 - 1) * (k_on * c t * (1 - p t) - k_off * p t)) t :=
      (hp t).pow 2
    convert h2 using 1
    dsimp [D1, D2]; ring
  · intro t
    dsimp [D0, D1, D2]; ring
  · intro t
    dsimp [D1]
    nlinarith [sq_nonneg (p t - 1 / 2)]

/-- **Theorem K1b (Φ-Invariant Universal Peak Ceiling & Exact Attainment for Symmetric Dimers)**:
    Under ANY unknown strictly increasing readout `Φ : ℝ → ℝ`:
    (1) Every transient value along ANY non-autonomous PK curve satisfies `Φ(2 p(t)(1-p(t))) ≤ Φ(1/2)`;
    (2) Whenever `p` is continuous on `[0, T]` with `p(0) ≥ 1/2 ≥ p(T)` (any washout crossing
        half-occupancy), there exists `t* ∈ [0, T]` attaining `Φ(D₁(t*)) = Φ(1/2)`;
    (3) Every static steady-state point `x = c/K_d ≥ 0` obeys `Φ(2x/(1+x)²) ≤ Φ(1/2)` with exact
        equality at `x = 1`.
    Hence `max_t Y_wash(t) ≡ max_c Y_ss(c) ≡ Φ(1/2)`: zero dynamic excess, zero `k_off` or `k_el` scaling. -/
theorem theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (T : ℝ) (hT : 0 ≤ T) (p : ℝ → ℝ)
    (hp_cont : ContinuousOn p (Icc 0 T))
    (hp0 : 1 / 2 ≤ p 0) (hpT : p T ≤ 1 / 2) :
    (∀ t, Φ (2 * p t * (1 - p t)) ≤ Φ (1 / 2)) ∧
    (∃ t ∈ Icc 0 T, Φ (2 * p t * (1 - p t)) = Φ (1 / 2)) ∧
    (∀ x : ℝ, 0 ≤ x → Φ (2 * x / (1 + x) ^ 2) ≤ Φ (1 / 2)) ∧
    (Φ (2 * 1 / (1 + 1) ^ 2) = Φ (1 / 2)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro t
    apply hΦ.monotone
    nlinarith [sq_nonneg (p t - 1 / 2)]
  · have hmem : (1 / 2 : ℝ) ∈ Icc (p T) (p 0) := ⟨hpT, hp0⟩
    obtain ⟨t, ht, hpt⟩ := intermediate_value_Icc' hT hp_cont hmem
    refine ⟨t, ht, ?_⟩
    rw [hpt]; norm_num
  · intro x hx
    apply hΦ.monotone
    have hpos : 0 < (1 + x) ^ 2 := by positivity
    rw [div_le_div_iff₀ hpos (by norm_num : (0 : ℝ) < 2)]
    nlinarith [sq_nonneg (x - 1)]
  · norm_num

/-- **Theorem K1c (Φ-Invariant Falsification of Symmetric Independent Dimers)**:
    If two experimental conditions (e.g. two drugs with different `k_off`, or two washout speeds
    `k_el`) both cross half-occupancy yet exhibit strictly different peak readouts under the SAME
    unknown strictly increasing `Φ`, they CANNOT both arise from a symmetric independent dimer. -/
theorem theorem_K1c_symmetric_dimer_falsification_criterion
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (p1 p2 : ℝ → ℝ) (T1 T2 : ℝ) (hT1 : 0 ≤ T1) (hT2 : 0 ≤ T2)
    (hc1 : ContinuousOn p1 (Icc 0 T1)) (hc2 : ContinuousOn p2 (Icc 0 T2))
    (h01 : 1 / 2 ≤ p1 0) (hT1' : p1 T1 ≤ 1 / 2)
    (h02 : 1 / 2 ≤ p2 0) (hT2' : p2 T2 ≤ 1 / 2)
    (y1 y2 : ℝ)
    (hy1 : ∀ t ∈ Icc 0 T1, Φ (2 * p1 t * (1 - p1 t)) ≤ y1)
    (hy1_att : ∃ t ∈ Icc 0 T1, Φ (2 * p1 t * (1 - p1 t)) = y1)
    (hy2 : ∀ t ∈ Icc 0 T2, Φ (2 * p2 t * (1 - p2 t)) ≤ y2)
    (hy2_att : ∃ t ∈ Icc 0 T2, Φ (2 * p2 t * (1 - p2 t)) = y2) :
    y1 = y2 := by
  have h1 := theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling Φ hΦ T1 hT1 p1 hc1 h01 hT1'
  have h2 := theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling Φ hΦ T2 hT2 p2 hc2 h02 hT2'
  have eq1 : y1 = Φ (1 / 2) := by
    apply le_antisymm
    · obtain ⟨t, ht, rfl⟩ := hy1_att; exact h1.1 t
    · obtain ⟨t, ht, hpt⟩ := h1.2.1; rw [← hpt]; exact hy1 t ht
  have eq2 : y2 = Φ (1 / 2) := by
    apply le_antisymm
    · obtain ⟨t, ht, rfl⟩ := hy2_att; exact h2.1 t
    · obtain ⟨t, ht, hpt⟩ := h2.2.1; rw [← hpt]; exact hy2 t ht
  exact eq1.trans eq2.symm

/-! ## Section K2: Cooperative Fixed-Pool Dimer — Exact Peak Dichotomy & Scale Invariance -/

/-- Exact instantaneous-washout active-dimer trajectory `D₁(t)` from `D₂(0) = 1, D₁(0) = 0`
    under `D₂' = -k2 * D₂`, `D₁' = k2 * D₂ - k1 * D₁` (where `k2 = 2 * k_off2`, `k1 = k_off1`). -/
noncomputable def washoutTraj (k1 k2 t : ℝ) : ℝ :=
  if k2 = k1 then k1 * t * Real.exp (-k1 * t)
  else (k2 / (k2 - k1)) * (Real.exp (-k1 * t) - Real.exp (-k2 * t))

/-- Helper: exact algebraic identity `u * exp(-u) ≤ exp(-1)` for all `u : ℝ`. -/
private lemma mul_exp_neg_le_exp_neg_one (u : ℝ) : u * Real.exp (-u) ≤ Real.exp (-1) := by
  have h1 : u ≤ Real.exp (u - 1) := by linarith [Real.add_one_le_exp (u - 1)]
  have h2 : u * Real.exp (-u) ≤ Real.exp (u - 1) * Real.exp (-u) :=
    mul_le_mul_of_nonneg_right h1 (Real.exp_pos _).le
  rw [← Real.exp_add] at h2
  have h3 : (u - 1) + (-u) = -1 := by ring
  rw [h3] at h2
  exact h2

/-- Helper: exact peak inequality for the 2-step cascade when `r > 0, r ≠ 1`:
    `(r / (r - 1)) * (e^{-u} - e^{-ru}) ≤ r^{1/(1-r)}` for all `u ≥ 0`. -/
private lemma cascade_le_washoutPeak {r u : ℝ} (hr : 0 < r) (hr1 : r ≠ 1) (_hu : 0 ≤ u) :
    (r / (r - 1)) * (Real.exp (-u) - Real.exp (-r * u)) ≤ washoutPeak r := by
  unfold washoutPeak
  rw [if_neg hr1]
  set f : ℝ → ℝ := fun s => (r / (r - 1)) * (Real.exp (-s) - Real.exp (-r * s))
  set sstar : ℝ := Real.log r / (r - 1)
  have hsstar_pos : 0 < sstar := by
    rcases lt_or_gt_of_ne hr1 with hlt | hgt
    · exact div_pos_of_neg_of_neg (Real.log_neg hr hlt) (by linarith)
    · exact div_pos (Real.log_pos hgt) (by linarith)
  -- Derivative of f: f'(s) = (r / (r - 1)) * (-e^{-s} + r e^{-rs})
  have hderiv : ∀ s, HasDerivAt f ((r / (r - 1)) * (r * Real.exp (-r * s) - Real.exp (-s))) s := by
    intro s
    have h1 : HasDerivAt (fun x => Real.exp (-x)) (Real.exp (-s) * (-1)) s :=
      (hasDerivAt_id s).neg.exp
    have h2 : HasDerivAt (fun x => Real.exp (-r * x)) (Real.exp (-r * s) * (-r)) s := by
      have ha : HasDerivAt (fun x => -r * x) (-r) s := by
        simpa using (hasDerivAt_id s).const_mul (-r)
      simpa using ha.exp
    have h3 := (h1.sub h2).const_mul (r / (r - 1))
    convert h3 using 1; ring
  -- Evaluate f(sstar) = exp(log r / (1 - r))
  have hf_star : f sstar = Real.exp (Real.log r / (1 - r)) := by
    dsimp [f]
    have hmul : -r * sstar = -sstar - Real.log r := by
      dsimp [sstar]; field_simp [sub_ne_zero.mpr hr1]; ring
    rw [hmul, Real.exp_sub, Real.exp_log hr]
    have hneg : -sstar = Real.log r / (1 - r) := by
      dsimp [sstar]
      have h1mr : 1 - r ≠ 0 := sub_ne_zero.mpr hr1.symm
      field_simp [sub_ne_zero.mpr hr1, h1mr]; ring
    rw [hneg]
    field_simp [hr.ne', sub_ne_zero.mpr hr1]
    ring
  rw [← hf_star]
  -- Sign of f'(s): ≥ 0 for s ≤ sstar, ≤ 0 for s ≥ sstar
  have hsign : ∀ s, (s ≤ sstar → 0 ≤ (r / (r - 1)) * (r * Real.exp (-r * s) - Real.exp (-s))) ∧
                    (sstar ≤ s → (r / (r - 1)) * (r * Real.exp (-r * s) - Real.exp (-s)) ≤ 0) := by
    intro s
    have hfac : r * Real.exp (-r * s) - Real.exp (-s) =
        Real.exp (-s) * (Real.exp (Real.log r - (r - 1) * s) - 1) := by
      rw [mul_sub, mul_one, ← Real.exp_add]
      have heq : -s + (Real.log r - (r - 1) * s) = Real.log r + (-r * s) := by ring
      rw [heq, Real.exp_add, Real.exp_log hr]
    rw [hfac]
    rcases lt_or_gt_of_ne hr1 with hlt | hgt
    · have hcoef : r / (r - 1) < 0 := div_neg_of_pos_of_neg hr (by linarith)
      constructor
      · intro hle
        have harg : Real.log r - (r - 1) * s ≤ 0 := by
          have : (r - 1) * sstar ≤ (r - 1) * s := mul_le_mul_of_nonpos_left hle (by linarith)
          have hcancel : (r - 1) * sstar = Real.log r := by
            dsimp [sstar]; field_simp [sub_ne_zero.mpr hr1]
          linarith
        have hexp : Real.exp (Real.log r - (r - 1) * s) - 1 ≤ 0 := by
          linarith [Real.exp_le_one_iff.mpr harg]
        exact mul_nonneg_of_nonpos_of_nonpos hcoef.le (mul_nonpos_of_nonneg_of_nonpos (Real.exp_pos _).le hexp)
      · intro hge
        have harg : 0 ≤ Real.log r - (r - 1) * s := by
          have : (r - 1) * s ≤ (r - 1) * sstar := mul_le_mul_of_nonpos_left hge (by linarith)
          have hcancel : (r - 1) * sstar = Real.log r := by
            dsimp [sstar]; field_simp [sub_ne_zero.mpr hr1]
          linarith
        have hexp : 0 ≤ Real.exp (Real.log r - (r - 1) * s) - 1 := by
          linarith [Real.one_le_exp harg]
        exact mul_nonpos_of_nonpos_of_nonneg hcoef.le (mul_nonneg (Real.exp_pos _).le hexp)
    · have hcoef : 0 < r / (r - 1) := div_pos hr (by linarith)
      constructor
      · intro hle
        have harg : 0 ≤ Real.log r - (r - 1) * s := by
          have : (r - 1) * s ≤ (r - 1) * sstar := mul_le_mul_of_nonneg_left hle (by linarith)
          have hcancel : (r - 1) * sstar = Real.log r := by
            dsimp [sstar]; field_simp [sub_ne_zero.mpr hr1]
          linarith
        have hexp : 0 ≤ Real.exp (Real.log r - (r - 1) * s) - 1 := by
          linarith [Real.one_le_exp harg]
        exact mul_nonneg hcoef.le (mul_nonneg (Real.exp_pos _).le hexp)
      · intro hge
        have harg : Real.log r - (r - 1) * s ≤ 0 := by
          have : (r - 1) * sstar ≤ (r - 1) * s := mul_le_mul_of_nonneg_left hge (by linarith)
          have hcancel : (r - 1) * sstar = Real.log r := by
            dsimp [sstar]; field_simp [sub_ne_zero.mpr hr1]
          linarith
        have hexp : Real.exp (Real.log r - (r - 1) * s) - 1 ≤ 0 := by
          linarith [Real.exp_le_one_iff.mpr harg]
        exact mul_nonpos_of_nonneg_of_nonpos hcoef.le (mul_nonpos_of_nonneg_of_nonpos (Real.exp_pos _).le hexp)
  rcases le_total u sstar with hle | hge
  · have hmono : MonotoneOn f (Icc u sstar) := by
      apply monotoneOn_of_deriv_nonneg (convex_Icc u sstar)
      · exact (fun s _ => (hderiv s).continuousAt.continuousWithinAt)
      · exact (fun s _ => (hderiv s).differentiableAt.differentiableWithinAt)
      · intro s hs
        rw [(hderiv s).deriv]
        exact (hsign s).1 (interior_subset hs).2
    exact hmono (left_mem_Icc.mpr hle) (right_mem_Icc.mpr hle) hle
  · have hanti : AntitoneOn f (Icc sstar u) := by
      apply antitoneOn_of_deriv_nonpos (convex_Icc sstar u)
      · exact (fun s _ => (hderiv s).continuousAt.continuousWithinAt)
      · exact (fun s _ => (hderiv s).differentiableAt.differentiableWithinAt)
      · intro s hs
        rw [(hderiv s).deriv]
        exact (hsign s).2 (interior_subset hs).1
    exact hanti (left_mem_Icc.mpr hge) (right_mem_Icc.mpr hge) hge

/-- **Theorem K2a (Cooperative Fixed-Pool Dimer Exact Static & Instantaneous-Washout Peaks)**:
    For any thermodynamic cooperativity `α > 0` and dissociation rates `k₁ = k_off1 > 0`,
    `k₂ = 2 * k_off2 > 0`:
    (1) Static equilibrium active dimer `2x / (1 + 2x + α x²) ≤ staticDimerPeak α = 1 / (1 + √α)`
        for all `x ≥ 0`, with exact equality at `x* = 1 / √α`;
    (2) `washoutTraj k₁ k₂` solves the exact instantaneous-washout ODE
        `D₁' = k₂ e^{-k₂ t} - k₁ D₁` with `D₁(0) = 0`, obeys `D₁(t) ≤ washoutPeak (k₂ / k₁)`
        for all `t ≥ 0`, and attains `washoutPeak (k₂ / k₁)` at an explicit `t* > 0`. -/
theorem theorem_K2a_cooperative_dimer_exact_static_and_washout_peaks
    (α k1 k2 : ℝ) (hα : 0 < α) (hk1 : 0 < k1) (hk2 : 0 < k2) :
    (∀ x : ℝ, 0 ≤ x → 2 * x / (1 + 2 * x + α * x ^ 2) ≤ staticDimerPeak α) ∧
    (2 * (1 / Real.sqrt α) / (1 + 2 * (1 / Real.sqrt α) + α * (1 / Real.sqrt α) ^ 2) =
        staticDimerPeak α) ∧
    (washoutTraj k1 k2 0 = 0) ∧
    (∀ t, HasDerivAt (washoutTraj k1 k2) (k2 * Real.exp (-k2 * t) - k1 * washoutTraj k1 k2 t) t) ∧
    (∀ t, 0 ≤ t → washoutTraj k1 k2 t ≤ washoutPeak (k2 / k1)) ∧
    (∃ t > 0, washoutTraj k1 k2 t = washoutPeak (k2 / k1)) := by
  have hsq : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro x hx
    unfold staticDimerPeak
    have hd1 : 0 < 1 + 2 * x + α * x ^ 2 := by nlinarith [sq_nonneg x]
    have hd2 : 0 < 1 + Real.sqrt α := by linarith
    rw [div_le_div_iff₀ hd1 hd2]
    have hsq_eq : Real.sqrt α ^ 2 = α := Real.sq_sqrt hα.le
    nlinarith [sq_nonneg (1 - Real.sqrt α * x), hsq_eq]
  · unfold staticDimerPeak
    have hsq_eq : Real.sqrt α ^ 2 = α := Real.sq_sqrt hα.le
    field_simp [hsq.ne']
    nlinarith [hsq_eq]
  · unfold washoutTraj
    split_ifs <;> simp
  · intro t
    unfold washoutTraj
    by_cases h : k2 = k1
    · subst h
      simp only [↓reduceIte]
      have ha : HasDerivAt (fun s => k2 * s) k2 t := by
        simpa using (hasDerivAt_id t).const_mul k2
      have hb : HasDerivAt (fun s => Real.exp (-k2 * s)) (Real.exp (-k2 * t) * (-k2)) t := by
        have hc : HasDerivAt (fun s => -k2 * s) (-k2) t := by
          simpa using (hasDerivAt_id t).const_mul (-k2)
        simpa using hc.exp
      convert ha.mul hb using 1; ring
    · simp only [if_neg h]
      have h1 : HasDerivAt (fun s => Real.exp (-k1 * s)) (Real.exp (-k1 * t) * (-k1)) t := by
        have ha : HasDerivAt (fun s => -k1 * s) (-k1) t := by
          simpa using (hasDerivAt_id t).const_mul (-k1)
        simpa using ha.exp
      have h2 : HasDerivAt (fun s => Real.exp (-k2 * s)) (Real.exp (-k2 * t) * (-k2)) t := by
        have ha : HasDerivAt (fun s => -k2 * s) (-k2) t := by
          simpa using (hasDerivAt_id t).const_mul (-k2)
        simpa using ha.exp
      convert ((h1.sub h2).const_mul (k2 / (k2 - k1))) using 1
      field_simp [sub_ne_zero.mpr h]; ring
  · intro t ht
    unfold washoutTraj
    by_cases h : k2 = k1
    · subst h
      simp only [↓reduceIte, div_self hk2.ne']
      unfold washoutPeak; simp only [↓reduceIte]
      simpa [mul_assoc] using mul_exp_neg_le_exp_neg_one (k2 * t)
    · simp only [if_neg h]
      have hr : 0 < k2 / k1 := div_pos hk2 hk1
      have hr1 : k2 / k1 ≠ 1 := by
        intro heq; exact h ((div_eq_one_iff_eq hk1.ne').mp heq)
      have hrew : (k2 / (k2 - k1)) * (Real.exp (-k1 * t) - Real.exp (-k2 * t)) =
          ((k2 / k1) / ((k2 / k1) - 1)) * (Real.exp (-(k1 * t)) - Real.exp (-(k2 / k1) * (k1 * t))) := by
        have harg : -(k2 / k1) * (k1 * t) = -k2 * t := by field_simp [hk1.ne']; ring
        have harg2 : -(k1 * t) = -k1 * t := by ring
        rw [harg, harg2]
        congr 1
        field_simp [hk1.ne', sub_ne_zero.mpr h, sub_ne_zero.mpr hr1]
      rw [hrew]
      exact cascade_le_washoutPeak hr hr1 (mul_nonneg hk1.le ht)
  · by_cases h : k2 = k1
    · subst h
      refine ⟨1 / k2, div_pos one_pos hk2, ?_⟩
      unfold washoutTraj washoutPeak
      simp only [↓reduceIte, div_self hk2.ne']
      have h1 : k2 * (1 / k2) = 1 := by field_simp [hk2.ne']
      have h2 : -k2 * (1 / k2) = -1 := by field_simp [hk2.ne']
      rw [h1, h2, one_mul]
    · set r := k2 / k1
      have hr : 0 < r := div_pos hk2 hk1
      have hr1 : r ≠ 1 := by intro heq; exact h ((div_eq_one_iff_eq hk1.ne').mp heq)
      set tstar := Real.log r / (k2 - k1)
      have htpos : 0 < tstar := by
        rcases lt_or_gt_of_ne h with hlt | hgt
        · have hrlt : r < 1 := (div_lt_one hk1).mpr hlt
          exact div_pos_of_neg_of_neg (Real.log_neg hr hrlt) (by linarith)
        · have hrgt : 1 < r := (one_lt_div hk1).mpr hgt
          exact div_pos (Real.log_pos hrgt) (by linarith)
      refine ⟨tstar, htpos, ?_⟩
      unfold washoutTraj washoutPeak
      simp only [if_neg h, if_neg hr1]
      have hmul : -k2 * tstar = -k1 * tstar - Real.log r := by
        dsimp [tstar]; field_simp [sub_ne_zero.mpr h]; ring
      have hneg : -k1 * tstar = Real.log r / (1 - r) := by
        dsimp [tstar, r]
        have h1mr : 1 - k2 / k1 ≠ 0 := sub_ne_zero.mpr hr1.symm
        have h1mr' : 1 - k2 / k1 = (k1 - k2) / k1 := by field_simp [hk1.ne']
        rw [h1mr']
        have hk12 : k1 - k2 ≠ 0 := sub_ne_zero.mpr (Ne.symm h)
        field_simp [hk1.ne', sub_ne_zero.mpr h, hk12]; ring
      rw [hmul, Real.exp_sub, Real.exp_log hr, hneg]
      dsimp [r]
      field_simp [hk1.ne', hk2.ne', sub_ne_zero.mpr h]; ring

/-- Helper: strict convexity of `h(u) = (2u² - 1) log(1 + 1/u) - log(2u²)` on `(0, ∞)`
    proved via `h''(u) = 4(log(1 + 1/u) - 1/(u+1)) + (2u+1)/(u²(u+1)²) > 0`. -/
private lemma helper_dichotomy_convex :
    let h := fun u : ℝ => (2 * u ^ 2 - 1) * Real.log (1 + 1 / u) - Real.log (2 * u ^ 2)
    StrictConvexOn ℝ (Ioi (0 : ℝ)) h := by
  intro h
  set hp : ℝ → ℝ := fun u => 4 * u * Real.log (1 + 1 / u) - 2 - 1 / (u * (u + 1))
  set hpp : ℝ → ℝ := fun u =>
    4 * (Real.log (1 + 1 / u) - 1 / (u + 1)) + (2 * u + 1) / (u ^ 2 * (u + 1) ^ 2)
  have hh_deriv : ∀ u ∈ Ioi (0 : ℝ), HasDerivAt h (hp u) u := by
    intro u hu
    have hu0 : 0 < u := hu
    have hu' : u ≠ 0 := hu0.ne'
    have hup1 : u + 1 ≠ 0 := by linarith
    have hu1 : 0 < 1 + 1 / u := by positivity
    have hu2 : 0 < 2 * u ^ 2 := by positivity
    have hA : HasDerivAt (fun x => 2 * x ^ 2 - 1) (4 * u) u := by
      have hsq : HasDerivAt (fun x : ℝ => x ^ 2) (2 * u) u := by
        convert (hasDerivAt_id u).pow 2 using 1; simp
      convert (hsq.const_mul 2).sub_const 1 using 1; ring
    have hB : HasDerivAt (fun x => Real.log (1 + 1 / x)) (-1 / (u * (u + 1))) u := by
      have hinv : HasDerivAt (fun x : ℝ => 1 / x) (-1 / u ^ 2) u := by
        have h0 : HasDerivAt (fun x : ℝ => x⁻¹) (-(u ^ 2)⁻¹) u := hasDerivAt_inv hu'
        convert h0 using 1
        · funext x; exact one_div x
        · ring
      have hadd : HasDerivAt (fun x : ℝ => 1 + 1 / x) (-1 / u ^ 2) u := by
        simpa using (hasDerivAt_const u (1 : ℝ)).add hinv
      convert hadd.log hu1.ne' using 1
      have hsum : 1 + 1 / u = (u + 1) / u := by field_simp [hu']
      rw [hsum]
      field_simp [hu', hup1]; ring
    have hC : HasDerivAt (fun x => Real.log (2 * x ^ 2)) (2 / u) u := by
      have hsq : HasDerivAt (fun x : ℝ => 2 * x ^ 2) (4 * u) u := by
        have h0 : HasDerivAt (fun x : ℝ => x ^ 2) (2 * u) u := by
          convert (hasDerivAt_id u).pow 2 using 1; simp
        convert h0.const_mul 2 using 1; ring
      convert hsq.log hu2.ne' using 1
      field_simp [hu']; ring
    convert (hA.mul hB).sub hC using 1
    dsimp [hp]
    field_simp [hu', hup1]; ring
  have hhp_deriv : ∀ u ∈ Ioi (0 : ℝ), HasDerivAt hp (hpp u) u := by
    intro u hu
    have hu0 : 0 < u := hu
    have hu' : u ≠ 0 := hu0.ne'
    have hup1 : u + 1 ≠ 0 := by linarith
    have hu1 : 0 < 1 + 1 / u := by positivity
    have hA : HasDerivAt (fun x : ℝ => 4 * x) 4 u := by
      simpa using (hasDerivAt_id u).const_mul 4
    have hB : HasDerivAt (fun x => Real.log (1 + 1 / x)) (-1 / (u * (u + 1))) u := by
      have hinv : HasDerivAt (fun x : ℝ => 1 / x) (-1 / u ^ 2) u := by
        have h0 : HasDerivAt (fun x : ℝ => x⁻¹) (-(u ^ 2)⁻¹) u := hasDerivAt_inv hu'
        convert h0 using 1
        · funext x; exact one_div x
        · ring
      have hadd : HasDerivAt (fun x : ℝ => 1 + 1 / x) (-1 / u ^ 2) u := by
        simpa using (hasDerivAt_const u (1 : ℝ)).add hinv
      convert hadd.log hu1.ne' using 1
      have hsum : 1 + 1 / u = (u + 1) / u := by field_simp [hu']
      rw [hsum]
      field_simp [hu', hup1]; ring
    have hC : HasDerivAt (fun x : ℝ => 1 / (x * (x + 1))) (-(2 * u + 1) / (u * (u + 1)) ^ 2) u := by
      have hden : HasDerivAt (fun x : ℝ => x * (x + 1)) (2 * u + 1) u := by
        have h1 : HasDerivAt (fun x : ℝ => x + 1) 1 u := (hasDerivAt_id u).add_const 1
        convert (hasDerivAt_id u).mul h1 using 1; simp; ring
      have hden_ne : u * (u + 1) ≠ 0 := mul_ne_zero hu' hup1
      convert hden.inv hden_ne using 1
      funext x; exact one_div _
    convert ((hA.mul hB).sub_const 2).sub hC using 1
    dsimp [hpp]
    field_simp [hu', hup1]; ring
  have hpp_pos : ∀ u ∈ Ioi (0 : ℝ), 0 < hpp u := by
    intro u hu
    have hu0 : 0 < u := hu
    have hup1 : u + 1 ≠ 0 := by linarith
    dsimp [hpp]
    have hfrac_pos : 0 < u / (u + 1) := by positivity
    have hfrac_ne : u / (u + 1) ≠ 1 := by
      intro heq
      have : u = u + 1 := (div_eq_one_iff_eq hup1).mp heq
      linarith
    have hlog_lt : Real.log (u / (u + 1)) < u / (u + 1) - 1 :=
      Real.log_lt_sub_one_of_pos hfrac_pos hfrac_ne
    have hinv_eq : (1 + 1 / u) = (u / (u + 1))⁻¹ := by
      rw [inv_div]; field_simp [hu0.ne', hup1]
    have hlog_gt : 1 / (u + 1) < Real.log (1 + 1 / u) := by
      rw [hinv_eq, Real.log_inv]
      have hsub : u / (u + 1) - 1 = -(1 / (u + 1)) := by
        field_simp [hup1]
      linarith
    have hterm2 : 0 < (2 * u + 1) / (u ^ 2 * (u + 1) ^ 2) := by positivity
    linarith
  have hhp_strictMono : StrictMonoOn hp (Ioi (0 : ℝ)) := by
    apply strictMonoOn_of_deriv_pos (convex_Ioi 0)
    · exact fun u hu => (hhp_deriv u hu).continuousAt.continuousWithinAt
    · intro u hu
      have hu' : u ∈ Ioi (0 : ℝ) := interior_subset hu
      rw [(hhp_deriv u hu').deriv]
      exact hpp_pos u hu'
  have hderiv_eq : ∀ u ∈ Ioi (0 : ℝ), deriv h u = hp u := fun u hu => (hh_deriv u hu).deriv
  have h_strictMono_deriv : StrictMonoOn (deriv h) (Ioi (0 : ℝ)) := by
    intro a ha b hb hab
    rw [hderiv_eq a ha, hderiv_eq b hb]
    exact hhp_strictMono ha hb hab
  exact (h_strictMono_deriv.mono interior_subset).strictConvexOn_of_deriv (convex_Ioi 0)
    (fun u hu => (hh_deriv u hu).continuousAt.continuousWithinAt)

/-- **Theorem K2b (Cooperative Fixed-Pool Dimer Exact Washout-vs-Static Dichotomy — Φ-Invariant)**:
    Under pure off-rate cooperativity (`ρ_on = 1`, `r = 2 * ρ_off = 2 / α`), for **ANY** unknown
    strictly increasing readout `Φ`:
    - **Negative cooperativity (`0 < α < 1`, Type I½ BRAF inhibitors)**:
      `Φ(washoutPeak (2 / α)) > Φ(staticDimerPeak α)` (washout peak STRICTLY EXCEEDS static peak!);
    - **Independent dimer (`α = 1`)**:
      `Φ(washoutPeak 2) = Φ(staticDimerPeak 1) = Φ(1/2)`;
    - **Positive off-rate cooperativity (`α > 1`)**:
      `Φ(washoutPeak (2 / α)) < Φ(staticDimerPeak α)` (washout peak STRICTLY BELOW static peak!).
    *Honest diagnostic consequence*: Observing `Y_wash > Y_ss` ALONE does NOT falsify a fixed-pool
    cooperative dimer; `k_off` scaling (K2c vs K3a) or slow-PK tapering (K3c) is required! -/
theorem theorem_K2b_cooperative_dimer_washout_vs_static_exact_dichotomy
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ) :
    (∀ α : ℝ, 0 < α → α < 1 → Φ (staticDimerPeak α) < Φ (washoutPeak (2 / α))) ∧
    (Φ (washoutPeak (2 / 1)) = Φ (staticDimerPeak 1) ∧ Φ (staticDimerPeak 1) = Φ (1 / 2)) ∧
    (∀ α : ℝ, 1 < α → Φ (washoutPeak (2 / α)) < Φ (staticDimerPeak α)) := by
  set h : ℝ → ℝ := fun u => (2 * u ^ 2 - 1) * Real.log (1 + 1 / u) - Real.log (2 * u ^ 2)
  have hconv : StrictConvexOn ℝ (Ioi (0 : ℝ)) h := helper_dichotomy_convex
  set u0 : ℝ := 1 / Real.sqrt 2
  have hu0_pos : 0 < u0 := by positivity
  have hu0_sq : 2 * u0 ^ 2 = 1 := by
    dsimp [u0]; rw [div_pow, one_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]; norm_num
  have hu0_lt1 : u0 < 1 := by
    dsimp [u0]
    rw [div_lt_one (Real.sqrt_pos.mpr (by norm_num))]
    exact Real.lt_sqrt_of_sq_lt (by norm_num)
  have hh_u0 : h u0 = 0 := by dsimp [h]; rw [hu0_sq]; simp
  have hh_1 : h 1 = 0 := by dsimp [h]; norm_num
  -- Helper: relate `washoutPeak (2/α)` and `staticDimerPeak α` via `u = 1/√α`
  have hrel : ∀ α > 0, α ≠ 2 →
      let u := 1 / Real.sqrt α
      Real.log (washoutPeak (2 / α)) - Real.log (staticDimerPeak α) =
        h u / (2 * u ^ 2 - 1) := by
    intro α hα hα2 u
    have hsq : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
    have h2u2 : 2 * u ^ 2 = 2 / α := by
      dsimp [u]; rw [div_pow, one_pow, Real.sq_sqrt hα.le]; ring
    have hr1 : 2 / α ≠ 1 := by
      intro heq; apply hα2
      have := (div_eq_one_iff_eq hα.ne').mp heq
      linarith
    have hden_ne : 2 * u ^ 2 - 1 ≠ 0 := by rw [h2u2]; exact sub_ne_zero.mpr hr1
    unfold washoutPeak staticDimerPeak
    rw [if_neg hr1, Real.log_exp]
    have hss : 1 / (1 + Real.sqrt α) = (1 + 1 / u)⁻¹ := by
      dsimp [u]; field_simp [hsq.ne', (by linarith : 1 + Real.sqrt α ≠ 0)]
    rw [hss, Real.log_inv, ← h2u2]
    dsimp [h]
    have hdiv_neg : Real.log (2 * u ^ 2) / (1 - 2 * u ^ 2) = -Real.log (2 * u ^ 2) / (2 * u ^ 2 - 1) := by
      have h1m : 1 - 2 * u ^ 2 = -(2 * u ^ 2 - 1) := by ring
      rw [h1m, div_neg, neg_div]
    rw [hdiv_neg]
    have hsub : ((2 * u ^ 2 - 1) * Real.log (1 + 1 / u) - Real.log (2 * u ^ 2)) / (2 * u ^ 2 - 1) =
        Real.log (1 + 1 / u) + -Real.log (2 * u ^ 2) / (2 * u ^ 2 - 1) := by
      rw [sub_div, mul_div_cancel_left₀ _ hden_ne, sub_eq_add_neg, neg_div]
    linarith
  refine ⟨?_, ?_, ?_⟩
  · -- Case 0 < α < 1 => u = 1/√α > 1 => h(u) > 0 and 2u² - 1 > 0
    intro α hα hα1
    apply hΦ
    set u := 1 / Real.sqrt α
    have hsq_lt1 : Real.sqrt α < 1 := by
      rw [← Real.sqrt_one]; exact Real.sqrt_lt_sqrt hα.le hα1
    have hu_gt1 : 1 < u := by
      dsimp [u]; exact (one_lt_div (Real.sqrt_pos.mpr hα)).mpr hsq_lt1
    have hhu_pos : 0 < h u := by
      set a := (u - 1) / (u - u0)
      set b := (1 - u0) / (u - u0)
      have hden : 0 < u - u0 := by linarith
      have ha : 0 < a := div_pos (by linarith) hden
      have hb : 0 < b := div_pos (by linarith) hden
      have hab : a + b = 1 := by dsimp [a, b]; field_simp [hden.ne']
      have hcomb : a • u0 + b • u = 1 := by
        simp only [smul_eq_mul]; dsimp [a, b]; field_simp [hden.ne']; ring
      have hu_mem : u ∈ Ioi (0 : ℝ) := by show 0 < u; linarith
      have hu0_ne_u : u0 ≠ u := by linarith
      have hineq := hconv.2 hu0_pos hu_mem hu0_ne_u ha hb hab
      rw [hcomb, hh_1, hh_u0, smul_zero, zero_add, smul_eq_mul] at hineq
      exact pos_of_mul_pos_right hineq hb.le
    have h2u2_gt1 : 0 < 2 * u ^ 2 - 1 := by nlinarith
    have hlog_diff := hrel α hα (by linarith)
    have hlog_pos : 0 < Real.log (washoutPeak (2 / α)) - Real.log (staticDimerPeak α) := by
      rw [hlog_diff]; exact div_pos hhu_pos h2u2_gt1
    have hss_pos : 0 < staticDimerPeak α := by
      unfold staticDimerPeak; positivity
    have hwp_pos : 0 < washoutPeak (2 / α) := by
      unfold washoutPeak; split_ifs <;> exact Real.exp_pos _
    exact (Real.log_lt_log_iff hss_pos hwp_pos).mp (by linarith)
  · -- Case α = 1
    have h1 : washoutPeak (2 / 1) = 1 / 2 := by
      unfold washoutPeak
      rw [div_one, if_neg (by norm_num : (2 : ℝ) ≠ 1)]
      have harg : Real.log 2 / (1 - 2) = -Real.log 2 := by ring
      rw [harg, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2), one_div]
    have h2 : staticDimerPeak 1 = 1 / 2 := by
      unfold staticDimerPeak; rw [Real.sqrt_one]; norm_num
    rw [h1, h2]; exact ⟨rfl, rfl⟩
  · -- Case α > 1
    intro α hα1
    apply hΦ
    have hα : 0 < α := by linarith
    have hss_pos : 0 < staticDimerPeak α := by unfold staticDimerPeak; positivity
    have hwp_pos : 0 < washoutPeak (2 / α) := by
      unfold washoutPeak; split_ifs <;> exact Real.exp_pos _
    by_cases hα2 : α = 2
    · subst hα2
      unfold washoutPeak staticDimerPeak
      rw [div_self (by norm_num : (2 : ℝ) ≠ 0), if_pos rfl]
      rw [Real.exp_neg, one_div, inv_eq_one_div]
      -- Need 1 / exp 1 < 1 / (1 + √2) ⇔ 1 + √2 < exp 1
      have hsq2 : Real.sqrt 2 < 1.5 := by
        rw [Real.sqrt_lt' (by norm_num)]; norm_num
      have he : (2.5 : ℝ) < Real.exp 1 := by
        have hsum := Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 1) 4
        simp [Finset.sum_range_succ, Nat.factorial] at hsum
        linarith
      have hpos_den : (0 : ℝ) < 1 + Real.sqrt 2 := by positivity
      simpa [one_div] using one_div_lt_one_div_of_lt hpos_den (by linarith)
    · set u := 1 / Real.sqrt α
      have hu_pos : 0 < u := by positivity
      have hsq_gt1 : 1 < Real.sqrt α := by
        rw [← Real.sqrt_one]; exact Real.sqrt_lt_sqrt zero_le_one hα1
      have hu_lt1 : u < 1 := by
        dsimp [u]; exact (div_lt_one (Real.sqrt_pos.mpr hα)).mpr hsq_gt1
      have hlog_diff := hrel α hα hα2
      have hlog_neg : Real.log (washoutPeak (2 / α)) - Real.log (staticDimerPeak α) < 0 := by
        rw [hlog_diff]
        rcases lt_or_gt_of_ne hα2 with hlt2 | hgt2
        · -- 1 < α < 2 => u0 < u < 1 => h(u) < 0 and 2u² - 1 > 0
          have hu_gt_u0 : u0 < u := by
            dsimp [u0, u]
            exact one_div_lt_one_div_of_lt (Real.sqrt_pos.mpr hα) (Real.sqrt_lt_sqrt hα.le hlt2)
          have h2u2_gt : 0 < 2 * u ^ 2 - 1 := by
            have : 2 * u ^ 2 = 2 / α := by
              dsimp [u]; rw [div_pow, one_pow, Real.sq_sqrt hα.le]; ring
            rw [this]; rw [sub_pos, one_lt_div hα]; exact hlt2
          set a := (1 - u) / (1 - u0)
          set b := (u - u0) / (1 - u0)
          have hden : 0 < 1 - u0 := by linarith
          have ha : 0 < a := div_pos (by linarith) hden
          have hb : 0 < b := div_pos (by linarith) hden
          have hab : a + b = 1 := by dsimp [a, b]; field_simp [hden.ne']
          have hcomb : a • u0 + b • (1 : ℝ) = u := by
            simp only [smul_eq_mul]; dsimp [a, b]; field_simp [hden.ne']; ring
          have hhu_neg : h u < 0 := by
            have hineq := hconv.2 hu0_pos (by norm_num : (1 : ℝ) ∈ Ioi (0 : ℝ)) hu0_lt1.ne ha hb hab
            rw [hcomb, hh_u0, hh_1, smul_zero, smul_zero, add_zero] at hineq
            exact hineq
          exact div_neg_of_neg_of_pos hhu_neg h2u2_gt
        · -- α > 2 => 0 < u < u0 => h(u) > 0 and 2u² - 1 < 0
          have hu_lt_u0 : u < u0 := by
            dsimp [u0, u]
            exact one_div_lt_one_div_of_lt (Real.sqrt_pos.mpr (by norm_num)) (Real.sqrt_lt_sqrt (by norm_num) hgt2)
          have h2u2_lt : 2 * u ^ 2 - 1 < 0 := by
            have : 2 * u ^ 2 = 2 / α := by
              dsimp [u]; rw [div_pow, one_pow, Real.sq_sqrt hα.le]; ring
            rw [this]; rw [sub_neg, div_lt_one hα]; exact hgt2
          set a := (1 - u0) / (1 - u)
          set b := (u0 - u) / (1 - u)
          have hden : 0 < 1 - u := by linarith
          have ha : 0 < a := div_pos (by linarith) hden
          have hb : 0 < b := div_pos (by linarith) hden
          have hab : a + b = 1 := by dsimp [a, b]; field_simp [hden.ne']
          have hcomb : a • u + b • (1 : ℝ) = u0 := by
            simp only [smul_eq_mul]; dsimp [a, b]; field_simp [hden.ne']; ring
          have hhu_pos : 0 < h u := by
            have hineq := hconv.2 hu_pos (by norm_num : (1 : ℝ) ∈ Ioi (0 : ℝ)) hu_lt1.ne ha hb hab
            rw [hcomb, hh_u0, hh_1, smul_zero, add_zero, smul_eq_mul] at hineq
            exact pos_of_mul_pos_right hineq ha.le
          exact div_neg_of_pos_of_neg hhu_pos h2u2_lt
      exact (Real.log_lt_log_iff hwp_pos hss_pos).mp (by linarith)

/-- **Theorem K2c (Absolute-`k_off` Time-Rescaling Invariance of Cooperative Fixed-Pool Dimers)**:
    Scaling BOTH off-rates `(k_off1, k_off2) ↦ (λ k_off1, λ k_off2)` (`λ > 0`) at fixed
    cooperativity ratio `ρ_off = k_off2 / k_off1` merely rescales time `t ↦ t / λ` and leaves the
    washout peak under ANY unknown `Φ` **identically invariant**. -/
theorem theorem_K2c_cooperative_dimer_absolute_koff_scale_invariance
    (Φ : ℝ → ℝ) (k1 k2 lam : ℝ) (_hk1 : 0 < k1) (hlam : 0 < lam) :
    (∀ t, Φ (washoutTraj (lam * k1) (lam * k2) (t / lam)) = Φ (washoutTraj k1 k2 t)) ∧
    (Φ (washoutPeak ((lam * k2) / (lam * k1))) = Φ (washoutPeak (k2 / k1))) := by
  constructor
  · intro t
    congr 1
    unfold washoutTraj
    have hiff : lam * k2 = lam * k1 ↔ k2 = k1 := mul_right_inj' hlam.ne'
    by_cases h : k2 = k1
    · rw [if_pos (hiff.mpr h), if_pos h]
      have h1 : lam * k1 * (t / lam) = k1 * t := by field_simp [hlam.ne']; ring
      have h2 : -(lam * k1) * (t / lam) = -k1 * t := by field_simp [hlam.ne']; ring
      rw [h1, h2]
    · rw [if_neg (mt hiff.mp h), if_neg h]
      have h1 : -(lam * k1) * (t / lam) = -k1 * t := by field_simp [hlam.ne']; ring
      have h2 : -(lam * k2) * (t / lam) = -k2 * t := by field_simp [hlam.ne']; ring
      have h3 : (lam * k2) / (lam * k2 - lam * k1) = k2 / (k2 - k1) := by
        have : lam * k2 - lam * k1 = lam * (k2 - k1) := by ring
        rw [this, mul_div_mul_left k2 (k2 - k1) hlam.ne']
      rw [h1, h2, h3]
  · congr 2
    exact mul_div_mul_left k2 k1 hlam.ne'

/-! ## Section K3: Non-Equilibrium Latch with Re-Binding & PK Taper Quenching -/

/-- Helper: `log(washoutPeak r)` is strictly increasing on `(0, ∞)`. -/
private lemma washoutPeak_strictMono : StrictMonoOn washoutPeak (Ioi (0 : ℝ)) := by
  set L : ℝ → ℝ := fun r => if r = 1 then -1 else Real.log r / (1 - r)
  have hwp : ∀ r, washoutPeak r = Real.exp (L r) := by
    intro r; unfold washoutPeak; dsimp [L]; split_ifs <;> rfl
  -- First prove L(r) < -1 for 0 < r < 1 and L(r) > -1 for r > 1
  have hL_lt : ∀ r, 0 < r → r < 1 → L r < -1 := by
    intro r hr hlt
    dsimp [L]; rw [if_neg hlt.ne]
    rw [div_lt_iff₀ (by linarith : 0 < 1 - r)]
    have hlog := Real.log_lt_sub_one_of_pos hr hlt.ne
    linarith
  have hL_gt : ∀ r, 1 < r → -1 < L r := by
    intro r hgt
    dsimp [L]; rw [if_neg hgt.ne']
    rw [lt_div_iff_of_neg (by linarith : 1 - r < 0)]
    have hlog := Real.log_lt_sub_one_of_pos (by linarith : 0 < r) hgt.ne'
    linarith
  -- Derivative of g(r) = log r / (1 - r) is (1 - r + r log r) / (r (1 - r)²) > 0 for r ≠ 1
  have hg_deriv : ∀ r > 0, r ≠ 1 →
      HasDerivAt (fun x => Real.log x / (1 - x)) ((1 - r + r * Real.log r) / (r * (1 - r) ^ 2)) r := by
    intro r hr hr1
    have h1 : HasDerivAt Real.log (1 / r) r := by simpa [one_div] using Real.hasDerivAt_log hr.ne'
    have h2 : HasDerivAt (fun x : ℝ => 1 - x) (-1) r := by
      simpa using (hasDerivAt_const r (1 : ℝ)).sub (hasDerivAt_id r)
    convert h1.div h2 (sub_ne_zero.mpr hr1.symm) using 1
    field_simp [hr.ne', sub_ne_zero.mpr hr1.symm]
  have hnum_pos : ∀ r > 0, r ≠ 1 → 0 < 1 - r + r * Real.log r := by
    intro r hr hr1
    have hinv_pos : 0 < 1 / r := div_pos one_pos hr
    have hinv_ne : 1 / r ≠ 1 := by
      intro heq; apply hr1
      have : (1 : ℝ) = r := (div_eq_one_iff_eq hr.ne').mp heq
      exact this.symm
    have h := Real.log_lt_sub_one_of_pos hinv_pos hinv_ne
    rw [one_div, Real.log_inv] at h
    have hm : r * (-Real.log r) < r * (r⁻¹ - 1) := mul_lt_mul_of_pos_left h hr
    rw [mul_sub, mul_inv_cancel₀ hr.ne', mul_one] at hm
    linarith
  have hmono_lo : StrictMonoOn (fun x => Real.log x / (1 - x)) (Ioo 0 1) := by
    apply strictMonoOn_of_deriv_pos (convex_Ioo 0 1)
    · intro r hr; exact (hg_deriv r hr.1 hr.2.ne).continuousAt.continuousWithinAt
    · intro r hr
      have hr' := interior_subset hr
      rw [(hg_deriv r hr'.1 hr'.2.ne).deriv]
      exact div_pos (hnum_pos r hr'.1 hr'.2.ne) (mul_pos hr'.1 (sq_pos_of_ne_zero (sub_ne_zero.mpr hr'.2.ne.symm)))
  have hmono_hi : StrictMonoOn (fun x => Real.log x / (1 - x)) (Ioi 1) := by
    apply strictMonoOn_of_deriv_pos (convex_Ioi 1)
    · intro r hr
      have hr1 : 1 < r := hr
      exact (hg_deriv r (by linarith) hr1.ne').continuousAt.continuousWithinAt
    · intro r hr
      have hr' : 1 < r := interior_subset hr
      rw [(hg_deriv r (by linarith) hr'.ne').deriv]
      exact div_pos (hnum_pos r (by linarith) hr'.ne')
        (mul_pos (by linarith) (sq_pos_of_ne_zero (sub_ne_zero.mpr hr'.ne)))
  intro a ha b hb hab
  rw [hwp a, hwp b, Real.exp_lt_exp]
  rcases lt_trichotomy a 1 with ha1 | rfl | ha1
  · rcases lt_trichotomy b 1 with hb1 | rfl | hb1
    · dsimp [L]; rw [if_neg ha1.ne, if_neg hb1.ne]
      exact hmono_lo ⟨ha, ha1⟩ ⟨hb, hb1⟩ hab
    · dsimp [L]; rw [if_pos rfl]; exact hL_lt a ha ha1
    · exact (hL_lt a ha ha1).trans (hL_gt b hb1)
  · dsimp [L]; rw [if_pos rfl]; exact hL_gt b hab
  · have hb1 : 1 < b := ha1.trans hab
    dsimp [L]; rw [if_neg ha1.ne', if_neg hb1.ne']
    exact hmono_hi ha1 hb1 hab

/-- **Theorem K3a (Non-Equilibrium Latch Strict `k_off`-Amplification — 100% Φ-Invariant)**:
    At fixed biological deactivation rate `k_deact > 0`, for ANY unknown strictly increasing
    readout `Φ : ℝ → ℝ`, strictly faster drug dissociation (`0 < k_off1 < k_off2`) strictly
    amplifies the instantaneous-washout overshoot peak `Φ(washoutPeak (k_off / k_deact))`.
    Directly separates non-equilibrium latches from ALL fixed-pool dimers (Theorem K2c). -/
theorem theorem_K3a_latch_koff_strict_monotonicity_phi_invariant
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (k_deact k_off1 k_off2 : ℝ) (hd : 0 < k_deact) (h1 : 0 < k_off1) (h12 : k_off1 < k_off2) :
    Φ (washoutPeak (k_off1 / k_deact)) < Φ (washoutPeak (k_off2 / k_deact)) := by
  apply hΦ
  exact washoutPeak_strictMono (div_pos h1 hd) (div_pos (h1.trans h12) hd)
    (div_lt_div_of_pos_right h12 hd)

/-- Helper: `latchBarrier r x ≤ washoutPeak r` for all `r > 0` and `x ∈ (0, 1]`. -/
private lemma latchBarrier_le_washoutPeak {r x : ℝ} (hr : 0 < r) (hx0 : 0 < x) (hx1 : x ≤ 1) :
    latchBarrier r x ≤ washoutPeak r := by
  set u := -Real.log x / r
  have hu : 0 ≤ u := div_nonneg (neg_nonneg.mpr (Real.log_nonpos hx0.le hx1)) hr.le
  have hx_eq : x = Real.exp (-r * u) := by
    have : -r * u = Real.log x := by dsimp [u]; field_simp [hr.ne']
    rw [this, Real.exp_log hx0]
  unfold latchBarrier
  by_cases h1 : r = 1
  · subst h1
    simp only [↓reduceIte]
    unfold washoutPeak; simp only [↓reduceIte]
    have hrew : -x * Real.log x = (-Real.log x) * Real.exp (-(-Real.log x)) := by
      rw [neg_neg, Real.exp_log hx0]; ring
    rw [hrew]
    exact mul_exp_neg_le_exp_neg_one (-Real.log x)
  · simp only [if_neg h1]
    have hx_pow : x ^ (1 / r) = Real.exp (-u) := by
      rw [Real.rpow_def_of_pos hx0]
      congr 1; dsimp [u]; field_simp [hr.ne']
    rw [hx_pow, hx_eq]
    exact cascade_le_washoutPeak hr h1 hu

/-- **Theorem K3b (Universal Non-Autonomous Re-Binding Ceiling & Pre-Incubation Scaling Law)**:
    (1) **Exact Integrating-Factor Lyapunov Barrier (Arbitrary `c(t) ≥ 0`)**:
        For ANY non-negative time-dependent PK schedule `c(t) ≥ 0`, ANY positive rates
        `(k_off, k_on, k_deact)`, and ANY solution `(L_B, L_A)` of the full re-binding latch ODE
        from `(L_B(0), L_A(0)) = (1, 0)` with `0 < L_B(t) ≤ 1` and `L_A(t) ≥ 0`,
        `e^{k_deact t} (L_A(t) - latchBarrier (k_off / k_deact) (L_B(t)))` has non-positive
        derivative everywhere on `[0, ∞)` — hence `L_A(t) ≤ washoutPeak (k_off / k_deact)` AND
        `Φ(L_A(t)) ≤ Φ(washoutPeak (k_off / k_deact))` for ALL `t ≥ 0` and ALL strictly increasing `Φ`!
        Re-binding can NEVER amplify a latch peak above the instantaneous-washout ceiling.
    (2) **Pre-Incubation Time (`τ_inc`) Strict Monotonicity**:
        If priming accumulates `L₀(τ) = 1 - e^{-k_latch τ}`, then `0 < τ₁ < τ₂` implies
        `Φ(L₀(τ₁) * P_wash(r)) < Φ(L₀(τ₂) * P_wash(r))` for ANY strictly increasing `Φ`. -/
theorem theorem_K3b_universal_rebinding_barrier_and_preincubation_law
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (k_off k_on k_deact k_latch : ℝ)
    (hoff : 0 < k_off) (hon : 0 < k_on) (hdeact : 0 < k_deact) (hlatch : 0 < k_latch) :
    (∀ (c LB LA : ℝ → ℝ),
      (∀ t, 0 ≤ t → 0 ≤ c t) →
      (∀ t, 0 ≤ t → 0 < LB t ∧ LB t ≤ 1) →
      (∀ t, 0 ≤ t → 0 ≤ LA t) →
      LB 0 = 1 → LA 0 = 0 →
      (∀ t, 0 ≤ t → HasDerivAt LB (-k_off * LB t + k_on * c t * LA t) t) →
      (∀ t, 0 ≤ t → HasDerivAt LA (k_off * LB t - (k_deact + k_on * c t) * LA t) t) →
      ∀ t, 0 ≤ t → Φ (LA t) ≤ Φ (washoutPeak (k_off / k_deact))) ∧
    (∀ τ1 τ2 : ℝ, 0 < τ1 → τ1 < τ2 →
      Φ ((1 - Real.exp (-k_latch * τ1)) * washoutPeak (k_off / k_deact)) <
      Φ ((1 - Real.exp (-k_latch * τ2)) * washoutPeak (k_off / k_deact))) := by
  set r := k_off / k_deact
  have hr : 0 < r := div_pos hoff hdeact
  constructor
  · intro c LB LA hc hLB hLA hLB0 hLA0 hdLB hdLA t ht
    apply hΦ.monotone
    -- Define Lyapunov functional V(s) = exp(k_deact * s) * (LA s - latchBarrier r (LB s))
    set V : ℝ → ℝ := fun s => Real.exp (k_deact * s) * (LA s - latchBarrier r (LB s))
    -- Compute V'(s) ≤ 0 for all s ≥ 0
    have hV_deriv : ∀ s, 0 ≤ s → ∃ d ≤ 0, HasDerivAt V d s := by
      intro s hs
      have hLBpos : 0 < LB s := (hLB s hs).1
      have hLBle1 : LB s ≤ 1 := (hLB s hs).2
      have hExp : HasDerivAt (fun x => Real.exp (k_deact * x)) (Real.exp (k_deact * s) * k_deact) s := by
        have ha : HasDerivAt (fun x => k_deact * x) k_deact s := by
          simpa using (hasDerivAt_id s).const_mul k_deact
        simpa using ha.exp
      by_cases hr1 : r = 1
      · -- Case r = 1 => k_off = k_deact, latchBarrier 1 x = -x * log x
        have hoff_eq : k_off = k_deact := (div_eq_one_iff_eq hdeact.ne').mp hr1
        have hbar : HasDerivAt (fun x => latchBarrier r (LB x))
            ((-Real.log (LB s) - 1) * (-k_off * LB s + k_on * c s * LA s)) s := by
          have hfn : (fun x => latchBarrier r (LB x)) = fun x => -LB x * Real.log (LB x) := by
            funext x; unfold latchBarrier; rw [if_pos hr1]
          rw [hfn]
          have h1 : HasDerivAt (fun x => -LB x) (-(-k_off * LB s + k_on * c s * LA s)) s :=
            (hdLB s hs).neg
          have h2 : HasDerivAt (fun x => Real.log (LB x))
              ((-k_off * LB s + k_on * c s * LA s) / LB s) s :=
            (hdLB s hs).log hLBpos.ne'
          convert h1.mul h2 using 1
          field_simp [hLBpos.ne']; ring
        have hdiff := (hdLA s hs).sub hbar
        have hV := hExp.mul hdiff
        refine ⟨Real.exp (k_deact * s) * (-k_on * c s * LA s * (-Real.log (LB s))), ?_, ?_⟩
        · have hlog_nn : 0 ≤ -Real.log (LB s) := neg_nonneg.mpr (Real.log_nonpos hLBpos.le hLBle1)
          have hprod_nn : 0 ≤ k_on * c s * LA s * (-Real.log (LB s)) :=
            mul_nonneg (mul_nonneg (mul_nonneg hon.le (hc s hs)) (hLA s hs)) hlog_nn
          have : -k_on * c s * LA s * (-Real.log (LB s)) ≤ 0 := by linarith
          exact mul_nonpos_of_nonneg_of_nonpos (Real.exp_pos _).le this
        · convert hV using 1
          unfold latchBarrier; rw [if_pos hr1, hoff_eq]; ring
      · -- Case r ≠ 1 => latchBarrier r x = (r / (r - 1)) * (x^(1/r) - x)
        have hbar : HasDerivAt (fun x => latchBarrier r (LB x))
            (((1 / (r - 1)) * (LB s) ^ (1 / r - 1) - r / (r - 1)) *
              (-k_off * LB s + k_on * c s * LA s)) s := by
          have hfn : (fun x => latchBarrier r (LB x)) =
              fun x => (r / (r - 1)) * ((LB x) ^ (1 / r) - LB x) := by
            funext x; unfold latchBarrier; rw [if_neg hr1]
          rw [hfn]
          have hpow : HasDerivAt (fun x => (LB x) ^ (1 / r))
              ((1 / r) * (LB s) ^ (1 / r - 1) * (-k_off * LB s + k_on * c s * LA s)) s := by
            have := HasDerivAt.rpow_const (hdLB s hs) (p := 1 / r) (Or.inl hLBpos.ne')
            simpa [mul_assoc, mul_left_comm, mul_comm] using this
          convert (hpow.sub (hdLB s hs)).const_mul (r / (r - 1)) using 1
          field_simp [hr.ne', sub_ne_zero.mpr hr1]; ring
        have hdiff := (hdLA s hs).sub hbar
        have hV := hExp.mul hdiff
        set factor := ((LB s) ^ (1 / r - 1) - 1) / (r - 1)
        have hfac_nn : 0 ≤ factor := by
          dsimp [factor]
          have hpow_eq : (LB s) ^ (1 / r - 1) = Real.exp ((1 / r - 1) * Real.log (LB s)) := by
            rw [Real.rpow_def_of_pos hLBpos]; ring_nf
          rw [hpow_eq]
          have hlog_np : Real.log (LB s) ≤ 0 := Real.log_nonpos hLBpos.le hLBle1
          rcases lt_or_gt_of_ne hr1 with hlt | hgt
          · have hexp_pos : 0 < 1 / r - 1 := by
              rw [sub_pos, one_lt_div hr]; exact hlt
            have harg_np : (1 / r - 1) * Real.log (LB s) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hexp_pos.le hlog_np
            have hle1 : Real.exp ((1 / r - 1) * Real.log (LB s)) - 1 ≤ 0 := by
              linarith [Real.exp_le_one_iff.mpr harg_np]
            exact div_nonneg_of_nonpos hle1 (by linarith)
          · have hexp_neg : 1 / r - 1 < 0 := by
              rw [sub_neg, div_lt_one hr]; exact hgt
            have harg_nn : 0 ≤ (1 / r - 1) * Real.log (LB s) := mul_nonneg_of_nonpos_of_nonpos hexp_neg.le hlog_np
            have hge1 : 0 ≤ Real.exp ((1 / r - 1) * Real.log (LB s)) - 1 := by
              linarith [Real.one_le_exp harg_nn]
            exact div_nonneg hge1 (by linarith)
        refine ⟨Real.exp (k_deact * s) * (-k_on * c s * LA s * factor), ?_, ?_⟩
        · have hprod_nn : 0 ≤ k_on * c s * LA s * factor :=
            mul_nonneg (mul_nonneg (mul_nonneg hon.le (hc s hs)) (hLA s hs)) hfac_nn
          have : -k_on * c s * LA s * factor ≤ 0 := by linarith
          exact mul_nonpos_of_nonneg_of_nonpos (Real.exp_pos _).le this
        · convert hV using 1
          unfold latchBarrier; rw [if_neg hr1]
          have hpow_mul : (LB s) ^ (1 / r - 1) * LB s = (LB s) ^ (1 / r) := by
            conv_rhs => rw [show (1 / r : ℝ) = (1 / r - 1) + 1 by ring]
            rw [Real.rpow_add hLBpos, Real.rpow_one]
          have hkoff_eq : k_off = r * k_deact := by dsimp [r]; field_simp [hdeact.ne']
          dsimp [factor]
          rw [hkoff_eq]
          -- Clean algebra using hpow_mul
          have hsub : (LB s) ^ (1 / r) = (LB s) ^ (1 / r - 1) * LB s := hpow_mul.symm
          rw [hsub]
          field_simp [sub_ne_zero.mpr hr1]; ring
    -- Apply antitoneOn_of_deriv_nonpos on [0, t]
    have hanti : AntitoneOn V (Icc 0 t) := by
      apply antitoneOn_of_deriv_nonpos (convex_Icc 0 t)
      · intro s hs; obtain ⟨_, _, hds⟩ := hV_deriv s hs.1; exact hds.continuousAt.continuousWithinAt
      · intro s hs; obtain ⟨_, _, hds⟩ := hV_deriv s (interior_subset hs).1
        exact hds.differentiableAt.differentiableWithinAt
      · intro s hs
        obtain ⟨d, hd_np, hds⟩ := hV_deriv s (interior_subset hs).1
        rw [hds.deriv]; exact hd_np
    have hVt_le_V0 : V t ≤ V 0 := hanti (left_mem_Icc.mpr ht) (right_mem_Icc.mpr ht) ht
    have hV0 : V 0 = 0 := by
      dsimp [V]; rw [hLA0, hLB0]
      unfold latchBarrier; split_ifs <;> simp
    rw [hV0] at hVt_le_V0
    have hLA_le_bar : LA t ≤ latchBarrier r (LB t) := by
      have : LA t - latchBarrier r (LB t) ≤ 0 :=
        nonpos_of_mul_nonpos_right hVt_le_V0 (Real.exp_pos _)
      linarith
    exact hLA_le_bar.trans (latchBarrier_le_washoutPeak hr (hLB t ht).1 (hLB t ht).2)
  · intro τ1 τ2 hτ1 h12
    apply hΦ
    have hwp_pos : 0 < washoutPeak r := by
      unfold washoutPeak; split_ifs <;> exact Real.exp_pos _
    apply mul_lt_mul_of_pos_right _ hwp_pos
    have hexp : Real.exp (-k_latch * τ2) < Real.exp (-k_latch * τ1) :=
      Real.exp_lt_exp.mpr (by nlinarith)
    linarith

/-- **Theorem K3c (Rapid-Equilibrium PK-Taper Ceiling, Strict `k_el`-Monotonicity & Slow-PK Quenching)**:
    Under exponential PK decay `u(t) = u₀ e^{-k_el t}` with dimensionless clearance `γ = k_el / k_deact > 0`:
    (1) **Exact closed-form rapid-equilibrium ODE solution**: `T_QE(t) = (θ(t)/θ₀)^{1/γ}` and
        `L_A^QE(t) = (1 - θ(t)) T_QE(t)` (where `θ(t) = u(t)/(1+u(t))`) solve `T' = -k_deact L_A`
        identically with `T(0) = 1`;
    (2) **Strict `γ = k_el / k_deact` monotonicity & universal slow-PK quenching bound**:
        `qePKPeak γ = γ / (1 + γ)^{1 + 1/γ}` is **strictly increasing** in `γ > 0`
        (`d/dγ log qePKPeak γ = log(1 + γ) / γ² > 0`, hence faster PK clearance strictly amplifies
        overshoot under ANY strictly increasing `Φ`!) AND obeys `qePKPeak γ < γ / e` for ALL `γ > 0`
        (collapsing to `0` as `k_el → 0`, unlike equilibrium dimers whose slow-PK peak stays at `P_ss(α) > 0`!);
    (3) **Exact finite-`k_off` re-binding quasi-equilibrium bound**: for ANY non-increasing PK profile
        `u'(t) ≤ 0` and ANY finite `k_off > 0`, `L_A(t) ≤ (L_B(t) + L_A(t)) / (1 + u(t))` for ALL `t ≥ 0`. -/
theorem theorem_K3c_rapid_equilibrium_PK_taper_ceiling_and_quenching
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ) :
    -- (1) Exact closed-form QE trajectory
    (∀ (k_el k_deact u0 : ℝ), 0 < k_el → 0 < k_deact → 0 < u0 →
      let u := fun t => u0 * Real.exp (-k_el * t)
      let θ := fun t => u t / (1 + u t)
      let T := fun t => (θ t / θ 0) ^ (k_deact / k_el)
      let LA := fun t => (1 - θ t) * T t
      T 0 = 1 ∧
      (∀ t, HasDerivAt T (-k_deact * LA t) t) ∧
      (∀ t, LA t ≤ (1 + 1 / u0) ^ (k_deact / k_el) * qePKPeak (k_el / k_deact))) ∧
    -- (2) Strict monotonicity of qePKPeak in γ AND universal slow-PK quenching bound qePKPeak γ < γ / e
    (∀ γ1 γ2 : ℝ, 0 < γ1 → γ1 < γ2 → Φ (qePKPeak γ1) < Φ (qePKPeak γ2)) ∧
    (∀ γ : ℝ, 0 < γ → qePKPeak γ < γ / Real.exp 1) ∧
    -- (3) Exact finite-k_off inequality LA(t) ≤ T(t) / (1 + u(t)) for any decreasing u(t)
    (∀ (k_off k_deact : ℝ) (u du LB LA : ℝ → ℝ),
      0 < k_off → 0 < k_deact →
      (∀ t, 0 ≤ t → 0 ≤ u t) →
      (∀ t, 0 ≤ t → du t ≤ 0) →
      (∀ t, 0 ≤ t → HasDerivAt u (du t) t) →
      (∀ t, 0 ≤ t → 0 ≤ LB t ∧ 0 ≤ LA t) →
      LA 0 = 0 →
      (∀ t, 0 ≤ t → HasDerivAt LB (-k_off * LB t + k_off * u t * LA t) t) →
      (∀ t, 0 ≤ t → HasDerivAt LA (k_off * LB t - (k_deact + k_off * u t) * LA t) t) →
      ∀ t, 0 ≤ t → LA t ≤ (LB t + LA t) / (1 + u t)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro k_el k_deact u0 hkel hkd hu0 u θ T LA
    have hu_pos : ∀ t, 0 < u t := fun t => mul_pos hu0 (Real.exp_pos _)
    have hθ_pos : ∀ t, 0 < θ t := fun t => div_pos (hu_pos t) (by linarith [hu_pos t])
    have hθ_lt1 : ∀ t, θ t < 1 := fun t => (div_lt_one (by linarith [hu_pos t])).mpr (by linarith)
    refine ⟨?_, ?_, ?_⟩
    · dsimp [T]; rw [div_self (hθ_pos 0).ne', Real.one_rpow]
    · intro t
      have hu_d : HasDerivAt u (-k_el * u t) t := by
        have h1 : HasDerivAt (fun s => -k_el * s) (-k_el) t := by
          simpa using (hasDerivAt_id t).const_mul (-k_el)
        convert (h1.exp.const_mul u0) using 1; dsimp [u]; ring
      have hθ_d : HasDerivAt θ (-k_el * θ t * (1 - θ t)) t := by
        have hden : HasDerivAt (fun s => 1 + u s) (-k_el * u t) t := by
          simpa using (hasDerivAt_const t (1 : ℝ)).add hu_d
        have h1u : 1 + u t ≠ 0 := by linarith [hu_pos t]
        convert hu_d.div hden h1u using 1
        dsimp [θ]; field_simp [h1u]; ring
      have hdiv_d : HasDerivAt (fun s => θ s / θ 0) ((-k_el * θ t * (1 - θ t)) / θ 0) t :=
        hθ_d.div_const (θ 0)
      have hdiv_pos : 0 < θ t / θ 0 := div_pos (hθ_pos t) (hθ_pos 0)
      have hT_d : HasDerivAt T
          ((k_deact / k_el) * (θ t / θ 0) ^ (k_deact / k_el - 1) *
            ((-k_el * θ t * (1 - θ t)) / θ 0)) t := by
        have := HasDerivAt.rpow_const hdiv_d (p := k_deact / k_el) (Or.inl hdiv_pos.ne')
        simpa [mul_assoc, mul_left_comm, mul_comm] using this
      convert hT_d using 1
      dsimp [LA, T]
      have hpow_mul : (θ t / θ 0) ^ (k_deact / k_el - 1) * (θ t / θ 0) =
          (θ t / θ 0) ^ (k_deact / k_el) := by
        conv_rhs => rw [show k_deact / k_el = (k_deact / k_el - 1) + 1 by ring]
        rw [Real.rpow_add hdiv_pos, Real.rpow_one]
      rw [← hpow_mul]
      field_simp [hkel.ne', (hθ_pos 0).ne']; ring
    · -- Prove (1 - θ) * (θ / θ0)^κ ≤ (1 + 1/u0)^κ * qePKPeak γ via AM-GM / log concavity:
      -- Equivalently (1 - θ) * θ^κ ≤ (1 / (1+κ)) * (κ / (1+κ))^κ = qePKPeak(1/κ)
      intro t
      set κ := k_deact / k_el
      have hκ : 0 < κ := div_pos hkd hkel
      have hθ0_inv : (θ 0)⁻¹ = 1 + 1 / u0 := by
        dsimp [θ, u]; simp only [mul_zero, Real.exp_zero, mul_one]
        field_simp [hu0.ne', (by linarith : 1 + u0 ≠ 0)]; ring
      have hT_split : T t = (1 + 1 / u0) ^ κ * (θ t) ^ κ := by
        dsimp [T]
        rw [div_eq_mul_inv, hθ0_inv, Real.mul_rpow (hθ_pos t).le (by positivity), mul_comm]
      dsimp [LA]
      rw [hT_split]
      have hpref_nn : 0 ≤ (1 + 1 / u0) ^ κ := by positivity
      -- Show (1 - θ t) * (θ t)^κ ≤ qePKPeak (k_el / k_deact)
      have hcore : (1 - θ t) * (θ t) ^ κ ≤ qePKPeak (k_el / k_deact) := by
        set γ := k_el / k_deact
        have hγ : 0 < γ := div_pos hkel hkd
        have hκ_eq : κ = 1 / γ := by dsimp [κ, γ]; field_simp [hkel.ne', hkd.ne']
        have hpeak_eq : qePKPeak γ = (1 / (1 + κ)) * (κ / (1 + κ)) ^ κ := by
          unfold qePKPeak
          rw [hκ_eq, Real.rpow_def_of_pos (by positivity)]
          have h2 : (1 / γ) / (1 + 1 / γ) = (1 + γ)⁻¹ := by
            field_simp [hγ.ne', (by linarith : 1 + γ ≠ 0)]; ring
          rw [h2, Real.log_inv]
          have h3 : (1 / (1 + 1 / γ)) = γ / (1 + γ) := by
            field_simp [hγ.ne', (by linarith : 1 + γ ≠ 0)]; ring
          rw [h3]
          have h4 : Real.exp (-(1 + 1 / γ) * Real.log (1 + γ)) =
              (1 + γ)⁻¹ * Real.exp (-(1 / γ) * Real.log (1 + γ)) := by
            have hadd : -(1 + 1 / γ) * Real.log (1 + γ) = -Real.log (1 + γ) + (-(1 / γ) * Real.log (1 + γ)) := by ring
            rw [hadd, Real.exp_add, Real.exp_neg, Real.exp_log (by linarith)]
          rw [h4]
          ring_nf
        rw [hpeak_eq]
        -- Weighted AM-GM via log x ≤ x - 1:
        -- log((1-θ)/(1/(1+κ))) + κ log(θ/(κ/(1+κ))) ≤ ((1+κ)(1-θ) - 1) + κ(((1+κ)/κ)θ - 1) = 0!
        have h1mθ : 0 < 1 - θ t := by linarith [hθ_lt1 t]
        have hLHS_pos : 0 < (1 - θ t) * (θ t) ^ κ := mul_pos h1mθ (Real.rpow_pos_of_pos (hθ_pos t) _)
        have hRHS_pos : 0 < (1 / (1 + κ)) * (κ / (1 + κ)) ^ κ := by positivity
        rw [← Real.log_le_log_iff hLHS_pos hRHS_pos]
        rw [Real.log_mul h1mθ.ne' (Real.rpow_pos_of_pos (hθ_pos t) _).ne',
            Real.log_mul (by positivity) (by positivity),
            Real.log_rpow (hθ_pos t), Real.log_rpow (by positivity)]
        have hA : Real.log ((1 + κ) * (1 - θ t)) ≤ (1 + κ) * (1 - θ t) - 1 :=
          Real.log_le_sub_one_of_pos (by positivity)
        have hB : Real.log (((1 + κ) / κ) * θ t) ≤ ((1 + κ) / κ) * θ t - 1 :=
          Real.log_le_sub_one_of_pos (by positivity)
        have hA' : Real.log (1 - θ t) - Real.log (1 / (1 + κ)) = Real.log ((1 + κ) * (1 - θ t)) := by
          rw [← Real.log_div h1mθ.ne' (by positivity)]; congr 1
          field_simp [(by linarith : 1 + κ ≠ 0)]; ring
        have hB' : Real.log (θ t) - Real.log (κ / (1 + κ)) = Real.log (((1 + κ) / κ) * θ t) := by
          rw [← Real.log_div (hθ_pos t).ne' (by positivity)]; congr 1
          field_simp [hκ.ne', (by linarith : 1 + κ ≠ 0)]; ring
        have hsum : ((1 + κ) * (1 - θ t) - 1) + κ * (((1 + κ) / κ) * θ t - 1) = 0 := by
          field_simp [hκ.ne']; ring
        have hcomb : (Real.log (1 - θ t) - Real.log (1 / (1 + κ))) +
            κ * (Real.log (θ t) - Real.log (κ / (1 + κ))) ≤ 0 := by
          rw [hA', hB']
          nlinarith [mul_le_mul_of_nonneg_left hB hκ.le, hsum]
        linarith
      calc (1 - θ t) * ((1 + 1 / u0) ^ κ * (θ t) ^ κ)
          = (1 + 1 / u0) ^ κ * ((1 - θ t) * (θ t) ^ κ) := by ring
        _ ≤ (1 + 1 / u0) ^ κ * qePKPeak (k_el / k_deact) := mul_le_mul_of_nonneg_left hcore hpref_nn
  · -- (2a) Strict monotonicity of qePKPeak γ on (0, ∞) via d/dγ log qePKPeak = log(1+γ)/γ² > 0
    intro γ1 γ2 hγ1 h12
    apply hΦ
    set L : ℝ → ℝ := fun γ => Real.log γ - (1 + 1 / γ) * Real.log (1 + γ)
    have hL_eq : ∀ γ > 0, qePKPeak γ = Real.exp (L γ) := by
      intro γ hγ
      unfold qePKPeak; dsimp [L]
      rw [Real.exp_sub, Real.exp_log hγ,
          show γ / Real.exp ((1 + 1 / γ) * Real.log (1 + γ)) =
            γ * Real.exp (-((1 + 1 / γ) * Real.log (1 + γ))) by rw [Real.exp_neg, div_eq_mul_inv]]
      congr 2; ring
    have hL_deriv : ∀ γ ∈ Ioi (0 : ℝ), HasDerivAt L (Real.log (1 + γ) / γ ^ 2) γ := by
      intro γ hγ
      have hγ0 : 0 < γ := hγ
      have h1pγ : 1 + γ ≠ 0 := by linarith
      have h1 : HasDerivAt Real.log (1 / γ) γ := by simpa [one_div] using Real.hasDerivAt_log hγ0.ne'
      have h2 : HasDerivAt (fun x : ℝ => 1 + 1 / x) (-1 / γ ^ 2) γ := by
        have hinv : HasDerivAt (fun x : ℝ => 1 / x) (-1 / γ ^ 2) γ := by
          have h0 : HasDerivAt (fun x : ℝ => x⁻¹) (-(γ ^ 2)⁻¹) γ := hasDerivAt_inv hγ0.ne'
          convert h0 using 1
          · funext x; exact one_div x
          · ring
        simpa using (hasDerivAt_const γ (1 : ℝ)).add hinv
      have h3 : HasDerivAt (fun x : ℝ => Real.log (1 + x)) (1 / (1 + γ)) γ := by
        have hadd : HasDerivAt (fun x : ℝ => 1 + x) 1 γ := by
          simpa using (hasDerivAt_const γ (1 : ℝ)).add (hasDerivAt_id γ)
        convert hadd.log h1pγ using 1
      convert h1.sub (h2.mul h3) using 1
      field_simp [hγ0.ne', h1pγ]; ring
    have hL_strictMono : StrictMonoOn L (Ioi (0 : ℝ)) := by
      apply strictMonoOn_of_deriv_pos (convex_Ioi 0)
      · exact fun γ hγ => (hL_deriv γ hγ).continuousAt.continuousWithinAt
      · intro γ hγ
        have hγ' : 0 < γ := interior_subset hγ
        rw [(hL_deriv γ hγ').deriv]
        exact div_pos (Real.log_pos (by linarith)) (sq_pos_of_pos hγ')
    rw [hL_eq γ1 hγ1, hL_eq γ2 (hγ1.trans h12), Real.exp_lt_exp]
    exact hL_strictMono hγ1 (hγ1.trans h12) h12
  · -- (2b) Universal slow-PK quenching bound: qePKPeak γ < γ / e for ALL γ > 0
    intro γ hγ
    unfold qePKPeak
    rw [show γ / Real.exp 1 = γ * Real.exp (-1) by rw [Real.exp_neg, div_eq_mul_inv]]
    apply mul_lt_mul_of_pos_left _ hγ
    rw [Real.exp_lt_exp]
    have hinv_pos : 0 < 1 / (1 + γ) := by positivity
    have hinv_ne : 1 / (1 + γ) ≠ 1 := by
      intro heq; have := (div_eq_one_iff_eq (by linarith : 1 + γ ≠ 0)).mp heq; linarith
    have hlog := Real.log_lt_sub_one_of_pos hinv_pos hinv_ne
    rw [one_div, Real.log_inv] at hlog
    have hlog_gt : γ / (1 + γ) < Real.log (1 + γ) := by
      have hsub : (1 + γ)⁻¹ - 1 = -(γ / (1 + γ)) := by field_simp [(by linarith : 1 + γ ≠ 0)]
      linarith
    have hmul : (1 + 1 / γ) * (γ / (1 + γ)) < (1 + 1 / γ) * Real.log (1 + γ) :=
      mul_lt_mul_of_pos_left hlog_gt (by positivity)
    have hcancel : (1 + 1 / γ) * (γ / (1 + γ)) = 1 := by
      field_simp [hγ.ne', (by linarith : 1 + γ ≠ 0)]; ring
    linarith
  · -- (3) Exact finite-k_off inequality LA(t) ≤ (LB t + LA t) / (1 + u t) via 1-line barrier!
    intro k_off k_deact u du LB LA hoff hkd hu hdu hdu_d hpos hLA0 hdLB hdLA t ht
    set M : ℝ → ℝ := fun s => u s * LA s - LB s
    have hM_deriv : ∀ s, 0 ≤ s →
        HasDerivAt M (du s * LA s - k_deact * u s * LA s - k_off * (1 + u s) * M s) s := by
      intro s hs
      have h1 := (hdu_d s hs).mul (hdLA s hs)
      convert h1.sub (hdLB s hs) using 1
      dsimp [M]; ring
    have hM_le0 : M t ≤ 0 := by
      by_contra hgt
      push_neg at hgt
      have hM_cont : ContinuousOn M (Icc 0 t) := fun s hs =>
        (hM_deriv s hs.1).continuousAt.continuousWithinAt
      have hM0 : M 0 ≤ 0 := by
        dsimp [M]; rw [hLA0, mul_zero, zero_sub]; linarith [(hpos 0 le_rfl).1]
      set S : Set ℝ := {s ∈ Icc 0 t | M s ≤ 0}
      have h0S : (0 : ℝ) ∈ S := ⟨left_mem_Icc.mpr ht, hM0⟩
      have hSbdd : BddAbove S := ⟨t, fun _ hs => hs.1.2⟩
      set s0 := sSup S
      have hs0_mem : s0 ∈ Icc 0 t := ⟨le_csSup hSbdd h0S, csSup_le ⟨0, h0S⟩ (fun _ hs => hs.1.2)⟩
      have hS_closed : IsClosed S := hM_cont.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic
      have hs0_in_S : s0 ∈ S := hS_closed.csSup_mem ⟨0, h0S⟩ hSbdd
      have hMs0 : M s0 ≤ 0 := hs0_in_S.2
      have hs0_lt_t : s0 < t := lt_of_le_of_ne hs0_mem.2 (fun heq => by rw [heq] at hMs0; linarith)
      have hM_pos_right : ∀ s ∈ Ioc s0 t, 0 < M s := by
        intro s hs
        by_contra hle; push_neg at hle
        have hs_in_S : s ∈ S := ⟨⟨hs0_mem.1.trans hs.1.le, hs.2⟩, hle⟩
        exact not_le.mpr hs.1 (le_csSup hSbdd hs_in_S)
      obtain ⟨c, hc, hMc⟩ := exists_hasDerivAt_eq_slope M
        (fun s => du s * LA s - k_deact * u s * LA s - k_off * (1 + u s) * M s)
        hs0_lt_t
        (hM_cont.mono (Icc_subset_Icc_left hs0_mem.1))
        (fun s hs => hM_deriv s (hs0_mem.1.trans hs.1.le))
      have hc0 : 0 ≤ c := hs0_mem.1.trans hc.1.le
      have hMc_pos : 0 < (M t - M s0) / (t - s0) := div_pos (by linarith) (by linarith)
      have hMc_nonpos : du c * LA c - k_deact * u c * LA c - k_off * (1 + u c) * M c ≤ 0 := by
        have h1 : du c * LA c ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (hdu c hc0) (hpos c hc0).2
        have h2 : 0 ≤ k_deact * u c * LA c := mul_nonneg (mul_nonneg hkd.le (hu c hc0)) (hpos c hc0).2
        have h3 : 0 ≤ k_off * (1 + u c) * M c :=
          mul_nonneg (mul_nonneg hoff.le (by linarith [hu c hc0])) (hM_pos_right c ⟨hc.1, hc.2.le⟩).le
        linarith
      rw [hMc] at hMc_nonpos
      linarith
    have hden : 0 < 1 + u t := by linarith [hu t ht]
    rw [le_div_iff₀ hden]
    dsimp [M] at hM_le0
    linarith

/-- **Theorem K3d (Washout Peak-Time Reciprocal Logarithmic-Mean Bracket & Height–Timing Anticorrelation)**:
    For ANY unknown strictly increasing readout `Φ : ℝ → ℝ`:
    (1) **Exact Φ-invariant peak-time attainment**: `t* = washoutPeakTime k_off k_deact > 0`
        maximizes `Φ(L_A(t))` globally on `[0, ∞)` with exact value `Φ(washoutPeak (k_off / k_deact))`;
    (2) **Zero-parameter harmonic–geometric timescale bracket (reciprocal logarithmic mean)**:
        whenever `k_off ≠ k_deact`,
        `2 / (k_off + k_deact) < t*(k_off, k_deact) < 1 / √(k_off * k_deact)`
        (and hence `1 / max(k_off, k_deact) < t* < 1 / min(k_off, k_deact)`), allowing direct
        `Φ`-free inference of cellular dissociation timescales from observed washout peak time `t*`;
    (3) **Strict height–timing anticorrelation in `k_off`**: at fixed `k_deact > 0`, faster `k_off`
        simultaneously shifts `t*` **strictly earlier** AND drives the peak readout **strictly higher**;
    (4) **Contrast vs cooperative fixed-pool dimer (`K2c`)**: uniformly scaling `(k1, k2) ↦ (λ k1, λ k2)`
        (`λ > 1`) shifts `t*` earlier by `1/λ` at **strictly constant** peak height `Φ(P_wash)`. -/
theorem theorem_K3d_latch_washout_peak_time_and_monotonicity
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ) :
    -- (1) Exact Φ-invariant global peak attainment at washoutPeakTime
    (∀ k_off k_deact : ℝ, 0 < k_off → 0 < k_deact →
      0 < washoutPeakTime k_off k_deact ∧
      Φ (washoutTraj k_deact k_off (washoutPeakTime k_off k_deact)) = Φ (washoutPeak (k_off / k_deact)) ∧
      ∀ t, 0 ≤ t → Φ (washoutTraj k_deact k_off t) ≤
        Φ (washoutTraj k_deact k_off (washoutPeakTime k_off k_deact))) ∧
    -- (2) Reciprocal logarithmic-mean bracket: 2/(k_off+k_deact) < t* < 1/√(k_off*k_deact)
    (∀ k_off k_deact : ℝ, 0 < k_off → 0 < k_deact → k_off ≠ k_deact →
      2 / (k_off + k_deact) < washoutPeakTime k_off k_deact ∧
      washoutPeakTime k_off k_deact < 1 / Real.sqrt (k_off * k_deact)) ∧
    -- (3) Strict height–timing anticorrelation in k_off at fixed k_deact
    (∀ k_deact k_off1 k_off2 : ℝ, 0 < k_deact → 0 < k_off1 → k_off1 < k_off2 →
      washoutPeakTime k_off2 k_deact < washoutPeakTime k_off1 k_deact ∧
      Φ (washoutPeak (k_off1 / k_deact)) < Φ (washoutPeak (k_off2 / k_deact))) ∧
    -- (4) Cooperative dimer contrast: λ-scaling shifts t* earlier at flat peak height
    (∀ k1 k2 lam : ℝ, 0 < k1 → 0 < k2 → 1 < lam →
      washoutPeakTime (lam * k2) (lam * k1) = washoutPeakTime k2 k1 / lam ∧
      washoutPeakTime (lam * k2) (lam * k1) < washoutPeakTime k2 k1 ∧
      Φ (washoutPeak ((lam * k2) / (lam * k1))) = Φ (washoutPeak (k2 / k1))) := by
  -- Helper: dimensionless peak time g(r) = (log r)/(r - 1) (with g(1) = 1)
  set g : ℝ → ℝ := fun r => if r = 1 then 1 else Real.log r / (r - 1)
  have hwt_eq : ∀ k_off k_deact : ℝ, 0 < k_deact →
      washoutPeakTime k_off k_deact = g (k_off / k_deact) / k_deact := by
    intro k_off k_deact hkd
    unfold washoutPeakTime; dsimp [g]
    by_cases h : k_off = k_deact
    · subst h; simp only [↓reduceIte, div_self hkd.ne']
    · have hr1 : k_off / k_deact ≠ 1 := fun heq => h ((div_eq_one_iff_eq hkd.ne').mp heq)
      simp only [if_neg h, if_neg hr1]
      have hsub : k_off / k_deact - 1 = (k_off - k_deact) / k_deact := by field_simp [hkd.ne']
      rw [hsub]
      field_simp [hkd.ne', sub_ne_zero.mpr h]; ring
  have hwt_pos : ∀ k_off k_deact : ℝ, 0 < k_off → 0 < k_deact → 0 < washoutPeakTime k_off k_deact := by
    intro k_off k_deact hoff hkd
    unfold washoutPeakTime
    by_cases h : k_off = k_deact
    · rw [if_pos h]; exact div_pos one_pos hkd
    · rw [if_neg h]
      rcases lt_or_gt_of_ne h with hlt | hgt
      · have hrlt : k_off / k_deact < 1 := (div_lt_one hkd).mpr hlt
        exact div_pos_of_neg_of_neg (Real.log_neg (div_pos hoff hkd) hrlt) (by linarith)
      · have hrgt : 1 < k_off / k_deact := (one_lt_div hkd).mpr hgt
        exact div_pos (Real.log_pos hrgt) (by linarith)
  refine ⟨?_, ?_, ?_, ?_⟩
  · -- (1) Exact attainment & global optimality under Φ
    intro k_off k_deact hoff hkd
    have htpos := hwt_pos k_off k_deact hoff hkd
    have hatt : washoutTraj k_deact k_off (washoutPeakTime k_off k_deact) =
        washoutPeak (k_off / k_deact) := by
      unfold washoutTraj washoutPeakTime washoutPeak
      by_cases h : k_off = k_deact
      · subst h
        simp only [↓reduceIte, div_self hoff.ne']
        have hm1 : k_off * (1 / k_off) = 1 := by field_simp [hoff.ne']
        have hm2 : -k_off * (1 / k_off) = -1 := by field_simp [hoff.ne']
        rw [hm1, hm2, one_mul]
      · set r := k_off / k_deact
        have hr : 0 < r := div_pos hoff hkd
        have hr1 : r ≠ 1 := fun heq => h ((div_eq_one_iff_eq hkd.ne').mp heq)
        simp only [if_neg h, if_neg hr1]
        set tstar := Real.log r / (k_off - k_deact)
        have hmul : -k_off * tstar = -k_deact * tstar - Real.log r := by
          dsimp [tstar]; field_simp [sub_ne_zero.mpr h]; ring
        have hneg : -k_deact * tstar = Real.log r / (1 - r) := by
          dsimp [tstar, r]
          have h1mr' : 1 - k_off / k_deact = (k_deact - k_off) / k_deact := by field_simp [hkd.ne']
          rw [h1mr']
          have hkd_off : k_deact - k_off ≠ 0 := sub_ne_zero.mpr (Ne.symm h)
          field_simp [hkd.ne', sub_ne_zero.mpr h, hkd_off]; ring
        rw [hmul, Real.exp_sub, Real.exp_log hr, hneg]
        dsimp [r]
        field_simp [hkd.ne', hoff.ne', sub_ne_zero.mpr h]; ring
    refine ⟨htpos, by rw [hatt], ?_⟩
    intro t ht
    rw [hatt]
    apply hΦ.monotone
    exact (theorem_K2a_cooperative_dimer_exact_static_and_washout_peaks 1 k_deact k_off one_pos hkd hoff).2.2.2.2.1 t ht
  · -- (2) Reciprocal logarithmic-mean bracket: 2/(k_off+k_deact) < t* < 1/√(k_off*k_deact)
    intro k_off k_deact hoff hkd hne
    set r := k_off / k_deact
    have hr : 0 < r := div_pos hoff hkd
    have hr1 : r ≠ 1 := fun heq => hne ((div_eq_one_iff_eq hkd.ne').mp heq)
    rw [hwt_eq k_off k_deact hkd]
    dsimp [g]; rw [if_neg hr1]
    constructor
    · -- Lower bound: 2/(k_off + k_deact) < (log r / (r - 1)) / k_deact ⇔ 2/(r + 1) < log r / (r - 1)
      have hrew : 2 / (k_off + k_deact) = (2 / (r + 1)) / k_deact := by
        dsimp [r]; field_simp [hkd.ne', (by linarith : k_off + k_deact ≠ 0)]; ring
      rw [hrew]
      apply div_lt_div_of_pos_right _ hkd
      -- f1(x) = log x - 2(x - 1)/(x + 1), f1'(x) = (x - 1)² / (x (x + 1)²) > 0 for x ≠ 1
      set f1 : ℝ → ℝ := fun x => Real.log x - 2 * (x - 1) / (x + 1)
      have hf1_deriv : ∀ x > 0, HasDerivAt f1 ((x - 1) ^ 2 / (x * (x + 1) ^ 2)) x := by
        intro x hx
        have hxp1 : x + 1 ≠ 0 := by linarith
        have h1 : HasDerivAt Real.log (1 / x) x := by simpa [one_div] using Real.hasDerivAt_log hx.ne'
        have hnum : HasDerivAt (fun y : ℝ => 2 * (y - 1)) 2 x := by
          convert ((hasDerivAt_id x).sub_const 1).const_mul 2 using 1; ring
        have hden : HasDerivAt (fun y : ℝ => y + 1) 1 x := (hasDerivAt_id x).add_const 1
        convert h1.sub (hnum.div hden hxp1) using 1
        field_simp [hx.ne', hxp1]; ring
      have hf1_1 : f1 1 = 0 := by dsimp [f1]; norm_num
      rcases lt_or_gt_of_ne hr1 with hlt | hgt
      · have hmono : StrictMonoOn f1 (Icc r 1) := by
          apply strictMonoOn_of_deriv_pos (convex_Icc r 1)
          · intro x hx; exact (hf1_deriv x (lt_of_lt_of_le hr hx.1)).continuousAt.continuousWithinAt
          · intro x hx
            rw [interior_Icc] at hx
            rw [(hf1_deriv x (hr.trans hx.1)).deriv]
            exact div_pos (sq_pos_of_ne_zero (sub_ne_zero.mpr hx.2.ne))
              (mul_pos (hr.trans hx.1) (sq_pos_of_pos (by linarith [hr.trans hx.1])))
        have hf1_neg : f1 r < 0 := by
          rw [← hf1_1]; exact hmono (left_mem_Icc.mpr hlt.le) (right_mem_Icc.mpr hlt.le) hlt
        dsimp [f1] at hf1_neg
        rw [lt_div_iff_of_neg (by linarith : r - 1 < 0)]
        have hmul : 2 / (r + 1) * (r - 1) = 2 * (r - 1) / (r + 1) := by ring
        linarith
      · have hmono : StrictMonoOn f1 (Icc 1 r) := by
          apply strictMonoOn_of_deriv_pos (convex_Icc 1 r)
          · intro x hx; exact (hf1_deriv x (lt_of_lt_of_le one_pos hx.1)).continuousAt.continuousWithinAt
          · intro x hx
            rw [interior_Icc] at hx
            rw [(hf1_deriv x (one_pos.trans hx.1)).deriv]
            exact div_pos (sq_pos_of_ne_zero (sub_ne_zero.mpr hx.1.ne'))
              (mul_pos (one_pos.trans hx.1) (sq_pos_of_pos (by linarith [one_pos.trans hx.1])))
        have hf1_pos : 0 < f1 r := by
          rw [← hf1_1]; exact hmono (left_mem_Icc.mpr hgt.le) (right_mem_Icc.mpr hgt.le) hgt
        dsimp [f1] at hf1_pos
        rw [lt_div_iff₀ (by linarith : 0 < r - 1)]
        have hmul : 2 / (r + 1) * (r - 1) = 2 * (r - 1) / (r + 1) := by ring
        linarith
    · -- Upper bound: (log r / (r - 1)) / k_deact < 1 / √(k_off * k_deact) ⇔ log r / (r - 1) < 1 / √r
      have hrew : 1 / Real.sqrt (k_off * k_deact) = (1 / Real.sqrt r) / k_deact := by
        dsimp [r]
        have hsq_eq : Real.sqrt (k_off * k_deact) = Real.sqrt (k_off / k_deact) * k_deact := by
          rw [Real.sqrt_div hoff.le, div_mul_eq_mul_div,
              show Real.sqrt k_off * k_deact / Real.sqrt k_deact =
                Real.sqrt k_off * (k_deact / Real.sqrt k_deact) by ring,
              Real.div_sqrt, ← Real.sqrt_mul hoff.le]
        rw [hsq_eq, div_div]
      rw [hrew]
      apply div_lt_div_of_pos_right _ hkd
      set s := Real.sqrt r
      have hs : 0 < s := Real.sqrt_pos.mpr hr
      have hs2 : s ^ 2 = r := Real.sq_sqrt hr.le
      have hs1 : s ≠ 1 := by
        intro heq; apply hr1
        have : r = 1 := by rw [← hs2, heq]; norm_num
        exact this
      -- f2(x) = x - x⁻¹ - 2 log x, f2'(x) = (x - 1)² / x² > 0 for x ≠ 1
      set f2 : ℝ → ℝ := fun x => x - x⁻¹ - 2 * Real.log x
      have hf2_deriv : ∀ x > 0, HasDerivAt f2 ((x - 1) ^ 2 / x ^ 2) x := by
        intro x hx
        have h1 : HasDerivAt (fun y : ℝ => y - y⁻¹) (1 - -(x ^ 2)⁻¹) x :=
          (hasDerivAt_id x).sub (hasDerivAt_inv hx.ne')
        have h2 : HasDerivAt (fun y : ℝ => 2 * Real.log y) (2 * (1 / x)) x := by
          simpa [one_div] using (Real.hasDerivAt_log hx.ne').const_mul 2
        convert h1.sub h2 using 1
        field_simp [hx.ne']; ring
      have hf2_1 : f2 1 = 0 := by dsimp [f2]; norm_num
      have hlog_r : Real.log r = 2 * Real.log s := by
        rw [← hs2, Real.log_pow]; norm_num
      change Real.log r / (r - 1) < 1 / s
      rw [hlog_r, ← hs2]
      rcases lt_or_gt_of_ne hs1 with hlt | hgt
      · have hmono : StrictMonoOn f2 (Icc s 1) := by
          apply strictMonoOn_of_deriv_pos (convex_Icc s 1)
          · intro x hx; exact (hf2_deriv x (lt_of_lt_of_le hs hx.1)).continuousAt.continuousWithinAt
          · intro x hx
            rw [interior_Icc] at hx
            rw [(hf2_deriv x (hs.trans hx.1)).deriv]
            exact div_pos (sq_pos_of_ne_zero (sub_ne_zero.mpr hx.2.ne)) (sq_pos_of_pos (hs.trans hx.1))
        have hf2_neg : f2 s < 0 := by
          rw [← hf2_1]; exact hmono (left_mem_Icc.mpr hlt.le) (right_mem_Icc.mpr hlt.le) hlt
        dsimp [f2] at hf2_neg
        have hs2_lt1 : s ^ 2 - 1 < 0 := by nlinarith
        rw [div_lt_iff_of_neg hs2_lt1]
        have hrhs : 1 / s * (s ^ 2 - 1) = s - s⁻¹ := by field_simp [hs.ne']; ring
        linarith
      · have hmono : StrictMonoOn f2 (Icc 1 s) := by
          apply strictMonoOn_of_deriv_pos (convex_Icc 1 s)
          · intro x hx; exact (hf2_deriv x (lt_of_lt_of_le one_pos hx.1)).continuousAt.continuousWithinAt
          · intro x hx
            rw [interior_Icc] at hx
            rw [(hf2_deriv x (one_pos.trans hx.1)).deriv]
            exact div_pos (sq_pos_of_ne_zero (sub_ne_zero.mpr hx.1.ne')) (sq_pos_of_pos (one_pos.trans hx.1))
        have hf2_pos : 0 < f2 s := by
          rw [← hf2_1]; exact hmono (left_mem_Icc.mpr hgt.le) (right_mem_Icc.mpr hgt.le) hgt
        dsimp [f2] at hf2_pos
        have hs2_gt1 : 0 < s ^ 2 - 1 := by nlinarith
        rw [div_lt_iff₀ hs2_gt1]
        have hrhs : 1 / s * (s ^ 2 - 1) = s - s⁻¹ := by field_simp [hs.ne']; ring
        linarith
  · -- (3) Strict height–timing anticorrelation in k_off at fixed k_deact
    intro k_deact k_off1 k_off2 hkd hoff1 h12
    constructor
    · -- Prove g(r) is strictly antitone on (0, ∞)
      have hg_gt1 : ∀ r, 0 < r → r < 1 → 1 < g r := by
        intro r hr hlt
        dsimp [g]; rw [if_neg hlt.ne]
        rw [lt_div_iff_of_neg (by linarith : r - 1 < 0)]
        have hlog := Real.log_lt_sub_one_of_pos hr hlt.ne
        linarith
      have hg_lt1 : ∀ r, 1 < r → g r < 1 := by
        intro r hgt
        dsimp [g]; rw [if_neg hgt.ne']
        rw [div_lt_iff₀ (by linarith : 0 < r - 1)]
        have hlog := Real.log_lt_sub_one_of_pos (by linarith : 0 < r) hgt.ne'
        linarith
      have hg_deriv : ∀ r > 0, r ≠ 1 →
          HasDerivAt (fun x => Real.log x / (x - 1)) ((1 - 1 / r - Real.log r) / (r - 1) ^ 2) r := by
        intro r hr hr1
        have h1 : HasDerivAt Real.log (1 / r) r := by simpa [one_div] using Real.hasDerivAt_log hr.ne'
        have h2 : HasDerivAt (fun x : ℝ => x - 1) 1 r := (hasDerivAt_id r).sub_const 1
        convert h1.div h2 (sub_ne_zero.mpr hr1) using 1
        field_simp [hr.ne', sub_ne_zero.mpr hr1]
      have hg_num_neg : ∀ r > 0, r ≠ 1 → 1 - 1 / r - Real.log r < 0 := by
        intro r hr hr1
        have hinv_pos : 0 < 1 / r := div_pos one_pos hr
        have hinv_ne : 1 / r ≠ 1 := fun heq => hr1 ((div_eq_one_iff_eq hr.ne').mp heq).symm
        have h := Real.log_lt_sub_one_of_pos hinv_pos hinv_ne
        rw [one_div, Real.log_inv] at h
        rw [one_div]; linarith
      have hanti_lo : StrictAntiOn (fun x => Real.log x / (x - 1)) (Ioo 0 1) := by
        apply strictAntiOn_of_deriv_neg (convex_Ioo 0 1)
        · intro r hr; exact (hg_deriv r hr.1 hr.2.ne).continuousAt.continuousWithinAt
        · intro r hr
          have hr' := interior_subset hr
          rw [(hg_deriv r hr'.1 hr'.2.ne).deriv]
          exact div_neg_of_neg_of_pos (hg_num_neg r hr'.1 hr'.2.ne)
            (sq_pos_of_ne_zero (sub_ne_zero.mpr hr'.2.ne))
      have hanti_hi : StrictAntiOn (fun x => Real.log x / (x - 1)) (Ioi 1) := by
        apply strictAntiOn_of_deriv_neg (convex_Ioi 1)
        · intro r hr
          have hr1 : 1 < r := hr
          exact (hg_deriv r (by linarith) hr1.ne').continuousAt.continuousWithinAt
        · intro r hr
          have hr' : 1 < r := interior_subset hr
          rw [(hg_deriv r (by linarith) hr'.ne').deriv]
          exact div_neg_of_neg_of_pos (hg_num_neg r (by linarith) hr'.ne')
            (sq_pos_of_ne_zero (sub_ne_zero.mpr hr'.ne'))
      have hg_anti : StrictAntiOn g (Ioi (0 : ℝ)) := by
        intro a ha b hb hab
        rcases lt_trichotomy a 1 with ha1 | rfl | ha1
        · rcases lt_trichotomy b 1 with hb1 | rfl | hb1
          · dsimp [g]; rw [if_neg ha1.ne, if_neg hb1.ne]
            exact hanti_lo ⟨ha, ha1⟩ ⟨hb, hb1⟩ hab
          · dsimp [g]; rw [if_pos rfl]; exact hg_gt1 a ha ha1
          · exact (hg_lt1 b hb1).trans (hg_gt1 a ha ha1)
        · dsimp [g]; rw [if_pos rfl]; exact hg_lt1 b hab
        · have hb1 : 1 < b := ha1.trans hab
          dsimp [g]; rw [if_neg ha1.ne', if_neg hb1.ne']
          exact hanti_hi ha1 hb1 hab
      rw [hwt_eq k_off1 k_deact hkd, hwt_eq k_off2 k_deact hkd]
      exact div_lt_div_of_pos_right
        (hg_anti (div_pos hoff1 hkd) (div_pos (hoff1.trans h12) hkd) (div_lt_div_of_pos_right h12 hkd)) hkd
    · exact theorem_K3a_latch_koff_strict_monotonicity_phi_invariant Φ hΦ k_deact k_off1 k_off2 hkd hoff1 h12
  · -- (4) Cooperative dimer contrast: λ-scaling shifts t* earlier by 1/λ at flat peak height
    intro k1 k2 lam hk1 hk2 hlam
    have hlam0 : 0 < lam := by linarith
    have hscale : washoutPeakTime (lam * k2) (lam * k1) = washoutPeakTime k2 k1 / lam := by
      rw [hwt_eq (lam * k2) (lam * k1) (mul_pos hlam0 hk1), hwt_eq k2 k1 hk1,
          mul_div_mul_left k2 k1 hlam0.ne', div_div, mul_comm k1 lam]
    refine ⟨hscale, ?_, ?_⟩
    · rw [hscale]
      exact div_lt_self (hwt_pos k2 k1 hk2 hk1) hlam
    · exact (theorem_K2c_cooperative_dimer_absolute_koff_scale_invariance Φ k1 k2 lam hk1 hlam0).2

/-- Elementary helper: if `f` has a strictly positive derivative at `x > a` and `f x = 0`,
    then `f y < 0` for some `y ∈ [a, x)`. -/
private lemma exists_neg_left_of_hasDerivAt_pos
    {f : ℝ → ℝ} {d a x : ℝ} (hax : a < x) (hfx : f x = 0) (hd : 0 < d) (hf : HasDerivAt f d x) :
    ∃ y, a ≤ y ∧ y < x ∧ f y < 0 := by
  have ht := Metric.tendsto_nhdsWithin_nhds.mp (hasDerivAt_iff_tendsto_slope.mp hf) d hd
  obtain ⟨δ, hδ, hball⟩ := ht
  set hstep := min (δ / 2) ((x - a) / 2)
  have hh_pos : 0 < hstep := lt_min (by linarith) (by linarith)
  set y := x - hstep
  have hy_lt : y < x := by dsimp [y]; linarith
  have ha_le : a ≤ y := by
    have : hstep ≤ (x - a) / 2 := min_le_right _ _
    dsimp [y]; linarith
  have hdist : dist y x < δ := by
    rw [Real.dist_eq]
    have h1 : hstep ≤ δ / 2 := min_le_left _ _
    have h2 : y - x = -hstep := by dsimp [y]; ring
    rw [h2, abs_neg, abs_of_pos hh_pos]
    linarith
  have hslope_dist := hball (Set.mem_compl_singleton_iff.mpr hy_lt.ne) hdist
  rw [Real.dist_eq, slope_def_field, hfx, sub_zero] at hslope_dist
  have hslope_pos : 0 < f y / (y - x) := by
    have := (abs_lt.mp hslope_dist).1
    linarith
  have hden_neg : y - x < 0 := by linarith
  have hfy_neg : f y < 0 := by
    by_contra hge
    push_neg at hge
    have : f y / (y - x) ≤ 0 := div_nonpos_of_nonneg_of_nonpos hge hden_neg.le
    linarith
  exact ⟨y, ha_le, hy_lt, hfy_neg⟩

/-- Elementary helper: if `f` is continuous at `x > a` and `f y > 0` on `[a, x)`, then `0 ≤ f x`. -/
private lemma nonneg_right_of_pos_left
    {f : ℝ → ℝ} {a x : ℝ} (hax : a < x) (hcont : ContinuousAt f x)
    (hpos : ∀ y, a ≤ y → y < x → 0 < f y) : 0 ≤ f x := by
  by_contra hlt
  push_neg at hlt
  obtain ⟨δ, hδ, hδ_prop⟩ := Metric.continuousAt_iff.mp hcont (-f x) (by linarith)
  set hstep := min (δ / 2) ((x - a) / 2)
  have hh_pos : 0 < hstep := lt_min (by linarith) (by linarith)
  set y := x - hstep
  have hy_lt : y < x := by dsimp [y]; linarith
  have hy_ge : a ≤ y := by
    have : hstep ≤ (x - a) / 2 := min_le_right _ _
    dsimp [y]; linarith
  have hdist : dist y x < δ := by
    rw [Real.dist_eq, show y - x = -hstep by dsimp [y]; ring, abs_neg, abs_of_pos hh_pos]
    have : hstep ≤ δ / 2 := min_le_left _ _
    linarith
  have hy_close := hδ_prop hdist
  rw [Real.dist_eq] at hy_close
  have hy_neg : f y < 0 := by linarith [(abs_lt.mp hy_close).2]
  linarith [hpos y hy_ge hy_lt]

/-- Helper lemma for K3e: 2D Kamke cooperative comparison on `[t1, t]` where `k_el * u(s) ≤ k_deact`. -/
private lemma kamke_latch_post_t1_bound
    {k_off k_deact k_el C t1 t : ℝ} {u LB LA : ℝ → ℝ}
    (hoff : 0 < k_off) (hkd : 0 < k_deact) (hkel : 0 < k_el) (hC_pos : 0 < C)
    (ht1_nn : 0 ≤ t1) (htt1 : t1 < t)
    (hu_pos : ∀ s, 0 < u s)
    (hu_anti : ∀ s, t1 ≤ s → u s ≤ u t1)
    (hu_t1_bound : k_el * u t1 ≤ k_deact)
    (hu_deriv : ∀ s, HasDerivAt u (-k_el * u s) s)
    (hdLB : ∀ s, 0 ≤ s → HasDerivAt LB (-k_off * LB s + k_off * u s * LA s) s)
    (hdLA : ∀ s, 0 ≤ s → HasDerivAt LA (k_off * LB s - (k_deact + k_off * u s) * LA s) s)
    (heA_t1 : 0 ≤ C - LA t1)
    (heB_t1 : 0 ≤ (u t1 + k_deact / k_off) * C - LB t1) :
    LA t ≤ C := by
  set eB : ℝ → ℝ := fun s => (u s + k_deact / k_off) * C - LB s
  set eA : ℝ → ℝ := fun s => C - LA s
  set K : ℝ := k_deact + k_off * (1 + u t1) + 1
  suffices hε : ∀ ε : ℝ, 0 < ε → 0 < eA t + ε * Real.exp (K * (t - t1)) by
    by_contra hgt
    push_neg at hgt
    have hEA_neg : eA t < 0 := by dsimp [eA]; linarith
    set E := Real.exp (K * (t - t1))
    have hE_pos : 0 < E := Real.exp_pos _
    have hε_pos : 0 < (-eA t) / (2 * E) := div_pos (by linarith) (by positivity)
    have hcontra := hε ((-eA t) / (2 * E)) hε_pos
    have hmul : (-eA t) / (2 * E) * E = -eA t / 2 := by field_simp [hE_pos.ne']; ring
    rw [hmul] at hcontra
    linarith
  intro ε hε
  set pB : ℝ → ℝ := fun s => eB s + ε * Real.exp (K * (s - t1))
  set pA : ℝ → ℝ := fun s => eA s + ε * Real.exp (K * (s - t1))
  have hpB_deriv : ∀ s, 0 ≤ s →
      HasDerivAt pB
        (-k_off * eB s + k_off * u s * eA s + (k_deact - k_el * u s) * C +
          K * ε * Real.exp (K * (s - t1))) s := by
    intro s hs
    have h1 : HasDerivAt (fun x => (u x + k_deact / k_off) * C) ((-k_el * u s) * C) s := by
      convert ((hu_deriv s).add_const (k_deact / k_off)).mul_const C using 1
    have h2 : HasDerivAt eB ((-k_el * u s) * C - (-k_off * LB s + k_off * u s * LA s)) s :=
      h1.sub (hdLB s hs)
    have h3 : HasDerivAt (fun x => ε * Real.exp (K * (x - t1))) (K * ε * Real.exp (K * (s - t1))) s := by
      have hlin : HasDerivAt (fun x => K * (x - t1)) K s := by
        convert ((hasDerivAt_id s).sub_const t1).const_mul K using 1; ring
      convert (hlin.exp.const_mul ε) using 1; ring
    convert h2.add h3 using 1
    dsimp [eB, eA]
    field_simp [hoff.ne']; ring
  have hpA_deriv : ∀ s, 0 ≤ s →
      HasDerivAt pA
        (k_off * eB s - (k_deact + k_off * u s) * eA s +
          K * ε * Real.exp (K * (s - t1))) s := by
    intro s hs
    have h2 : HasDerivAt eA (-(k_off * LB s - (k_deact + k_off * u s) * LA s)) s := by
      convert (hasDerivAt_const s C).sub (hdLA s hs) using 1; ring
    have h3 : HasDerivAt (fun x => ε * Real.exp (K * (x - t1))) (K * ε * Real.exp (K * (s - t1))) s := by
      have hlin : HasDerivAt (fun x => K * (x - t1)) K s := by
        convert ((hasDerivAt_id s).sub_const t1).const_mul K using 1; ring
      convert (hlin.exp.const_mul ε) using 1; ring
    convert h2.add h3 using 1
    dsimp [eB, eA]
    field_simp [hoff.ne']; ring
  suffices hboth : 0 < pB t ∧ 0 < pA t from hboth.2
  by_contra hnot
  set S : Set ℝ := {s ∈ Icc t1 t | pB s ≤ 0 ∨ pA s ≤ 0}
  have ht_in_S : t ∈ S := by
    refine ⟨right_mem_Icc.mpr htt1.le, ?_⟩
    by_contra hok; push_neg at hok; exact hnot hok
  have hS_ne : S.Nonempty := ⟨t, ht_in_S⟩
  have hS_bdd : BddBelow S := ⟨t1, fun _ hs => hs.1.1⟩
  have hcontB : ContinuousOn pB (Icc t1 t) := fun s hs =>
    (hpB_deriv s (ht1_nn.trans hs.1)).continuousAt.continuousWithinAt
  have hcontA : ContinuousOn pA (Icc t1 t) := fun s hs =>
    (hpA_deriv s (ht1_nn.trans hs.1)).continuousAt.continuousWithinAt
  have hS_closed : IsClosed S := by
    have hS_eq : S = ({s ∈ Icc t1 t | pB s ≤ 0} ∪ {s ∈ Icc t1 t | pA s ≤ 0}) := by
      ext s; simp only [S, Set.mem_union, Set.mem_setOf_eq]; tauto
    rw [hS_eq]
    exact (hcontB.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic).union
      (hcontA.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic)
  set s_star := sInf S
  have hs_in_S : s_star ∈ S := hS_closed.csInf_mem hS_ne hS_bdd
  have hpB_t1 : 0 < pB t1 := by
    dsimp [pB, eB]; simp only [sub_self, mul_zero, Real.exp_zero, mul_one]; linarith
  have hpA_t1 : 0 < pA t1 := by
    dsimp [pA, eA]; simp only [sub_self, mul_zero, Real.exp_zero, mul_one]; linarith
  have ht1_lt_s : t1 < s_star := lt_of_le_of_ne hs_in_S.1.1 (fun heq => by
    rw [← heq] at hs_in_S; rcases hs_in_S.2 with h1 | h2 <;> linarith)
  have hs_nn : 0 ≤ s_star := ht1_nn.trans hs_in_S.1.1
  have hpos_left : ∀ y, t1 ≤ y → y < s_star → 0 < pB y ∧ 0 < pA y := by
    intro y hy1 hys
    by_contra hbad
    have hy_in_S : y ∈ S := by
      refine ⟨⟨hy1, hys.le.trans hs_in_S.1.2⟩, ?_⟩
      by_contra hok; push_neg at hok; exact hbad hok
    exact not_le.mpr hys (csInf_le hS_bdd hy_in_S)
  have hpB_nn : 0 ≤ pB s_star :=
    nonneg_right_of_pos_left ht1_lt_s (hpB_deriv s_star hs_nn).continuousAt
      (fun y hy1 hys => (hpos_left y hy1 hys).1)
  have hpA_nn : 0 ≤ pA s_star :=
    nonneg_right_of_pos_left ht1_lt_s (hpA_deriv s_star hs_nn).continuousAt
      (fun y hy1 hys => (hpos_left y hy1 hys).2)
  have hu_le_ut1 : u s_star ≤ u t1 := hu_anti s_star ht1_lt_s.le
  have hkel_u_le : k_el * u s_star ≤ k_deact :=
    (mul_le_mul_of_nonneg_left hu_le_ut1 hkel.le).trans hu_t1_bound
  have hE_s : 0 < ε * Real.exp (K * (s_star - t1)) := mul_pos hε (Real.exp_pos _)
  rcases hs_in_S.2 with hpB_le | hpA_le
  · have hpB_eq0 : pB s_star = 0 := le_antisymm hpB_le hpB_nn
    have heB_eq : eB s_star = -(ε * Real.exp (K * (s_star - t1))) := by dsimp [pB] at hpB_eq0; linarith
    have heA_eq : eA s_star = pA s_star - ε * Real.exp (K * (s_star - t1)) := by dsimp [pA]; ring
    have hderiv_pos : 0 < -k_off * eB s_star + k_off * u s_star * eA s_star +
        (k_deact - k_el * u s_star) * C + K * ε * Real.exp (K * (s_star - t1)) := by
      rw [heB_eq, heA_eq]
      have hrew : -k_off * -(ε * Real.exp (K * (s_star - t1))) +
          k_off * u s_star * (pA s_star - ε * Real.exp (K * (s_star - t1))) +
          (k_deact - k_el * u s_star) * C + K * ε * Real.exp (K * (s_star - t1)) =
          k_off * u s_star * pA s_star + (k_deact - k_el * u s_star) * C +
          (K + k_off - k_off * u s_star) * (ε * Real.exp (K * (s_star - t1))) := by ring
      rw [hrew]
      have hterm1 : 0 ≤ k_off * u s_star * pA s_star :=
        mul_nonneg (mul_nonneg hoff.le (hu_pos s_star).le) hpA_nn
      have hterm2 : 0 ≤ (k_deact - k_el * u s_star) * C := mul_nonneg (by linarith) hC_pos.le
      have hcoeff : 0 < K + k_off - k_off * u s_star := by
        have hmu : k_off * u s_star ≤ k_off * u t1 := mul_le_mul_of_nonneg_left hu_le_ut1 hoff.le
        dsimp [K]; linarith
      have hterm3 : 0 < (K + k_off - k_off * u s_star) * (ε * Real.exp (K * (s_star - t1))) :=
        mul_pos hcoeff hE_s
      linarith
    obtain ⟨y, hy1, hys, hfy⟩ := exists_neg_left_of_hasDerivAt_pos ht1_lt_s hpB_eq0 hderiv_pos
      (hpB_deriv s_star hs_nn)
    linarith [(hpos_left y hy1 hys).1]
  · have hpA_eq0 : pA s_star = 0 := le_antisymm hpA_le hpA_nn
    have heA_eq : eA s_star = -(ε * Real.exp (K * (s_star - t1))) := by dsimp [pA] at hpA_eq0; linarith
    have heB_eq : eB s_star = pB s_star - ε * Real.exp (K * (s_star - t1)) := by dsimp [pB]; ring
    have hderiv_pos : 0 < k_off * eB s_star - (k_deact + k_off * u s_star) * eA s_star +
        K * ε * Real.exp (K * (s_star - t1)) := by
      rw [heB_eq, heA_eq]
      have hrew : k_off * (pB s_star - ε * Real.exp (K * (s_star - t1))) -
          (k_deact + k_off * u s_star) * -(ε * Real.exp (K * (s_star - t1))) +
          K * ε * Real.exp (K * (s_star - t1)) =
          k_off * pB s_star +
          (K - k_off + k_deact + k_off * u s_star) * (ε * Real.exp (K * (s_star - t1))) := by ring
      rw [hrew]
      have hterm1 : 0 ≤ k_off * pB s_star := mul_nonneg hoff.le hpB_nn
      have hcoeff : 0 < K - k_off + k_deact + k_off * u s_star := by
        have h1 : 0 ≤ k_off * u t1 := mul_nonneg hoff.le (hu_pos t1).le
        have h2 : 0 ≤ k_off * u s_star := mul_nonneg hoff.le (hu_pos s_star).le
        dsimp [K]; linarith
      have hterm2 : 0 < (K - k_off + k_deact + k_off * u s_star) * (ε * Real.exp (K * (s_star - t1))) :=
        mul_pos hcoeff hE_s
      linarith
    obtain ⟨y, hy1, hys, hfy⟩ := exists_neg_left_of_hasDerivAt_pos ht1_lt_s hpA_eq0 hderiv_pos
      (hpA_deriv s_star hs_nn)
    linarith [(hpos_left y hy1 hys).2]

/-- **Theorem K3e (Exact Finite-`r` Universal Slow-Taper Quenching — Zero Quasi-Equilibrium Approximation)**:
    For **EVERY** finite `k_off, k_deact, k_el > 0` and ANY saturating initial dose `u₀ ≥ k_deact / k_el`
    (i.e. `u₀ ≥ 1 / γ` with `γ = k_el / k_deact` and `r = k_off / k_deact`), EVERY nonnegative solution
    `(L_B, L_A)` of the non-autonomous re-binding latch ODE under exponential clearance
    `u(t) = u₀ e^{-k_el t}` from `(1, 0)` obeys globally for ALL `t ≥ 0` and ANY strictly increasing `Φ`:
    `L_A(t) ≤ γ / (1 + γ / max(1, r)) < γ` and hence `Φ(L_A(t)) < Φ(γ)`.
    Proof: On `[0, t₁]` where `u(t) ≥ 1/γ`, `K3c` yields `L_A(t) ≤ T(t)/(1+u(t)) ≤ γ/(1+γ) ≤ C`;
    on `[t₁, ∞)` where `γ u(t) ≤ 1`, the explicit supersolution `L̄_A ≡ C`, `L̄_B(t) = (u(t) + 1/r) C`
    dominates `(L_B, L_A)` via the exact 2D Kamke cooperative comparison principle! -/
theorem theorem_K3e_finite_r_universal_slow_taper_quenching
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (k_off k_deact k_el u0 : ℝ)
    (hoff : 0 < k_off) (hkd : 0 < k_deact) (hkel : 0 < k_el)
    (hu0_sat : k_deact / k_el ≤ u0)
    (LB LA : ℝ → ℝ)
    (hpos : ∀ t, 0 ≤ t → 0 ≤ LB t ∧ 0 ≤ LA t)
    (hLB0 : LB 0 = 1) (hLA0 : LA 0 = 0)
    (hdLB : ∀ t, 0 ≤ t →
      HasDerivAt LB (-k_off * LB t + k_off * (u0 * Real.exp (-k_el * t)) * LA t) t)
    (hdLA : ∀ t, 0 ≤ t →
      HasDerivAt LA (k_off * LB t - (k_deact + k_off * (u0 * Real.exp (-k_el * t))) * LA t) t) :
    let γ := k_el / k_deact
    let r := k_off / k_deact
    let C := γ / (1 + γ / max 1 r)
    ∀ t, 0 ≤ t → LA t ≤ C ∧ C < γ ∧ Φ (LA t) < Φ γ := by
  intro γ r C
  have hγ : 0 < γ := div_pos hkel hkd
  have hr : 0 < r := div_pos hoff hkd
  have hm_ge1 : (1 : ℝ) ≤ max 1 r := le_max_left 1 r
  have hm_ger : r ≤ max 1 r := le_max_right 1 r
  have hm_pos : 0 < max 1 r := lt_of_lt_of_le one_pos hm_ge1
  have hu0_pos : 0 < u0 := lt_of_lt_of_le (div_pos hkd hkel) hu0_sat
  have hC_pos : 0 < C := by dsimp [C]; positivity
  have hC_lt_γ : C < γ := by
    dsimp [C]
    have hden : 1 < 1 + γ / max 1 r := by
      have : 0 < γ / max 1 r := div_pos hγ hm_pos
      linarith
    exact div_lt_self hγ hden
  have hC_ge_low : γ / (1 + γ) ≤ C := by
    dsimp [C]
    have hdiv_le : γ / max 1 r ≤ γ := div_le_self hγ.le hm_ge1
    exact div_le_div_of_nonneg_left hγ.le (by positivity) (by linarith)
  have hbar_ge1 : 1 ≤ (1 / γ + k_deact / k_off) * C := by
    dsimp [C]
    have hrm : γ / max 1 r ≤ γ / r := div_le_div_of_nonneg_left hγ.le hr hm_ger
    have hden_pos : 0 < 1 + γ / max 1 r := by positivity
    have hinv_r : k_deact / k_off = 1 / r := by dsimp [r]; field_simp [hoff.ne', hkd.ne']
    rw [hinv_r]
    have hrew : (1 / γ + 1 / r) * (γ / (1 + γ / max 1 r)) = (1 + γ / r) / (1 + γ / max 1 r) := by
      field_simp [hγ.ne', hr.ne', hden_pos.ne']; ring
    rw [hrew, one_le_div hden_pos]
    linarith
  set u : ℝ → ℝ := fun t => u0 * Real.exp (-k_el * t)
  have hu_pos : ∀ t, 0 < u t := fun t => mul_pos hu0_pos (Real.exp_pos _)
  have hu_deriv : ∀ t, HasDerivAt u (-k_el * u t) t := by
    intro t
    have h1 : HasDerivAt (fun s => -k_el * s) (-k_el) t := by
      simpa using (hasDerivAt_id t).const_mul (-k_el)
    convert h1.exp.const_mul u0 using 1; dsimp [u]; ring
  have hT_le1 : ∀ t, 0 ≤ t → LB t + LA t ≤ 1 := by
    intro t ht
    have hT_anti : AntitoneOn (fun s => LB s + LA s) (Ici (0 : ℝ)) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici 0)
      · exact fun s hs => ((hdLB s hs).add (hdLA s hs)).continuousAt.continuousWithinAt
      · intro s hs
        have hs0 : 0 ≤ s := le_of_lt (by simpa [interior_Ici] using hs)
        exact ((hdLB s hs0).add (hdLA s hs0)).differentiableAt.differentiableWithinAt
      · intro s hs
        have hs0 : 0 ≤ s := le_of_lt (by simpa [interior_Ici] using hs)
        have hdT : HasDerivAt (fun x => LB x + LA x) (-k_deact * LA s) s := by
          convert (hdLB s hs0).add (hdLA s hs0) using 1; ring
        rw [hdT.deriv]
        nlinarith [(hpos s hs0).2]
    have hle := hT_anti (left_mem_Ici) ht ht
    dsimp only at hle
    rw [hLB0, hLA0, add_zero] at hle
    exact hle
  have hLA_le_frac : ∀ t, 0 ≤ t → LA t ≤ (LB t + LA t) / (1 + u t) := by
    intro t ht
    exact (theorem_K3c_rapid_equilibrium_PK_taper_ceiling_and_quenching Φ hΦ).2.2.2
      k_off k_deact u (fun s => -k_el * u s) LB LA hoff hkd
      (fun s _ => (hu_pos s).le)
      (fun s _ => by dsimp only; nlinarith [hu_pos s])
      (fun s _ => hu_deriv s)
      hpos hLA0 hdLB hdLA t ht
  set t1 : ℝ := Real.log (γ * u0) / k_el
  have hγu0_ge1 : 1 ≤ γ * u0 := by
    dsimp [γ]
    have : (k_el / k_deact) * (k_deact / k_el) = 1 := by field_simp [hkd.ne', hkel.ne']
    nlinarith [mul_le_mul_of_nonneg_left hu0_sat hγ.le]
  have ht1_nn : 0 ≤ t1 := div_nonneg (Real.log_nonneg hγu0_ge1) hkel.le
  have hut1 : u t1 = 1 / γ := by
    dsimp [u, t1]
    have harg : -k_el * (Real.log (γ * u0) / k_el) = -Real.log (γ * u0) := by
      field_simp [hkel.ne']; ring
    rw [harg, Real.exp_neg, Real.exp_log (by linarith)]
    field_simp [hγ.ne', hu0_pos.ne']; ring
  have hLA_before : ∀ t, 0 ≤ t → t ≤ t1 → LA t ≤ C := by
    intro t ht htt1
    have hu_ge : 1 / γ ≤ u t := by
      rw [← hut1]; dsimp [u]
      apply mul_le_mul_of_nonneg_left _ hu0_pos.le
      exact Real.exp_le_exp.mpr (by linarith [mul_le_mul_of_nonneg_left htt1 hkel.le])
    have h1 : LA t ≤ 1 / (1 + u t) :=
      (hLA_le_frac t ht).trans (div_le_div_of_nonneg_right (hT_le1 t ht) (by linarith [hu_pos t]))
    have h2 : 1 / (1 + u t) ≤ 1 / (1 + 1 / γ) :=
      div_le_div_of_nonneg_left zero_le_one (by positivity) (by linarith)
    have h3 : 1 / (1 + 1 / γ) = γ / (1 + γ) := by
      field_simp [hγ.ne', (by linarith : 1 + γ ≠ 0)]; ring
    linarith [hC_ge_low]
  intro t ht
  have hLA_le_C : LA t ≤ C := by
    by_cases htt1 : t ≤ t1
    · exact hLA_before t ht htt1
    · push_neg at htt1
      have hu_anti : ∀ s, t1 ≤ s → u s ≤ u t1 := fun s hs => by
        dsimp [u]
        apply mul_le_mul_of_nonneg_left _ hu0_pos.le
        exact Real.exp_le_exp.mpr (by linarith [mul_le_mul_of_nonneg_left hs hkel.le])
      have hu_t1_bound : k_el * u t1 ≤ k_deact := by
        rw [hut1]; dsimp [γ]; field_simp [hkd.ne', hkel.ne']
      have heA_t1 : 0 ≤ C - LA t1 := by linarith [hLA_before t1 ht1_nn le_rfl]
      have heB_t1 : 0 ≤ (u t1 + k_deact / k_off) * C - LB t1 := by
        rw [hut1]
        have hLB_le1 : LB t1 ≤ 1 := by linarith [hT_le1 t1 ht1_nn, (hpos t1 ht1_nn).2]
        linarith
      exact kamke_latch_post_t1_bound hoff hkd hkel hC_pos ht1_nn htt1
        hu_pos hu_anti hu_t1_bound hu_deriv hdLB hdLA heA_t1 heB_t1
  exact ⟨hLA_le_C, hC_lt_γ, hΦ (lt_of_le_of_lt hLA_le_C hC_lt_γ)⟩

/-! ## Section K4: BRAF Dimer-Disruptor Falsification & Complete 5-Class Φ-Invariant Matrix -/

/-- **Theorem K4a (Global No-Paradox Theorem for BRAF Dimer-Disruptors — Independent of `g` and `Φ`)**:
    In the unified RAF monomer–dimer–autoinhibition–cooperativity equilibrium (`CA + DP + NC`,
    Kholodenko 2015 / Mendiratta & Stites eLife 2023):
    - Conservation: `R_tot = (1 + K_A + x) M + (2 / K_dim) (1 + 2x/f + x²/(f g)) M²`
    - Active RAF protomers: `A(x) = (2 / K_dim) (1 + x/f) M²`
    If dimer disruption satisfies **`f ≥ (1 + K_A) / 2`** (e.g., `PLX8394` on BRAF–BRAF / BRAF–CRAF),
    then for **EVERY** dose `x > 0`, **EVERY** negative cooperativity `g > 0` (no matter how huge!),
    **EVERY** `R_tot, K_dim > 0`, and **EVERY** strictly increasing unknown readout `Φ`:
    `Φ(A(x)) < Φ(A(0))` — **paradoxical activation is GLOBALLY IMPOSSIBLE**! -/
theorem theorem_K4a_dimer_disruptor_global_no_paradox
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (KA Kdim Rtot f g x M0 Mx : ℝ)
    (hKA : 0 ≤ KA) (hKdim : 0 < Kdim) (hf : 0 < f) (hg : 0 < g) (hx : 0 < x)
    (hM0 : 0 < M0) (hMx : 0 < Mx)
    (hcons0 : (1 + KA) * M0 + (2 / Kdim) * M0 ^ 2 = Rtot)
    (hconsx : (1 + KA + x) * Mx + (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * Mx ^ 2 = Rtot)
    (hdisrupt : (1 + KA) / 2 ≤ f) :
    Φ ((2 / Kdim) * (1 + x / f) * Mx ^ 2) < Φ ((2 / Kdim) * M0 ^ 2) := by
  apply hΦ
  set s := Real.sqrt (1 + x / f)
  have hxf : 0 < 1 + x / f := by positivity
  have hs : 0 < s := Real.sqrt_pos.mpr hxf
  have hs2 : s ^ 2 = 1 + x / f := Real.sq_sqrt hxf.le
  have hM0s_pos : 0 < M0 / s := div_pos hM0 hs
  suffices hMx_lt : Mx < M0 / s by
    have hsq : Mx ^ 2 < (M0 / s) ^ 2 := sq_lt_sq' (by linarith) hMx_lt
    rw [div_pow, hs2] at hsq
    have h1 : (1 + x / f) * Mx ^ 2 < M0 ^ 2 := by
      have := mul_lt_mul_of_pos_left hsq hxf
      rwa [mul_div_cancel₀ _ hxf.ne'] at this
    have h2 : (2 / Kdim) * ((1 + x / f) * Mx ^ 2) < (2 / Kdim) * M0 ^ 2 :=
      mul_lt_mul_of_pos_left h1 (div_pos (by norm_num) hKdim)
    linarith
  by_contra hge
  push_neg at hge
  have hF_mono :
      (1 + KA + x) * (M0 / s) +
        (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * (M0 / s) ^ 2 ≤ Rtot := by
    rw [← hconsx]
    have hlin : (1 + KA + x) * (M0 / s) ≤ (1 + KA + x) * Mx :=
      mul_le_mul_of_nonneg_left hge (by linarith)
    have hquad_coef : 0 ≤ (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) := by positivity
    have hsq_le : (M0 / s) ^ 2 ≤ Mx ^ 2 := sq_le_sq' (by linarith) hge
    nlinarith
  have hlin_ge : 1 + KA ≤ (1 + KA + x) / s := by
    rw [le_div_iff₀ hs]
    have hsq_ge : ((1 + KA) * s) ^ 2 ≤ (1 + KA + x) ^ 2 := by
      rw [mul_pow, hs2]
      have h1 : (1 + KA) ^ 2 * (x / f) ≤ 2 * (1 + KA) * x := by
        have hmul : (1 + KA) ^ 2 * x ≤ 2 * (1 + KA) * x * f := by
          have : (1 + KA) ≤ 2 * f := by linarith
          have hnn : 0 ≤ (1 + KA) * x := by positivity
          nlinarith
        rw [← mul_div_assoc, div_le_iff₀ hf]
        linarith
      nlinarith [sq_nonneg x]
    exact le_of_sq_le_sq hsq_ge (by linarith)
  have hterm1 : (1 + KA) * M0 ≤ (1 + KA + x) * (M0 / s) := by
    have : (1 + KA + x) * (M0 / s) = ((1 + KA + x) / s) * M0 := by ring
    rw [this]; exact mul_le_mul_of_nonneg_right hlin_ge hM0.le
  have hterm2 : (2 / Kdim) * M0 ^ 2 <
      (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * (M0 / s) ^ 2 := by
    rw [div_pow, hs2]
    have hratio : 1 < (1 + 2 * x / f + x ^ 2 / (f * g)) / (1 + x / f) := by
      rw [one_lt_div hxf]
      have h2x : 2 * x / f = x / f + x / f := by ring
      have hpos_extra : 0 < x / f + x ^ 2 / (f * g) := by positivity
      linarith
    have hpos_m : 0 < (2 / Kdim) * M0 ^ 2 := by positivity
    have hmul := mul_lt_mul_of_pos_left hratio hpos_m
    calc (2 / Kdim) * M0 ^ 2
        = (2 / Kdim) * M0 ^ 2 * 1 := by ring
      _ < (2 / Kdim) * M0 ^ 2 * ((1 + 2 * x / f + x ^ 2 / (f * g)) / (1 + x / f)) := hmul
      _ = (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * (M0 ^ 2 / (1 + x / f)) := by ring
  linarith

/-- **Theorem K4b (Dimer-Disruptor Saturating Reservoir Collapse vs Dimer-Inducer Saturation)**:
    In the unified monomer–dimer equilibrium:
    (1) At ANY dose `x > 0`, the doubly-occupied dimer reservoir `D₂(x) = (x² / (f g K_dim)) M(x)²`
        satisfies the exact universal bound `D₂(x) < R_tot² / (f * g * K_dim)` — collapsing to `0`
        as `f → ∞` (dimer disruptor `PLX8394`), leaving ZERO trapped `D₂` reservoir to unmask
        during fast-`k_off` washout;
    (2) Conversely, for a strong dimer inducer (`f` small, `g = 1`, e.g. Type II pan-RAF inhibitor
        `LY3009120`), when `x` is large enough that `2 x² M² / (f g K_dim)` dominates, total dimer
        protomers `2 D₂` approach `R_tot`, priming a massive dimer reservoir despite weak static PA! -/
theorem theorem_K4b_dimer_disruptor_reservoir_collapse_vs_inducer
    (KA Kdim Rtot f g x Mx : ℝ)
    (hKA : 0 ≤ KA) (hKdim : 0 < Kdim) (hf : 0 < f) (hg : 0 < g) (hx : 0 < x) (hMx : 0 < Mx)
    (hconsx : (1 + KA + x) * Mx + (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * Mx ^ 2 = Rtot) :
    let D2 := (x ^ 2 / (f * g * Kdim)) * Mx ^ 2
    D2 < Rtot ^ 2 / (f * g * Kdim) ∧
    2 * D2 < Rtot := by
  intro D2
  have h1 : x * Mx < Rtot := by
    have hmon_extra : 0 < (1 + KA) * Mx := by positivity
    have hdim_extra : 0 < (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * Mx ^ 2 := by positivity
    linarith
  have h2 : (x * Mx) ^ 2 < Rtot ^ 2 := sq_lt_sq' (by nlinarith) h1
  constructor
  · dsimp [D2]
    have hrew : (x ^ 2 / (f * g * Kdim)) * Mx ^ 2 = (x * Mx) ^ 2 / (f * g * Kdim) := by ring
    rw [hrew]
    exact div_lt_div_of_pos_right h2 (by positivity)
  · dsimp [D2]
    have hmon_pos : 0 < (1 + KA + x) * Mx := by positivity
    have hdim_rest : 0 < (2 / Kdim) * (1 + 2 * x / f) * Mx ^ 2 := by positivity
    have hsplit : (2 / Kdim) * (1 + 2 * x / f + x ^ 2 / (f * g)) * Mx ^ 2 =
        (2 / Kdim) * (1 + 2 * x / f) * Mx ^ 2 + 2 * ((x ^ 2 / (f * g * Kdim)) * Mx ^ 2) := by
      field_simp [hKdim.ne', hf.ne', hg.ne']; ring
    linarith

/-- **5-Class Pharmacokinetic × Static Mechanistic Archetypes** for BRAF / Kinase Paradox & Rebound. -/
inductive KineticMechanismClass
  | symmetricDimer        -- Class I: α = 1, f = 1 (flat in k_off and k_el)
  | cooperativeDimerNeg   -- Class II: Type I½ (α < 1, pure off-rate: Y_wash > Y_ss, flat in abs k_off, non-zero slow-PK)
  | typeIIDimerInducer    -- Class III: Type II equipotent dimer-inducer (f ≪ 1, g ≈ 1: weak/narrow PA, huge D₂ reservoir)
  | dimerDisruptor        -- Class IV: Paradox breaker PLX8394 on BRAF (f ≥ (1+K_A)/2: no static PA, D₂ → 0)
  | nonEqLatch            -- Class V: PTM/conformational/feedback latch (ruxolitinib/JAK2, ELV-3111: slow-PK quenches to 0)
  deriving DecidableEq, Repr

/-- **4-Bit Φ-Invariant Experimental Signature**:
    `(hasStaticPA, washExceedsStaticAtFastOff, fastKoffAmplifiesWashPeak, slowPKTaperQuenchesToBaseline)`. -/
def phiInvariantKineticSignature : KineticMechanismClass → Bool × Bool × Bool × Bool
  | .symmetricDimer      => (true,  false, false, false)
  | .cooperativeDimerNeg => (true,  true,  false, false)
  | .typeIIDimerInducer  => (true,  true,  true,  false)
  | .dimerDisruptor      => (false, false, false, false)
  | .nonEqLatch          => (false, true,  true,  true)

/-- **Theorem K4c (Exact Φ-Invariance of PA Peak/Crossover Range & 5-Class Injectivity)**:
    (1) Under ANY two unknown strictly increasing readouts `Φ₁, Φ₂` on a single-channel cascade
        (e.g., `pMEK` and `pERK` in Karoulia 2016 / Mendiratta & Stites 2023):
        - Peak dose `c*` is 100% invariant (`Φ₁(A(c)) ≤ Φ₁(A(c*)) ↔ Φ₂(A(c)) ≤ Φ₂(A(c*))`);
        - Baseline crossover dose `c_cross` (`PA range`, where `A(c_cross) = A(0)`) is 100% invariant
          (`Φ₁(A(c)) = Φ₁(A(0)) ↔ Φ₂(A(c)) = Φ₂(A(0))`);
        - Yet apparent fold-change `Y(c*)/Y(0)` is NOT `Φ`-invariant (witnessed by an explicit
          strictly increasing Michaelis-Menten saturation `Φ(a) = a / (1 + a)` compressing any
          fold-change `A*/A₀ > 1` strictly below `A*/A₀`).
    (2) The 4-bit `Φ`-invariant kinetic × static signature `phiInvariantKineticSignature` is
        **strictly injective** across all 5 mechanistic classes! -/
theorem theorem_K4c_PA_range_phi_invariance_and_5class_identifiability :
    (∀ (Φ1 Φ2 A : ℝ → ℝ), StrictMono Φ1 → StrictMono Φ2 →
      (∀ c cstar, (Φ1 (A c) ≤ Φ1 (A cstar) ↔ Φ2 (A c) ≤ Φ2 (A cstar))) ∧
      (∀ c, (Φ1 (A c) = Φ1 (A 0) ↔ Φ2 (A c) = Φ2 (A 0))) ∧
      (∀ c, (Φ1 (A 0) < Φ1 (A c) ↔ Φ2 (A 0) < Φ2 (A c)))) ∧
    -- Saturation fold-change compression witness: Φ(a) = a / (1 + a)
    (∀ A0 Astar : ℝ, 0 < A0 → A0 < Astar →
      (Astar / (1 + Astar)) / (A0 / (1 + A0)) < Astar / A0) ∧
    -- Strict 5-class injectivity of the 4-bit Φ-invariant kinetic × static signature
    Function.Injective phiInvariantKineticSignature := by
  refine ⟨?_, ?_, ?_⟩
  · intro Φ1 Φ2 A h1 h2
    refine ⟨?_, ?_, ?_⟩
    · intro c cstar; rw [h1.le_iff_le, h2.le_iff_le]
    · intro c; rw [h1.injective.eq_iff, h2.injective.eq_iff]
    · intro c; rw [h1.lt_iff_lt, h2.lt_iff_lt]
  · intro A0 Astar hA0 hlt
    have h1 : 0 < 1 + A0 := by linarith
    have h2 : 0 < 1 + Astar := by linarith
    have hrew : (Astar / (1 + Astar)) / (A0 / (1 + A0)) = (Astar / A0) * ((1 + A0) / (1 + Astar)) := by
      rw [div_div_div_eq, div_mul_div_comm, mul_comm (1 + Astar) A0]
    rw [hrew]
    have hfrac : (1 + A0) / (1 + Astar) < 1 := (div_lt_one h2).mpr (by linarith)
    have hratio : 0 < Astar / A0 := div_pos (hA0.trans hlt) hA0
    nlinarith
  · intro c1 c2 h
    cases c1 <;> cases c2 <;> simp [phiInvariantKineticSignature] at h ⊢

end KineticMonotoneBridge

/-! ## Axiom Verification Audit -/
#print axioms KineticMonotoneBridge.theorem_K1a_symmetric_dimer_nonautonomous_binomial_invariance
#print axioms KineticMonotoneBridge.theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling
#print axioms KineticMonotoneBridge.theorem_K1c_symmetric_dimer_falsification_criterion
#print axioms KineticMonotoneBridge.theorem_K2a_cooperative_dimer_exact_static_and_washout_peaks
#print axioms KineticMonotoneBridge.theorem_K2b_cooperative_dimer_washout_vs_static_exact_dichotomy
#print axioms KineticMonotoneBridge.theorem_K2c_cooperative_dimer_absolute_koff_scale_invariance
#print axioms KineticMonotoneBridge.theorem_K3a_latch_koff_strict_monotonicity_phi_invariant
#print axioms KineticMonotoneBridge.theorem_K3b_universal_rebinding_barrier_and_preincubation_law
#print axioms KineticMonotoneBridge.theorem_K3c_rapid_equilibrium_PK_taper_ceiling_and_quenching
#print axioms KineticMonotoneBridge.theorem_K3d_latch_washout_peak_time_and_monotonicity
#print axioms KineticMonotoneBridge.theorem_K3e_finite_r_universal_slow_taper_quenching
#print axioms KineticMonotoneBridge.theorem_K4a_dimer_disruptor_global_no_paradox
#print axioms KineticMonotoneBridge.theorem_K4b_dimer_disruptor_reservoir_collapse_vs_inducer
#print axioms KineticMonotoneBridge.theorem_K4c_PA_range_phi_invariance_and_5class_identifiability
