/-
  Cascade-Filtered Nonautonomous Separation (`C1a–C4e`)
  =====================================================
  Machine-checked Lean 4 (v4.16.0 + Mathlib) formalization (0 errors, 0 warnings, 0 `sorry`,
  standard axioms `[propext, Classical.choice, Quot.sound]` only).

  Motivated by the JAK2 ruxolitinib washout obstruction (Gurevic 2025 / Tvorogov 2018:
  upstream total `pJAK2` decays monotonically from `t = 0` while downstream `pSTAT1/2/3/5`
  peaks at `~60 min`), this self-contained module replaces the memoryless readout `Φ(A(t))`
  by an arbitrary fixed `N`-stage linear downstream cascade (`N ≥ 1`) with positive rates
  `k : Fin N → ℝ` observed through an unknown strictly increasing readout `Φ`:

      z_0(t) = A(t),   ż_{j+1}(t) = k_j (z_j(t) - z_{j+1}(t)),   Y(t) = Φ(z_N(t)).

  Two exact accounting ledgers classify precisely what survives, splits, and dies:
    - **Ledger 1 (Latch Telescoping Conservation Ledger)**:
        `d/dt [ (L_B + L_A) / k_deact + ∑_{j=0}^{N-1} z_{j+1} / k_j ] = -z_N ≤ 0`.
    - **Ledger 2 (Cooperative Dimer Cumulative Metzler Lag Ledger)**:
        In cumulative coordinates `(F_0, F_1) = (D_0, 1 - D_2)`, the finite-`k_off1`
        cooperative dimer ODE is Metzler-cooperative with uniform driving derivative
        `0 ≤ dF_i^ss/dt ≤ k_el / 2`, enforcing `0 ≤ F_i^ss(u(t)) - F_i(t) ≤ k_el / (2 λ_dim(m))`.

  Ten machine-checked theorems (`C1a–C4e`):
    1. `theorem_C1a_arbitrary_protocol_ledger_and_pjak2_monotonicity`:
       For ANY drug protocol `u : ℝ → ℝ` yielding nonnegative `(L_B, L_A)` (explicitly
       including instantaneous washout `u ≡ 0`), total upstream pool `L_B + L_A` is globally
       nonincreasing (`AntitoneOn`), the telescoping ledger obeys `W' = -z_N ≤ 0`, and
       `0 ≤ z_N(t) ≤ k_j / k_deact` for every stage `j`.
    2. `theorem_C1_telescoping_ledger_and_latch_triple_ceiling`:
       Specializes `C1a` to exponential clearance `u(t) = u₀ e^{-k_el t}` (`u₀ ≥ 1/γ`,
       `γ = k_el / k_deact`), adding the 2D Metzler barrier `z_N(t) ≤ C(r, γ) < γ` uniformly
       in `N`, `k`, and `Φ`.
    3. `theorem_C2_static_ceiling_survival_and_washout_converse_breakdown`:
       (a) `K1b` independent-dimer ceiling `Φ(z_N(t)) ≤ Φ(1/2)` survives identically;
       (b) `N`-stage linear cascades preserve PRL #2's `K2b` (`α ≥ 1`) upstream bound
           `A(t) ≤ P_ss(α)` to `Φ(z_N(t)) ≤ Φ(P_ss(α))`;
       (c) for EVERY `α ∈ (0, 1)`, slow filtering (`k_z < k_off1 P_ss(α)`) strictly quenches
           pure washout below `P_ss(α)` via `z_wash(t) ≤ k_z / k_off1`.
    4. `theorem_C2b_independent_dimer_unpinning_and_fast_excess_transmission`:
       (a) `K1b` static steady-state pinning survives while transient washout pinning dies
           (`z_1 ≤ k_z / k_off < 1/2`); (b) fast `N`-stage cascades still transmit any
           continuous upstream excess `A(t*) > P` to `Φ(z_N(t*)) > Φ(P)`.
    5. `theorem_C3_cascade_peak_time_symmetry_and_pairwise_lower_bound`:
       Certifies the exact 3-stage `c ≡ 0` washout ODE with explicit `AntitoneOn (LB + LA) (Ici 0)`,
       proves exact pointwise `k_off ↔ k_z` symmetry (`z(k₁,k₂,k₃;t) = z(k₃,k₂,k₁;t)`), and
       proves strict delay past all three pairwise Bateman peak times.
    6. `theorem_C4_cascade_invariant_slow_taper_separation` &
       `theorem_C4b_explicit_slow_taper_threshold`:
       Finite-`k_off1` cumulative Metzler lag bound + inductive `N`-stage dwell lower bound
       and explicit `k_el* > 0` separating latches and cooperative dimers across `Φ(P_ss(α)/2)`.
    7. `theorem_C4c_exact_two_sided_slow_taper_convergence`:
       Fixing `(N, k_j > 0)` first, for every `ε > 0`, `∃ k_el* > 0` such that `k_el / k_deact < ε`
       and every finite-`k_off1` cooperative dimer pinches two-sidedly into `(P_ss - ε, P_ss + ε]`.
    8. `theorem_C4d_quantifier_order_joint_scaling_quenches_dimer`:
       Quantifier-order sharpness: for QE cooperative dimers, `z_1(t) ≤ (4 / √α) (k_z / k_el)`
       globally, so joint scaling `k_z / k_el → 0` quenches cooperative dimers too.
    9. `theorem_C4e_combined_latch_vs_dimer_slow_taper_separation`:
       Glues `C1` and `C4c` directly into one theorem: for fixed `(N, k_j > 0)` and any `ε > 0`,
       `∃ k_el* > 0` so every finite-`r` latch obeys `z_L < ε` globally while every cooperative
       dimer hits `> P_ss - ε` and stays `≤ P_ss + ε` globally (`Φ(z_L) < Φ(ε) < Φ(z_D(t_hit))`
       whenever `ε ≤ P_ss(α) / 2`).
-/

import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.Convex.Deriv
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Algebra.BigOperators.Fin

open Real Set Finset

namespace CascadeFilteredBounds

/-! ## Shared Definitions -/

/-- Exact static steady-state active dimer peak `P_ss(α) = 1 / (1 + √α)`. -/
noncomputable def staticDimerPeak (α : ℝ) : ℝ :=
  1 / (1 + Real.sqrt α)

/-- Exact 2-stage instantaneous-washout peak time (reciprocal logarithmic mean). -/
noncomputable def batemanPeakTime (a b : ℝ) : ℝ :=
  if a = b then 1 / a else Real.log (a / b) / (a - b)

/-- Symmetric 3-rate hypoexponential kernel `H(k₁, k₂, k₃; t)` for pairwise distinct rates. -/
noncomputable def symKernel3 (k1 k2 k3 t : ℝ) : ℝ :=
  Real.exp (-k1 * t) / ((k2 - k1) * (k3 - k1)) +
  Real.exp (-k2 * t) / ((k1 - k2) * (k3 - k2)) +
  Real.exp (-k3 * t) / ((k1 - k3) * (k2 - k3))

/-- Exact closed-form 1-stage filtered latch washout trajectory `z(t)` from `(1, 0, 0)`. -/
noncomputable def filteredWashout3 (k_off k_deact k_z t : ℝ) : ℝ :=
  k_off * k_z * symKernel3 k_off k_deact k_z t

/-- Finite-`r` latch slow-taper ceiling `C(r, γ) = γ / (1 + γ / max(1, r))`. -/
noncomputable def finiteRTaperCeiling (r γ : ℝ) : ℝ :=
  γ / (1 + γ / max 1 r)

/-- Equilibrium cumulative dimer distribution `F₀^ss(u) = D₀^ss(u) = 1 / (1 + 2u + α u²)`. -/
noncomputable def dimerF0ss (α u : ℝ) : ℝ :=
  1 / (1 + 2 * u + α * u ^ 2)

/-- Equilibrium cumulative dimer distribution `F₁^ss(u) = 1 - D₂^ss(u) = (1 + 2u) / (1 + 2u + α u²)`. -/
noncomputable def dimerF1ss (α u : ℝ) : ℝ :=
  (1 + 2 * u) / (1 + 2 * u + α * u ^ 2)

/-- Equilibrium active dimer fraction `D₁^ss(u) = 2u / (1 + 2u + α u²)`. -/
noncomputable def dimerD1ss (α u : ℝ) : ℝ :=
  (2 * u) / (1 + 2 * u + α * u ^ 2)

/-- Uniform Metzler row-excess lower bound `λ_dim(m) = 2 k_off1 min(1/(m √α), ρ_off)` on `u ≥ 1/(m √α)`. -/
noncomputable def dimerMetzlerMargin (k_off1 ρ_off α m : ℝ) : ℝ :=
  2 * k_off1 * min (1 / (m * Real.sqrt α)) ρ_off

/-! ## Reusable Elementary Analysis & Barrier Primitives -/

/-- If `f` has strictly positive derivative at `x > a` with `f x = 0`, then `f y < 0` for some `y ∈ [a, x)`. -/
private lemma exists_neg_left_of_hasDerivAt_pos
    {f : ℝ → ℝ} {a x d : ℝ} (hax : a < x) (hfx : f x = 0) (hd : 0 < d)
    (hderiv : HasDerivAt f d x) : ∃ y, a ≤ y ∧ y < x ∧ f y < 0 := by
  have htend := hasDerivAt_iff_tendsto_slope.mp hderiv
  have hmem : Ioi (d / 2) ∈ nhds d := Ioi_mem_nhds (by linarith)
  have hev := htend.eventually hmem
  rw [eventually_nhdsWithin_iff, Metric.eventually_nhds_iff] at hev
  obtain ⟨δ, hδ, hδ_prop⟩ := hev
  set hstep := min (δ / 2) ((x - a) / 2)
  have hh_pos : 0 < hstep := lt_min (by linarith) (by linarith)
  set y := x - hstep
  have hy_lt : y < x := by dsimp [y]; linarith
  have ha_le : a ≤ y := by
    have : hstep ≤ (x - a) / 2 := min_le_right _ _
    dsimp [y]; linarith
  have hdist : dist y x < δ := by
    rw [Real.dist_eq, show y - x = -hstep by dsimp [y]; ring, abs_neg, abs_of_pos hh_pos]
    have : hstep ≤ δ / 2 := min_le_left _ _
    linarith
  have hslope := hδ_prop hdist (Set.mem_compl_singleton_iff.mpr (ne_of_lt hy_lt))
  rw [slope_def_field, hfx, sub_zero] at hslope
  have hden_neg : y - x < 0 := by linarith
  have hfy_neg : f y < 0 := by
    by_contra hge
    push_neg at hge
    have : f y / (y - x) ≤ 0 := div_nonpos_of_nonneg_of_nonpos hge hden_neg.le
    linarith
  exact ⟨y, ha_le, hy_lt, hfy_neg⟩

/-- If `f` is continuous at `x > a` and strictly positive on `[a, x)`, then `0 ≤ f x`. -/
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

/-- **Reusable 2D Nonautonomous Metzler Positivity Barrier** on `[a, b]`:
    If `x' = -a₁₁ x + a₁₂ y + f₁` and `y' = a₂₁ x - a₂₂ y + f₂` with `x(a), y(a) ≥ 0`,
    nonnegative off-diagonals `a₁₂, a₂₁ ≥ 0`, nonnegative forcings `f₁, f₂ ≥ 0`, and
    uniformly upper-bounded `a₁₂ - a₁₁ < K`, `a₂₁ - a₂₂ < K` on `[a, b]`, then
    `0 ≤ x(t)` and `0 ≤ y(t)` for every `t ∈ [a, b]`. -/
private lemma metzler_2d_nonneg_on
    {a b K : ℝ} (_hab : a ≤ b) (_hK_pos : 0 < K)
    {x y a11 a12 a21 a22 f1 f2 : ℝ → ℝ}
    (hx0 : 0 ≤ x a) (hy0 : 0 ≤ y a)
    (ha12 : ∀ s ∈ Icc a b, 0 ≤ a12 s)
    (ha21 : ∀ s ∈ Icc a b, 0 ≤ a21 s)
    (hf1 : ∀ s ∈ Icc a b, 0 ≤ f1 s)
    (hf2 : ∀ s ∈ Icc a b, 0 ≤ f2 s)
    (hK1 : ∀ s ∈ Icc a b, a12 s - a11 s < K)
    (hK2 : ∀ s ∈ Icc a b, a21 s - a22 s < K)
    (hdx : ∀ s ∈ Icc a b, HasDerivAt x (-a11 s * x s + a12 s * y s + f1 s) s)
    (hdy : ∀ s ∈ Icc a b, HasDerivAt y (a21 s * x s - a22 s * y s + f2 s) s) :
    ∀ t ∈ Icc a b, 0 ≤ x t ∧ 0 ≤ y t := by
  intro t ht
  rcases eq_or_lt_of_le ht.1 with rfl | hat
  · exact ⟨hx0, hy0⟩
  have hε_pos_both : ∀ ε : ℝ, 0 < ε →
      0 < x t + ε * Real.exp (K * (t - a)) ∧ 0 < y t + ε * Real.exp (K * (t - a)) := by
    intro ε hε
    set px : ℝ → ℝ := fun s => x s + ε * Real.exp (K * (s - a))
    set py : ℝ → ℝ := fun s => y s + ε * Real.exp (K * (s - a))
    have hpx_d : ∀ s ∈ Icc a t,
        HasDerivAt px (-a11 s * x s + a12 s * y s + f1 s + K * ε * Real.exp (K * (s - a))) s := by
      intro s hs
      have hsub : s ∈ Icc a b := ⟨hs.1, hs.2.trans ht.2⟩
      have hE : HasDerivAt (fun r => ε * Real.exp (K * (r - a))) (K * ε * Real.exp (K * (s - a))) s := by
        have hlin : HasDerivAt (fun r => K * (r - a)) K s := by
          convert ((hasDerivAt_id s).sub_const a).const_mul K using 1; ring
        convert hlin.exp.const_mul ε using 1; ring
      exact (hdx s hsub).add hE
    have hpy_d : ∀ s ∈ Icc a t,
        HasDerivAt py (a21 s * x s - a22 s * y s + f2 s + K * ε * Real.exp (K * (s - a))) s := by
      intro s hs
      have hsub : s ∈ Icc a b := ⟨hs.1, hs.2.trans ht.2⟩
      have hE : HasDerivAt (fun r => ε * Real.exp (K * (r - a))) (K * ε * Real.exp (K * (s - a))) s := by
        have hlin : HasDerivAt (fun r => K * (r - a)) K s := by
          convert ((hasDerivAt_id s).sub_const a).const_mul K using 1; ring
        convert hlin.exp.const_mul ε using 1; ring
      exact (hdy s hsub).add hE
    by_contra hnot
    set S : Set ℝ := {s ∈ Icc a t | px s ≤ 0 ∨ py s ≤ 0}
    have ht_in_S : t ∈ S := by
      refine ⟨right_mem_Icc.mpr hat.le, ?_⟩
      by_contra hok; push_neg at hok; exact hnot hok
    have hS_ne : S.Nonempty := ⟨t, ht_in_S⟩
    have hS_bdd : BddBelow S := ⟨a, fun _ hs => hs.1.1⟩
    have hcontx : ContinuousOn px (Icc a t) := fun s hs => (hpx_d s hs).continuousAt.continuousWithinAt
    have hconty : ContinuousOn py (Icc a t) := fun s hs => (hpy_d s hs).continuousAt.continuousWithinAt
    have hS_closed : IsClosed S := by
      have hS_eq : S = ({s ∈ Icc a t | px s ≤ 0} ∪ {s ∈ Icc a t | py s ≤ 0}) := by
        ext s; simp only [S, Set.mem_union, Set.mem_setOf_eq]; tauto
      rw [hS_eq]
      exact (hcontx.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic).union
        (hconty.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic)
    set s_star := sInf S
    have hs_in_S : s_star ∈ S := hS_closed.csInf_mem hS_ne hS_bdd
    have hpx_a : 0 < px a := by
      dsimp [px]; simp only [sub_self, mul_zero, Real.exp_zero, mul_one]; linarith
    have hpy_a : 0 < py a := by
      dsimp [py]; simp only [sub_self, mul_zero, Real.exp_zero, mul_one]; linarith
    have ha_lt_s : a < s_star := lt_of_le_of_ne hs_in_S.1.1 (fun heq => by
      rw [← heq] at hs_in_S; rcases hs_in_S.2 with h1 | h2 <;> linarith)
    have hs_Icc_t : s_star ∈ Icc a t := hs_in_S.1
    have hs_Icc_b : s_star ∈ Icc a b := ⟨hs_Icc_t.1, hs_Icc_t.2.trans ht.2⟩
    have hpos_left : ∀ r, a ≤ r → r < s_star → 0 < px r ∧ 0 < py r := by
      intro r har hrs
      by_contra hbad
      have hr_in_S : r ∈ S := by
        refine ⟨⟨har, hrs.le.trans hs_Icc_t.2⟩, ?_⟩
        by_contra hok; push_neg at hok; exact hbad hok
      exact not_le.mpr hrs (csInf_le hS_bdd hr_in_S)
    have hpx_nn : 0 ≤ px s_star :=
      nonneg_right_of_pos_left ha_lt_s (hpx_d s_star hs_Icc_t).continuousAt
        (fun r har hrs => (hpos_left r har hrs).1)
    have hpy_nn : 0 ≤ py s_star :=
      nonneg_right_of_pos_left ha_lt_s (hpy_d s_star hs_Icc_t).continuousAt
        (fun r har hrs => (hpos_left r har hrs).2)
    have hEs : 0 < ε * Real.exp (K * (s_star - a)) := mul_pos hε (Real.exp_pos _)
    rcases hs_in_S.2 with hpx_le | hpy_le
    · have hpx_eq0 : px s_star = 0 := le_antisymm hpx_le hpx_nn
      have hx_eq : x s_star = -(ε * Real.exp (K * (s_star - a))) := by dsimp [px] at hpx_eq0; linarith
      have hy_eq : y s_star = py s_star - ε * Real.exp (K * (s_star - a)) := by dsimp [py]; ring
      have hd_pos : 0 < -a11 s_star * x s_star + a12 s_star * y s_star + f1 s_star +
          K * ε * Real.exp (K * (s_star - a)) := by
        rw [hx_eq, hy_eq]
        have hrew : -a11 s_star * -(ε * Real.exp (K * (s_star - a))) +
            a12 s_star * (py s_star - ε * Real.exp (K * (s_star - a))) + f1 s_star +
            K * ε * Real.exp (K * (s_star - a)) =
            a12 s_star * py s_star + f1 s_star +
            (K - (a12 s_star - a11 s_star)) * (ε * Real.exp (K * (s_star - a))) := by ring
        rw [hrew]
        have h1 : 0 ≤ a12 s_star * py s_star := mul_nonneg (ha12 s_star hs_Icc_b) hpy_nn
        have h2 : 0 ≤ f1 s_star := hf1 s_star hs_Icc_b
        have h3 : 0 < (K - (a12 s_star - a11 s_star)) * (ε * Real.exp (K * (s_star - a))) :=
          mul_pos (by linarith [hK1 s_star hs_Icc_b]) hEs
        linarith
      obtain ⟨r, har, hrs, hfr⟩ := exists_neg_left_of_hasDerivAt_pos ha_lt_s hpx_eq0 hd_pos
        (hpx_d s_star hs_Icc_t)
      linarith [(hpos_left r har hrs).1]
    · have hpy_eq0 : py s_star = 0 := le_antisymm hpy_le hpy_nn
      have hy_eq : y s_star = -(ε * Real.exp (K * (s_star - a))) := by dsimp [py] at hpy_eq0; linarith
      have hx_eq : x s_star = px s_star - ε * Real.exp (K * (s_star - a)) := by dsimp [px]; ring
      have hd_pos : 0 < a21 s_star * x s_star - a22 s_star * y s_star + f2 s_star +
          K * ε * Real.exp (K * (s_star - a)) := by
        rw [hx_eq, hy_eq]
        have hrew : a21 s_star * (px s_star - ε * Real.exp (K * (s_star - a))) -
            a22 s_star * -(ε * Real.exp (K * (s_star - a))) + f2 s_star +
            K * ε * Real.exp (K * (s_star - a)) =
            a21 s_star * px s_star + f2 s_star +
            (K - (a21 s_star - a22 s_star)) * (ε * Real.exp (K * (s_star - a))) := by ring
        rw [hrew]
        have h1 : 0 ≤ a21 s_star * px s_star := mul_nonneg (ha21 s_star hs_Icc_b) hpx_nn
        have h2 : 0 ≤ f2 s_star := hf2 s_star hs_Icc_b
        have h3 : 0 < (K - (a21 s_star - a22 s_star)) * (ε * Real.exp (K * (s_star - a))) :=
          mul_pos (by linarith [hK2 s_star hs_Icc_b]) hEs
        linarith
      obtain ⟨r, har, hrs, hfr⟩ := exists_neg_left_of_hasDerivAt_pos ha_lt_s hpy_eq0 hd_pos
        (hpy_d s_star hs_Icc_t)
      linarith [(hpos_left r har hrs).2]
  have hE_pos : 0 < Real.exp (K * (t - a)) := Real.exp_pos _
  constructor
  · by_contra hlt; push_neg at hlt
    have hε : 0 < (-x t) / (2 * Real.exp (K * (t - a))) := div_pos (by linarith) (by positivity)
    have hc := (hε_pos_both _ hε).1
    have hm : (-x t) / (2 * Real.exp (K * (t - a))) * Real.exp (K * (t - a)) = -x t / 2 := by
      field_simp [hE_pos.ne']; ring
    rw [hm] at hc; linarith
  · by_contra hlt; push_neg at hlt
    have hε : 0 < (-y t) / (2 * Real.exp (K * (t - a))) := div_pos (by linarith) (by positivity)
    have hc := (hε_pos_both _ hε).2
    have hm : (-y t) / (2 * Real.exp (K * (t - a))) * Real.exp (K * (t - a)) = -y t / 2 := by
      field_simp [hE_pos.ne']; ring
    rw [hm] at hc; linarith

/-- **1-Stage Linear Filter `L∞` Contraction**:
    If `z' = k (a - z)` (`k > 0`), `z(0) ≤ M`, and `a(s) ≤ M` for all `s ∈ [0, t]`,
    then `z(t) ≤ M`. -/
lemma filter_Linf_contraction
    {k M t : ℝ} (hk : 0 < k) (ht : 0 ≤ t) {a z : ℝ → ℝ}
    (hz0 : z 0 ≤ M)
    (ha_le : ∀ s ∈ Icc 0 t, a s ≤ M)
    (hdz : ∀ s ∈ Icc 0 t, HasDerivAt z (k * (a s - z s)) s) :
    z t ≤ M := by
  set g : ℝ → ℝ := fun s => Real.exp (k * s) * (z s - M)
  have hg_anti : AntitoneOn g (Icc 0 t) := by
    apply antitoneOn_of_deriv_nonpos (convex_Icc 0 t)
    · intro s hs
      have hd1 : HasDerivAt (fun r => Real.exp (k * r)) (k * Real.exp (k * s)) s := by
        have hlin : HasDerivAt (fun r => k * r) k s := by
          simpa using (hasDerivAt_id s).const_mul k
        convert hlin.exp using 1; ring
      have hd2 : HasDerivAt (fun r => z r - M) (k * (a s - z s)) s := (hdz s hs).sub_const M
      exact (hd1.mul hd2).continuousAt.continuousWithinAt
    · intro s hs
      have hsI : s ∈ Icc 0 t := interior_subset hs
      have hd1 : HasDerivAt (fun r => Real.exp (k * r)) (k * Real.exp (k * s)) s := by
        have hlin : HasDerivAt (fun r => k * r) k s := by
          simpa using (hasDerivAt_id s).const_mul k
        convert hlin.exp using 1; ring
      have hd2 : HasDerivAt (fun r => z r - M) (k * (a s - z s)) s := (hdz s hsI).sub_const M
      exact (hd1.mul hd2).differentiableAt.differentiableWithinAt
    · intro s hs
      have hsI : s ∈ Icc 0 t := interior_subset hs
      have hd1 : HasDerivAt (fun r => Real.exp (k * r)) (k * Real.exp (k * s)) s := by
        have hlin : HasDerivAt (fun r => k * r) k s := by
          simpa using (hasDerivAt_id s).const_mul k
        convert hlin.exp using 1; ring
      have hd2 : HasDerivAt (fun r => z r - M) (k * (a s - z s)) s := (hdz s hsI).sub_const M
      have hdg : HasDerivAt g (k * Real.exp (k * s) * (a s - M)) s := by
        convert hd1.mul hd2 using 1; ring
      rw [hdg.deriv]
      exact mul_nonpos_of_nonneg_of_nonpos (by positivity) (by linarith [ha_le s hsI])
  have hle : g t ≤ g 0 := hg_anti (left_mem_Icc.mpr ht) (right_mem_Icc.mpr ht) ht
  have hg0 : g 0 ≤ 0 := by
    dsimp [g]; simp only [mul_zero, Real.exp_zero, one_mul]; linarith
  have hgt : Real.exp (k * t) * (z t - M) ≤ 0 := hle.trans hg0
  have hexp : 0 < Real.exp (k * t) := Real.exp_pos _
  nlinarith

/-- **Shifted 1D Linear Upper Barrier** on `[a₀, b₀]`:
    If `z` has derivative `d s ≤ k * (M - z s)` on `[a₀, b₀]` (`k > 0`) and `z(a₀) ≤ M`,
    then `z(t) ≤ M` for every `t ∈ [a₀, b₀]`. -/
private lemma linear_upper_barrier_on
    {k M a0 b0 : ℝ} (_hk : 0 < k) {d z : ℝ → ℝ}
    (hz0 : z a0 ≤ M)
    (hd : ∀ s ∈ Icc a0 b0, HasDerivAt z (d s) s)
    (hle : ∀ s ∈ Icc a0 b0, d s ≤ k * (M - z s)) :
    ∀ t ∈ Icc a0 b0, z t ≤ M := by
  intro t ht
  set g : ℝ → ℝ := fun s => Real.exp (k * (s - a0)) * (z s - M)
  have hg_anti : AntitoneOn g (Icc a0 t) := by
    apply antitoneOn_of_deriv_nonpos (convex_Icc a0 t)
    · intro s hs
      have hsub : s ∈ Icc a0 b0 := ⟨hs.1, hs.2.trans ht.2⟩
      have hd1 : HasDerivAt (fun r => Real.exp (k * (r - a0))) (k * Real.exp (k * (s - a0))) s := by
        have hlin : HasDerivAt (fun r => k * (r - a0)) k s := by
          convert ((hasDerivAt_id s).sub_const a0).const_mul k using 1; ring
        convert hlin.exp using 1; ring
      exact (hd1.mul ((hd s hsub).sub_const M)).continuousAt.continuousWithinAt
    · intro s hs
      have hsub : s ∈ Icc a0 b0 := ⟨(interior_subset hs).1, (interior_subset hs).2.trans ht.2⟩
      have hd1 : HasDerivAt (fun r => Real.exp (k * (r - a0))) (k * Real.exp (k * (s - a0))) s := by
        have hlin : HasDerivAt (fun r => k * (r - a0)) k s := by
          convert ((hasDerivAt_id s).sub_const a0).const_mul k using 1; ring
        convert hlin.exp using 1; ring
      exact (hd1.mul ((hd s hsub).sub_const M)).differentiableAt.differentiableWithinAt
    · intro s hs
      have hsub : s ∈ Icc a0 b0 := ⟨(interior_subset hs).1, (interior_subset hs).2.trans ht.2⟩
      have hd1 : HasDerivAt (fun r => Real.exp (k * (r - a0))) (k * Real.exp (k * (s - a0))) s := by
        have hlin : HasDerivAt (fun r => k * (r - a0)) k s := by
          convert ((hasDerivAt_id s).sub_const a0).const_mul k using 1; ring
        convert hlin.exp using 1; ring
      have hdg : HasDerivAt g (Real.exp (k * (s - a0)) * (k * (z s - M) + d s)) s := by
        convert hd1.mul ((hd s hsub).sub_const M) using 1; ring
      rw [hdg.deriv]
      exact mul_nonpos_of_nonneg_of_nonpos (Real.exp_pos _).le (by linarith [hle s hsub])
  have hgt_le : g t ≤ g a0 := hg_anti (left_mem_Icc.mpr ht.1) (right_mem_Icc.mpr ht.1) ht.1
  have hg0 : g a0 ≤ 0 := by
    dsimp [g]; simp only [sub_self, mul_zero, Real.exp_zero, one_mul]; linarith
  have hgt : Real.exp (k * (t - a0)) * (z t - M) ≤ 0 := hgt_le.trans hg0
  have hexp : 0 < Real.exp (k * (t - a0)) := Real.exp_pos _
  nlinarith

/-- Elementary Bernoulli inequality: `1 + n * a ≤ (1 + a)^n` for `a ≥ -1`. -/
private lemma bernoulli_one_add (n : ℕ) {a : ℝ} (ha : -1 ≤ a) :
    1 + (n : ℝ) * a ≤ (1 + a) ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
    push_cast
    have h1a : 0 ≤ 1 + a := by linarith
    have hstep : (1 + (n : ℝ) * a) * (1 + a) ≤ (1 + a) ^ n * (1 + a) :=
      mul_le_mul_of_nonneg_right ih h1a
    have hsq : 0 ≤ (n : ℝ) * a ^ 2 := mul_nonneg (Nat.cast_nonneg n) (sq_nonneg a)
    rw [pow_succ]
    nlinarith

/-- Lower bound on `∏_{j : Fin N} (1 - exp(-x j))` via `exp(-x) ≤ 1/x` and Bernoulli's inequality. -/
private lemma prod_one_sub_exp_ge
    {N : ℕ} (hN : 0 < N) {δ : ℝ} (hδ_pos : 0 < δ) (hδ_le : δ ≤ 1)
    {x : Fin N → ℝ} (hx : ∀ j, (N : ℝ) / δ ≤ x j) :
    1 - δ ≤ ∏ j : Fin N, (1 - Real.exp (-x j)) := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hN_ge1 : (1 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
  have hfrac_le1 : δ / (N : ℝ) ≤ 1 := (div_le_one hN_pos).mpr (hδ_le.trans hN_ge1)
  have hbase_nn : 0 ≤ 1 - δ / (N : ℝ) := by linarith
  have heach : ∀ j : Fin N, 1 - δ / (N : ℝ) ≤ 1 - Real.exp (-x j) := by
    intro j
    have hxj : (N : ℝ) / δ ≤ x j := hx j
    have hpos_ND : 0 < (N : ℝ) / δ := div_pos hN_pos hδ_pos
    have hexp_le : Real.exp (-x j) ≤ δ / (N : ℝ) := by
      rw [Real.exp_neg, ← one_div]
      have hinv : δ / (N : ℝ) = 1 / ((N : ℝ) / δ) := by field_simp [hN_pos.ne', hδ_pos.ne']
      rw [hinv]
      apply one_div_le_one_div_of_le hpos_ND
      linarith [Real.add_one_le_exp (x j)]
    linarith
  have hprod_pow : (1 - δ / (N : ℝ)) ^ N ≤ ∏ j : Fin N, (1 - Real.exp (-x j)) := by
    have hconst : (1 - δ / (N : ℝ)) ^ N = ∏ _j : Fin N, (1 - δ / (N : ℝ)) := by
      rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
    rw [hconst]
    exact Finset.prod_le_prod (fun _ _ => hbase_nn) (fun j _ => heach j)
  have hb := bernoulli_one_add N (a := -(δ / (N : ℝ))) (by linarith)
  have hL : 1 + (N : ℝ) * -(δ / (N : ℝ)) = 1 - δ := by field_simp [hN_pos.ne']; ring
  have hR : 1 + -(δ / (N : ℝ)) = 1 - δ / (N : ℝ) := by ring
  rw [hL, hR] at hb
  exact hb.trans hprod_pow

/-- **1-Stage Linear Filter Nonnegativity Preservation**:
    If `z' = k (a - z)` (`k > 0`), `0 ≤ z(a₀)`, and `0 ≤ a(s)` on `[a₀, b₀]`, then `0 ≤ z(t)` on `[a₀, b₀]`. -/
lemma filter_nonneg_on
    {k a0 b0 : ℝ} (hk : 0 < k) (_hab : a0 ≤ b0) {a z : ℝ → ℝ}
    (hz0 : 0 ≤ z a0)
    (ha_nn : ∀ s ∈ Icc a0 b0, 0 ≤ a s)
    (hdz : ∀ s ∈ Icc a0 b0, HasDerivAt z (k * (a s - z s)) s) :
    ∀ t ∈ Icc a0 b0, 0 ≤ z t := by
  intro t ht
  set g : ℝ → ℝ := fun s => Real.exp (k * s) * z s
  have hg_mono : MonotoneOn g (Icc a0 t) := by
    apply monotoneOn_of_deriv_nonneg (convex_Icc a0 t)
    · intro s hs
      have hsub : s ∈ Icc a0 b0 := ⟨hs.1, hs.2.trans ht.2⟩
      have hd1 : HasDerivAt (fun r => Real.exp (k * r)) (k * Real.exp (k * s)) s := by
        have hlin : HasDerivAt (fun r => k * r) k s := by
          simpa using (hasDerivAt_id s).const_mul k
        convert hlin.exp using 1; ring
      exact (hd1.mul (hdz s hsub)).continuousAt.continuousWithinAt
    · intro s hs
      have hsub : s ∈ Icc a0 b0 := ⟨(interior_subset hs).1, (interior_subset hs).2.trans ht.2⟩
      have hd1 : HasDerivAt (fun r => Real.exp (k * r)) (k * Real.exp (k * s)) s := by
        have hlin : HasDerivAt (fun r => k * r) k s := by
          simpa using (hasDerivAt_id s).const_mul k
        convert hlin.exp using 1; ring
      exact (hd1.mul (hdz s hsub)).differentiableAt.differentiableWithinAt
    · intro s hs
      have hsub : s ∈ Icc a0 b0 := ⟨(interior_subset hs).1, (interior_subset hs).2.trans ht.2⟩
      have hd1 : HasDerivAt (fun r => Real.exp (k * r)) (k * Real.exp (k * s)) s := by
        have hlin : HasDerivAt (fun r => k * r) k s := by
          simpa using (hasDerivAt_id s).const_mul k
        convert hlin.exp using 1; ring
      have hdg : HasDerivAt g (k * Real.exp (k * s) * a s) s := by
        convert hd1.mul (hdz s hsub) using 1; ring
      rw [hdg.deriv]
      exact mul_nonneg (by positivity) (ha_nn s hsub)
  have hge : g a0 ≤ g t := hg_mono (left_mem_Icc.mpr ht.1) (right_mem_Icc.mpr ht.1) ht.1
  have hga : 0 ≤ g a0 := mul_nonneg (Real.exp_pos _).le hz0
  have hgt : 0 ≤ Real.exp (k * t) * z t := hga.trans hge
  have hexp : 0 < Real.exp (k * t) := Real.exp_pos _
  nlinarith

/-- **1-Stage Linear Filter Dwell-Window Lower Bound**:
    If `z' = k (a - z)` (`k > 0`), `0 ≤ z(s₀)`, and `L ≤ a(s)` for all `s ∈ [s₀, s₁]` (`s₀ ≤ s₁`),
    then `L * (1 - exp(-k * (s₁ - s₀))) ≤ z(s₁)`. -/
lemma filter_dwell_lower_bound
    {k L s0 s1 : ℝ} (hk : 0 < k) (hs : s0 ≤ s1) {a z : ℝ → ℝ}
    (hz0 : 0 ≤ z s0)
    (ha_ge : ∀ s ∈ Icc s0 s1, L ≤ a s)
    (hdz : ∀ s ∈ Icc s0 s1, HasDerivAt z (k * (a s - z s)) s) :
    L * (1 - Real.exp (-k * (s1 - s0))) ≤ z s1 := by
  set g : ℝ → ℝ := fun s => Real.exp (k * (s - s0)) * (z s - L)
  have hg_mono : MonotoneOn g (Icc s0 s1) := by
    apply monotoneOn_of_deriv_nonneg (convex_Icc s0 s1)
    · intro s hsI
      have hd1 : HasDerivAt (fun r => Real.exp (k * (r - s0))) (k * Real.exp (k * (s - s0))) s := by
        have hlin : HasDerivAt (fun r => k * (r - s0)) k s := by
          convert ((hasDerivAt_id s).sub_const s0).const_mul k using 1; ring
        convert hlin.exp using 1; ring
      exact (hd1.mul ((hdz s hsI).sub_const L)).continuousAt.continuousWithinAt
    · intro s hsI
      have hI : s ∈ Icc s0 s1 := interior_subset hsI
      have hd1 : HasDerivAt (fun r => Real.exp (k * (r - s0))) (k * Real.exp (k * (s - s0))) s := by
        have hlin : HasDerivAt (fun r => k * (r - s0)) k s := by
          convert ((hasDerivAt_id s).sub_const s0).const_mul k using 1; ring
        convert hlin.exp using 1; ring
      exact (hd1.mul ((hdz s hI).sub_const L)).differentiableAt.differentiableWithinAt
    · intro s hsI
      have hI : s ∈ Icc s0 s1 := interior_subset hsI
      have hd1 : HasDerivAt (fun r => Real.exp (k * (r - s0))) (k * Real.exp (k * (s - s0))) s := by
        have hlin : HasDerivAt (fun r => k * (r - s0)) k s := by
          convert ((hasDerivAt_id s).sub_const s0).const_mul k using 1; ring
        convert hlin.exp using 1; ring
      have hdg : HasDerivAt g (k * Real.exp (k * (s - s0)) * (a s - L)) s := by
        convert hd1.mul ((hdz s hI).sub_const L) using 1; ring
      rw [hdg.deriv]
      exact mul_nonneg (by positivity) (by linarith [ha_ge s hI])
  have hge : g s0 ≤ g s1 := hg_mono (left_mem_Icc.mpr hs) (right_mem_Icc.mpr hs) hs
  have hg0 : g s0 = z s0 - L := by
    dsimp [g]; simp only [sub_self, mul_zero, Real.exp_zero, one_mul]
  rw [hg0] at hge
  have hge2 : -L ≤ Real.exp (k * (s1 - s0)) * (z s1 - L) := by dsimp [g] at hge; linarith
  have hexp_pos : 0 < Real.exp (-k * (s1 - s0)) := Real.exp_pos _
  have hmul := mul_le_mul_of_nonneg_left hge2 hexp_pos.le
  have hcancel : Real.exp (-k * (s1 - s0)) * Real.exp (k * (s1 - s0)) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  have hstep : Real.exp (-k * (s1 - s0)) * (Real.exp (k * (s1 - s0)) * (z s1 - L)) = z s1 - L := by
    rw [← mul_assoc, hcancel, one_mul]
  rw [hstep] at hmul
  linarith

/-- **Inductive `N`-Stage Cascade `L∞` Contraction**:
    If `z_0(s) ≤ M` on `[0, t]` and `z_{j+1}(0) ≤ M` for every `j : Fin N`,
    then `z_k(s) ≤ M` for EVERY stage `k : Fin (N + 1)` and every `s ∈ [0, t]`. -/
lemma cascade_Linf_contraction
    {N : ℕ} {M t : ℝ} (_ht : 0 ≤ t)
    {k : Fin N → ℝ} (hk : ∀ j, 0 < k j)
    {z : Fin (N + 1) → ℝ → ℝ}
    (hz0_le : ∀ s ∈ Icc 0 t, z 0 s ≤ M)
    (hinit : ∀ j : Fin N, z j.succ 0 ≤ M)
    (hdz : ∀ j : Fin N, ∀ s ∈ Icc 0 t, HasDerivAt (z j.succ) (k j * (z j.castSucc s - z j.succ s)) s) :
    ∀ i : Fin (N + 1), ∀ s ∈ Icc 0 t, z i s ≤ M := by
  intro i
  refine Fin.induction ?_ ?_ i
  · exact hz0_le
  · intro j ih s hs
    exact filter_Linf_contraction (hk j) hs.1 (hinit j)
      (fun r hr => ih r ⟨hr.1, hr.2.trans hs.2⟩)
      (fun r hr => hdz j r ⟨hr.1, hr.2.trans hs.2⟩)

/-- **Inductive `N`-Stage Cascade Nonnegativity**:
    If `0 ≤ z_0(s)` on `[a₀, b₀]` and `0 ≤ z_{j+1}(a₀)` for every `j : Fin N`,
    then `0 ≤ z_i(s)` for every stage `i : Fin (N + 1)` and `s ∈ [a₀, b₀]`. -/
lemma cascade_nonneg_on
    {N : ℕ} {a0 b0 : ℝ} (hab : a0 ≤ b0)
    {k : Fin N → ℝ} (hk : ∀ j, 0 < k j)
    {z : Fin (N + 1) → ℝ → ℝ}
    (hz0_nn : ∀ s ∈ Icc a0 b0, 0 ≤ z 0 s)
    (hinit : ∀ j : Fin N, 0 ≤ z j.succ a0)
    (hdz : ∀ j : Fin N, ∀ s ∈ Icc a0 b0, HasDerivAt (z j.succ) (k j * (z j.castSucc s - z j.succ s)) s) :
    ∀ i : Fin (N + 1), ∀ s ∈ Icc a0 b0, 0 ≤ z i s := by
  intro i
  refine Fin.induction ?_ ?_ i
  · exact hz0_nn
  · intro j ih
    exact filter_nonneg_on (hk j) hab (hinit j) ih (hdz j)

/-- **Inductive `N`-Stage Dwell-Window Equilibration**:
    Splitting `[t₁, t₂]` (`t₁ ≤ t₂`) into `N` equal sub-intervals of length `Δ = (t₂ - t₁) / N`,
    if `0 ≤ z_0(s)` and `L ≤ z_0(s)` for all `s ∈ [t₁, t₂]` (`0 ≤ L`) and `z_{j+1}(t₁) ≥ 0`, then
      `z_N(t₂) ≥ L * ∏_{j : Fin N} (1 - exp(-k_j * (t₂ - t₁) / N))`. -/
lemma cascade_dwell_lower_bound
    {N : ℕ} (hN : 0 < N) {L t1 t2 : ℝ} (hL : 0 ≤ L) (ht : t1 ≤ t2)
    {k : Fin N → ℝ} (hk : ∀ j, 0 < k j)
    {z : Fin (N + 1) → ℝ → ℝ}
    (hz0_ge : ∀ s ∈ Icc t1 t2, L ≤ z 0 s)
    (hinit : ∀ j : Fin N, 0 ≤ z j.succ t1)
    (hdz : ∀ j : Fin N, ∀ s ∈ Icc t1 t2, HasDerivAt (z j.succ) (k j * (z j.castSucc s - z j.succ s)) s) :
    L * ∏ j : Fin N, (1 - Real.exp (-k j * ((t2 - t1) / (N : ℝ)))) ≤ z (Fin.last N) t2 := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  set Δ : ℝ := (t2 - t1) / (N : ℝ)
  have hΔ_nn : 0 ≤ Δ := div_nonneg (by linarith) hN_pos.le
  have hz_nn : ∀ i : Fin (N + 1), ∀ s ∈ Icc t1 t2, 0 ≤ z i s :=
    cascade_nonneg_on ht hk (fun s hs => hL.trans (hz0_ge s hs)) hinit hdz
  -- Inductive statement for prefix m ≤ N:
  -- For all s ∈ [t₁ + m Δ, t₂], z_m(s) ≥ L * ∏_{j < m} (1 - exp(-k_j Δ)).
  have hind : ∀ (m : ℕ) (hm : m ≤ N),
      ∀ s ∈ Icc (t1 + (m : ℝ) * Δ) t2,
        L * ∏ j : Fin m, (1 - Real.exp (-k ⟨j.1, by omega⟩ * Δ)) ≤ z ⟨m, by omega⟩ s := by
    intro m
    induction m with
    | zero =>
      intro _ s hs
      simp only [Nat.cast_zero, zero_mul, add_zero, Finset.univ_eq_empty, Finset.prod_empty, mul_one] at hs ⊢
      exact hz0_ge s hs
    | succ m ih =>
      intro hm s hs
      set jm : Fin N := ⟨m, hm⟩
      set Lm : ℝ := L * ∏ j : Fin m, (1 - Real.exp (-k ⟨j.1, by omega⟩ * Δ))
      have hfac_nn : ∀ j : Fin m, 0 ≤ 1 - Real.exp (-k ⟨j.1, by omega⟩ * Δ) := by
        intro j
        have : -k ⟨j.1, by omega⟩ * Δ ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (by linarith [hk ⟨j.1, by omega⟩]) hΔ_nn
        linarith [Real.exp_le_one_iff.mpr this]
      have hLm_nn : 0 ≤ Lm := mul_nonneg hL (Finset.prod_nonneg (fun j _ => hfac_nn j))
      set a0 : ℝ := t1 + (m : ℝ) * Δ
      set a1 : ℝ := t1 + ((m + 1 : ℕ) : ℝ) * Δ
      have ha0_ge_t1 : t1 ≤ a0 := by dsimp [a0]; nlinarith
      have ha0_le_a1 : a0 ≤ a1 := by
        dsimp [a0, a1]; push_cast; linarith
      have ha1_le_s : a1 ≤ s := hs.1
      have hs_le_t2 : s ≤ t2 := hs.2
      have ha0_le_s : a0 ≤ s := ha0_le_a1.trans ha1_le_s
      have hstep_sub : ∀ r ∈ Icc a0 s, r ∈ Icc t1 t2 := fun r hr =>
        ⟨ha0_ge_t1.trans hr.1, hr.2.trans hs_le_t2⟩
      have hprev_ge : ∀ r ∈ Icc a0 s, Lm ≤ z jm.castSucc r := by
        intro r hr
        exact ih (Nat.le_of_succ_le hm) r ⟨hr.1, hr.2.trans hs_le_t2⟩
      have hz_a0_nn : 0 ≤ z jm.succ a0 :=
        hz_nn jm.succ a0 ⟨ha0_ge_t1, ha0_le_s.trans hs_le_t2⟩
      have hdwell := filter_dwell_lower_bound (hk jm) ha0_le_s hz_a0_nn hprev_ge
        (fun r hr => hdz jm r (hstep_sub r hr))
      have hlen_ge : Δ ≤ s - a0 := by
        have ha1_sub : a1 - a0 = Δ := by dsimp [a0, a1]; push_cast; ring
        linarith
      have hexp_le : Real.exp (-k jm * (s - a0)) ≤ Real.exp (-k jm * Δ) :=
        Real.exp_le_exp.mpr (by nlinarith [hk jm])
      have hprod_eq :
          L * ∏ j : Fin (m + 1), (1 - Real.exp (-k ⟨j.1, by omega⟩ * Δ)) =
          Lm * (1 - Real.exp (-k jm * Δ)) := by
        rw [Fin.prod_univ_castSucc, ← mul_assoc]
        rfl
      rw [hprod_eq]
      have hstep2 : Lm * (1 - Real.exp (-k jm * Δ)) ≤ Lm * (1 - Real.exp (-k jm * (s - a0))) :=
        mul_le_mul_of_nonneg_left (by linarith) hLm_nn
      exact hstep2.trans hdwell
  have ht2_eq : t1 + (N : ℝ) * Δ = t2 := by
    dsimp [Δ]; field_simp [hN_pos.ne']
  have hfin := hind N le_rfl t2 ⟨ht2_eq.le, le_rfl⟩
  simpa [Fin.last] using hfin

/-! ## Theorem C1: Telescoping Conservation Ledger & Filtered Latch Triple Ceiling -/

/-- **Theorem C1a (Arbitrary-Protocol Latch Telescoping Conservation Ledger & Upstream `pJAK2` Monotonicity)**:
    Holds for **ANY** time-varying drug profile `u : ℝ → ℝ` — including instantaneous washout
    `u ≡ 0`, arbitrary pulsed protocols, and exponential clearance — without any saturation
    condition `u₀ ≥ 1/γ`:
    1. Total upstream phospho-pool `S(t) = L_B(t) + L_A(t)` is globally antitone on `[0, ∞)`
       (`pJAK2` monotone decay from `t = 0`, even while `L_A` and downstream `z_N` peak later);
    2. The telescoping conservation ledger `W_N(t) = (L_B(t)+L_A(t))/k_deact + ∑ z_{j+1}(t)/k_j`
       obeys `HasDerivAt W_N (-z_N t) t` for all `t ≥ 0`;
    3. Every terminal cascade value obeys `0 ≤ z_N(t) ≤ k_j / k_deact` for EVERY stage `j : Fin N`
       and EVERY `t ≥ 0`. -/
theorem theorem_C1a_arbitrary_protocol_ledger_and_pjak2_monotonicity
    {N : ℕ}
    (k_off k_deact : ℝ) (hkd : 0 < k_deact)
    (u : ℝ → ℝ)
    (k : Fin N → ℝ) (hk : ∀ j, 0 < k j)
    (LB LA : ℝ → ℝ) (z : Fin (N + 1) → ℝ → ℝ)
    (hpos : ∀ t, 0 ≤ t → 0 ≤ LB t ∧ 0 ≤ LA t)
    (hLB0 : LB 0 = 1) (hLA0 : LA 0 = 0)
    (hz0 : z 0 = LA)
    (hz_init : ∀ j : Fin N, z j.succ 0 = 0)
    (hdLB : ∀ t, 0 ≤ t → HasDerivAt LB (-k_off * LB t + k_off * u t * LA t) t)
    (hdLA : ∀ t, 0 ≤ t → HasDerivAt LA (k_off * LB t - (k_deact + k_off * u t) * LA t) t)
    (hdz : ∀ j : Fin N, ∀ t, 0 ≤ t →
      HasDerivAt (z j.succ) (k j * (z j.castSucc t - z j.succ t)) t) :
    let W : ℝ → ℝ := fun t => (LB t + LA t) / k_deact + ∑ j : Fin N, z j.succ t / k j
    AntitoneOn (fun t => LB t + LA t) (Ici 0) ∧
    (∀ t, 0 ≤ t → HasDerivAt W (-z (Fin.last N) t) t) ∧
    (∀ t, 0 ≤ t → 0 ≤ z (Fin.last N) t ∧ ∀ j : Fin N, z (Fin.last N) t ≤ k j / k_deact) := by
  intro W
  have hS_deriv : ∀ t, 0 ≤ t → HasDerivAt (fun s => LB s + LA s) (-k_deact * LA t) t := by
    intro t ht
    convert (hdLB t ht).add (hdLA t ht) using 1; ring
  have hS_anti : AntitoneOn (fun t => LB t + LA t) (Ici 0) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ici 0)
    · exact fun s hs => (hS_deriv s hs).continuousAt.continuousWithinAt
    · exact fun s hs => (hS_deriv s (interior_subset hs)).differentiableAt.differentiableWithinAt
    · intro s hs
      rw [(hS_deriv s (interior_subset hs)).deriv]
      exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (hpos s (interior_subset hs)).2
  have hz_nn : ∀ t, 0 ≤ t → ∀ i : Fin (N + 1), 0 ≤ z i t := by
    intro t ht i
    exact cascade_nonneg_on ht hk
      (fun s hs => by rw [hz0]; exact (hpos s hs.1).2)
      (fun j => by rw [hz_init j])
      (fun j s hs => hdz j s hs.1) i t (right_mem_Icc.mpr ht)
  have hW_deriv_prefix : ∀ (m : ℕ) (hm : m ≤ N) (t : ℝ), 0 ≤ t →
      HasDerivAt
        (fun s => (LB s + LA s) / k_deact +
          ∑ j : Fin m, z ⟨j.1 + 1, by omega⟩ s / k ⟨j.1, by omega⟩)
        (-z ⟨m, by omega⟩ t) t := by
    intro m
    induction m with
    | zero =>
      intro _ t ht
      have h1 : HasDerivAt (fun s => (LB s + LA s) / k_deact) (-LA t) t := by
        convert (hS_deriv t ht).div_const k_deact using 1
        field_simp [hkd.ne']; ring
      simpa [hz0] using h1
    | succ m ih =>
      intro hm t ht
      have hprev := ih (Nat.le_of_succ_le hm) t ht
      let jm : Fin N := ⟨m, hm⟩
      have hstep : HasDerivAt (fun s => z jm.succ s / k jm) (z jm.castSucc t - z jm.succ t) t := by
        convert (hdz jm t ht).div_const (k jm) using 1
        field_simp [(hk jm).ne']
      have hsum_eq :
          (fun s => (LB s + LA s) / k_deact +
            ∑ j : Fin (m + 1), z ⟨j.1 + 1, by omega⟩ s / k ⟨j.1, by omega⟩) =
          (fun s => ((LB s + LA s) / k_deact +
            ∑ j : Fin m, z ⟨j.1 + 1, by omega⟩ s / k ⟨j.1, by omega⟩) +
            z jm.succ s / k jm) := by
        funext s
        rw [Fin.sum_univ_castSucc, ← add_assoc]
        rfl
      rw [hsum_eq]
      convert hprev.add hstep using 1
      simp only [jm, Fin.castSucc_mk, Fin.succ_mk]
      ring
  have hW_deriv : ∀ t, 0 ≤ t → HasDerivAt W (-z (Fin.last N) t) t := by
    intro t ht
    simpa [W, Fin.last] using hW_deriv_prefix N le_rfl t ht
  have hstage_cap : ∀ j : Fin N, ∀ s, 0 ≤ s → z j.succ s ≤ k j / k_deact := by
    intro j s hs
    let m := j.1 + 1
    have hm : m ≤ N := j.2
    set Wm : ℝ → ℝ := fun r => (LB r + LA r) / k_deact +
      ∑ i : Fin m, z ⟨i.1 + 1, by omega⟩ r / k ⟨i.1, by omega⟩
    have hWm_d : ∀ r, 0 ≤ r → HasDerivAt Wm (-z ⟨m, by omega⟩ r) r := hW_deriv_prefix m hm
    have hWm_anti : AntitoneOn Wm (Ici 0) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici 0)
      · exact fun r hr => (hWm_d r hr).continuousAt.continuousWithinAt
      · exact fun r hr => (hWm_d r (interior_subset hr)).differentiableAt.differentiableWithinAt
      · intro r hr
        rw [(hWm_d r (interior_subset hr)).deriv]
        linarith [hz_nn r (interior_subset hr) ⟨m, by omega⟩]
    have hWm_le : Wm s ≤ Wm 0 := hWm_anti (left_mem_Ici) hs hs
    have hWm0 : Wm 0 = 1 / k_deact := by
      dsimp [Wm]
      have hsum0 : ∑ i : Fin m, z ⟨i.1 + 1, by omega⟩ 0 / k ⟨i.1, by omega⟩ = 0 := by
        apply Finset.sum_eq_zero
        intro i _
        have hi := hz_init ⟨i.1, by omega⟩
        simp only [Fin.succ_mk] at hi
        rw [hi, zero_div]
      rw [hLB0, hLA0, add_zero, hsum0, add_zero]
    have hterm_le : z j.succ s / k j ≤ Wm s := by
      dsimp [Wm]
      have hS_nn : 0 ≤ (LB s + LA s) / k_deact := div_nonneg (by linarith [hpos s hs]) hkd.le
      have hsingle_le : z j.succ s / k j ≤
          ∑ i : Fin m, z ⟨i.1 + 1, by omega⟩ s / k ⟨i.1, by omega⟩ := by
        have hmem : (⟨j.1, Nat.lt_succ_self j.1⟩ : Fin m) ∈ Finset.univ := Finset.mem_univ _
        have hle_sum := Finset.single_le_sum
          (f := fun i : Fin m => z ⟨i.1 + 1, by omega⟩ s / k ⟨i.1, by omega⟩)
          (fun i _ => div_nonneg (hz_nn s hs ⟨i.1 + 1, by omega⟩) (hk ⟨i.1, by omega⟩).le)
          hmem
        simpa [Fin.succ_mk] using hle_sum
      linarith
    have hdiv_le : z j.succ s / k j ≤ 1 / k_deact := hterm_le.trans (hWm_le.trans_eq hWm0)
    have hmul := mul_le_mul_of_nonneg_right hdiv_le (hk j).le
    rw [div_mul_cancel₀ _ (hk j).ne', show (1 / k_deact) * k j = k j / k_deact by ring] at hmul
    exact hmul
  have hterm_cap : ∀ t, 0 ≤ t → ∀ j : Fin N, z (Fin.last N) t ≤ k j / k_deact := by
    intro t ht j
    have hprop : ∀ (d : ℕ) (hd : j.1 + 1 + d ≤ N), ∀ s ∈ Icc 0 t,
        z ⟨j.1 + 1 + d, by omega⟩ s ≤ k j / k_deact := by
      intro d
      induction d with
      | zero =>
        intro _ s hs
        simpa [Fin.succ_mk] using hstage_cap j s hs.1
      | succ d ih =>
        intro hd s hs
        let jd : Fin N := ⟨j.1 + 1 + d, by omega⟩
        have hinit_le : z jd.succ 0 ≤ k j / k_deact := by
          rw [hz_init jd]; exact div_nonneg (hk j).le hkd.le
        have hres := filter_Linf_contraction (hk jd) hs.1 hinit_le
          (fun r hr => ih (by omega) r ⟨hr.1, hr.2.trans hs.2⟩)
          (fun r hr => hdz jd r hr.1)
        simpa [jd, Fin.succ_mk, Nat.add_assoc] using hres
    have hdN : j.1 + 1 + (N - (j.1 + 1)) = N := Nat.add_sub_cancel' j.2
    have hfin := hprop (N - (j.1 + 1)) (by omega) t (right_mem_Icc.mpr ht)
    convert hfin using 2
    ext; simp [Fin.last]; omega
  exact ⟨hS_anti, hW_deriv, fun t ht => ⟨hz_nn t ht (Fin.last N), hterm_cap t ht⟩⟩

/-- **Theorem C1 (Exponential-Clearance Latch Telescoping Ledger & Uniform Slow-Taper Quenching)**:
    Specializes `theorem_C1a` to exponential clearance `u(t) = u₀ e^{-k_el t}` (`u₀ ≥ 1/γ`) and
    adds the finite-`r` 2D Metzler rebinding barrier `z_N(t) ≤ finiteRTaperCeiling r γ < γ`,
    so `Φ(z_N(t)) < Φ(γ)` for every finite `r, γ > 0`, every `N`, every `k_j > 0`, and every
    strictly increasing `Φ`. -/
theorem theorem_C1_telescoping_ledger_and_latch_triple_ceiling
    {N : ℕ} (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (k_off k_deact k_el u0 : ℝ)
    (hoff : 0 < k_off) (hkd : 0 < k_deact) (hkel : 0 < k_el)
    (hu0_sat : k_deact / k_el ≤ u0)
    (k : Fin N → ℝ) (hk : ∀ j, 0 < k j)
    (LB LA : ℝ → ℝ) (z : Fin (N + 1) → ℝ → ℝ)
    (hpos : ∀ t, 0 ≤ t → 0 ≤ LB t ∧ 0 ≤ LA t)
    (hLB0 : LB 0 = 1) (hLA0 : LA 0 = 0)
    (hz0 : z 0 = LA)
    (hz_init : ∀ j : Fin N, z j.succ 0 = 0)
    (hdLB : ∀ t, 0 ≤ t →
      HasDerivAt LB (-k_off * LB t + k_off * (u0 * Real.exp (-k_el * t)) * LA t) t)
    (hdLA : ∀ t, 0 ≤ t →
      HasDerivAt LA (k_off * LB t - (k_deact + k_off * (u0 * Real.exp (-k_el * t))) * LA t) t)
    (hdz : ∀ j : Fin N, ∀ t, 0 ≤ t →
      HasDerivAt (z j.succ) (k j * (z j.castSucc t - z j.succ t)) t) :
    let γ := k_el / k_deact
    let r := k_off / k_deact
    let C := finiteRTaperCeiling r γ
    let W : ℝ → ℝ := fun t => (LB t + LA t) / k_deact + ∑ j : Fin N, z j.succ t / k j
    AntitoneOn (fun t => LB t + LA t) (Ici 0) ∧
    (∀ t, 0 ≤ t → HasDerivAt W (-z (Fin.last N) t) t) ∧
    (∀ t, 0 ≤ t →
      0 ≤ z (Fin.last N) t ∧
      (∀ j : Fin N, z (Fin.last N) t ≤ k j / k_deact) ∧
      z (Fin.last N) t ≤ C ∧ C < γ ∧ Φ (z (Fin.last N) t) < Φ γ) := by
  intro γ r C W
  have hγ : 0 < γ := div_pos hkel hkd
  have hr : 0 < r := div_pos hoff hkd
  have hu0_pos : 0 < u0 := lt_of_lt_of_le (div_pos hkd hkel) hu0_sat
  have hC1a := theorem_C1a_arbitrary_protocol_ledger_and_pjak2_monotonicity
    k_off k_deact hkd (fun t => u0 * Real.exp (-k_el * t)) k hk LB LA z
    hpos hLB0 hLA0 hz0 hz_init hdLB hdLA hdz
  have hS_anti : AntitoneOn (fun t => LB t + LA t) (Ici 0) := hC1a.1
  have hW_deriv : ∀ t, 0 ≤ t → HasDerivAt W (-z (Fin.last N) t) t := hC1a.2.1
  have hz_nn_last : ∀ t, 0 ≤ t → 0 ≤ z (Fin.last N) t := fun t ht => (hC1a.2.2 t ht).1
  have hterm_cap : ∀ t, 0 ≤ t → ∀ j : Fin N, z (Fin.last N) t ≤ k j / k_deact :=
    fun t ht => (hC1a.2.2 t ht).2
  -- 3. Self-contained K3e upper bound on L_A(t) ≤ C < γ via metzler_2d_nonneg_on
  have hm_ge1 : (1 : ℝ) ≤ max 1 r := le_max_left 1 r
  have hm_ger : r ≤ max 1 r := le_max_right 1 r
  have hm_pos : 0 < max 1 r := lt_of_lt_of_le one_pos hm_ge1
  have hC_pos : 0 < C := by dsimp [C, finiteRTaperCeiling]; positivity
  have hC_lt_γ : C < γ := by
    dsimp [C, finiteRTaperCeiling]
    have hden : 1 < 1 + γ / max 1 r := by have := div_pos hγ hm_pos; linarith
    exact div_lt_self hγ hden
  have hC_ge_low : γ / (1 + γ) ≤ C := by
    dsimp [C, finiteRTaperCeiling]
    have hdiv_le : γ / max 1 r ≤ γ := div_le_self hγ.le hm_ge1
    exact div_le_div_of_nonneg_left hγ.le (by positivity) (by linarith)
  have hbar_ge1 : 1 ≤ (1 / γ + k_deact / k_off) * C := by
    dsimp [C, finiteRTaperCeiling]
    have hrm : γ / max 1 r ≤ γ / r := div_le_div_of_nonneg_left hγ.le hr hm_ger
    have hden_pos : 0 < 1 + γ / max 1 r := by positivity
    have hinv_r : k_deact / k_off = 1 / r := by dsimp [r]; field_simp [hoff.ne', hkd.ne']
    rw [hinv_r]
    have hrew : (1 / γ + 1 / r) * (γ / (1 + γ / max 1 r)) = (1 + γ / r) / (1 + γ / max 1 r) := by
      field_simp [hγ.ne', hr.ne', hden_pos.ne']; ring
    rw [hrew, one_le_div hden_pos]; linarith
  set u : ℝ → ℝ := fun t => u0 * Real.exp (-k_el * t)
  have hu_pos : ∀ t, 0 < u t := fun t => mul_pos hu0_pos (Real.exp_pos _)
  have hu_deriv : ∀ t, HasDerivAt u (-k_el * u t) t := by
    intro t
    have hlin : HasDerivAt (fun s => -k_el * s) (-k_el) t := by
      simpa using (hasDerivAt_id t).const_mul (-k_el)
    convert hlin.exp.const_mul u0 using 1; dsimp [u]; ring
  have hS_le1 : ∀ t, 0 ≤ t → LB t + LA t ≤ 1 := by
    intro t ht
    have hle := hS_anti left_mem_Ici ht ht
    dsimp only at hle
    linarith [hLB0, hLA0]
  -- Pre-t1 bound: L_A(t) ≤ (L_B(t)+L_A(t)) / (1 + u(t)) for all t ≥ 0
  have hLA_le_qss : ∀ t, 0 ≤ t → LA t ≤ (LB t + LA t) / (1 + u t) := by
    intro t ht
    have h1u : 0 < 1 + u t := by linarith [hu_pos t]
    rw [le_div_iff₀ h1u]
    -- Show q(t) = LB(t) - u(t) * LA(t) ≥ 0 on [0, t] via integrating factor
    set q : ℝ → ℝ := fun s => LB s - u s * LA s
    have hq_d : ∀ s, 0 ≤ s → HasDerivAt q
        (-k_off * (1 + u s) * q s + (k_deact + k_el) * u s * LA s) s := by
      intro s hs
      have hd_prod := (hu_deriv s).mul (hdLA s hs)
      convert (hdLB s hs).sub hd_prod using 1; dsimp [q]; ring
    have hq0 : q 0 = 1 := by dsimp [q]; rw [hLB0, hLA0, mul_zero, sub_zero]
    -- Use 1D positive-damping barrier on [0, t] via metzler_2d_nonneg_on with y ≡ 0
    have hq_nn : 0 ≤ q t := by
      have hK : 0 < k_off * (1 + u0) + 1 := by positivity
      have hres := metzler_2d_nonneg_on ht hK
        (x := q) (y := fun _ => (0 : ℝ))
        (a11 := fun s => k_off * (1 + u s)) (a12 := fun _ => 0)
        (a21 := fun _ => 0) (a22 := fun _ => 0)
        (f1 := fun s => (k_deact + k_el) * u s * LA s) (f2 := fun _ => 0)
        (by rw [hq0]; linarith) le_rfl
        (fun _ _ => le_rfl) (fun _ _ => le_rfl)
        (fun s hs => mul_nonneg (mul_nonneg (by linarith) (hu_pos s).le) (hpos s hs.1).2)
        (fun _ _ => le_rfl)
        (fun s _ => by
          dsimp only
          have : 0 ≤ k_off * (1 + u s) := mul_nonneg hoff.le (by linarith [hu_pos s])
          linarith)
        (fun _ _ => by dsimp only; linarith)
        (fun s hs => by simpa using hq_d s hs.1)
        (fun s _ => by simpa using hasDerivAt_const s (0 : ℝ))
        t (right_mem_Icc.mpr ht)
      exact hres.1
    dsimp [q] at hq_nn; linarith
  -- Split time at t₁ = log(γ u₀) / k_el where u(t₁) = 1 / γ
  set t1 : ℝ := Real.log (γ * u0) / k_el
  have hγu0_ge1 : 1 ≤ γ * u0 := by
    have : γ * u0 = u0 / (k_deact / k_el) := by dsimp [γ]; field_simp [hkd.ne', hkel.ne']; ring
    rw [this, one_le_div (div_pos hkd hkel)]; exact hu0_sat
  have ht1_nn : 0 ≤ t1 := div_nonneg (Real.log_nonneg hγu0_ge1) hkel.le
  have hut1_eq : u t1 = 1 / γ := by
    dsimp [u, t1]
    have hmul : -k_el * (Real.log (γ * u0) / k_el) = -Real.log (γ * u0) := by
      field_simp [hkel.ne']; ring
    rw [hmul, Real.exp_neg, Real.exp_log (by linarith)]
    field_simp [hγ.ne', hu0_pos.ne']; ring
  have hLA_le_C : ∀ t, 0 ≤ t → LA t ≤ C := by
    intro t ht
    by_cases hle : t ≤ t1
    · have hu_ge : 1 / γ ≤ u t := by
        rw [← hut1_eq]; dsimp [u]
        exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith)) hu0_pos.le
      have h1 : LA t ≤ 1 / (1 + u t) :=
        (hLA_le_qss t ht).trans (div_le_div_of_nonneg_right (hS_le1 t ht) (by linarith [hu_pos t]))
      have h2 : 1 / (1 + u t) ≤ 1 / (1 + 1 / γ) :=
        one_div_le_one_div_of_le (by positivity) (by linarith)
      have h3 : 1 / (1 + 1 / γ) = γ / (1 + γ) := by field_simp [hγ.ne']; ring
      linarith [h1, h2, h3, hC_ge_low]
    · push_neg at hle
      have hLA_t1 : LA t1 ≤ C := by
        have h1 : LA t1 ≤ 1 / (1 + 1 / γ) := by
          rw [← hut1_eq]
          exact (hLA_le_qss t1 ht1_nn).trans
            (div_le_div_of_nonneg_right (hS_le1 t1 ht1_nn) (by linarith [hu_pos t1]))
        have h2 : 1 / (1 + 1 / γ) = γ / (1 + γ) := by field_simp [hγ.ne']; ring
        linarith [h1, h2, hC_ge_low]
      have hLB_t1 : LB t1 ≤ (u t1 + k_deact / k_off) * C := by
        have h1 : LB t1 ≤ 1 := by linarith [hS_le1 t1 ht1_nn, (hpos t1 ht1_nn).2]
        rw [hut1_eq]; linarith [h1, hbar_ge1]
      have hu_le_t1 : ∀ s, t1 ≤ s → u s ≤ u t1 := by
        intro s hs
        dsimp [u]
        exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith)) hu0_pos.le
      set K : ℝ := k_off * (1 + u t1) + 1
      have hK_pos : 0 < K := by dsimp [K]; have := hu_pos t1; positivity
      have hres := metzler_2d_nonneg_on hle.le hK_pos
        (x := fun s => (u s + k_deact / k_off) * C - LB s)
        (y := fun s => C - LA s)
        (a11 := fun _ => k_off) (a12 := fun s => k_off * u s)
        (a21 := fun _ => k_off) (a22 := fun s => k_deact + k_off * u s)
        (f1 := fun s => (k_deact - k_el * u s) * C) (f2 := fun _ => 0)
        (by dsimp only; linarith) (by dsimp only; linarith)
        (fun s _ => mul_nonneg hoff.le (hu_pos s).le)
        (fun _ _ => hoff.le)
        (fun s hs => by
          dsimp only
          have hus := hu_le_t1 s hs.1
          have hkelu : k_el * u s ≤ k_deact := by
            have h1 := mul_le_mul_of_nonneg_left hus hkel.le
            rw [hut1_eq] at h1
            have h2 : k_el * (1 / γ) = k_deact := by dsimp [γ]; field_simp [hkd.ne', hkel.ne']
            linarith
          exact mul_nonneg (by linarith) hC_pos.le)
        (fun _ _ => le_rfl)
        (fun s hs => by
          dsimp only [K]
          have hm : k_off * u s ≤ k_off * u t1 := mul_le_mul_of_nonneg_left (hu_le_t1 s hs.1) hoff.le
          linarith)
        (fun s _ => by
          dsimp only [K]
          have h1 : 0 < k_off * u s := mul_pos hoff (hu_pos s)
          have h2 : 0 < k_off * u t1 := mul_pos hoff (hu_pos t1)
          linarith)
        (fun s hs => by
          have h1 : HasDerivAt (fun r => (u r + k_deact / k_off) * C) ((-k_el * u s) * C) s := by
            convert ((hu_deriv s).add_const (k_deact / k_off)).mul_const C using 1
          convert h1.sub (hdLB s (ht1_nn.trans hs.1)) using 1
          field_simp [hoff.ne']; ring)
        (fun s hs => by
          convert (hasDerivAt_const s C).sub (hdLA s (ht1_nn.trans hs.1)) using 1
          field_simp [hoff.ne']; ring)
        t (right_mem_Icc.mpr hle.le)
      dsimp only at hres
      linarith [hres.2]
  -- Propagate L_A(s) ≤ C through all N cascade stages
  refine ⟨hS_anti, hW_deriv, ?_⟩
  intro t ht
  have hzN_le_C : z (Fin.last N) t ≤ C :=
    cascade_Linf_contraction ht hk
      (fun s hs => by rw [hz0]; exact hLA_le_C s hs.1)
      (fun j => by rw [hz_init j]; exact hC_pos.le)
      (fun j s hs => hdz j s hs.1)
      (Fin.last N) t (right_mem_Icc.mpr ht)
  exact ⟨hz_nn_last t ht, hterm_cap t ht, hzN_le_C, hC_lt_γ,
    hΦ (lt_of_le_of_lt hzN_le_C hC_lt_γ)⟩

/-! ## Theorem C2: Survival of `K1b` & `α ≥ 1` vs. Constructive Death of `K2b`'s Converse -/

/-- **Theorem C2 (What Survives vs. What Dies Under Downstream Linear Filtering)**:
    1. **(`K1b` survives for all `N, k_j`)**: For an independent symmetric dimer
       `D₁(t) = 2 θ(t) (1 - θ(t))` (`0 ≤ θ(t) ≤ 1`) feeding an `N`-stage linear cascade with
       `z_{j+1}(0) ≤ 1/2`, `z_N(t) ≤ 1/2` and `Φ(z_N(t)) ≤ Φ(1/2)` for all `t ≥ 0`.
    2. **(`α ≥ 1` half of `K2b` survives for all `N, k_j`)**: Any upstream trajectory obeying
       `A(t) ≤ P_ss(α)` feeding an `N`-stage linear cascade with `z_{j+1}(0) ≤ P_ss(α)` obeys
       `Φ(z_N(t)) ≤ Φ(P_ss(α))` for all `t ≥ 0`.
    3. **(`K2b` converse strictly DIES for EVERY `α ∈ (0, 1)`)**: Under cooperative dimer
       instantaneous washout (`D₀' = k_off1 D₁`, `D₀(0) = 0`, `D₀ ≤ 1`) through a 1-stage filter
       `z' = k_z (D₁ - z)` (`z(0) = 0`), the exact washout ledger
       `d/dt [ z/k_z + (1 - D₀)/k_off1 ] = -z ≤ 0` forces `z(t) ≤ k_z / k_off1` for ALL `t ≥ 0`.
       Hence for EVERY `α ∈ (0, 1)`, any slow downstream filter `0 < k_z < k_off1 * P_ss(α)`
       strictly quenches washout below static: `Φ(z(t)) < Φ(P_ss(α))` for ALL `t ≥ 0`. -/
theorem theorem_C2_static_ceiling_survival_and_washout_converse_breakdown
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ) :
    -- (1) K1b survival across arbitrary N-stage linear cascade
    (∀ {N : ℕ} (k : Fin N → ℝ), (∀ j, 0 < k j) →
      ∀ (θ : ℝ → ℝ) (z : Fin (N + 1) → ℝ → ℝ),
      (∀ t, 0 ≤ t → 0 ≤ θ t ∧ θ t ≤ 1) →
      (∀ t, z 0 t = 2 * θ t * (1 - θ t)) →
      (∀ j : Fin N, z j.succ 0 ≤ 1 / 2) →
      (∀ j : Fin N, ∀ t, 0 ≤ t → HasDerivAt (z j.succ) (k j * (z j.castSucc t - z j.succ t)) t) →
      ∀ t, 0 ≤ t → z (Fin.last N) t ≤ 1 / 2 ∧ Φ (z (Fin.last N) t) ≤ Φ (1 / 2)) ∧
    -- (2) α ≥ 1 (or any static-bounded upstream) survival across arbitrary N-stage cascade
    (∀ {N : ℕ} (α : ℝ) (k : Fin N → ℝ), (∀ j, 0 < k j) →
      ∀ (z : Fin (N + 1) → ℝ → ℝ),
      (∀ t, 0 ≤ t → z 0 t ≤ staticDimerPeak α) →
      (∀ j : Fin N, z j.succ 0 ≤ staticDimerPeak α) →
      (∀ j : Fin N, ∀ t, 0 ≤ t → HasDerivAt (z j.succ) (k j * (z j.castSucc t - z j.succ t)) t) →
      ∀ t, 0 ≤ t → z (Fin.last N) t ≤ staticDimerPeak α ∧
        Φ (z (Fin.last N) t) ≤ Φ (staticDimerPeak α)) ∧
    -- (3) K2b converse breakdown for EVERY α ∈ (0, 1) under slow downstream rate k_z
    (∀ (α k_off1 k_z : ℝ), 0 < α → α < 1 → 0 < k_off1 →
      0 < k_z → k_z < k_off1 * staticDimerPeak α →
      ∀ (D0 D1 z : ℝ → ℝ),
      (∀ t, 0 ≤ t → 0 ≤ D0 t ∧ D0 t ≤ 1 ∧ 0 ≤ D1 t) →
      D0 0 = 0 → z 0 = 0 →
      (∀ t, 0 ≤ t → HasDerivAt D0 (k_off1 * D1 t) t) →
      (∀ t, 0 ≤ t → HasDerivAt z (k_z * (D1 t - z t)) t) →
      ∀ t, 0 ≤ t → z t ≤ k_z / k_off1 ∧ Φ (z t) < Φ (staticDimerPeak α)) := by
  refine ⟨?_, ?_, ?_⟩
  · -- Part 1: K1b survival
    intro N k hk θ z hθ hz0 hinit hdz t ht
    have hD1_le : ∀ s ∈ Icc 0 t, z 0 s ≤ 1 / 2 := by
      intro s hs
      rw [hz0 s]
      nlinarith [sq_nonneg (θ s - 1 / 2)]
    have hzN : z (Fin.last N) t ≤ 1 / 2 :=
      cascade_Linf_contraction ht hk hD1_le hinit (fun j s hs => hdz j s hs.1)
        (Fin.last N) t (right_mem_Icc.mpr ht)
    exact ⟨hzN, hΦ.monotone hzN⟩
  · -- Part 2: static-bounded survival
    intro N α k hk z hz0 hinit hdz t ht
    have hzN : z (Fin.last N) t ≤ staticDimerPeak α :=
      cascade_Linf_contraction ht hk (fun s hs => hz0 s hs.1) hinit (fun j s hs => hdz j s hs.1)
        (Fin.last N) t (right_mem_Icc.mpr ht)
    exact ⟨hzN, hΦ.monotone hzN⟩
  · -- Part 3: K2b converse death via dimer washout conservation ledger
    intro α k_off1 k_z _ _ hoff1 hkz hkz_small D0 D1 z hpos hD00 hz0 hdD0 hdz t ht
    have hz_nn : ∀ s, 0 ≤ s → 0 ≤ z s := fun s hs =>
      filter_nonneg_on hkz hs (by rw [hz0]) (fun r hr => (hpos r hr.1).2.2)
        (fun r hr => hdz r hr.1) s (right_mem_Icc.mpr hs)
    set V : ℝ → ℝ := fun s => z s / k_z + (1 - D0 s) / k_off1
    have hV_deriv : ∀ s, 0 ≤ s → HasDerivAt V (-z s) s := by
      intro s hs
      have h1 : HasDerivAt (fun r => z r / k_z) (D1 s - z s) s := by
        convert (hdz s hs).div_const k_z using 1
        field_simp [hkz.ne']
      have h2 : HasDerivAt (fun r => (1 - D0 r) / k_off1) (-D1 s) s := by
        convert ((hasDerivAt_const s (1 : ℝ)).sub (hdD0 s hs)).div_const k_off1 using 1
        field_simp [hoff1.ne']; ring
      convert h1.add h2 using 1; ring
    have hV_anti : AntitoneOn V (Ici 0) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici 0)
      · exact fun s hs => (hV_deriv s hs).continuousAt.continuousWithinAt
      · exact fun s hs => (hV_deriv s (interior_subset hs)).differentiableAt.differentiableWithinAt
      · intro s hs
        rw [(hV_deriv s (interior_subset hs)).deriv]
        linarith [hz_nn s (interior_subset hs)]
    have hVt_le : V t ≤ V 0 := hV_anti left_mem_Ici ht ht
    have hV0 : V 0 = 1 / k_off1 := by dsimp [V]; rw [hz0, hD00, zero_div, sub_zero, zero_add]
    have hrem_nn : 0 ≤ (1 - D0 t) / k_off1 := div_nonneg (by linarith [(hpos t ht).2.1]) hoff1.le
    have hdiv_le : z t / k_z ≤ 1 / k_off1 := by dsimp [V] at hVt_le; linarith
    have hz_le : z t ≤ k_z / k_off1 := by
      have hm := mul_le_mul_of_nonneg_right hdiv_le hkz.le
      rw [div_mul_cancel₀ _ hkz.ne', show (1 / k_off1) * k_z = k_z / k_off1 by ring] at hm
      exact hm
    have hlt_Pss : k_z / k_off1 < staticDimerPeak α := (div_lt_iff₀ hoff1).mpr (by linarith)
    exact ⟨hz_le, hΦ (lt_of_le_of_lt hz_le hlt_Pss)⟩

/-- **Theorem C2b (Split of `K1b` Dynamic Pinning vs. Fast-Cascade Transmission of `K2b` Excess)**:
    Completes the two-sided diagnostic verdict of `C2` under linear downstream filtering:
    1. **(`K1b` dynamic unpinning vs. steady-state survival)**:
       - At steady state (`z_{j+1} = z_j`, equilibrium `z_0 = 2 θ (1 - θ)` at `θ = 1/2`),
         `z_N = 1/2` and `Φ(z_N) = Φ(1/2)` STILL hold (so static peaks across drugs still test `K1b`);
       - Under instantaneous washout (`D₀' = k_off D₁`, `D₀(0) = 0`, `D₀ ≤ 1`) through a slow
         1-stage filter (`0 < k_z < k_off / 2`), the washout ledger forces `z(t) ≤ k_z / k_off < 1/2`
         and `Φ(z(t)) < Φ(1/2)` strictly for ALL `t ≥ 0` — breaking dynamic pinning `max_t Y ≡ Φ(1/2)`
         so two distinct transient peak heights on the same filtered readout no longer falsify
         independent dimerization.
    2. **(Fast-cascade transmission of excess — why dynamic overshoot still cannot prove a latch)**:
       For ANY fixed `N ≥ 1`, ANY `t* > 0`, ANY threshold `P ≥ 0`, and ANY continuous nonnegative
       upstream signal `A` attaining `A(t*) > P`, there exists `k* > 0` such that EVERY sufficiently
       fast `N`-stage cascade (`∀ j, k* < k_j`) strictly transmits the excess: `P < z_N(t*)` and
       `Φ(P) < Φ(z_N(t*))`. In particular, fast cascades still transmit `α < 1` cooperative-dimer
       washout overshoot above `Φ(P_ss(α))`. -/
theorem theorem_C2b_independent_dimer_unpinning_and_fast_excess_transmission
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ) :
    -- (1a) Static steady-state pinning survives across arbitrary N-stage cascade
    (∀ {N : ℕ} (z_ss : Fin (N + 1) → ℝ),
      z_ss 0 = 2 * (1 / 2 : ℝ) * (1 - 1 / 2) →
      (∀ j : Fin N, z_ss j.succ = z_ss j.castSucc) →
      z_ss (Fin.last N) = 1 / 2 ∧ Φ (z_ss (Fin.last N)) = Φ (1 / 2)) ∧
    -- (1b) Independent-dimer dynamic pinning strictly DIES under slow washout filtering
    (∀ (k_off k_z : ℝ), 0 < k_off → 0 < k_z → k_z < k_off / 2 →
      ∀ (D0 D1 z : ℝ → ℝ),
      (∀ t, 0 ≤ t → 0 ≤ D0 t ∧ D0 t ≤ 1 ∧ 0 ≤ D1 t) →
      D0 0 = 0 → z 0 = 0 →
      (∀ t, 0 ≤ t → HasDerivAt D0 (k_off * D1 t) t) →
      (∀ t, 0 ≤ t → HasDerivAt z (k_z * (D1 t - z t)) t) →
      ∀ t, 0 ≤ t → z t ≤ k_z / k_off ∧ z t < 1 / 2 ∧ Φ (z t) < Φ (1 / 2)) ∧
    -- (2) Fast N-stage cascade still transmits ANY continuous upstream excess A(t*) > P
    (∀ {N : ℕ} (_hN : 0 < N) {t_star P : ℝ} (_ht : 0 < t_star) (_hP : 0 ≤ P)
      (A : ℝ → ℝ), ContinuousAt A t_star →
      (∀ s ∈ Icc 0 t_star, 0 ≤ A s) → P < A t_star →
      ∃ k_star : ℝ, 0 < k_star ∧
        ∀ (k : Fin N → ℝ), (∀ j, k_star < k j) →
          ∀ (z : Fin (N + 1) → ℝ → ℝ),
          z 0 = A →
          (∀ j : Fin N, 0 ≤ z j.succ 0) →
          (∀ j : Fin N, ∀ s ∈ Icc 0 t_star,
            HasDerivAt (z j.succ) (k j * (z j.castSucc s - z j.succ s)) s) →
          P < z (Fin.last N) t_star ∧ Φ P < Φ (z (Fin.last N) t_star)) := by
  refine ⟨?_, ?_, ?_⟩
  · -- (1a) Static steady-state equality z_N = z_0 = 1/2
    intro N z_ss hz0 hstep
    have hall : ∀ i : Fin (N + 1), z_ss i = 1 / 2 := by
      intro i
      refine Fin.induction ?_ ?_ i
      · linarith
      · intro j ih; rw [hstep j, ih]
    have hlast := hall (Fin.last N)
    exact ⟨hlast, congrArg Φ hlast⟩
  · -- (1b) Independent-dimer washout dynamic unpinning via the exact washout ledger
    intro k_off k_z hoff hkz hkz_small D0 D1 z hpos hD00 hz0 hdD0 hdz t ht
    have hz_nn : ∀ s, 0 ≤ s → 0 ≤ z s := fun s hs =>
      filter_nonneg_on hkz hs (by rw [hz0]) (fun r hr => (hpos r hr.1).2.2)
        (fun r hr => hdz r hr.1) s (right_mem_Icc.mpr hs)
    set V : ℝ → ℝ := fun s => z s / k_z + (1 - D0 s) / k_off
    have hV_deriv : ∀ s, 0 ≤ s → HasDerivAt V (-z s) s := by
      intro s hs
      have h1 : HasDerivAt (fun r => z r / k_z) (D1 s - z s) s := by
        convert (hdz s hs).div_const k_z using 1
        field_simp [hkz.ne']
      have h2 : HasDerivAt (fun r => (1 - D0 r) / k_off) (-D1 s) s := by
        convert ((hasDerivAt_const s (1 : ℝ)).sub (hdD0 s hs)).div_const k_off using 1
        field_simp [hoff.ne']; ring
      convert h1.add h2 using 1; ring
    have hV_anti : AntitoneOn V (Ici 0) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici 0)
      · exact fun s hs => (hV_deriv s hs).continuousAt.continuousWithinAt
      · exact fun s hs => (hV_deriv s (interior_subset hs)).differentiableAt.differentiableWithinAt
      · intro s hs
        rw [(hV_deriv s (interior_subset hs)).deriv]
        linarith [hz_nn s (interior_subset hs)]
    have hVt_le : V t ≤ V 0 := hV_anti left_mem_Ici ht ht
    have hV0 : V 0 = 1 / k_off := by dsimp [V]; rw [hz0, hD00, zero_div, sub_zero, zero_add]
    have hrem_nn : 0 ≤ (1 - D0 t) / k_off := div_nonneg (by linarith [(hpos t ht).2.1]) hoff.le
    have hdiv_le : z t / k_z ≤ 1 / k_off := by dsimp [V] at hVt_le; linarith
    have hz_le : z t ≤ k_z / k_off := by
      have hm := mul_le_mul_of_nonneg_right hdiv_le hkz.le
      rw [div_mul_cancel₀ _ hkz.ne', show (1 / k_off) * k_z = k_z / k_off by ring] at hm
      exact hm
    have hlt_half : k_z / k_off < 1 / 2 := (div_lt_iff₀ hoff).mpr (by linarith)
    have hz_lt : z t < 1 / 2 := lt_of_le_of_lt hz_le hlt_half
    exact ⟨hz_le, hz_lt, hΦ hz_lt⟩
  · -- (2) Fast N-stage cascade excess transmission
    intro N hN t_star P ht hP A hcont hA_nn hgt
    set M : ℝ := (A t_star + P) / 2
    have hM_pos : 0 < M := by dsimp [M]; linarith
    have hM_gt_P : P < M := by dsimp [M]; linarith
    have hA_gt_M : M < A t_star := by dsimp [M]; linarith
    obtain ⟨δ0, hδ0_pos, hδ0_prop⟩ :=
      Metric.continuousAt_iff.mp hcont (A t_star - M) (by linarith)
    set δ : ℝ := min (δ0 / 2) (t_star / 2)
    have hδ_pos : 0 < δ := lt_min (by linarith) (by linarith)
    have hδ_le_t : δ ≤ t_star / 2 := min_le_right _ _
    have hδ_lt_δ0 : δ < δ0 := lt_of_le_of_lt (min_le_left _ _) (by linarith)
    set t0 : ℝ := t_star - δ
    have ht0_nn : 0 ≤ t0 := by dsimp [t0]; linarith
    have ht0_le : t0 ≤ t_star := by dsimp [t0]; linarith
    have hA_ge_M : ∀ s ∈ Icc t0 t_star, M ≤ A s := by
      intro s hs
      have hdist : dist s t_star < δ0 := by
        rw [Real.dist_eq, abs_lt]
        have hs1 : t_star - δ ≤ s := hs.1
        have hs2 : s ≤ t_star := hs.2
        constructor <;> linarith
      have hclose := hδ0_prop hdist
      rw [Real.dist_eq, abs_lt] at hclose
      linarith
    set η : ℝ := (M - P) / (2 * M)
    have hη_pos : 0 < η := div_pos (by linarith) (by linarith)
    have hη_le1 : η ≤ 1 := by
      dsimp [η]; rw [div_le_one (by linarith)]; linarith
    have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
    set k_star : ℝ := (N : ℝ) ^ 2 / (δ * η)
    have hk_star_pos : 0 < k_star := by dsimp [k_star]; positivity
    refine ⟨k_star, hk_star_pos, ?_⟩
    intro k hk_gt z hz0 hinit hdz
    have hk_pos : ∀ j, 0 < k j := fun j => hk_star_pos.trans (hk_gt j)
    -- Nonnegativity of all stages at t0 ∈ [0, t_star]
    have hz_t0_nn : ∀ j : Fin N, 0 ≤ z j.succ t0 := fun j =>
      cascade_nonneg_on ht0_nn hk_pos
        (fun s hs => by rw [hz0]; exact hA_nn s ⟨hs.1, hs.2.trans ht0_le⟩)
        hinit
        (fun i s hs => hdz i s ⟨hs.1, hs.2.trans ht0_le⟩)
        j.succ t0 (right_mem_Icc.mpr ht0_nn)
    have hdwell := cascade_dwell_lower_bound hN hM_pos.le ht0_le hk_pos
      (fun s hs => by rw [hz0]; exact hA_ge_M s hs)
      hz_t0_nn
      (fun j s hs => hdz j s ⟨ht0_nn.trans hs.1, hs.2⟩)
    have hprod : 1 - η ≤ ∏ j : Fin N, (1 - Real.exp (-k j * ((t_star - t0) / (N : ℝ)))) := by
      have hsub_eq : t_star - t0 = δ := by dsimp [t0]; ring
      rw [hsub_eq]
      have hx : ∀ j : Fin N, (N : ℝ) / η ≤ k j * (δ / (N : ℝ)) := by
        intro j
        have hgt_j := hk_gt j
        dsimp [k_star] at hgt_j
        have hmul := (div_lt_iff₀ (mul_pos hδ_pos hη_pos)).mp hgt_j
        rw [div_le_iff₀ hη_pos]
        have hrew : k j * (δ / (N : ℝ)) * η = k j * (δ * η) / (N : ℝ) := by ring
        rw [hrew, le_div_iff₀ hN_pos]
        nlinarith
      have hprod_raw := prod_one_sub_exp_ge hN hη_pos hη_le1 hx
      refine hprod_raw.trans_eq (Finset.prod_congr rfl fun j _ => ?_)
      congr 2; ring
    have hM_mul : M * (1 - η) ≤ z (Fin.last N) t_star :=
      (mul_le_mul_of_nonneg_left hprod hM_pos.le).trans hdwell
    have hM_gt : P < M * (1 - η) := by
      have hrew : M * (1 - η) = (M + P) / 2 := by dsimp [η]; field_simp [hM_pos.ne']; ring
      linarith
    have hfin : P < z (Fin.last N) t_star := lt_of_lt_of_le hM_gt hM_mul
    exact ⟨hfin, hΦ hfin⟩

/-! ## Theorem C3: Washout Peak-Time Symmetry & Pairwise Bateman Lower Bound (JAK2 Resolution) -/

/-- Exact `S₃` swap symmetries of `symKernel3`. -/
private lemma symKernel3_swap12 (k1 k2 k3 t : ℝ) :
    symKernel3 k1 k2 k3 t = symKernel3 k2 k1 k3 t := by
  dsimp [symKernel3]
  have h3 : (k1 - k3) * (k2 - k3) = (k2 - k3) * (k1 - k3) := mul_comm _ _
  rw [h3]; ring

private lemma symKernel3_swap23 (k1 k2 k3 t : ℝ) :
    symKernel3 k1 k2 k3 t = symKernel3 k1 k3 k2 t := by
  dsimp [symKernel3]
  have h1 : (k2 - k1) * (k3 - k1) = (k3 - k1) * (k2 - k1) := mul_comm _ _
  rw [h1]; ring

private lemma symKernel3_swap13 (k1 k2 k3 t : ℝ) :
    symKernel3 k1 k2 k3 t = symKernel3 k3 k2 k1 t := by
  rw [symKernel3_swap12, symKernel3_swap23, symKernel3_swap12]

/-- The explicit Bateman function `LA(t) = k₁ (e^{-k₂ t} - e^{-k₁ t}) / (k₁ - k₂)` has strictly
    positive derivative on `(0, batemanPeakTime k₁ k₂)` whenever `k₁, k₂ > 0`, `k₁ ≠ k₂`. -/
private lemma bateman_deriv_pos_before_peak
    {k1 k2 t : ℝ} (hk1 : 0 < k1) (hk2 : 0 < k2) (hne : k1 ≠ k2)
    (_ht0 : 0 < t) (ht_lt : t < batemanPeakTime k1 k2) :
    0 < k1 * (k1 * Real.exp (-k1 * t) - k2 * Real.exp (-k2 * t)) / (k1 - k2) := by
  have hpeak : batemanPeakTime k1 k2 = Real.log (k1 / k2) / (k1 - k2) := by
    dsimp [batemanPeakTime]; simp [hne]
  rw [hpeak] at ht_lt
  have h1 : 0 < Real.exp (-k2 * t) := Real.exp_pos _
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have hdiff_neg : k1 - k2 < 0 := by linarith
    have hmul : (k1 - k2) * t > Real.log (k1 / k2) := by
      have := (lt_div_iff_of_neg hdiff_neg).mp ht_lt
      linarith
    have hexp_lt : k1 / k2 < Real.exp ((k1 - k2) * t) := by
      rw [← Real.exp_log (div_pos hk1 hk2)]
      exact Real.exp_lt_exp.mpr hmul
    have hcmp : k1 * Real.exp (-k1 * t) < k2 * Real.exp (-k2 * t) := by
      have hm := mul_lt_mul_of_pos_right hexp_lt (mul_pos hk2 (Real.exp_pos (-k1 * t)))
      have hL : k1 / k2 * (k2 * Real.exp (-k1 * t)) = k1 * Real.exp (-k1 * t) := by
        field_simp [hk2.ne']; ring
      have hR : Real.exp ((k1 - k2) * t) * (k2 * Real.exp (-k1 * t)) = k2 * Real.exp (-k2 * t) := by
        calc Real.exp ((k1 - k2) * t) * (k2 * Real.exp (-k1 * t))
            = k2 * (Real.exp ((k1 - k2) * t) * Real.exp (-k1 * t)) := by ring
          _ = k2 * Real.exp ((k1 - k2) * t + (-k1 * t)) := by rw [← Real.exp_add]
          _ = k2 * Real.exp (-k2 * t) := by congr 2; ring
      linarith
    exact div_pos_of_neg_of_neg (mul_neg_of_pos_of_neg hk1 (by linarith)) hdiff_neg
  · have hdiff_pos : 0 < k1 - k2 := by linarith
    have hmul : (k1 - k2) * t < Real.log (k1 / k2) := by
      have := (lt_div_iff₀ hdiff_pos).mp ht_lt
      linarith
    have hexp_lt : Real.exp ((k1 - k2) * t) < k1 / k2 := by
      rw [← Real.exp_log (div_pos hk1 hk2)]
      exact Real.exp_lt_exp.mpr hmul
    have hcmp : k2 * Real.exp (-k2 * t) < k1 * Real.exp (-k1 * t) := by
      have hm := mul_lt_mul_of_pos_right hexp_lt (mul_pos hk2 (Real.exp_pos (-k1 * t)))
      have hL : Real.exp ((k1 - k2) * t) * (k2 * Real.exp (-k1 * t)) = k2 * Real.exp (-k2 * t) := by
        calc Real.exp ((k1 - k2) * t) * (k2 * Real.exp (-k1 * t))
            = k2 * (Real.exp ((k1 - k2) * t) * Real.exp (-k1 * t)) := by ring
          _ = k2 * Real.exp ((k1 - k2) * t + (-k1 * t)) := by rw [← Real.exp_add]
          _ = k2 * Real.exp (-k2 * t) := by congr 2; ring
      have hR : k1 / k2 * (k2 * Real.exp (-k1 * t)) = k1 * Real.exp (-k1 * t) := by
        field_simp [hk2.ne']; ring
      linarith
    exact div_pos (mul_pos hk1 (by linarith)) hdiff_pos

/-- Derivative of `symKernel3 k1 k2 k3` is strictly positive on `(0, batemanPeakTime k1 k2]`
    whenever `k1, k2, k3 > 0` are pairwise distinct. -/
private lemma symKernel3_deriv_pos_on_pair12
    {k1 k2 k3 : ℝ} (hk1 : 0 < k1) (hk2 : 0 < k2) (hk3 : 0 < k3)
    (h12 : k1 ≠ k2) (h13 : k1 ≠ k3) (h23 : k2 ≠ k3) :
    ∀ t, 0 < t → t ≤ batemanPeakTime k1 k2 →
      0 < deriv (symKernel3 k1 k2 k3) t := by
  have hd12 : k1 - k2 ≠ 0 := sub_ne_zero.mpr h12
  have hd21 : k2 - k1 ≠ 0 := sub_ne_zero.mpr h12.symm
  have hd13 : k1 - k3 ≠ 0 := sub_ne_zero.mpr h13
  have hd31 : k3 - k1 ≠ 0 := sub_ne_zero.mpr h13.symm
  have hd23 : k2 - k3 ≠ 0 := sub_ne_zero.mpr h23
  have hd32 : k3 - k2 ≠ 0 := sub_ne_zero.mpr h23.symm
  -- Define LA(t) and z(t) = k1 * k3 * symKernel3 k1 k2 k3 t; let w(t) = LA(t) - z(t)
  set LA : ℝ → ℝ := fun s => k1 * (Real.exp (-k2 * s) - Real.exp (-k1 * s)) / (k1 - k2)
  set z : ℝ → ℝ := fun s => filteredWashout3 k1 k2 k3 s
  have hz_d : ∀ s, HasDerivAt z (k3 * (LA s - z s)) s := by
    intro s
    have he1 : HasDerivAt (fun r => Real.exp (-k1 * r)) (-k1 * Real.exp (-k1 * s)) s := by
      have hlin : HasDerivAt (fun r => -k1 * r) (-k1) s := by
        simpa using (hasDerivAt_id s).const_mul (-k1)
      convert hlin.exp using 1; ring
    have he2 : HasDerivAt (fun r => Real.exp (-k2 * r)) (-k2 * Real.exp (-k2 * s)) s := by
      have hlin : HasDerivAt (fun r => -k2 * r) (-k2) s := by
        simpa using (hasDerivAt_id s).const_mul (-k2)
      convert hlin.exp using 1; ring
    have he3 : HasDerivAt (fun r => Real.exp (-k3 * r)) (-k3 * Real.exp (-k3 * s)) s := by
      have hlin : HasDerivAt (fun r => -k3 * r) (-k3) s := by
        simpa using (hasDerivAt_id s).const_mul (-k3)
      convert hlin.exp using 1; ring
    have hK : HasDerivAt (symKernel3 k1 k2 k3)
        ((-k1 * Real.exp (-k1 * s)) / ((k2 - k1) * (k3 - k1)) +
         (-k2 * Real.exp (-k2 * s)) / ((k1 - k2) * (k3 - k2)) +
         (-k3 * Real.exp (-k3 * s)) / ((k1 - k3) * (k2 - k3))) s :=
      ((he1.div_const _).add (he2.div_const _)).add (he3.div_const _)
    convert hK.const_mul (k1 * k3) using 1
    dsimp [z, filteredWashout3, symKernel3, LA]
    field_simp [hd12, hd21, hd13, hd31, hd23, hd32]
    ring
  have hLA_d : ∀ s, HasDerivAt LA
      (k1 * (k1 * Real.exp (-k1 * s) - k2 * Real.exp (-k2 * s)) / (k1 - k2)) s := by
    intro s
    have he1 : HasDerivAt (fun r => Real.exp (-k1 * r)) (-k1 * Real.exp (-k1 * s)) s := by
      have hlin : HasDerivAt (fun r => -k1 * r) (-k1) s := by
        simpa using (hasDerivAt_id s).const_mul (-k1)
      convert hlin.exp using 1; ring
    have he2 : HasDerivAt (fun r => Real.exp (-k2 * r)) (-k2 * Real.exp (-k2 * s)) s := by
      have hlin : HasDerivAt (fun r => -k2 * r) (-k2) s := by
        simpa using (hasDerivAt_id s).const_mul (-k2)
      convert hlin.exp using 1; ring
    convert ((he2.sub he1).const_mul k1).div_const (k1 - k2) using 1; ring
  have hLA0 : LA 0 = 0 := by dsimp [LA]; simp
  have hz0 : z 0 = 0 := by
    dsimp [z, filteredWashout3, symKernel3]
    simp only [mul_zero, Real.exp_zero]
    field_simp [hd21, hd31, hd12, hd32, hd13, hd23]
    ring
  -- g(s) = exp(k3 * s) * (LA(s) - z(s)) has derivative exp(k3 * s) * LA'(s) > 0 on (0, t_Bat(k1, k2))
  set g : ℝ → ℝ := fun s => Real.exp (k3 * s) * (LA s - z s)
  have hg_d : ∀ s, HasDerivAt g
      (Real.exp (k3 * s) * (k1 * (k1 * Real.exp (-k1 * s) - k2 * Real.exp (-k2 * s)) / (k1 - k2))) s := by
    intro s
    have he3 : HasDerivAt (fun r => Real.exp (k3 * r)) (k3 * Real.exp (k3 * s)) s := by
      have hlin : HasDerivAt (fun r => k3 * r) k3 s := by
        simpa using (hasDerivAt_id s).const_mul k3
      convert hlin.exp using 1; ring
    convert he3.mul ((hLA_d s).sub (hz_d s)) using 1; ring
  have hpeak_pos : 0 < batemanPeakTime k1 k2 := by
    dsimp [batemanPeakTime]; simp only [h12, ↓reduceIte]
    rcases lt_or_gt_of_ne h12 with hlt | hgt
    · exact div_pos_of_neg_of_neg (Real.log_neg (div_pos hk1 hk2) ((div_lt_one hk2).mpr hlt)) (by linarith)
    · exact div_pos (Real.log_pos ((one_lt_div hk2).mpr hgt)) (by linarith)
  have hg_smono : StrictMonoOn g (Icc 0 (batemanPeakTime k1 k2)) := by
    apply strictMonoOn_of_deriv_pos (convex_Icc 0 (batemanPeakTime k1 k2))
    · exact fun s _ => (hg_d s).continuousAt.continuousWithinAt
    · intro s hs
      rw [interior_Icc] at hs
      rw [(hg_d s).deriv]
      exact mul_pos (Real.exp_pos _) (bateman_deriv_pos_before_peak hk1 hk2 h12 hs.1 hs.2)
  intro t ht0 ht_le
  have hg0 : g 0 = 0 := by dsimp [g]; rw [hLA0, hz0, sub_self, mul_zero]
  have hgt : 0 < g t := by
    rw [← hg0]
    exact hg_smono (left_mem_Icc.mpr hpeak_pos.le) ⟨ht0.le, ht_le⟩ ht0
  have hdiff_pos : 0 < LA t - z t := by
    have hE := Real.exp_pos (k3 * t)
    dsimp [g] at hgt; nlinarith
  have hdz_pos : 0 < deriv z t := by
    rw [(hz_d t).deriv]; exact mul_pos hk3 hdiff_pos
  have hz_eq : deriv z t = k1 * k3 * deriv (symKernel3 k1 k2 k3) t := by
    have hK_diff : DifferentiableAt ℝ (symKernel3 k1 k2 k3) t := by
      have he1 : DifferentiableAt ℝ (fun r => Real.exp (-k1 * r)) t :=
        ((differentiableAt_id.const_mul (-k1)).exp)
      have he2 : DifferentiableAt ℝ (fun r => Real.exp (-k2 * r)) t :=
        ((differentiableAt_id.const_mul (-k2)).exp)
      have he3 : DifferentiableAt ℝ (fun r => Real.exp (-k3 * r)) t :=
        ((differentiableAt_id.const_mul (-k3)).exp)
      exact ((he1.div_const _).add (he2.div_const _)).add (he3.div_const _)
    change deriv (fun s => (k1 * k3) * symKernel3 k1 k2 k3 s) t = _
    exact deriv_const_mul (k1 * k3) hK_diff
  rw [hz_eq] at hdz_pos
  have hk13 : 0 < k1 * k3 := mul_pos hk1 hk3
  nlinarith

/-- **Theorem C3 (Washout Peak-Time Symmetry, Pointwise `k_off ↔ k_z` Non-Identifiability,
    & Strict Pairwise Bateman Lower Bound — JAK2 `pJAK2 → pSTAT` Resolution)**:
    For pairwise distinct `k_off, k_deact, k_z > 0`, the exact 1-stage filtered latch washout
    trajectory `z(t) = filteredWashout3 k_off k_deact k_z t` obeys:
    1. Exact 3-state washout ODE `L_B' = -k_off L_B`, `L_A' = k_off L_B - k_deact L_A`,
       `z' = k_z (L_A - z)` from `(1, 0, 0)`;
    2. **Exact pointwise `k_off ↔ k_z` non-identifiability** (even for known `Φ = id`!):
       `filteredWashout3 k_off k_deact k_z t = filteredWashout3 k_z k_deact k_off t` for all `t`;
    3. **Full `S₃` rate symmetry** of the normalized shape `symKernel3`, leaving every critical
       point / peak time strictly invariant under all 6 permutations of `(k_off, k_deact, k_z)`;
    4. **Strict delay past all three pairwise Bateman peak times**: `deriv z t > 0` on ALL of
       `(0, max (batemanPeakTime k_off k_deact) (max (batemanPeakTime k_off k_z) (batemanPeakTime k_deact k_z))]`,
       forcing every stationary peak time `t_z* > 0` (`deriv z t_z* = 0`) to strictly exceed all
       three pairwise Bateman peak times (and breaking `K3d`'s upper bound as `k_z → 0⁺`). -/
theorem theorem_C3_cascade_peak_time_symmetry_and_pairwise_lower_bound
    (k_off k_deact k_z : ℝ)
    (hoff : 0 < k_off) (hkd : 0 < k_deact) (hkz : 0 < k_z)
    (h12 : k_off ≠ k_deact) (h13 : k_off ≠ k_z) (h23 : k_deact ≠ k_z) :
    -- (1) Exact pointwise k_off <-> k_z non-identifiability
    (∀ t, filteredWashout3 k_off k_deact k_z t = filteredWashout3 k_z k_deact k_off t) ∧
    -- (2) Exact 3-stage c ≡ 0 washout ODE certification from (1, 0, 0) + monotone total pJAK2 (LB + LA)
    (let LB : ℝ → ℝ := fun t => Real.exp (-k_off * t)
     let LA : ℝ → ℝ := fun t => k_off * (Real.exp (-k_deact * t) - Real.exp (-k_off * t)) / (k_off - k_deact)
     let z : ℝ → ℝ := filteredWashout3 k_off k_deact k_z
     LB 0 = 1 ∧ LA 0 = 0 ∧ z 0 = 0 ∧
     (∀ t, HasDerivAt LB (-k_off * LB t) t) ∧
     (∀ t, HasDerivAt LA (k_off * LB t - k_deact * LA t) t) ∧
     (∀ t, HasDerivAt z (k_z * (LA t - z t)) t) ∧
     AntitoneOn (fun t => LB t + LA t) (Ici 0)) ∧
    -- (3) Strict positivity of deriv z up to and including max of all 3 pairwise Bateman peak times
    (∀ t, 0 < t →
      t ≤ max (batemanPeakTime k_off k_deact)
            (max (batemanPeakTime k_off k_z) (batemanPeakTime k_deact k_z)) →
      0 < deriv (filteredWashout3 k_off k_deact k_z) t) ∧
    -- (4) Consequently every stationary peak t_z* > 0 strictly exceeds all 3 pairwise Bateman times
    (∀ t_star, 0 < t_star → deriv (filteredWashout3 k_off k_deact k_z) t_star = 0 →
      max (batemanPeakTime k_off k_deact)
        (max (batemanPeakTime k_off k_z) (batemanPeakTime k_deact k_z)) < t_star) := by
  have hd12 : k_off - k_deact ≠ 0 := sub_ne_zero.mpr h12
  have hd21 : k_deact - k_off ≠ 0 := sub_ne_zero.mpr h12.symm
  have hd13 : k_off - k_z ≠ 0 := sub_ne_zero.mpr h13
  have hd31 : k_z - k_off ≠ 0 := sub_ne_zero.mpr h13.symm
  have hd23 : k_deact - k_z ≠ 0 := sub_ne_zero.mpr h23
  have hd32 : k_z - k_deact ≠ 0 := sub_ne_zero.mpr h23.symm
  have hpointwise : ∀ t, filteredWashout3 k_off k_deact k_z t = filteredWashout3 k_z k_deact k_off t := by
    intro t
    dsimp [filteredWashout3]
    rw [symKernel3_swap13, mul_comm k_off k_z]
  have hderiv_pos : ∀ t, 0 < t →
      t ≤ max (batemanPeakTime k_off k_deact)
            (max (batemanPeakTime k_off k_z) (batemanPeakTime k_deact k_z)) →
      0 < deriv (filteredWashout3 k_off k_deact k_z) t := by
    intro t ht0 hle
    have hK_pos : 0 < deriv (symKernel3 k_off k_deact k_z) t := by
      rcases le_max_iff.mp hle with h1 | h23m
      · exact symKernel3_deriv_pos_on_pair12 hoff hkd hkz h12 h13 h23 t ht0 h1
      · rcases le_max_iff.mp h23m with h2 | h3
        · have heq : symKernel3 k_off k_deact k_z = symKernel3 k_off k_z k_deact := by
            funext s; exact symKernel3_swap23 k_off k_deact k_z s
          rw [heq]
          exact symKernel3_deriv_pos_on_pair12 hoff hkz hkd h13 h12 h23.symm t ht0 h2
        · have heq : symKernel3 k_off k_deact k_z = symKernel3 k_deact k_z k_off := by
            funext s
            rw [symKernel3_swap12, symKernel3_swap23]
          rw [heq]
          exact symKernel3_deriv_pos_on_pair12 hkd hkz hoff h23 h12.symm h13.symm t ht0 h3
    have hK_diff : DifferentiableAt ℝ (symKernel3 k_off k_deact k_z) t := by
      have he1 : DifferentiableAt ℝ (fun r => Real.exp (-k_off * r)) t :=
        (differentiableAt_id.const_mul (-k_off)).exp
      have he2 : DifferentiableAt ℝ (fun r => Real.exp (-k_deact * r)) t :=
        (differentiableAt_id.const_mul (-k_deact)).exp
      have he3 : DifferentiableAt ℝ (fun r => Real.exp (-k_z * r)) t :=
        (differentiableAt_id.const_mul (-k_z)).exp
      exact ((he1.div_const _).add (he2.div_const _)).add (he3.div_const _)
    have hmul : deriv (filteredWashout3 k_off k_deact k_z) t =
        (k_off * k_z) * deriv (symKernel3 k_off k_deact k_z) t := by
      change deriv (fun s => (k_off * k_z) * symKernel3 k_off k_deact k_z s) t = _
      exact deriv_const_mul (k_off * k_z) hK_diff
    rw [hmul]
    exact mul_pos (mul_pos hoff hkz) hK_pos
  refine ⟨hpointwise, ?_, hderiv_pos, ?_⟩
  · -- Exact c ≡ 0 washout ODE certification + upstream LB + LA monotonicity
    dsimp only
    have hdLB_w : ∀ t, HasDerivAt (fun s => Real.exp (-k_off * s)) (-k_off * Real.exp (-k_off * t)) t := by
      intro t
      have hlin : HasDerivAt (fun r => -k_off * r) (-k_off) t := by
        simpa using (hasDerivAt_id t).const_mul (-k_off)
      convert hlin.exp using 1; ring
    have hdLA_w : ∀ t, HasDerivAt
        (fun s => k_off * (Real.exp (-k_deact * s) - Real.exp (-k_off * s)) / (k_off - k_deact))
        (k_off * Real.exp (-k_off * t) -
          k_deact * (k_off * (Real.exp (-k_deact * t) - Real.exp (-k_off * t)) / (k_off - k_deact))) t := by
      intro t
      have he1 := hdLB_w t
      have he2 : HasDerivAt (fun r => Real.exp (-k_deact * r)) (-k_deact * Real.exp (-k_deact * t)) t := by
        have hlin : HasDerivAt (fun r => -k_deact * r) (-k_deact) t := by
          simpa using (hasDerivAt_id t).const_mul (-k_deact)
        convert hlin.exp using 1; ring
      convert ((he2.sub he1).const_mul k_off).div_const (k_off - k_deact) using 1
      field_simp [hd12]; ring
    have hS_anti_w : AntitoneOn
        (fun t => Real.exp (-k_off * t) +
          k_off * (Real.exp (-k_deact * t) - Real.exp (-k_off * t)) / (k_off - k_deact)) (Ici 0) := by
      have hS_d : ∀ t, HasDerivAt
          (fun s => Real.exp (-k_off * s) +
            k_off * (Real.exp (-k_deact * s) - Real.exp (-k_off * s)) / (k_off - k_deact))
          (-k_deact * (k_off * (Real.exp (-k_deact * t) - Real.exp (-k_off * t)) / (k_off - k_deact))) t := by
        intro t
        convert (hdLB_w t).add (hdLA_w t) using 1; ring
      apply antitoneOn_of_deriv_nonpos (convex_Ici 0)
      · exact fun s _ => (hS_d s).continuousAt.continuousWithinAt
      · exact fun s _ => (hS_d s).differentiableAt.differentiableWithinAt
      · intro s hs
        have hs0 : 0 ≤ s := interior_subset hs
        rw [(hS_d s).deriv]
        have hLA_nn : 0 ≤ k_off * (Real.exp (-k_deact * s) - Real.exp (-k_off * s)) / (k_off - k_deact) := by
          rcases lt_or_gt_of_ne h12 with hlt | hgt
          · have hdiff_neg : k_off - k_deact < 0 := by linarith
            have hexp : Real.exp (-k_deact * s) ≤ Real.exp (-k_off * s) :=
              Real.exp_le_exp.mpr (by nlinarith)
            exact div_nonneg_of_nonpos (mul_nonpos_of_nonneg_of_nonpos hoff.le (by linarith)) hdiff_neg.le
          · have hdiff_pos : 0 < k_off - k_deact := by linarith
            have hexp : Real.exp (-k_off * s) ≤ Real.exp (-k_deact * s) :=
              Real.exp_le_exp.mpr (by nlinarith)
            exact div_nonneg (mul_nonneg hoff.le (by linarith)) hdiff_pos.le
        exact mul_nonpos_of_nonpos_of_nonneg (by linarith) hLA_nn
    refine ⟨by simp, by simp, ?_, hdLB_w, hdLA_w, ?_, hS_anti_w⟩
    · dsimp [filteredWashout3, symKernel3]
      simp only [mul_zero, Real.exp_zero]
      field_simp [hd21, hd31, hd12, hd32, hd13, hd23]; ring
    · intro t
      have he1 := hdLB_w t
      have he2 : HasDerivAt (fun r => Real.exp (-k_deact * r)) (-k_deact * Real.exp (-k_deact * t)) t := by
        have hlin : HasDerivAt (fun r => -k_deact * r) (-k_deact) t := by
          simpa using (hasDerivAt_id t).const_mul (-k_deact)
        convert hlin.exp using 1; ring
      have he3 : HasDerivAt (fun r => Real.exp (-k_z * r)) (-k_z * Real.exp (-k_z * t)) t := by
        have hlin : HasDerivAt (fun r => -k_z * r) (-k_z) t := by
          simpa using (hasDerivAt_id t).const_mul (-k_z)
        convert hlin.exp using 1; ring
      have hK : HasDerivAt (symKernel3 k_off k_deact k_z)
          ((-k_off * Real.exp (-k_off * t)) / ((k_deact - k_off) * (k_z - k_off)) +
           (-k_deact * Real.exp (-k_deact * t)) / ((k_off - k_deact) * (k_z - k_deact)) +
           (-k_z * Real.exp (-k_z * t)) / ((k_off - k_z) * (k_deact - k_z))) t :=
        ((he1.div_const _).add (he2.div_const _)).add (he3.div_const _)
      convert hK.const_mul (k_off * k_z) using 1
      dsimp [filteredWashout3, symKernel3]
      field_simp [hd12, hd21, hd13, hd31, hd23, hd32]; ring
  · -- Stationary peak strictly exceeds max of all three pairwise Bateman peak times
    intro t_star ht0 hstat
    by_contra hle
    push_neg at hle
    linarith [hderiv_pos t_star ht0 hle]

/-! ## Theorem C4: Cascade-Invariant Slow-Taper Separation (Cumulative Dimer Metzler Ledger) -/

/-- Exact derivative of equilibrium cumulative distribution `F₀^ss(u(t))` along `u'(t) = -k_el u(t)`. -/
private lemma hasDerivAt_dimerF0ss
    {α k_el : ℝ} {u : ℝ → ℝ} (hα : 0 < α) (hu_pos : ∀ s, 0 < u s)
    (hu_d : ∀ s, HasDerivAt u (-k_el * u s) s) (s : ℝ) :
    HasDerivAt (fun r => dimerF0ss α (u r))
      (k_el * (2 * u s + 2 * α * (u s) ^ 2) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2) s := by
  have hden_pos : 0 < 1 + 2 * u s + α * (u s) ^ 2 := by
    have := hu_pos s; positivity
  have hd_den : HasDerivAt (fun r => 1 + 2 * u r + α * (u r) ^ 2)
      (-k_el * (2 * u s + 2 * α * (u s) ^ 2)) s := by
    have h1 : HasDerivAt (fun r => 2 * u r) (2 * (-k_el * u s)) s := (hu_d s).const_mul 2
    have h2 : HasDerivAt (fun r => α * (u r) ^ 2) (α * (2 * u s * (-k_el * u s))) s := by
      have hsq : HasDerivAt (fun r => (u r) ^ 2) (2 * u s * (-k_el * u s)) s := by
        convert (hu_d s).pow 2 using 1; ring
      exact hsq.const_mul α
    convert ((hasDerivAt_const s (1 : ℝ)).add h1).add h2 using 1; ring
  have hq := (hasDerivAt_const s (1 : ℝ)).div hd_den hden_pos.ne'
  convert hq using 1
  field_simp [hden_pos.ne']

/-- Exact derivative of equilibrium cumulative distribution `F₁^ss(u(t))` along `u'(t) = -k_el u(t)`. -/
private lemma hasDerivAt_dimerF1ss
    {α k_el : ℝ} {u : ℝ → ℝ} (hα : 0 < α) (hu_pos : ∀ s, 0 < u s)
    (hu_d : ∀ s, HasDerivAt u (-k_el * u s) s) (s : ℝ) :
    HasDerivAt (fun r => dimerF1ss α (u r))
      (k_el * (2 * α * (u s) ^ 2 * (1 + u s)) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2) s := by
  have hden_pos : 0 < 1 + 2 * u s + α * (u s) ^ 2 := by
    have := hu_pos s; positivity
  have hd_num : HasDerivAt (fun r => 1 + 2 * u r) (2 * (-k_el * u s)) s := by
    convert (hasDerivAt_const s (1 : ℝ)).add ((hu_d s).const_mul 2) using 1; ring
  have hd_den : HasDerivAt (fun r => 1 + 2 * u r + α * (u r) ^ 2)
      (-k_el * (2 * u s + 2 * α * (u s) ^ 2)) s := by
    have h1 : HasDerivAt (fun r => 2 * u r) (2 * (-k_el * u s)) s := (hu_d s).const_mul 2
    have h2 : HasDerivAt (fun r => α * (u r) ^ 2) (α * (2 * u s * (-k_el * u s))) s := by
      have hsq : HasDerivAt (fun r => (u r) ^ 2) (2 * u s * (-k_el * u s)) s := by
        convert (hu_d s).pow 2 using 1; ring
      exact hsq.const_mul α
    convert ((hasDerivAt_const s (1 : ℝ)).add h1).add h2 using 1; ring
  have hq := hd_num.div hd_den hden_pos.ne'
  convert hq using 1
  field_simp [hden_pos.ne']; ring

/-- Uniform `k_el / 2` bound on both equilibrium cumulative driving derivatives. -/
private lemma dimer_ss_deriv_le_half
    {α k_el u : ℝ} (hα : 0 < α) (hkel : 0 < k_el) (hu : 0 < u) :
    k_el * (2 * u + 2 * α * u ^ 2) / (1 + 2 * u + α * u ^ 2) ^ 2 ≤ k_el / 2 ∧
    k_el * (2 * α * u ^ 2 * (1 + u)) / (1 + 2 * u + α * u ^ 2) ^ 2 ≤ k_el / 2 := by
  have hden_pos : 0 < (1 + 2 * u + α * u ^ 2) ^ 2 := by positivity
  set x := 2 * u
  set y := α * u ^ 2
  have hx : 0 ≤ x := by dsimp [x]; linarith
  have hy : 0 ≤ y := by dsimp [y]; positivity
  constructor
  · rw [div_le_div_iff₀ hden_pos two_pos]
    have h1 : 2 * (x + 2 * y) ≤ (1 + x + y) ^ 2 := by
      nlinarith [sq_nonneg (1 - y), sq_nonneg x, mul_nonneg hx hy]
    have hrew1 : k_el * (2 * u + 2 * α * u ^ 2) * 2 = k_el * (2 * (x + 2 * y)) := by
      dsimp [x, y]; ring
    have hrew2 : k_el * (1 + 2 * u + α * u ^ 2) ^ 2 = k_el * (1 + x + y) ^ 2 := rfl
    rw [hrew1, hrew2]
    exact mul_le_mul_of_nonneg_left h1 hkel.le
  · rw [div_le_div_iff₀ hden_pos two_pos]
    have h2 : 2 * (y * (2 + x)) ≤ (1 + x + y) ^ 2 := by
      nlinarith [sq_nonneg (1 - y), sq_nonneg x]
    have hrew1 : k_el * (2 * α * u ^ 2 * (1 + u)) * 2 = k_el * (2 * (y * (2 + x))) := by
      dsimp [x, y]; ring
    have hrew2 : k_el * (1 + 2 * u + α * u ^ 2) ^ 2 = k_el * (1 + x + y) ^ 2 := rfl
    rw [hrew1, hrew2]
    exact mul_le_mul_of_nonneg_left h2 hkel.le

/-- Dwell-window equilibrium dimer floor: on `u ∈ [1/(m √α), m/√α]` (`m > 1`),
    `D₁^ss(u) ≥ (2 / (m + 1/m)) * P_ss(α)`. -/
private lemma dimerD1ss_dwell_floor
    {α m u : ℝ} (hα : 0 < α) (hm : 1 < m)
    (hu_lo : 1 / (m * Real.sqrt α) ≤ u) (hu_hi : u ≤ m / Real.sqrt α) :
    (2 / (m + 1 / m)) * staticDimerPeak α ≤ dimerD1ss α u := by
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hm_pos : 0 < m := by linarith
  have hu_pos : 0 < u := lt_of_lt_of_le (by positivity) hu_lo
  set s := u * Real.sqrt α
  have hs_lo : 1 / m ≤ s := by
    dsimp [s]; rw [div_le_iff₀ hm_pos]
    have h1 := mul_le_mul_of_nonneg_right hu_lo (mul_pos hm_pos hsα).le
    have hL : 1 / (m * Real.sqrt α) * (m * Real.sqrt α) = 1 :=
      one_div_mul_cancel (mul_pos hm_pos hsα).ne'
    linarith
  have hs_hi : s ≤ m := by
    dsimp [s]
    have h1 := mul_le_mul_of_nonneg_right hu_hi hsα.le
    rw [div_mul_cancel₀ _ hsα.ne'] at h1; exact h1
  have hs_pos : 0 < s := mul_pos hu_pos hsα
  have hs_sum : s + 1 / s ≤ m + 1 / m := by
    have hprod : (m - s) * (s - 1 / m) ≥ 0 := mul_nonneg (by linarith) (by linarith)
    have hrew : (m + 1 / m) - (s + 1 / s) = (m - s) * (s - 1 / m) / s := by
      field_simp [hm_pos.ne', hs_pos.ne']; ring
    have hnn : 0 ≤ (m - s) * (s - 1 / m) / s := div_nonneg hprod hs_pos.le
    linarith
  have hm_sum_gt2 : 2 < m + 1 / m := by
    have : 0 < (m - 1) ^ 2 / m := div_pos (sq_pos_of_pos (by linarith)) hm_pos
    have hrew : (m + 1 / m) - 2 = (m - 1) ^ 2 / m := by field_simp [hm_pos.ne']; ring
    linarith
  have hden_eq : (1 + 2 * u + α * u ^ 2) / u = 2 + Real.sqrt α * (s + 1 / s) := by
    have hsq : Real.sqrt α * Real.sqrt α = α := Real.mul_self_sqrt hα.le
    dsimp [s]
    field_simp [hu_pos.ne', hsα.ne']
    calc (1 + 2 * u + α * u ^ 2) * (u * Real.sqrt α)
        = u * Real.sqrt α + 2 * u ^ 2 * Real.sqrt α +
            (Real.sqrt α * Real.sqrt α) * u ^ 3 * Real.sqrt α := by
          rw [hsq]; ring
      _ = (2 * (u * Real.sqrt α) + Real.sqrt α * (u * Real.sqrt α * (u * Real.sqrt α) + 1)) * u := by
          ring
  have hD1_eq : dimerD1ss α u = 2 / (2 + Real.sqrt α * (s + 1 / s)) := by
    dsimp [dimerD1ss]
    rw [← hden_eq]
    field_simp [hu_pos.ne']
  rw [hD1_eq]
  dsimp [staticDimerPeak]
  have hden1 : 0 < (m + 1 / m) * (1 + Real.sqrt α) := by positivity
  have hden2 : 0 < 2 + Real.sqrt α * (s + 1 / s) := by positivity
  have hLHS : 2 / (m + 1 / m) * (1 / (1 + Real.sqrt α)) = 2 / ((m + 1 / m) * (1 + Real.sqrt α)) := by
    rw [div_mul_div_comm, mul_one]
  rw [hLHS]
  apply div_le_div_of_nonneg_left (by norm_num) hden2
  have h1 : Real.sqrt α * (s + 1 / s) ≤ Real.sqrt α * (m + 1 / m) :=
    mul_le_mul_of_nonneg_left hs_sum hsα.le
  nlinarith

/-- **Cumulative Dimer Metzler Lag Bound** on `[0, t₂]`:
    For the nonautonomous cooperative dimer along `u(t) = u₀ e^{-k_el t}`, the cumulative
    equilibrium tracking errors `e₀ = F₀^ss - D₀` and `e₁ = F₁^ss - (1 - D₂)` satisfy
    `0 ≤ e₀(t), e₁(t) ≤ B := k_el / (2 λ_dim(m))` on `[0, t₂]`, yielding `D₁(t) ≥ D₁^ss(u(t)) - B`. -/
private lemma dimer_cumulative_metzler_lag
    {k_off1 ρ_on ρ_off k_el m u0 t2 : ℝ}
    (hoff1 : 0 < k_off1) (hron : 0 < ρ_on) (hroff : 0 < ρ_off)
    (hkel : 0 < k_el) (hm_pos : 0 < m) (hu0_pos : 0 < u0) (ht2_nn : 0 ≤ t2)
    (hut2_eq : u0 * Real.exp (-k_el * t2) = 1 / (m * Real.sqrt (ρ_on / ρ_off)))
    {D0 D1 D2 : ℝ → ℝ}
    (hsum1 : ∀ t, 0 ≤ t → D0 t + D1 t + D2 t = 1)
    (hD0_0 : D0 0 = dimerF0ss (ρ_on / ρ_off) u0)
    (hD2_0 : 1 - D2 0 = dimerF1ss (ρ_on / ρ_off) u0)
    (hdD0 : ∀ t, 0 ≤ t →
      HasDerivAt D0 (-2 * k_off1 * (u0 * Real.exp (-k_el * t)) * D0 t + k_off1 * D1 t) t)
    (hdD2 : ∀ t, 0 ≤ t →
      HasDerivAt D2 (ρ_on * k_off1 * (u0 * Real.exp (-k_el * t)) * D1 t -
        2 * ρ_off * k_off1 * D2 t) t) :
    let α := ρ_on / ρ_off
    let u : ℝ → ℝ := fun t => u0 * Real.exp (-k_el * t)
    let lam := dimerMetzlerMargin k_off1 ρ_off α m
    let B := k_el / (2 * lam)
    ∀ t ∈ Icc 0 t2,
      0 ≤ dimerF0ss α (u t) - D0 t ∧ dimerF0ss α (u t) - D0 t ≤ B ∧
      0 ≤ dimerF1ss α (u t) - (1 - D2 t) ∧ dimerF1ss α (u t) - (1 - D2 t) ≤ B ∧
      dimerD1ss α (u t) - B ≤ D1 t := by
  intro α u lam B
  have hα : 0 < α := div_pos hron hroff
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hlam_pos : 0 < lam := by
    dsimp [lam, dimerMetzlerMargin]
    have h1 : 0 < 1 / (m * Real.sqrt α) := by positivity
    have hmin : 0 < min (1 / (m * Real.sqrt α)) ρ_off := lt_min h1 hroff
    positivity
  have hB_pos : 0 < B := div_pos hkel (by linarith)
  have hu_pos : ∀ s, 0 < u s := fun s => mul_pos hu0_pos (Real.exp_pos _)
  have hu_d : ∀ s, HasDerivAt u (-k_el * u s) s := by
    intro s
    have hlin : HasDerivAt (fun r => -k_el * r) (-k_el) s := by
      simpa using (hasDerivAt_id s).const_mul (-k_el)
    convert hlin.exp.const_mul u0 using 1; dsimp [u]; ring
  have hu_ge_t2 : ∀ s, s ≤ t2 → u t2 ≤ u s := by
    intro s hs
    dsimp [u]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith)) hu0_pos.le
  set e0 : ℝ → ℝ := fun s => dimerF0ss α (u s) - D0 s
  set e1 : ℝ → ℝ := fun s => dimerF1ss α (u s) - (1 - D2 s)
  have he0_0 : e0 0 = 0 := by
    dsimp [e0, u]; simp only [mul_zero, Real.exp_zero, mul_one]; linarith [hD0_0]
  have he1_0 : e1 0 = 0 := by
    dsimp [e1, u]; simp only [mul_zero, Real.exp_zero, mul_one]; linarith [hD2_0]
  have hde0 : ∀ s ∈ Icc 0 t2, HasDerivAt e0
      (-(2 * k_off1 * u s + k_off1) * e0 s + k_off1 * e1 s +
        k_el * (2 * u s + 2 * α * (u s) ^ 2) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2) s := by
    intro s hs
    have hdss := hasDerivAt_dimerF0ss hα hu_pos hu_d s
    have hd := hdss.sub (hdD0 s hs.1)
    convert hd using 1
    have hD1_eq : D1 s = (1 - D2 s) - D0 s := by linarith [hsum1 s hs.1]
    have hden_pos : 0 < 1 + 2 * u s + α * (u s) ^ 2 := by have := hu_pos s; positivity
    dsimp [e0, e1, dimerF0ss, dimerF1ss, u]
    rw [hD1_eq]
    field_simp [hden_pos.ne']; ring
  have hde1 : ∀ s ∈ Icc 0 t2, HasDerivAt e1
      (ρ_on * k_off1 * u s * e0 s - (ρ_on * k_off1 * u s + 2 * ρ_off * k_off1) * e1 s +
        k_el * (2 * α * (u s) ^ 2 * (1 + u s)) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2) s := by
    intro s hs
    have hdss := hasDerivAt_dimerF1ss hα hu_pos hu_d s
    have hd1m : HasDerivAt (fun r => 1 - D2 r)
        (-(ρ_on * k_off1 * u s * D1 s - 2 * ρ_off * k_off1 * D2 s)) s := by
      convert (hasDerivAt_const s (1 : ℝ)).sub (hdD2 s hs.1) using 1; ring
    have hd := hdss.sub hd1m
    convert hd using 1
    have hD1_eq : D1 s = (1 - D2 s) - D0 s := by linarith [hsum1 s hs.1]
    have hden_pos : 0 < 1 + 2 * u s + α * (u s) ^ 2 := by have := hu_pos s; positivity
    dsimp [e0, e1, dimerF0ss, dimerF1ss, α, u]
    rw [hD1_eq]
    field_simp [hroff.ne', hden_pos.ne']; ring
  -- Call 1: 0 ≤ e0, 0 ≤ e1 on [0, t2]
  have he_nn : ∀ t ∈ Icc 0 t2, 0 ≤ e0 t ∧ 0 ≤ e1 t :=
    metzler_2d_nonneg_on ht2_nn one_pos
      (x := e0) (y := e1)
      (a11 := fun s => 2 * k_off1 * u s + k_off1) (a12 := fun _ => k_off1)
      (a21 := fun s => ρ_on * k_off1 * u s) (a22 := fun s => ρ_on * k_off1 * u s + 2 * ρ_off * k_off1)
      (f1 := fun s => k_el * (2 * u s + 2 * α * (u s) ^ 2) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2)
      (f2 := fun s => k_el * (2 * α * (u s) ^ 2 * (1 + u s)) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2)
      (by rw [he0_0]) (by rw [he1_0])
      (fun _ _ => hoff1.le)
      (fun s _ => mul_nonneg (mul_nonneg hron.le hoff1.le) (hu_pos s).le)
      (fun s _ => by have := hu_pos s; positivity)
      (fun s _ => by have := hu_pos s; positivity)
      (fun s _ => by
        dsimp only
        have hpos1 : 0 < 2 * k_off1 * u s := by have := hu_pos s; positivity
        linarith only [hpos1])
      (fun _ _ => by
        dsimp only
        have hpos2 : 0 < 2 * ρ_off * k_off1 := by positivity
        linarith only [hpos2])
      hde0 hde1
  -- Call 2: 0 ≤ B - e0, 0 ≤ B - e1 on [0, t2]
  have hB_eq : lam * B = k_el / 2 := by dsimp [B]; field_simp [hlam_pos.ne']; ring
  have hde0_sub : ∀ s ∈ Icc 0 t2,
      HasDerivAt (fun r => B - e0 r)
        (-(2 * k_off1 * u s + k_off1) * (B - e0 s) + k_off1 * (B - e1 s) +
          (2 * k_off1 * u s * B -
            k_el * (2 * u s + 2 * α * (u s) ^ 2) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2)) s := by
    intro s hs
    exact ((hasDerivAt_const s B).sub (hde0 s hs)).congr_deriv (by ring)
  have hde1_sub : ∀ s ∈ Icc 0 t2,
      HasDerivAt (fun r => B - e1 r)
        (ρ_on * k_off1 * u s * (B - e0 s) - (ρ_on * k_off1 * u s + 2 * ρ_off * k_off1) * (B - e1 s) +
          (2 * ρ_off * k_off1 * B -
            k_el * (2 * α * (u s) ^ 2 * (1 + u s)) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2)) s := by
    intro s hs
    exact ((hasDerivAt_const s B).sub (hde1 s hs)).congr_deriv (by ring)
  have he_le_B : ∀ t ∈ Icc 0 t2, 0 ≤ B - e0 t ∧ 0 ≤ B - e1 t :=
    metzler_2d_nonneg_on ht2_nn one_pos
      (x := fun s => B - e0 s) (y := fun s => B - e1 s)
      (a11 := fun s => 2 * k_off1 * u s + k_off1) (a12 := fun _ => k_off1)
      (a21 := fun s => ρ_on * k_off1 * u s) (a22 := fun s => ρ_on * k_off1 * u s + 2 * ρ_off * k_off1)
      (f1 := fun s => 2 * k_off1 * u s * B -
        k_el * (2 * u s + 2 * α * (u s) ^ 2) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2)
      (f2 := fun s => 2 * ρ_off * k_off1 * B -
        k_el * (2 * α * (u s) ^ 2 * (1 + u s)) / (1 + 2 * u s + α * (u s) ^ 2) ^ 2)
      (by dsimp only; rw [he0_0, sub_zero]; exact hB_pos.le)
      (by dsimp only; rw [he1_0, sub_zero]; exact hB_pos.le)
      (fun _ _ => hoff1.le)
      (fun s _ => mul_nonneg (mul_nonneg hron.le hoff1.le) (hu_pos s).le)
      (fun s hs => by
        dsimp only
        have hus := hu_ge_t2 s hs.2
        have hlam_le : lam ≤ 2 * k_off1 * u s := by
          dsimp [lam, dimerMetzlerMargin]
          have hm1 : 2 * k_off1 * min (u t2) ρ_off ≤ 2 * k_off1 * u t2 :=
            mul_le_mul_of_nonneg_left (min_le_left _ _) (by positivity)
          have hm2 : 2 * k_off1 * u t2 ≤ 2 * k_off1 * u s :=
            mul_le_mul_of_nonneg_left hus (by positivity)
          have hut2' : u t2 = 1 / (m * Real.sqrt α) := hut2_eq
          rw [← hut2']
          exact hm1.trans hm2
        have hterm : k_el / 2 ≤ 2 * k_off1 * u s * B := by
          rw [← hB_eq]; exact mul_le_mul_of_nonneg_right hlam_le hB_pos.le
        have hdrv := (dimer_ss_deriv_le_half hα hkel (hu_pos s)).1
        linarith only [hterm, hdrv])
      (fun s _ => by
        dsimp only
        have hlam_le : lam ≤ 2 * ρ_off * k_off1 := by
          dsimp [lam, dimerMetzlerMargin]
          have hmin : min (1 / (m * Real.sqrt α)) ρ_off ≤ ρ_off := min_le_right _ _
          have hm1 := mul_le_mul_of_nonneg_left hmin (by positivity : (0 : ℝ) ≤ 2 * k_off1)
          linarith only [hm1]
        have hterm : k_el / 2 ≤ 2 * ρ_off * k_off1 * B := by
          rw [← hB_eq]; exact mul_le_mul_of_nonneg_right hlam_le hB_pos.le
        have hdrv := (dimer_ss_deriv_le_half hα hkel (hu_pos s)).2
        linarith only [hterm, hdrv])
      (fun s _ => by
        dsimp only
        have hpos1 : 0 < 2 * k_off1 * u s := by have := hu_pos s; positivity
        linarith only [hpos1])
      (fun _ _ => by
        dsimp only
        have hpos2 : 0 < 2 * ρ_off * k_off1 := by positivity
        linarith only [hpos2])
      hde0_sub hde1_sub
  intro t ht
  have h1 := he_nn t ht
  have h2 := he_le_B t ht
  dsimp [e0, e1] at h1 h2
  have hD1_rel : dimerD1ss α (u t) = dimerF1ss α (u t) - dimerF0ss α (u t) := by
    dsimp [dimerD1ss, dimerF1ss, dimerF0ss]; ring
  have hD1_eq : D1 t = (1 - D2 t) - D0 t := by linarith only [hsum1 t ht.1]
  refine ⟨h1.1, by linarith only [h2.1], h1.2, by linarith only [h2.2], ?_⟩
  linarith only [hD1_rel, hD1_eq, h1.1, h2.2]

/-- **Theorem C4 (Cascade-Invariant Slow-Taper Separation — Cumulative Metzler Lag Ledger)**:
    For ANY finite cooperative dimer rates `k_off1, ρ_on, ρ_off > 0` (`α = ρ_on / ρ_off`),
    ANY clearance rate `k_el > 0`, ANY window parameter `m > 1`, ANY saturating start
    `u₀ ≥ m / √α`, and ANY `N`-stage linear cascade (`N ≥ 1`, `k : Fin N → ℝ`, `k_j > 0`)
    driven by the exact nonautonomous cooperative dimer ODE along `u(t) = u₀ e^{-k_el t}`
    from equilibrium `(D₀^ss(u₀), D₁^ss(u₀), D₂^ss(u₀))` with `z_{j+1}(0) ≥ 0`:
    1. **Exact Cumulative Metzler Lag Bound** on `[0, t₂]` (`t₂ = log(u₀ m √α) / k_el`):
       `0 ≤ F₀^ss(u(t)) - D₀(t) ≤ B` and `0 ≤ F₁^ss(u(t)) - (1 - D₂(t)) ≤ B`
       where `B = k_el / (2 * dimerMetzlerMargin k_off1 ρ_off α m)`, and hence
       `D₁(t) ≥ D₁^ss(u(t)) - B` for ALL `t ∈ [0, t₂]`.
    2. **Explicit `N`-Stage Dwell-Window Lower Bound** (whenever `B ≤ (2/(m+1/m)) P_ss(α)`):
       `z_N(t₂) ≥ ((2 / (m + 1/m)) * P_ss(α) - B) * ∏_{j : Fin N} (1 - exp(-2 k_j log m / (N k_el)))`.
    3. **Strict `Φ`-Invariant Slow-Taper Separation**:
       There exists an explicit `k_el* > 0` (independent of `Φ`) such that for EVERY `0 < k_el < k_el*`
       and EVERY strictly increasing `Φ`, the cascade-filtered latch is globally bounded below
       `Φ(P_ss(α) / 2)` while the cascade-filtered cooperative dimer strictly exceeds `Φ(P_ss(α) / 2)`. -/
theorem theorem_C4_cascade_invariant_slow_taper_separation
    {N : ℕ} (hN : 0 < N) (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (k_off1 ρ_on ρ_off k_el m u0 : ℝ)
    (hoff1 : 0 < k_off1) (hron : 0 < ρ_on) (hroff : 0 < ρ_off)
    (hkel : 0 < k_el) (hm : 1 < m)
    (hu0 : m / Real.sqrt (ρ_on / ρ_off) ≤ u0)
    (k : Fin N → ℝ) (hk : ∀ j, 0 < k j)
    (D0 D1 D2 : ℝ → ℝ) (z : Fin (N + 1) → ℝ → ℝ)
    (hD1_nn : ∀ t, 0 ≤ t → 0 ≤ D1 t)
    (hsum1 : ∀ t, 0 ≤ t → D0 t + D1 t + D2 t = 1)
    (hD0_0 : D0 0 = dimerF0ss (ρ_on / ρ_off) u0)
    (hD2_0 : 1 - D2 0 = dimerF1ss (ρ_on / ρ_off) u0)
    (hz0 : z 0 = D1)
    (hz_init : ∀ j : Fin N, 0 ≤ z j.succ 0)
    (hdD0 : ∀ t, 0 ≤ t →
      HasDerivAt D0 (-2 * k_off1 * (u0 * Real.exp (-k_el * t)) * D0 t + k_off1 * D1 t) t)
    (hdD2 : ∀ t, 0 ≤ t →
      HasDerivAt D2 (ρ_on * k_off1 * (u0 * Real.exp (-k_el * t)) * D1 t -
        2 * ρ_off * k_off1 * D2 t) t)
    (hdz : ∀ j : Fin N, ∀ t, 0 ≤ t →
      HasDerivAt (z j.succ) (k j * (z j.castSucc t - z j.succ t)) t) :
    let α := ρ_on / ρ_off
    let u : ℝ → ℝ := fun t => u0 * Real.exp (-k_el * t)
    let t1 := Real.log (u0 * Real.sqrt α / m) / k_el
    let t2 := Real.log (u0 * m * Real.sqrt α) / k_el
    let lam := dimerMetzlerMargin k_off1 ρ_off α m
    let B := k_el / (2 * lam)
    let L := (2 / (m + 1 / m)) * staticDimerPeak α - B
    0 ≤ t1 ∧ t1 < t2 ∧
    (∀ t ∈ Icc 0 t2,
      0 ≤ dimerF0ss α (u t) - D0 t ∧ dimerF0ss α (u t) - D0 t ≤ B ∧
      0 ≤ dimerF1ss α (u t) - (1 - D2 t) ∧ dimerF1ss α (u t) - (1 - D2 t) ≤ B ∧
      dimerD1ss α (u t) - B ≤ D1 t) ∧
    (0 ≤ L →
      L * ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log m / ((N : ℝ) * k_el)))) ≤
        z (Fin.last N) t2) ∧
    (∀ (k_deact : ℝ), 0 < k_deact →
      0 ≤ L →
      k_el / k_deact < L * ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log m / ((N : ℝ) * k_el)))) →
      ∀ (latch_val : ℝ), latch_val < k_el / k_deact →
      Φ latch_val < Φ (z (Fin.last N) t2)) := by
  intro α u t1 t2 lam B L
  have hα : 0 < α := div_pos hron hroff
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hm_pos : 0 < m := by linarith
  have hu0_pos : 0 < u0 := lt_of_lt_of_le (by positivity) hu0
  have hu0_ge_m : 1 ≤ u0 * Real.sqrt α / m := by
    rw [one_le_div hm_pos]
    have h1 := mul_le_mul_of_nonneg_right hu0 hsα.le
    rw [div_mul_cancel₀ _ hsα.ne'] at h1; exact h1
  have ht1_nn : 0 ≤ t1 := div_nonneg (Real.log_nonneg hu0_ge_m) hkel.le
  have hlog_lt : Real.log (u0 * Real.sqrt α / m) < Real.log (u0 * m * Real.sqrt α) := by
    apply Real.log_lt_log (by positivity)
    have h1 : u0 * Real.sqrt α / m < u0 * Real.sqrt α * m := by
      have hsq : 1 < m ^ 2 := by nlinarith
      have hpos_p : 0 < u0 * Real.sqrt α := mul_pos hu0_pos hsα
      rw [div_lt_iff₀ hm_pos]
      nlinarith
    linarith
  have ht1_lt_t2 : t1 < t2 := div_lt_div_of_pos_right hlog_lt hkel
  have ht2_nn : 0 ≤ t2 := ht1_nn.trans ht1_lt_t2.le
  have hut1_eq : u t1 = m / Real.sqrt α := by
    dsimp [u, t1]
    have hm1 : -k_el * (Real.log (u0 * Real.sqrt α / m) / k_el) = -Real.log (u0 * Real.sqrt α / m) := by
      field_simp [hkel.ne']; ring
    rw [hm1, Real.exp_neg, Real.exp_log (by positivity)]
    field_simp [hu0_pos.ne', hsα.ne', hm_pos.ne']; ring
  have hut2_eq : u t2 = 1 / (m * Real.sqrt α) := by
    dsimp [u, t2]
    have hm2 : -k_el * (Real.log (u0 * m * Real.sqrt α) / k_el) = -Real.log (u0 * m * Real.sqrt α) := by
      field_simp [hkel.ne']; ring
    rw [hm2, Real.exp_neg, Real.exp_log (by positivity)]
    field_simp [hu0_pos.ne', hsα.ne', hm_pos.ne']; ring
  have ht2_sub_t1 : t2 - t1 = 2 * Real.log m / k_el := by
    dsimp [t1, t2]
    rw [← sub_div, ← Real.log_div (by positivity) (by positivity)]
    have hrat : (u0 * m * Real.sqrt α) / (u0 * Real.sqrt α / m) = m ^ 2 := by
      field_simp [hu0_pos.ne', hsα.ne', hm_pos.ne']; ring
    rw [hrat, Real.log_pow]; push_cast; ring
  have hlag_all : ∀ t ∈ Icc 0 t2,
      0 ≤ dimerF0ss α (u t) - D0 t ∧ dimerF0ss α (u t) - D0 t ≤ B ∧
      0 ≤ dimerF1ss α (u t) - (1 - D2 t) ∧ dimerF1ss α (u t) - (1 - D2 t) ≤ B ∧
      dimerD1ss α (u t) - B ≤ D1 t :=
    dimer_cumulative_metzler_lag hoff1 hron hroff hkel hm_pos hu0_pos ht2_nn
      hut2_eq hsum1 hD0_0 hD2_0 hdD0 hdD2
  -- Nonnegativity of all cascade stages at t1
  have hz_t1_nn : ∀ j : Fin N, 0 ≤ z j.succ t1 := fun j =>
    cascade_nonneg_on ht1_nn hk
      (fun s hs => by rw [hz0]; exact hD1_nn s hs.1)
      hz_init
      (fun i s hs => hdz i s hs.1)
      j.succ t1 (right_mem_Icc.mpr ht1_nn)
  -- Dwell-window lower bound on z_N(t2)
  have hdwell_z : 0 ≤ L →
      L * ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log m / ((N : ℝ) * k_el)))) ≤
        z (Fin.last N) t2 := by
    intro hL_nn
    have hz0_ge : ∀ s ∈ Icc t1 t2, L ≤ z 0 s := by
      intro s hs
      rw [hz0]
      have hs_Icc0 : s ∈ Icc 0 t2 := ⟨ht1_nn.trans hs.1, hs.2⟩
      have hu_lo : 1 / (m * Real.sqrt α) ≤ u s := by
        rw [← hut2_eq]; dsimp [u]
        exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith [hs.2])) hu0_pos.le
      have hu_hi : u s ≤ m / Real.sqrt α := by
        rw [← hut1_eq]; dsimp [u]
        exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith [hs.1])) hu0_pos.le
      have hfl := dimerD1ss_dwell_floor hα hm hu_lo hu_hi
      have hlg := (hlag_all s hs_Icc0).2.2.2.2
      dsimp [L]; linarith
    have hcd := cascade_dwell_lower_bound hN hL_nn ht1_lt_t2.le hk hz0_ge hz_t1_nn
      (fun j s hs => hdz j s (ht1_nn.trans hs.1))
    have hdiv_eq : (t2 - t1) / (N : ℝ) = 2 * Real.log m / ((N : ℝ) * k_el) := by
      rw [ht2_sub_t1]; ring
    simpa [hdiv_eq] using hcd
  refine ⟨ht1_nn, ht1_lt_t2, hlag_all, hdwell_z, ?_⟩
  intro k_deact _ hL_nn hsep latch_val hlatch
  have hz_ge := hdwell_z hL_nn
  exact hΦ (lt_of_lt_of_le (lt_trans hlatch hsep) hz_ge)

/-- **Explicit Slow-Taper Separation Threshold Existence (Companion to C1 & C4)**:
    For ANY fixed finite `(k_off1, ρ_on, ρ_off, k_deact > 0)`, ANY `N ≥ 1`, and ANY positive
    cascade rate vector `k : Fin N → ℝ`, there exists an explicit `k_el* > 0` (independent of `Φ`
    and `k_off`) such that for EVERY `0 < k_el < k_el*`, the `m = 2` dimer dwell lower bound
    strictly exceeds `P_ss(α) / 2 > k_el / k_deact` — guaranteeing strict `Φ`-invariant separation
    between every finite-`r` cascade-filtered latch and every finite-`k_off1` cascade-filtered dimer. -/
theorem theorem_C4b_explicit_slow_taper_threshold
    {N : ℕ} (hN : 0 < N)
    (k_off1 ρ_on ρ_off k_deact : ℝ)
    (hoff1 : 0 < k_off1) (hron : 0 < ρ_on) (hroff : 0 < ρ_off) (hkd : 0 < k_deact)
    (k : Fin N → ℝ) (hk : ∀ j, 0 < k j) :
    let α := ρ_on / ρ_off
    let lam := dimerMetzlerMargin k_off1 ρ_off α 2
    ∃ k_el_star : ℝ, 0 < k_el_star ∧
      ∀ k_el : ℝ, 0 < k_el → k_el < k_el_star →
        let B := k_el / (2 * lam)
        let L := (2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - B
        0 ≤ L ∧
        k_el / k_deact < staticDimerPeak α / 2 ∧
        staticDimerPeak α / 2 <
          L * ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log 2 / ((N : ℝ) * k_el)))) := by
  intro α lam
  have hα : 0 < α := div_pos hron hroff
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hP_pos : 0 < staticDimerPeak α := by dsimp [staticDimerPeak]; positivity
  have hlam_pos : 0 < lam := by
    dsimp [lam, dimerMetzlerMargin]
    have h1 : 0 < 1 / (2 * Real.sqrt α) := by positivity
    have hmin : 0 < min (1 / (2 * Real.sqrt α)) ρ_off := lt_min h1 hroff
    positivity
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  -- Minimum cascade rate k_min = inf' of k on Fin N (nonempty since N > 0)
  have huniv : (Finset.univ : Finset (Fin N)).Nonempty :=
    ⟨⟨0, hN⟩, Finset.mem_univ _⟩
  set k_min : ℝ := Finset.inf' Finset.univ huniv k
  have hk_min_pos : 0 < k_min := by
    rw [Finset.lt_inf'_iff]; intro j _; exact hk j
  have hk_min_le : ∀ j : Fin N, k_min ≤ k j := fun j => Finset.inf'_le k (Finset.mem_univ j)
  -- Explicit choice of k_el_star:
  --   (1) k_el < (k_deact * P_ss) / 2               => k_el / k_deact < P_ss / 2
  --   (2) k_el < (lam * P_ss) / 5                   => B = k_el / (2 lam) < P_ss / 10 => L > (7/10) P_ss
  --   (3) k_el < (k_min * log 2) / (2 * N^2)        => exp(-2 k_j log 2 / (N k_el)) < 1 / (4 N)
  --       so ∏ (1 - exp(...)) ≥ (1 - 1/(4 N))^N ≥ 1 - 1/4 = 3/4,
  --       and L * (3/4) > (7/10)*(3/4) P_ss = (21/40) P_ss > (1/2) P_ss!
  set b1 : ℝ := k_deact * staticDimerPeak α / 2
  set b2 : ℝ := lam * staticDimerPeak α / 5
  set b3 : ℝ := k_min * Real.log 2 / (2 * (N : ℝ) ^ 2)
  have hb1 : 0 < b1 := by dsimp [b1]; positivity
  have hb2 : 0 < b2 := by dsimp [b2]; positivity
  have hb3 : 0 < b3 := by dsimp [b3]; positivity
  refine ⟨min b1 (min b2 b3), lt_min hb1 (lt_min hb2 hb3), ?_⟩
  intro k_el hkel hlt
  have hlt1 : k_el < b1 := lt_of_lt_of_le hlt (min_le_left _ _)
  have hlt2 : k_el < b2 := lt_of_lt_of_le hlt ((min_le_right _ _).trans (min_le_left _ _))
  have hlt3 : k_el < b3 := lt_of_lt_of_le hlt ((min_le_right _ _).trans (min_le_right _ _))
  dsimp only
  have h1 : k_el / k_deact < staticDimerPeak α / 2 := by
    rw [div_lt_iff₀ hkd]; dsimp [b1] at hlt1; linarith
  have hB_lt : k_el / (2 * lam) < staticDimerPeak α / 10 := by
    rw [div_lt_iff₀ (by linarith)]; dsimp [b2] at hlt2; linarith
  have h25 : (2 : ℝ) / (2 + 1 / 2) = 4 / 5 := by norm_num
  have hL_gt : (7 / 10 : ℝ) * staticDimerPeak α <
      (2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - k_el / (2 * lam) := by
    rw [h25]; linarith
  have hL_nn : 0 ≤ (2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - k_el / (2 * lam) := by linarith
  -- Bound each exponential factor: exp(-k_j * 2 log 2 / (N k_el)) ≤ 1 / (4 N)
  -- Since exp(-x) ≤ 1 / x for x > 0 (from 1 + x ≤ exp(x)), we only need x ≥ 4 N!
  have hexp_each : ∀ j : Fin N,
      1 - 1 / (4 * (N : ℝ)) ≤ 1 - Real.exp (-k j * (2 * Real.log 2 / ((N : ℝ) * k_el))) := by
    intro j
    set x := k j * (2 * Real.log 2 / ((N : ℝ) * k_el))
    have hx_ge : 4 * (N : ℝ) ≤ x := by
      dsimp [x]
      have hmul_b3 : 2 * (N : ℝ) ^ 2 * k_el < k_min * Real.log 2 := by
        dsimp [b3] at hlt3
        have h := (lt_div_iff₀ (by positivity : 0 < 2 * (N : ℝ) ^ 2)).mp hlt3
        linarith
      have hkj : k_min * Real.log 2 ≤ k j * Real.log 2 :=
        mul_le_mul_of_nonneg_right (hk_min_le j) hlog2.le
      have hnum : 4 * (N : ℝ) * ((N : ℝ) * k_el) < k j * (2 * Real.log 2) := by nlinarith
      rw [show k j * (2 * Real.log 2 / ((N : ℝ) * k_el)) =
          k j * (2 * Real.log 2) / ((N : ℝ) * k_el) by ring]
      rw [le_div_iff₀ (mul_pos hN_pos hkel)]
      linarith
    have hx_pos : 0 < x := lt_of_lt_of_le (by positivity) hx_ge
    have hexp_le : Real.exp (-x) ≤ 1 / (4 * (N : ℝ)) := by
      rw [Real.exp_neg, ← one_div]
      apply one_div_le_one_div_of_le (by positivity)
      have hadd := Real.add_one_le_exp x
      linarith
    have hneg_eq : -k j * (2 * Real.log 2 / ((N : ℝ) * k_el)) = -x := by dsimp [x]; ring
    rw [hneg_eq]; linarith
  -- Bernoulli's inequality: (1 - 1/(4 N))^N ≥ 1 - N * (1/(4 N)) = 3/4
  have hprod_ge : (3 / 4 : ℝ) ≤
      ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log 2 / ((N : ℝ) * k_el)))) := by
    have hbase_nn : (0 : ℝ) ≤ 1 - 1 / (4 * (N : ℝ)) := by
      have h4N : (1 : ℝ) ≤ 4 * (N : ℝ) := by
        have : (1 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
        linarith
      have : 1 / (4 * (N : ℝ)) ≤ 1 := div_le_one_of_le₀ h4N (by positivity)
      linarith
    have h1_prod : (1 - 1 / (4 * (N : ℝ))) ^ N ≤
        ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log 2 / ((N : ℝ) * k_el)))) := by
      have hconst : (1 - 1 / (4 * (N : ℝ))) ^ N =
          ∏ _j : Fin N, (1 - 1 / (4 * (N : ℝ))) := by
        rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
      rw [hconst]
      exact Finset.prod_le_prod (fun _ _ => hbase_nn) (fun j _ => hexp_each j)
    -- Elementary Bernoulli: ∀ n : ℕ, -1 ≤ a → 1 + n * a ≤ (1 + a)^n
    have hbern : ∀ (n : ℕ) (a : ℝ), -1 ≤ a → 1 + (n : ℝ) * a ≤ (1 + a) ^ n := by
      intro n a ha
      induction n with
      | zero => simp
      | succ n ih =>
        push_cast
        have h1a : 0 ≤ 1 + a := by linarith
        have hstep : (1 + (n : ℝ) * a) * (1 + a) ≤ (1 + a) ^ n * (1 + a) :=
          mul_le_mul_of_nonneg_right ih h1a
        have hsq : 0 ≤ (n : ℝ) * a ^ 2 := mul_nonneg (Nat.cast_nonneg n) (sq_nonneg a)
        rw [pow_succ]
        nlinarith
    have ha_ge : (-1 : ℝ) ≤ -(1 / (4 * (N : ℝ))) := by linarith
    have hb := hbern N (-(1 / (4 * (N : ℝ)))) ha_ge
    have h34 : 1 + (N : ℝ) * -(1 / (4 * (N : ℝ))) = 3 / 4 := by
      field_simp [hN_pos.ne']; ring
    have hbase_eq : 1 + -(1 / (4 * (N : ℝ))) = 1 - 1 / (4 * (N : ℝ)) := by ring
    rw [h34, hbase_eq] at hb
    exact hb.trans h1_prod
  have hprod_mul : (7 / 10 : ℝ) * staticDimerPeak α * (3 / 4) <
      ((2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - k_el / (2 * lam)) *
      ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log 2 / ((N : ℝ) * k_el)))) := by
    have hstep1 : (7 / 10 : ℝ) * staticDimerPeak α * (3 / 4) <
        ((2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - k_el / (2 * lam)) * (3 / 4) :=
      mul_lt_mul_of_pos_right hL_gt (by norm_num)
    have hstep2 : ((2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - k_el / (2 * lam)) * (3 / 4) ≤
        ((2 / ((2 : ℝ) + 1 / 2)) * staticDimerPeak α - k_el / (2 * lam)) *
        ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log 2 / ((N : ℝ) * k_el)))) :=
      mul_le_mul_of_nonneg_left hprod_ge hL_nn
    exact lt_of_lt_of_le hstep1 hstep2
  exact ⟨hL_nn, h1, by linarith⟩

/-- Equilibrium active dimer peak ceiling: `dimerD1ss α u ≤ staticDimerPeak α` for all `α, u > 0`. -/
private lemma dimerD1ss_le_peak {α u : ℝ} (hα : 0 < α) (hu : 0 < u) :
    dimerD1ss α u ≤ staticDimerPeak α := by
  dsimp [dimerD1ss, staticDimerPeak]
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hden1 : 0 < 1 + 2 * u + α * u ^ 2 := by positivity
  have hden2 : 0 < 1 + Real.sqrt α := by positivity
  rw [div_le_div_iff₀ hden1 hden2, one_mul]
  have hsq : Real.sqrt α * Real.sqrt α = α := Real.mul_self_sqrt hα.le
  have hnn : 0 ≤ (1 - u * Real.sqrt α) ^ 2 := sq_nonneg _
  nlinarith [hsq, hnn]

/-- **Global Cooperative Dimer Upper Bound on `[0, ∞)`** (for `C4c`):
    Combines `dimer_cumulative_metzler_lag` on `[0, t₃]` (`u(t₃) = η = 1/(m₃ √α)`) with two
    shifted 1D upper barriers (`D₂` then `D₁`) on `[t₃, ∞)`, proving
    `D₁(t) ≤ staticDimerPeak α + ε` for EVERY `t ≥ 0` once `k_el` is small enough. -/
private lemma dimer_global_upper_tail_bound
    {k_off1 ρ_on ρ_off k_el u0 ε : ℝ}
    (hoff1 : 0 < k_off1) (hron : 0 < ρ_on) (hroff : 0 < ρ_off)
    (hkel : 0 < k_el) (hε : 0 < ε)
    (hu0 : 2 / Real.sqrt (ρ_on / ρ_off) ≤ u0)
    (m3 : ℝ) (hm3_gt1 : 1 < m3)
    (hη_le_half : 1 / (m3 * Real.sqrt (ρ_on / ρ_off)) ≤ 1 / 2)
    (hη_small : 2 * (1 + ρ_on) * (1 / (m3 * Real.sqrt (ρ_on / ρ_off))) ≤
      staticDimerPeak (ρ_on / ρ_off) / 2)
    (hB3_le_ε : k_el / (2 * dimerMetzlerMargin k_off1 ρ_off (ρ_on / ρ_off) m3) ≤ ε)
    (hB3_small : k_el / (2 * dimerMetzlerMargin k_off1 ρ_off (ρ_on / ρ_off) m3) ≤
      staticDimerPeak (ρ_on / ρ_off) / (4 * (1 + 2 * ρ_off)))
    {D0 D1 D2 : ℝ → ℝ}
    (hD_nn : ∀ t, 0 ≤ t → 0 ≤ D0 t ∧ 0 ≤ D1 t ∧ 0 ≤ D2 t)
    (hsum1 : ∀ t, 0 ≤ t → D0 t + D1 t + D2 t = 1)
    (hD0_0 : D0 0 = dimerF0ss (ρ_on / ρ_off) u0)
    (hD2_0 : 1 - D2 0 = dimerF1ss (ρ_on / ρ_off) u0)
    (hdD0 : ∀ t, 0 ≤ t →
      HasDerivAt D0 (-2 * k_off1 * (u0 * Real.exp (-k_el * t)) * D0 t + k_off1 * D1 t) t)
    (hdD2 : ∀ t, 0 ≤ t →
      HasDerivAt D2 (ρ_on * k_off1 * (u0 * Real.exp (-k_el * t)) * D1 t -
        2 * ρ_off * k_off1 * D2 t) t) :
    ∀ t, 0 ≤ t → D1 t ≤ staticDimerPeak (ρ_on / ρ_off) + ε := by
  set α : ℝ := ρ_on / ρ_off
  have hα : 0 < α := div_pos hron hroff
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hm3_pos : 0 < m3 := by linarith
  have hu0_pos : 0 < u0 := lt_of_lt_of_le (by positivity) hu0
  have hP_pos : 0 < staticDimerPeak α := by dsimp [staticDimerPeak]; positivity
  set u : ℝ → ℝ := fun t => u0 * Real.exp (-k_el * t)
  set η : ℝ := 1 / (m3 * Real.sqrt α)
  have hη_pos : 0 < η := by dsimp [η]; positivity
  set t3 : ℝ := Real.log (u0 * m3 * Real.sqrt α) / k_el
  have harg_gt1 : 1 < u0 * m3 * Real.sqrt α := by
    have h1 := mul_le_mul_of_nonneg_right hu0 hsα.le
    rw [div_mul_cancel₀ _ hsα.ne'] at h1
    nlinarith
  have ht3_pos : 0 < t3 := div_pos (Real.log_pos harg_gt1) hkel
  have hut3_eq : u t3 = η := by
    dsimp [u, t3, η]
    have hm : -k_el * (Real.log (u0 * m3 * Real.sqrt α) / k_el) = -Real.log (u0 * m3 * Real.sqrt α) := by
      field_simp [hkel.ne']; ring
    rw [hm, Real.exp_neg, Real.exp_log (by linarith)]
    field_simp [hu0_pos.ne', hsα.ne', hm3_pos.ne']; ring
  set lam3 : ℝ := dimerMetzlerMargin k_off1 ρ_off α m3
  set B3 : ℝ := k_el / (2 * lam3)
  have hlag := dimer_cumulative_metzler_lag hoff1 hron hroff hkel hm3_pos hu0_pos ht3_pos.le
    hut3_eq hsum1 hD0_0 hD2_0 hdD0 hdD2
  -- First, for any t ∈ [0, t3], D1(t) = D1^ss(u(t)) + e0(t) - e1(t) ≤ P_ss(α) + B3 ≤ P_ss(α) + ε
  have hpre : ∀ t ∈ Icc 0 t3, D1 t ≤ staticDimerPeak α + B3 := by
    intro t ht
    have hl := hlag t ht
    have hD1_rel : dimerD1ss α (u t) = dimerF1ss α (u t) - dimerF0ss α (u t) := by
      dsimp [dimerD1ss, dimerF1ss, dimerF0ss]; ring
    have hD1_eq : D1 t = (1 - D2 t) - D0 t := by linarith only [hsum1 t ht.1]
    have hss_le : dimerD1ss α (u t) ≤ staticDimerPeak α :=
      dimerD1ss_le_peak hα (mul_pos hu0_pos (Real.exp_pos _))
    linarith only [hl.2.1, hl.2.2.1, hD1_rel, hD1_eq, hss_le]
  intro t ht
  by_cases hle : t ≤ t3
  · linarith only [hpre t ⟨ht, hle⟩, hB3_le_ε]
  · push_neg at hle
    have hu_le_η : ∀ s ∈ Icc t3 t, u s ≤ η := by
      intro s hs
      rw [← hut3_eq]; dsimp [u]
      exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith [hs.1])) hu0_pos.le
    -- At t3, bound D2(t3) and D1(t3) from hlag
    have hlt3 := hlag t3 (right_mem_Icc.mpr ht3_pos.le)
    have hD2_t3_le : D2 t3 ≤ α * η ^ 2 + B3 := by
      have hss2 : 1 - dimerF1ss α (u t3) ≤ α * η ^ 2 := by
        rw [hut3_eq]; dsimp [dimerF1ss]
        have hpos_t : 0 ≤ 2 * η + α * η ^ 2 := by positivity
        have hden_ge1 : 1 ≤ 1 + 2 * η + α * η ^ 2 := by linarith only [hpos_t]
        have hden_pos : 0 < 1 + 2 * η + α * η ^ 2 := by linarith only [hden_ge1]
        have hrew : 1 - (1 + 2 * η) / (1 + 2 * η + α * η ^ 2) =
            (α * η ^ 2) / (1 + 2 * η + α * η ^ 2) := by
          field_simp [hden_pos.ne']
        rw [hrew]
        exact div_le_self (by positivity) hden_ge1
      linarith only [hlt3.2.2.2.1, hss2]
    have hD1_t3_le : D1 t3 ≤ 2 * η + B3 := by
      have hD1_rel : dimerD1ss α (u t3) = dimerF1ss α (u t3) - dimerF0ss α (u t3) := by
        dsimp [dimerD1ss, dimerF1ss, dimerF0ss]; ring
      have hD1_eq : D1 t3 = (1 - D2 t3) - D0 t3 := by linarith only [hsum1 t3 ht3_pos.le]
      have hss1 : dimerD1ss α (u t3) ≤ 2 * η := by
        rw [hut3_eq]; dsimp [dimerD1ss]
        have hpos_t : 0 ≤ 2 * η + α * η ^ 2 := by positivity
        have hden_ge1 : 1 ≤ 1 + 2 * η + α * η ^ 2 := by linarith only [hpos_t]
        exact div_le_self (by positivity) hden_ge1
      linarith only [hlt3.2.1, hlt3.2.2.1, hD1_rel, hD1_eq, hss1]
    -- Step 1 on [t3, t]: 1D upper barrier for D2 ≤ M2 := α η^2 + B3 + α η / 2
    set M2 : ℝ := α * η ^ 2 + B3 + α * η / 2
    have hB3_nn : 0 ≤ B3 := by
      dsimp [B3, lam3, dimerMetzlerMargin]
      have hmin : 0 < min (1 / (m3 * Real.sqrt α)) ρ_off := lt_min (by positivity) hroff
      positivity
    have hD2_le : ∀ s ∈ Icc t3 t, D2 s ≤ M2 := by
      apply linear_upper_barrier_on (k := 2 * ρ_off * k_off1) (M := M2) (by positivity)
      · dsimp [M2]
        have hnn : 0 ≤ α * η / 2 := by positivity
        linarith only [hD2_t3_le, hnn]
      · exact fun s hs => hdD2 s (ht3_pos.le.trans hs.1)
      · intro s hs
        have hD1_le1 : D1 s ≤ 1 := by
          have hnn := hD_nn s (ht3_pos.le.trans hs.1)
          linarith only [hsum1 s (ht3_pos.le.trans hs.1), hnn.1, hnn.2.2]
        have hu_s := hu_le_η s hs
        have h1 : ρ_on * k_off1 * u s * D1 s ≤ ρ_on * k_off1 * η := by
          have hnn_D1 := (hD_nn s (ht3_pos.le.trans hs.1)).2.1
          have hmul1 : u s * D1 s ≤ η * 1 :=
            mul_le_mul hu_s hD1_le1 hnn_D1 hη_pos.le
          have hmul2 := mul_le_mul_of_nonneg_left hmul1 (by positivity : (0 : ℝ) ≤ ρ_on * k_off1)
          linarith only [hmul2]
        have h2 : ρ_on * k_off1 * η = (2 * ρ_off * k_off1) * (α * η / 2) := by
          dsimp [α]; field_simp [hroff.ne']; ring
        have h3 : (2 * ρ_off * k_off1) * (α * η / 2) ≤ (2 * ρ_off * k_off1) * M2 := by
          apply mul_le_mul_of_nonneg_left _ (by positivity)
          dsimp [M2]
          have hnn : 0 ≤ α * η ^ 2 := by positivity
          linarith only [hB3_nn, hnn]
        dsimp [u] at h1
        rw [mul_sub]
        exact sub_le_sub_right ((h1.trans_eq h2).trans h3) _
    -- Step 2 on [t3, t]: derive HasDerivAt D1 on [t3, t] from D1 = 1 - D0 - D2 on (0, ∞)
    have hdD1 : ∀ s ∈ Icc t3 t,
        HasDerivAt D1
          (2 * k_off1 * u s * D0 s - (k_off1 + ρ_on * k_off1 * u s) * D1 s +
            2 * ρ_off * k_off1 * D2 s) s := by
      intro s hs
      have hs_pos : 0 < s := lt_of_lt_of_le ht3_pos hs.1
      have hd_sub := ((hasDerivAt_const s (1 : ℝ)).sub (hdD0 s hs_pos.le)).sub (hdD2 s hs_pos.le)
      have hev : D1 =ᶠ[nhds s] (fun r => 1 - D0 r - D2 r) := by
        filter_upwards [Ioi_mem_nhds hs_pos] with r hr
        linarith only [hsum1 r (le_of_lt hr)]
      exact (hd_sub.congr_of_eventuallyEq hev).congr_deriv (by dsimp [u]; ring)
    -- 1D upper barrier for D1 ≤ M1 := 2 η + B3 + 2 ρ_off M2
    set M1 : ℝ := 2 * η + B3 + 2 * ρ_off * M2
    have hD1_le_M1 : D1 t ≤ M1 := by
      refine linear_upper_barrier_on (k := k_off1) (M := M1) hoff1 ?_ hdD1 ?_ t (right_mem_Icc.mpr hle.le)
      · dsimp [M1]
        have hM2_nn : 0 ≤ M2 := by dsimp [M2]; positivity
        have hnn : 0 ≤ 2 * ρ_off * M2 := mul_nonneg (by positivity) hM2_nn
        linarith only [hD1_t3_le, hnn]
      · intro s hs
        have hnn := hD_nn s (ht3_pos.le.trans hs.1)
        have hD0_le1 : D0 s ≤ 1 := by linarith only [hsum1 s (ht3_pos.le.trans hs.1), hnn.2.1, hnn.2.2]
        have hu_s := hu_le_η s hs
        have hterm0 : 2 * k_off1 * u s * D0 s ≤ 2 * k_off1 * η := by
          have hmul1 : u s * D0 s ≤ η * 1 := mul_le_mul hu_s hD0_le1 hnn.1 hη_pos.le
          have hmul2 := mul_le_mul_of_nonneg_left hmul1 (by positivity : (0 : ℝ) ≤ 2 * k_off1)
          linarith only [hmul2]
        have hterm1 : 0 ≤ ρ_on * k_off1 * u s * D1 s := by
          have : 0 < u s := mul_pos hu0_pos (Real.exp_pos _)
          exact mul_nonneg (mul_nonneg (mul_nonneg hron.le hoff1.le) this.le) hnn.2.1
        have hterm2 : 2 * ρ_off * k_off1 * D2 s ≤ 2 * ρ_off * k_off1 * M2 :=
          mul_le_mul_of_nonneg_left (hD2_le s hs) (by positivity)
        have hterm3 : 0 ≤ k_off1 * B3 := mul_nonneg hoff1.le hB3_nn
        dsimp [M1]; linarith only [hterm0, hterm1, hterm2, hterm3]
    -- Show M1 ≤ staticDimerPeak α
    have hM1_le_P : M1 ≤ staticDimerPeak α := by
      have hron_eq : ρ_off * α = ρ_on := by dsimp [α]; field_simp [hroff.ne']
      have hM1_exp : M1 = 2 * η + 2 * ρ_on * η ^ 2 + ρ_on * η + (1 + 2 * ρ_off) * B3 := by
        dsimp [M1, M2]
        calc 2 * η + B3 + 2 * ρ_off * (α * η ^ 2 + B3 + α * η / 2)
            = 2 * η + 2 * (ρ_off * α) * η ^ 2 + (ρ_off * α) * η + (1 + 2 * ρ_off) * B3 := by ring
          _ = 2 * η + 2 * ρ_on * η ^ 2 + ρ_on * η + (1 + 2 * ρ_off) * B3 := by rw [hron_eq]
      have hη_sq_le : 2 * ρ_on * η ^ 2 ≤ ρ_on * η := by
        have h1 : 2 * η ≤ 1 := by linarith only [hη_le_half]
        have h2 := mul_le_mul_of_nonneg_right h1 (mul_nonneg hron.le hη_pos.le)
        linarith only [h2]
      have hB3_term : (1 + 2 * ρ_off) * B3 ≤ staticDimerPeak α / 4 := by
        have hpos_f : 0 < 1 + 2 * ρ_off := by linarith
        have hmul := mul_le_mul_of_nonneg_left hB3_small hpos_f.le
        have hR : (1 + 2 * ρ_off) * (staticDimerPeak α / (4 * (1 + 2 * ρ_off))) =
            staticDimerPeak α / 4 := by field_simp [hpos_f.ne']; ring
        dsimp [B3, lam3] at hmul ⊢
        linarith only [hmul, hR]
      linarith only [hM1_exp, hη_sq_le, hη_small, hB3_term, hP_pos]
    linarith only [hD1_le_M1, hM1_le_P, hε]

/-- **Theorem C4c (Exact Two-Sided Slow-Taper Convergence to `Φ(P_ss(α))` for Any Fixed Linear Cascade)**:
    Makes the quantifier order explicit: **FIX** `(N ≥ 1, k_1, ..., k_N > 0)` and finite kinetic rates
    `(k_off1, ρ_on, ρ_off, k_deact > 0)` FIRST; then for **EVERY** `ε > 0`, there exists an explicit
    `k_el* > 0` (independent of `Φ` and `u₀`) such that for EVERY `0 < k_el < k_el*`, EVERY saturating
    start `u₀ ≥ 2 / √α`, and EVERY strictly increasing `Φ`:
    1. Every finite-`r` cascade-filtered latch is quenched globally below `ε`: `k_el / k_deact < ε`,
       so `Φ(z_{N,latch}(t)) < Φ(ε)` for all `t ≥ 0`;
    2. Every finite-`k_off1` cascade-filtered cooperative dimer is pinched into `[P_ss(α) - ε, P_ss(α) + ε]`:
       there exists `t₂ > 0` with `P_ss(α) - ε < z_N(t₂)` AND `∀ t ≥ 0, z_N(t) ≤ P_ss(α) + ε`
       (hence `Φ(P_ss(α) - ε) < Φ(z_N(t₂))` and `∀ t ≥ 0, Φ(z_N(t)) ≤ Φ(P_ss(α) + ε)`). -/
theorem theorem_C4c_exact_two_sided_slow_taper_convergence
    {N : ℕ} (hN : 0 < N)
    (k_off1 ρ_on ρ_off k_deact : ℝ)
    (hoff1 : 0 < k_off1) (hron : 0 < ρ_on) (hroff : 0 < ρ_off) (hkd : 0 < k_deact)
    (k : Fin N → ℝ) (hk : ∀ j, 0 < k j)
    (ε : ℝ) (hε : 0 < ε) :
    let α := ρ_on / ρ_off
    ∃ k_el_star : ℝ, 0 < k_el_star ∧
      ∀ k_el : ℝ, 0 < k_el → k_el < k_el_star →
        k_el / k_deact < ε ∧
        ∀ (u0 : ℝ), 2 / Real.sqrt α ≤ u0 →
          ∀ (Φ : ℝ → ℝ), StrictMono Φ →
            ∀ (D0 D1 D2 : ℝ → ℝ) (z : Fin (N + 1) → ℝ → ℝ),
            (∀ t, 0 ≤ t → 0 ≤ D0 t ∧ 0 ≤ D1 t ∧ 0 ≤ D2 t) →
            (∀ t, 0 ≤ t → D0 t + D1 t + D2 t = 1) →
            D0 0 = dimerF0ss α u0 →
            1 - D2 0 = dimerF1ss α u0 →
            z 0 = D1 →
            (∀ j : Fin N, 0 ≤ z j.succ 0 ∧ z j.succ 0 ≤ staticDimerPeak α) →
            (∀ t, 0 ≤ t →
              HasDerivAt D0 (-2 * k_off1 * (u0 * Real.exp (-k_el * t)) * D0 t + k_off1 * D1 t) t) →
            (∀ t, 0 ≤ t →
              HasDerivAt D2 (ρ_on * k_off1 * (u0 * Real.exp (-k_el * t)) * D1 t -
                2 * ρ_off * k_off1 * D2 t) t) →
            (∀ j : Fin N, ∀ t, 0 ≤ t →
              HasDerivAt (z j.succ) (k j * (z j.castSucc t - z j.succ t)) t) →
            (∃ t_hit : ℝ, 0 ≤ t_hit ∧
              staticDimerPeak α - ε < z (Fin.last N) t_hit ∧
              Φ (staticDimerPeak α - ε) < Φ (z (Fin.last N) t_hit)) ∧
            (∀ t, 0 ≤ t →
              z (Fin.last N) t ≤ staticDimerPeak α + ε ∧
              Φ (z (Fin.last N) t) ≤ Φ (staticDimerPeak α + ε)) := by
  intro α
  have hα : 0 < α := div_pos hron hroff
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hP_pos : 0 < staticDimerPeak α := by dsimp [staticDimerPeak]; positivity
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  -- Shrink ε to ε0 := min ε (P_ss / 2) so all lower factors remain strictly positive
  set ε0 : ℝ := min ε (staticDimerPeak α / 2)
  have hε0_pos : 0 < ε0 := lt_min hε (by linarith only [hP_pos])
  have hε0_le_ε : ε0 ≤ ε := min_le_left _ _
  have hε0_le_P2 : ε0 ≤ staticDimerPeak α / 2 := min_le_right _ _
  -- Window parameter m ∈ (1, 2] chosen close enough to 1 that (2/(m+1/m)) P_ss ≥ P_ss - ε0/6
  set δm : ℝ := min 1 (ε0 / (6 * staticDimerPeak α))
  have hδm_pos : 0 < δm := lt_min one_pos (by positivity)
  have hδm_le1 : δm ≤ 1 := min_le_left _ _
  have hδm_le_eps : δm ≤ ε0 / (6 * staticDimerPeak α) := min_le_right _ _
  set m : ℝ := 1 + δm
  have hm_gt1 : 1 < m := by dsimp [m]; linarith only [hδm_pos]
  have hm_le2 : m ≤ 2 := by dsimp [m]; linarith only [hδm_le1]
  have hlogm_pos : 0 < Real.log m := Real.log_pos hm_gt1
  -- Tail cutoff parameter m3 > 1 for the global upper bound on [t3, ∞)
  set m3 : ℝ := max 2 (max (2 / Real.sqrt α) (4 * (1 + ρ_on) / (Real.sqrt α * staticDimerPeak α)))
  have hm3_gt1 : 1 < m3 := lt_of_lt_of_le (by norm_num) (le_max_left _ _)
  have hm3_pos : 0 < m3 := by linarith only [hm3_gt1]
  have hη_le_half : 1 / (m3 * Real.sqrt α) ≤ 1 / 2 := by
    have hm3_ge : 2 / Real.sqrt α ≤ m3 := (le_max_left _ _).trans (le_max_right _ _)
    have hmul : 2 ≤ m3 * Real.sqrt α := by
      have := mul_le_mul_of_nonneg_right hm3_ge hsα.le
      rw [div_mul_cancel₀ _ hsα.ne'] at this; exact this
    rw [div_le_div_iff₀ (by positivity) two_pos]; linarith only [hmul]
  have hη_small : 2 * (1 + ρ_on) * (1 / (m3 * Real.sqrt α)) ≤ staticDimerPeak α / 2 := by
    have hm3_ge : 4 * (1 + ρ_on) / (Real.sqrt α * staticDimerPeak α) ≤ m3 :=
      (le_max_right _ _).trans (le_max_right _ _)
    have hmul := mul_le_mul_of_nonneg_right hm3_ge (mul_pos hsα hP_pos).le
    rw [div_mul_cancel₀ _ (mul_pos hsα hP_pos).ne'] at hmul
    rw [show 2 * (1 + ρ_on) * (1 / (m3 * Real.sqrt α)) =
        (2 * (1 + ρ_on)) / (m3 * Real.sqrt α) by ring]
    rw [div_le_div_iff₀ (by positivity) two_pos]
    linarith only [hmul]
  -- Minimum cascade rate k_min
  have huniv : (Finset.univ : Finset (Fin N)).Nonempty := ⟨⟨0, hN⟩, Finset.mem_univ _⟩
  set k_min : ℝ := Finset.inf' Finset.univ huniv k
  have hk_min_pos : 0 < k_min := by rw [Finset.lt_inf'_iff]; intro j _; exact hk j
  have hk_min_le : ∀ j : Fin N, k_min ≤ k j := fun j => Finset.inf'_le k (Finset.mem_univ j)
  -- Explicit positive thresholds b1..b5
  set lam_m : ℝ := dimerMetzlerMargin k_off1 ρ_off α m
  set lam3 : ℝ := dimerMetzlerMargin k_off1 ρ_off α m3
  have hlam_m_pos : 0 < lam_m := by
    dsimp [lam_m, dimerMetzlerMargin]
    have hmin : 0 < min (1 / (m * Real.sqrt α)) ρ_off := lt_min (by positivity) hroff
    positivity
  have hlam3_pos : 0 < lam3 := by
    dsimp [lam3, dimerMetzlerMargin]
    have hmin : 0 < min (1 / (m3 * Real.sqrt α)) ρ_off := lt_min (by positivity) hroff
    positivity
  set δp : ℝ := ε0 / (3 * staticDimerPeak α)
  have hδp_pos : 0 < δp := by dsimp [δp]; positivity
  have hδp_le1 : δp ≤ 1 := by
    dsimp [δp]; rw [div_le_one (by linarith only [hP_pos])]; linarith only [hε0_le_P2, hP_pos]
  set b1 : ℝ := k_deact * ε0
  set b2 : ℝ := 2 * lam_m * (ε0 / 3)
  set b3 : ℝ := (2 * k_min * Real.log m * δp) / ((N : ℝ) ^ 2)
  set b4 : ℝ := 2 * lam3 * ε0
  set b5 : ℝ := 2 * lam3 * (staticDimerPeak α / (4 * (1 + 2 * ρ_off)))
  have hb1 : 0 < b1 := by dsimp [b1]; positivity
  have hb2 : 0 < b2 := by dsimp [b2]; positivity
  have hb3 : 0 < b3 := by dsimp [b3]; positivity
  have hb4 : 0 < b4 := by dsimp [b4]; positivity
  have hb5 : 0 < b5 := by dsimp [b5]; positivity
  set k_el_star : ℝ := min b1 (min b2 (min b3 (min b4 b5)))
  have hks_pos : 0 < k_el_star := lt_min hb1 (lt_min hb2 (lt_min hb3 (lt_min hb4 hb5)))
  -- Pre-compute window floor bound independent of k_el
  have hfloor_ge : staticDimerPeak α - ε0 / 6 ≤ (2 / (m + 1 / m)) * staticDimerPeak α := by
    have hm_pos : 0 < m := by linarith only [hm_gt1]
    have hgap : 1 - 2 / (m + 1 / m) = δm ^ 2 / (m ^ 2 + 1) := by
      have hm2p : 0 < (1 + δm) ^ 2 + 1 := by positivity
      dsimp [m]; field_simp [hm_pos.ne', hm2p.ne']; ring
    have hgap_le : 1 - 2 / (m + 1 / m) ≤ δm := by
      rw [hgap, div_le_iff₀ (by positivity)]
      have hsq : δm ^ 2 ≤ δm := by nlinarith only [hδm_pos, hδm_le1]
      have hm2 : (1 : ℝ) ≤ m ^ 2 + 1 := by nlinarith only [sq_nonneg m]
      nlinarith only [hsq, hm2, hδm_pos]
    have hmul : (1 - 2 / (m + 1 / m)) * staticDimerPeak α ≤ ε0 / 6 := by
      have h1 := mul_le_mul_of_nonneg_right (hgap_le.trans hδm_le_eps) hP_pos.le
      have hR : ε0 / (6 * staticDimerPeak α) * staticDimerPeak α = ε0 / 6 := by
        field_simp [hP_pos.ne']; ring
      linarith only [h1, hR]
    linarith only [hmul]
  refine ⟨k_el_star, hks_pos, ?_⟩
  intro k_el hkel hlt
  have hlt1 : k_el < b1 := lt_of_lt_of_le hlt (min_le_left _ _)
  have hlt2 : k_el < b2 := lt_of_lt_of_le hlt ((min_le_right _ _).trans (min_le_left _ _))
  have hlt3 : k_el < b3 := lt_of_lt_of_le hlt
    ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_left _ _)))
  have hlt4 : k_el < b4 := lt_of_lt_of_le hlt
    ((min_le_right _ _).trans ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_left _ _))))
  have hlt5 : k_el < b5 := lt_of_lt_of_le hlt
    ((min_le_right _ _).trans ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_right _ _))))
  have hlatch_lt : k_el / k_deact < ε := by
    have h1 : k_el / k_deact < ε0 := (div_lt_iff₀ hkd).mpr (by dsimp [b1] at hlt1; linarith only [hlt1])
    linarith only [h1, hε0_le_ε]
  refine ⟨hlatch_lt, ?_⟩
  intro u0 hu0_2 Φ hΦ D0 D1 D2 z hD_nn hsum1 hD0_0 hD2_0 hz0 hz_init hdD0 hdD2 hdz
  have hu0_m : m / Real.sqrt α ≤ u0 :=
    (div_le_div_of_nonneg_right hm_le2 hsα.le).trans hu0_2
  -- (A) Lower pinch at t2 via theorem_C4 + Bernoulli
  have hC4 := theorem_C4_cascade_invariant_slow_taper_separation hN Φ hΦ
    k_off1 ρ_on ρ_off k_el m u0 hoff1 hron hroff hkel hm_gt1 hu0_m k hk
    D0 D1 D2 z (fun t ht => (hD_nn t ht).2.1) hsum1 hD0_0 hD2_0 hz0
    (fun j => (hz_init j).1) hdD0 hdD2 hdz
  set t2 : ℝ := Real.log (u0 * m * Real.sqrt α) / k_el
  have ht2_nn : 0 ≤ t2 := hC4.1.trans hC4.2.1.le
  set B_m : ℝ := k_el / (2 * lam_m)
  have hBm_lt : B_m < ε0 / 3 := by
    dsimp [B_m]; rw [div_lt_iff₀ (by linarith only [hlam_m_pos])]
    dsimp [b2] at hlt2; linarith only [hlt2]
  set L_m : ℝ := (2 / (m + 1 / m)) * staticDimerPeak α - B_m
  have hLm_gt : staticDimerPeak α - ε0 / 2 < L_m := by
    dsimp [L_m]; linarith only [hfloor_ge, hBm_lt]
  have hLm_nn : 0 ≤ L_m := by
    have h1 : ε0 / 2 ≤ staticDimerPeak α / 4 := by
      calc ε0 / 2 ≤ (staticDimerPeak α / 2) / 2 := div_le_div_of_nonneg_right hε0_le_P2 two_pos.le
        _ = staticDimerPeak α / 4 := by ring
    have h2 : 0 < staticDimerPeak α - ε0 / 2 := by
      calc (0 : ℝ) < (3 / 4 : ℝ) * staticDimerPeak α := by positivity
        _ = staticDimerPeak α - staticDimerPeak α / 4 := by ring
        _ ≤ staticDimerPeak α - ε0 / 2 := sub_le_sub_left h1 _
    exact (h2.trans hLm_gt).le
  have hprod_ge : 1 - δp ≤
      ∏ j : Fin N, (1 - Real.exp (-k j * (2 * Real.log m / ((N : ℝ) * k_el)))) := by
    have hx : ∀ j : Fin N, (N : ℝ) / δp ≤ k j * (2 * Real.log m / ((N : ℝ) * k_el)) := by
      intro j
      have hkj : k_min ≤ k j := hk_min_le j
      have hmul_b3 : (N : ℝ) ^ 2 * k_el < 2 * k_min * Real.log m * δp := by
        dsimp [b3] at hlt3
        have h := (lt_div_iff₀ (by positivity : (0 : ℝ) < (N : ℝ) ^ 2)).mp hlt3
        linarith only [h]
      have hkj_mul : 2 * k_min * Real.log m * δp ≤ 2 * k j * Real.log m * δp :=
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_right (by linarith only [hkj]) hlogm_pos.le) hδp_pos.le
      rw [show k j * (2 * Real.log m / ((N : ℝ) * k_el)) =
          (2 * k j * Real.log m) / ((N : ℝ) * k_el) by ring]
      rw [div_le_div_iff₀ hδp_pos (mul_pos hN_pos hkel)]
      have hsqN : (N : ℝ) * ((N : ℝ) * k_el) = (N : ℝ) ^ 2 * k_el := by ring
      linarith only [hmul_b3, hkj_mul, hsqN]
    have hpr := prod_one_sub_exp_ge hN hδp_pos hδp_le1 hx
    refine hpr.trans_eq (Finset.prod_congr rfl fun j _ => ?_)
    congr 2; ring
  have hz_t2_ge : L_m * (1 - δp) ≤ z (Fin.last N) t2 :=
    (mul_le_mul_of_nonneg_left hprod_ge hLm_nn).trans (hC4.2.2.2.1 hLm_nn)
  have hlower_strict : staticDimerPeak α - ε < z (Fin.last N) t2 := by
    have h1 : (staticDimerPeak α - ε0 / 2) * (1 - δp) < L_m * (1 - δp) := by
      have h1m : 0 < 1 - δp := by
        dsimp [δp]; rw [sub_pos, div_lt_one (by linarith only [hP_pos])]
        calc ε0 ≤ staticDimerPeak α / 2 := hε0_le_P2
          _ < 3 * staticDimerPeak α := by linarith only [hP_pos]
      exact mul_lt_mul_of_pos_right hLm_gt h1m
    have h2 : (staticDimerPeak α - ε0 / 2) * (1 - δp) =
        staticDimerPeak α - (5 / 6 : ℝ) * ε0 + (ε0 / 2) * δp := by
      dsimp [δp]; field_simp [hP_pos.ne']; ring
    have hpos_prod : 0 < (ε0 / 2) * δp := by positivity
    have h56 : (5 / 6 : ℝ) * ε0 ≤ ε :=
      (mul_le_of_le_one_left hε0_pos.le (by norm_num)).trans hε0_le_ε
    calc staticDimerPeak α - ε
        ≤ staticDimerPeak α - (5 / 6 : ℝ) * ε0 := sub_le_sub_left h56 _
      _ < staticDimerPeak α - (5 / 6 : ℝ) * ε0 + (ε0 / 2) * δp := lt_add_of_pos_right _ hpos_prod
      _ = (staticDimerPeak α - ε0 / 2) * (1 - δp) := h2.symm
      _ < L_m * (1 - δp) := h1
      _ ≤ z (Fin.last N) t2 := hz_t2_ge
  -- (B) Global upper pinch on [0, ∞) via dimer_global_upper_tail_bound + cascade_Linf_contraction
  have hB3_le_ε : k_el / (2 * lam3) ≤ ε := by
    have h1 : k_el / (2 * lam3) < ε0 := by
      rw [div_lt_iff₀ (by linarith only [hlam3_pos])]; dsimp [b4] at hlt4; linarith only [hlt4]
    linarith only [h1, hε0_le_ε]
  have hB3_small : k_el / (2 * lam3) ≤ staticDimerPeak α / (4 * (1 + 2 * ρ_off)) := by
    rw [div_le_iff₀ (by linarith only [hlam3_pos])]; dsimp [b5] at hlt5; linarith only [hlt5]
  have hD1_upper : ∀ t, 0 ≤ t → D1 t ≤ staticDimerPeak α + ε :=
    dimer_global_upper_tail_bound hoff1 hron hroff hkel hε hu0_2 m3 hm3_gt1
      hη_le_half hη_small hB3_le_ε hB3_small hD_nn hsum1 hD0_0 hD2_0 hdD0 hdD2
  refine ⟨⟨t2, ht2_nn, hlower_strict, hΦ hlower_strict⟩, ?_⟩
  intro t ht
  have hz_le : z (Fin.last N) t ≤ staticDimerPeak α + ε :=
    cascade_Linf_contraction ht hk
      (fun s hs => by rw [hz0]; exact hD1_upper s hs.1)
      (fun j => by linarith only [(hz_init j).2, hε])
      (fun j s hs => hdz j s hs.1)
      (Fin.last N) t (right_mem_Icc.mpr ht)
  exact ⟨hz_le, hΦ.monotone hz_le⟩

/-- **Theorem C4d (Quantifier-Order Sharpness — Joint Slow Scaling `k_z ≪ k_el` Quenches Even Dimers)**:
    Proves that fixing `(N, k_j > 0)` *before* taking `γ → 0` in `C4c` is strictly necessary:
    for a quasi-equilibrium cooperative dimer `D₁^ss(u(t))` (`u(t) = u₀ e^{-k_el t}`, `u₀ ≥ 1/√α`)
    driving a 1-stage filter `z' = k_z (D₁^ss(u(t)) - z)` from `z(0) = 0`, two elementary
    antiderivative barriers on `[0, t₀]` and `[t₀, ∞)` (`u(t₀) = 1/√α`) prove
      `0 ≤ z(t) ≤ (4 / √α) * (k_z / k_el)` for ALL `t ≥ 0`.
    Hence if `k_z` shrinks faster than `k_el` (`k_z / k_el < (√α / 4) * δ`), the filtered cooperative
    dimer peak is itself quenched below `Φ(δ)` globally. -/
theorem theorem_C4d_quantifier_order_joint_scaling_quenches_dimer
    (Φ : ℝ → ℝ) (hΦ : StrictMono Φ)
    (α k_el k_z u0 : ℝ)
    (hα : 0 < α) (hkel : 0 < k_el) (hkz : 0 < k_z)
    (hu0 : 1 / Real.sqrt α ≤ u0)
    (z : ℝ → ℝ) (hz0 : z 0 = 0)
    (hdz : ∀ t, 0 ≤ t →
      HasDerivAt z (k_z * (dimerD1ss α (u0 * Real.exp (-k_el * t)) - z t)) t) :
    (∀ t, 0 ≤ t → 0 ≤ z t ∧ z t ≤ (4 / Real.sqrt α) * (k_z / k_el)) ∧
    (∀ δ : ℝ, 0 < δ → k_z / k_el < (Real.sqrt α / 4) * δ →
      ∀ t, 0 ≤ t → z t < δ ∧ Φ (z t) < Φ δ) := by
  have hsα : 0 < Real.sqrt α := Real.sqrt_pos.mpr hα
  have hu0_pos : 0 < u0 := lt_of_lt_of_le (by positivity) hu0
  set u : ℝ → ℝ := fun t => u0 * Real.exp (-k_el * t)
  have hu_pos : ∀ s, 0 < u s := fun s => mul_pos hu0_pos (Real.exp_pos _)
  have hu_d : ∀ s, HasDerivAt u (-k_el * u s) s := by
    intro s
    have hlin : HasDerivAt (fun r => -k_el * r) (-k_el) s := by
      simpa using (hasDerivAt_id s).const_mul (-k_el)
    convert hlin.exp.const_mul u0 using 1; dsimp [u]; ring
  have hz_nn : ∀ t, 0 ≤ t → 0 ≤ z t := fun t ht =>
    filter_nonneg_on hkz ht (by rw [hz0])
      (fun s _ => by dsimp [dimerD1ss]; have := hu_pos s; positivity)
      (fun s hs => hdz s hs.1) t (right_mem_Icc.mpr ht)
  -- Split time at t0 = log(u0 * √α) / k_el where u(t0) = 1 / √α
  set t0 : ℝ := Real.log (u0 * Real.sqrt α) / k_el
  have harg_ge1 : 1 ≤ u0 * Real.sqrt α := by
    have h1 := mul_le_mul_of_nonneg_right hu0 hsα.le
    rw [div_mul_cancel₀ _ hsα.ne'] at h1; exact h1
  have ht0_nn : 0 ≤ t0 := div_nonneg (Real.log_nonneg harg_ge1) hkel.le
  have hut0_eq : u t0 = 1 / Real.sqrt α := by
    dsimp [u, t0]
    have hm : -k_el * (Real.log (u0 * Real.sqrt α) / k_el) = -Real.log (u0 * Real.sqrt α) := by
      field_simp [hkel.ne']; ring
    rw [hm, Real.exp_neg, Real.exp_log (by linarith)]
    field_simp [hu0_pos.ne', hsα.ne']
  -- Interval 1: [0, t0] via V1(s) = z(s)/k_z - 2 / (α * k_el * u(s))
  set V1 : ℝ → ℝ := fun s => z s / k_z - 2 / (α * k_el * u s)
  have hV1_d : ∀ s, 0 ≤ s → HasDerivAt V1 (dimerD1ss α (u s) - z s - 2 / (α * u s)) s := by
    intro s hs
    have h1 : HasDerivAt (fun r => z r / k_z) (dimerD1ss α (u s) - z s) s :=
      ((hdz s hs).div_const k_z).congr_deriv (by dsimp [u]; exact mul_div_cancel_left₀ _ hkz.ne')
    have hden_d : HasDerivAt (fun r => α * k_el * u r) (α * k_el * (-k_el * u s)) s :=
      (hu_d s).const_mul (α * k_el)
    have hden_ne : α * k_el * u s ≠ 0 := by have := hu_pos s; positivity
    have h2 : HasDerivAt (fun r => 2 / (α * k_el * u r)) (2 / (α * u s)) s := by
      convert (hasDerivAt_const s (2 : ℝ)).div hden_d hden_ne using 1
      have := hu_pos s
      field_simp [hα.ne', hkel.ne', this.ne']; ring
    exact h1.sub h2
  have hV1_anti : AntitoneOn V1 (Icc 0 t0) := by
    apply antitoneOn_of_deriv_nonpos (convex_Icc 0 t0)
    · exact fun s hs => (hV1_d s hs.1).continuousAt.continuousWithinAt
    · exact fun s hs => (hV1_d s (interior_subset hs).1).differentiableAt.differentiableWithinAt
    · intro s hs
      have hs0 := (interior_subset hs).1
      rw [(hV1_d s hs0).deriv]
      have hdom : dimerD1ss α (u s) ≤ 2 / (α * u s) := by
        dsimp [dimerD1ss]
        have hus := hu_pos s
        have hden : 0 < 1 + 2 * u s + α * (u s) ^ 2 := by positivity
        rw [div_le_div_iff₀ hden (by positivity)]
        nlinarith
      linarith [hdom, hz_nn s hs0]
  have hpre : ∀ t ∈ Icc 0 t0, z t / k_z ≤ 2 / (Real.sqrt α * k_el) := by
    intro t ht
    have hle := hV1_anti (left_mem_Icc.mpr ht0_nn) ht ht.1
    have hV10 : V1 0 ≤ 0 := by
      dsimp [V1]; rw [hz0, zero_div]
      have hu0p := hu_pos 0
      have hpos2 : 0 < 2 / (α * k_el * u 0) := by positivity
      linarith
    have hu_ge : 1 / Real.sqrt α ≤ u t := by
      rw [← hut0_eq]; dsimp [u]
      exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith [ht.2])) hu0_pos.le
    have hstep : 2 / (α * k_el * u t) ≤ 2 / (Real.sqrt α * k_el) := by
      have hus := hu_pos t
      rw [div_le_div_iff₀ (by positivity) (by positivity)]
      have hsq : Real.sqrt α * Real.sqrt α = α := Real.mul_self_sqrt hα.le
      have hm := mul_le_mul_of_nonneg_left hu_ge (by positivity : (0 : ℝ) ≤ α * k_el)
      have hL : α * k_el * (1 / Real.sqrt α) = Real.sqrt α * k_el := by
        field_simp [hsα.ne']
        calc α * k_el = (Real.sqrt α * Real.sqrt α) * k_el := congrArg (· * k_el) hsq.symm
          _ = Real.sqrt α * k_el * Real.sqrt α := by ring
      nlinarith
    dsimp [V1] at hle hV10; linarith
  -- Interval 2: [t0, ∞) via V2(s) = z(s)/k_z + 2 * u(s) / k_el
  set V2 : ℝ → ℝ := fun s => z s / k_z + 2 * u s / k_el
  have hV2_d : ∀ s, 0 ≤ s → HasDerivAt V2 (dimerD1ss α (u s) - z s - 2 * u s) s := by
    intro s hs
    have h1 : HasDerivAt (fun r => z r / k_z) (dimerD1ss α (u s) - z s) s :=
      ((hdz s hs).div_const k_z).congr_deriv (by dsimp [u]; exact mul_div_cancel_left₀ _ hkz.ne')
    have h2 : HasDerivAt (fun r => 2 * u r / k_el) (-2 * u s) s := by
      convert ((hu_d s).const_mul 2).div_const k_el using 1; field_simp [hkel.ne']; ring
    convert h1.add h2 using 1; ring
  have hV2_anti : AntitoneOn V2 (Ici t0) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ici t0)
    · exact fun s hs => (hV2_d s (ht0_nn.trans hs)).continuousAt.continuousWithinAt
    · exact fun s hs => (hV2_d s (ht0_nn.trans (interior_subset hs))).differentiableAt.differentiableWithinAt
    · intro s hs
      have hs0 := ht0_nn.trans (interior_subset hs)
      rw [(hV2_d s hs0).deriv]
      have hdom : dimerD1ss α (u s) ≤ 2 * u s := by
        dsimp [dimerD1ss]
        have hus := hu_pos s
        have hpos_t : 0 ≤ 2 * u s + α * (u s) ^ 2 := by positivity
        exact div_le_self (by positivity) (by linarith only [hpos_t])
      linarith [hdom, hz_nn s hs0]
  have hbound : ∀ t, 0 ≤ t → 0 ≤ z t ∧ z t ≤ (4 / Real.sqrt α) * (k_z / k_el) := by
    intro t ht
    refine ⟨hz_nn t ht, ?_⟩
    have hdiv : z t / k_z ≤ 4 / (Real.sqrt α * k_el) := by
      have h4 : 2 / (Real.sqrt α * k_el) + 2 / (Real.sqrt α * k_el) = 4 / (Real.sqrt α * k_el) := by ring
      by_cases hle : t ≤ t0
      · have h1 := hpre t ⟨ht, hle⟩
        have hpos_t : 0 < 2 / (Real.sqrt α * k_el) := by positivity
        linarith
      · push_neg at hle
        have h2 := hV2_anti left_mem_Ici hle.le hle.le
        have hzt0 := hpre t0 (right_mem_Icc.mpr ht0_nn)
        have hu_term : 2 * u t0 / k_el = 2 / (Real.sqrt α * k_el) := by
          rw [hut0_eq]; field_simp [hsα.ne', hkel.ne']
        have hu_nn : 0 ≤ 2 * u t / k_el := by have := hu_pos t; positivity
        dsimp [V2] at h2; linarith
    have hm := mul_le_mul_of_nonneg_right hdiv hkz.le
    rw [div_mul_cancel₀ _ hkz.ne'] at hm
    have hrew : 4 / (Real.sqrt α * k_el) * k_z = (4 / Real.sqrt α) * (k_z / k_el) := by ring
    linarith
  refine ⟨hbound, ?_⟩
  intro δ hδ hratio t ht
  have hle := (hbound t ht).2
  have hlt : (4 / Real.sqrt α) * (k_z / k_el) < δ := by
    have hmul := mul_lt_mul_of_pos_left hratio (by positivity : (0 : ℝ) < 4 / Real.sqrt α)
    have hR : 4 / Real.sqrt α * (Real.sqrt α / 4 * δ) = δ := by field_simp [hsα.ne']; ring
    linarith
  have hz_lt : z t < δ := lt_of_le_of_lt hle hlt
  exact ⟨hz_lt, hΦ hz_lt⟩

/-- **Corollary C4e (Direct Gluing of `C1` + `C4c`: Simultaneous Latch `< ε` & Dimer `∈ (P_ss - ε, P_ss + ε]`)**:
    Closes the 3-line gluing corollary connecting `theorem_C1` (`z_{N,latch} < γ`) and
    `theorem_C4c` (`γ < ε` and dimer pinched in `(P_ss(α) - ε, P_ss(α) + ε]`):
    for any **fixed** cascade `(N ≥ 1, k_j > 0)`, finite dimer rates `(k_off1, ρ_on, ρ_off > 0)`,
    latch deactivation `k_deact > 0`, and **any** `ε > 0`, there exists `k_el* > 0` (independent of
    `Φ`, `k_off`, and `u₀`) such that for EVERY `0 < k_el < k_el*` and EVERY strictly increasing `Φ`:
    1. Every finite-`r` cascade-filtered latch trajectory obeys `∀ t ≥ 0, z_{N,latch}(t) < ε`
       and `Φ(z_{N,latch}(t)) < Φ(ε)`;
    2. Every finite-`k_off1` cascade-filtered cooperative dimer trajectory hits `> P_ss(α) - ε`
       at some `t_hit ≥ 0` and stays `≤ P_ss(α) + ε` globally (hence `Φ(P_ss - ε) < Φ(z_N(t_hit))`
       and `∀ t ≥ 0, Φ(z_N(t)) ≤ Φ(P_ss + ε)`);
    3. Whenever `ε ≤ P_ss(α) / 2`, every latch trajectory stays strictly below `Φ(z_{N,dimer}(t_hit))`. -/
theorem theorem_C4e_combined_latch_vs_dimer_slow_taper_separation
    {N : ℕ} (hN : 0 < N)
    (k_off1 ρ_on ρ_off k_deact : ℝ)
    (hoff1 : 0 < k_off1) (hron : 0 < ρ_on) (hroff : 0 < ρ_off) (hkd : 0 < k_deact)
    (k : Fin N → ℝ) (hk : ∀ j, 0 < k j)
    (ε : ℝ) (hε : 0 < ε) :
    let α := ρ_on / ρ_off
    ∃ k_el_star : ℝ, 0 < k_el_star ∧
      ∀ k_el : ℝ, 0 < k_el → k_el < k_el_star →
        ∀ (Φ : ℝ → ℝ), StrictMono Φ →
          -- (1) Every finite-r cascade-filtered latch is quenched globally below ε
          (∀ (k_off u0_L : ℝ), 0 < k_off → k_deact / k_el ≤ u0_L →
            ∀ (LB LA : ℝ → ℝ) (zL : Fin (N + 1) → ℝ → ℝ),
            (∀ t, 0 ≤ t → 0 ≤ LB t ∧ 0 ≤ LA t) →
            LB 0 = 1 → LA 0 = 0 → zL 0 = LA → (∀ j : Fin N, zL j.succ 0 = 0) →
            (∀ t, 0 ≤ t →
              HasDerivAt LB (-k_off * LB t + k_off * (u0_L * Real.exp (-k_el * t)) * LA t) t) →
            (∀ t, 0 ≤ t →
              HasDerivAt LA (k_off * LB t - (k_deact + k_off * (u0_L * Real.exp (-k_el * t))) * LA t) t) →
            (∀ j : Fin N, ∀ t, 0 ≤ t →
              HasDerivAt (zL j.succ) (k j * (zL j.castSucc t - zL j.succ t)) t) →
            ∀ t, 0 ≤ t → 0 ≤ zL (Fin.last N) t ∧ zL (Fin.last N) t < ε ∧
              Φ (zL (Fin.last N) t) < Φ ε) ∧
          -- (2) Every finite-k_off1 cascade-filtered cooperative dimer is pinched into (P_ss - ε, P_ss + ε]
          (∀ (u0_D : ℝ), 2 / Real.sqrt α ≤ u0_D →
            ∀ (D0 D1 D2 : ℝ → ℝ) (zD : Fin (N + 1) → ℝ → ℝ),
            (∀ t, 0 ≤ t → 0 ≤ D0 t ∧ 0 ≤ D1 t ∧ 0 ≤ D2 t) →
            (∀ t, 0 ≤ t → D0 t + D1 t + D2 t = 1) →
            D0 0 = dimerF0ss α u0_D →
            1 - D2 0 = dimerF1ss α u0_D →
            zD 0 = D1 →
            (∀ j : Fin N, 0 ≤ zD j.succ 0 ∧ zD j.succ 0 ≤ staticDimerPeak α) →
            (∀ t, 0 ≤ t →
              HasDerivAt D0 (-2 * k_off1 * (u0_D * Real.exp (-k_el * t)) * D0 t + k_off1 * D1 t) t) →
            (∀ t, 0 ≤ t →
              HasDerivAt D2 (ρ_on * k_off1 * (u0_D * Real.exp (-k_el * t)) * D1 t -
                2 * ρ_off * k_off1 * D2 t) t) →
            (∀ j : Fin N, ∀ t, 0 ≤ t →
              HasDerivAt (zD j.succ) (k j * (zD j.castSucc t - zD j.succ t)) t) →
            (∃ t_hit : ℝ, 0 ≤ t_hit ∧
              staticDimerPeak α - ε < zD (Fin.last N) t_hit ∧
              Φ (staticDimerPeak α - ε) < Φ (zD (Fin.last N) t_hit) ∧
              (ε ≤ staticDimerPeak α / 2 → Φ ε < Φ (zD (Fin.last N) t_hit))) ∧
            (∀ t, 0 ≤ t →
              zD (Fin.last N) t ≤ staticDimerPeak α + ε ∧
              Φ (zD (Fin.last N) t) ≤ Φ (staticDimerPeak α + ε))) := by
  intro α
  obtain ⟨k_el_star, hks_pos, hC4c⟩ :=
    theorem_C4c_exact_two_sided_slow_taper_convergence hN k_off1 ρ_on ρ_off k_deact
      hoff1 hron hroff hkd k hk ε hε
  refine ⟨k_el_star, hks_pos, ?_⟩
  intro k_el hkel hlt Φ hΦ
  have hstep := hC4c k_el hkel hlt
  refine ⟨?_, ?_⟩
  · -- (1) Glue theorem_C1 (zL < k_el / k_deact) with hstep.1 (k_el / k_deact < ε)
    intro k_off u0_L hoff hu0_sat LB LA zL hpos hLB0 hLA0 hz0 hz_init hdLB hdLA hdz t ht
    have hC1 := (theorem_C1_telescoping_ledger_and_latch_triple_ceiling Φ hΦ
      k_off k_deact k_el u0_L hoff hkd hkel hu0_sat k hk LB LA zL
      hpos hLB0 hLA0 hz0 hz_init hdLB hdLA hdz).2.2 t ht
    have hz_lt_γ : zL (Fin.last N) t < k_el / k_deact := lt_of_le_of_lt hC1.2.2.1 hC1.2.2.2.1
    have hz_lt_ε : zL (Fin.last N) t < ε := lt_trans hz_lt_γ hstep.1
    exact ⟨hC1.1, hz_lt_ε, hΦ hz_lt_ε⟩
  · -- (2) Direct forwarding of C4c dimer pinch + strict separation when ε ≤ P_ss / 2
    intro u0_D hu0_D D0 D1 D2 zD hD_nn hsum1 hD0_0 hD2_0 hz0 hz_init hdD0 hdD2 hdz
    have hD := hstep.2 u0_D hu0_D Φ hΦ D0 D1 D2 zD hD_nn hsum1 hD0_0 hD2_0 hz0 hz_init hdD0 hdD2 hdz
    obtain ⟨t_hit, ht_hit, hlo, hΦlo⟩ := hD.1
    refine ⟨⟨t_hit, ht_hit, hlo, hΦlo, fun hε2 => hΦ (by linarith only [hlo, hε2])⟩, hD.2⟩

end CascadeFilteredBounds

#print axioms CascadeFilteredBounds.theorem_C1a_arbitrary_protocol_ledger_and_pjak2_monotonicity
#print axioms CascadeFilteredBounds.theorem_C1_telescoping_ledger_and_latch_triple_ceiling
#print axioms CascadeFilteredBounds.theorem_C2_static_ceiling_survival_and_washout_converse_breakdown
#print axioms CascadeFilteredBounds.theorem_C2b_independent_dimer_unpinning_and_fast_excess_transmission
#print axioms CascadeFilteredBounds.theorem_C3_cascade_peak_time_symmetry_and_pairwise_lower_bound
#print axioms CascadeFilteredBounds.theorem_C4_cascade_invariant_slow_taper_separation
#print axioms CascadeFilteredBounds.theorem_C4b_explicit_slow_taper_threshold
#print axioms CascadeFilteredBounds.theorem_C4c_exact_two_sided_slow_taper_convergence
#print axioms CascadeFilteredBounds.theorem_C4d_quantifier_order_joint_scaling_quenches_dimer
#print axioms CascadeFilteredBounds.theorem_C4e_combined_latch_vs_dimer_slow_taper_separation

