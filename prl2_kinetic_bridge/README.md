# Direction 1 × Direction 2 Bridge: Nonautonomous Kinetic Bounds & $\Phi$-Invariant Mechanism Identifiability

Machine-checked **Lean 4 (v4.16.0 + Mathlib)** formalization, stiff ODE verification, and strictly honest theorem-by-theorem experimental audit answering:

> **Core Question**: When observing *only* a single unknown strictly increasing nonlinear readout $Y(t) = \Phi(A(t))$ (e.g., `p-ERK` or `p-STAT5`) along a decaying pharmacokinetic (PK) or washout trajectory $c(t) \downarrow 0$, when **can** (and when **cannot**) we separate independent two-site dimers, reversible cooperative dimers, equilibrium interface disruptors, and nonequilibrium kinetic latches?

---

## 1. Machine-Checked Lean 4 Theorem Suite ([`../lean/KineticMonotoneBridge.lean`](../lean/KineticMonotoneBridge.lean))

14 machine-checked theorems (**0 errors, 0 warnings, 0 `sorry`, standard axioms `[propext, Classical.choice, Quot.sound]` only**):

| Section | Theorem | Key Mathematical Result (100% $\Phi$-Invariant) |
|---|---|---|
| **K1** | `theorem_K1a_symmetric_dimer_nonautonomous_binomial_invariance` | Binomial manifold $((1-p)^2, 2p(1-p), p^2)$ is an exact invariant solution of the 3-state nonautonomous master equation for **arbitrary** $c(t) \ge 0$, with $D_1(t) \le 1/2$. |
| **K1** | `theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling` | For any continuous $p(t)$ crossing $1/2$ and any strictly increasing $\Phi$, $\max_t Y(t) \equiv \max_c Y_{\mathrm{ss}}(c) \equiv \Phi(1/2)$ (zero dynamic excess, zero $k_{\mathrm{off}}$ or $k_{\mathrm{el}}$ dependence). |
| **K1** | `theorem_K1c_symmetric_dimer_falsification_criterion` | Strictly distinct peak heights across two drugs or washout speeds on the *same* readout falsify independent dimerization without knowing $\Phi$. |
| **K2** | `theorem_K2a_cooperative_dimer_exact_static_and_washout_peaks` | Certifies exact static peak $P_{\mathrm{ss}}(\alpha) = (1+\sqrt{\alpha})^{-1}$ and exact instantaneous-washout ($c \equiv 0$) peak $P_{\mathrm{wash}}(r) = r^{1/(1-r)}$ ($r = 2 k_{\mathrm{off},2}/k_{\mathrm{off},1}$). |
| **K2** | `theorem_K2b_cooperative_dimer_washout_vs_static_exact_dichotomy` | **Diagnostic negative result** (proved via strict convexity of $h(u) = (2u^2-1)\ln(1+1/u)-\ln(2u^2)$): under pure off-rate cooperativity ($\rho_{\mathrm{on}}=1, r=2/\alpha$), $\Phi(P_{\mathrm{wash}}) > \Phi(P_{\mathrm{ss}}) \iff \alpha < 1$, $= \iff \alpha = 1$, $< \iff \alpha > 1$. Hence $Y_{\mathrm{wash}} > Y_{\mathrm{ss}}$ *alone* does **not** prove a nonequilibrium latch. |
| **K2** | `theorem_K2c_cooperative_dimer_absolute_koff_scale_invariance` | Under $c \equiv 0$, rescaling $(k_{\mathrm{off},1}, k_{\mathrm{off},2}) \mapsto \lambda(k_{\mathrm{off},1}, k_{\mathrm{off},2})$ merely rescales time $t \mapsto t/\lambda$, keeping $\Phi(P_{\mathrm{wash}})$ strictly flat. |
| **K3** | `theorem_K3a_latch_koff_strict_monotonicity_phi_invariant` | Under instantaneous washout, $P_{\mathrm{inst}}(r) = P_{\mathrm{wash}}(r)$ is strictly increasing in $r = k_{\mathrm{off}}/k_{\mathrm{deact}}$ on $(0, \infty)$; faster $k_{\mathrm{off}}$ at fixed $k_{\mathrm{deact}}$ strictly raises $\Phi(\max_t L_A)$. |
| **K3** | `theorem_K3b_universal_rebinding_barrier_and_preincubation_law` | Exact Lyapunov barrier $\frac{d}{dt}[e^{k_{\mathrm{deact}} t}(L_A - g_r(L_B))] \le 0$ proves $L_A(t) \le g_r(L_B(t)) \le P_{\mathrm{inst}}(r)$ for **arbitrary** $c(t) \ge 0$ (re-binding can never lift the peak above instantaneous washout); plus strict $\tau_{\mathrm{inc}}$ pre-incubation monotonicity. |
| **K3** | `theorem_K3c_rapid_equilibrium_PK_taper_ceiling_and_quenching` | Under exponential clearance $u(t) = u_0 e^{-k_{\mathrm{el}} t}$ ($\gamma = k_{\mathrm{el}}/k_{\mathrm{deact}}$), the rapid-equilibrium limit ($k_{\mathrm{off}}, k_{\mathrm{on}} \to \infty$ at **fixed $K_d$**) yields peak $(1 + u_0^{-1})^{1/\gamma} P_{\mathrm{QE}}(\gamma)$ with $P_{\mathrm{QE}}(\gamma) = \gamma(1+\gamma)^{-(1+1/\gamma)} < \gamma/e \to 0$; plus finite-$k_{\mathrm{off}}$ bound $L_A(t) \le (L_B+L_A)/(1+u(t))$. |
| **K3** | `theorem_K3d_latch_washout_peak_time_and_monotonicity` | Under a single-channel memoryless readout $\Phi(A(t))$, instantaneous-washout peak time $t^* = \frac{\ln(k_{\mathrm{off}}/k_{\mathrm{deact}})}{k_{\mathrm{off}} - k_{\mathrm{deact}}}$ obeys $\frac{2}{k_{\mathrm{off}}+k_{\mathrm{deact}}} < t^* < \frac{1}{\sqrt{k_{\mathrm{off}}k_{\mathrm{deact}}}}$ and shifts strictly earlier as $\Phi(P_{\mathrm{inst}})$ rises. |
| **K3** | `theorem_K3e_finite_r_universal_slow_taper_quenching` | **Proved finite-$r$ slow-taper upper bound (zero QE approximation)**: via 2D Kamke cooperative comparison, for **every** finite $r > 0, \gamma > 0$ and $u_0 \ge 1/\gamma$, $L_A(t) \le \frac{\gamma}{1 + \gamma/\max(1,r)} < \gamma \to 0$ as $\gamma \to 0$ (a non-tight upper bound approaching $\gamma$ at large $r$, looser than $P_{\mathrm{QE}}(\gamma) < \gamma/e$; quenching follows because both vanish linearly as $\gamma \to 0$). Together with `K3c`, co-scaling $(k_{\mathrm{off}}, k_{\mathrm{on}})$ up at fixed $K_d$ hugs equilibrium and does **not** automatically amplify declining-PK peaks (for $\alpha < 1$ dimers it even *lowers* peaks from $P_{\mathrm{wash}}(2/\alpha)$ down to $P_{\mathrm{ss}}(\alpha)$). |
| **K4** | `theorem_K4a_dimer_disruptor_global_no_paradox` | Equilibrium wall: in the autoinhibited monomer–dimer model, $f \ge (1 + K_A)/2 \implies \Phi(A(x)) < \Phi(A(0))$ for all $x, g > 0$. |
| **K4** | `theorem_K4b_dimer_disruptor_reservoir_collapse_vs_inducer` | Universal bound $D_2(x) < R_{\mathrm{tot}}^2 / (f g K_{\mathrm{dim}})$ collapses trapped dimer reservoir as $f \to \infty$ (suppressing washout spikes even at fast $k_{\mathrm{off}}$). |
| **K4** | `theorem_K4c_PA_range_phi_invariance_and_5class_identifiability` | Certifies 100% $\Phi$-invariance of peak dose $c^*$ and baseline crossover dose $c_{\mathrm{cross}}$ (while saturating $\Phi$ compresses fold-change) and strict injectivity of the 4-bit $\Phi$-invariant signature across all 5 classes. |

---

## 2. Theorem-by-Theorem Empirical Audit: Falsifications, Cascade Breakdown & Undecided Tests

Every dataset is audited strictly from open-access raw tables and author-reported observables (zero blot digitization; zero cross-trial Spearman/cSCC confounds; zero arbitrary parameter-picked ODE ratios presented as explanations; full `CC-BY-ND 4.0` compliance):

| Dataset | Primary Sources | Laws Tested | Verdict | Strictly Established vs Open / Undecided |
|---|---|---|---|---|
| **1. SK-MEL-2 9-RAFi Dual Readout** | `Karoulia 2016 Cancer Cell 30:485`; `Mendiratta & Stites 2023 eLife PMC10627510` | `K1`, `K4c` | **Falsifies `K1`; Shows `K4c`** | Same-assay static peaks span `1.26×–11.17×` (`pMEK/MEK`) and `1.03×–2.67×` (`pERK/MEK`), strictly falsifying the shared independent-dimer null (that all nine curves follow independent dimerization crossing half-occupancy — not dimerization itself) without knowing $\Phi$. `GDC-0879` compresses `4.19×` downstream while $c_{\mathrm{cross}}$ stays matched (`AZ` `0.42` vs `0.46`, `LY` `0.25` vs `0.33`, `SB` `1.19` vs `1.28 μM`), and `3/9` published static-only ODE fits invert known mechanisms (`AZ`, `LY`, `PB`). Static only: does not separate `K2` vs `K3`. |
| **2. PLX8394 BRAF vs CRAF Interface** | `Yao 2019 Nat. Commun. PMC6404779` | `K4a`, `K4b` | **Qualitative Support; Wall Undecided** | Disrupts BRAF dimers within `15 min` (`IC50 100–300 nM`) with zero paradox, spares CRAF homodimers (`IC50 > 10 μM`, paradox returns), and regains suppression with `CRAF Y340D/Y341D`. Because $K_A$ was not measured, `IC50` does **not** numerically verify $f \ge (1+K_A)/2$; quantitative wall stays **undecided**. |
| **3. ELV-3111 vs Naporafenib In Vivo** | `Desaunay et al. 2026 bioRxiv 10.64898/2026.10.05.756774` | `K2c`, `K3c`/`K3e` | **Class Comparison (Undecided); Open Taper Test** | Type 1 `ELV-3111` (`3 mg/kg`, $>10\times$ faster $k_{\mathrm{off}}$) triggers `~3×` lung / `~2×` kidney RAS(WT) rebound during PK decline vs Type 2 `Naporafenib` (`25 mg/kg`), despite matched RAS–BRAF/CRAF-pS338 priming; `RAS-less` KO and `R509H`/`R401H` abolish rebound. However, `3` vs `25 mg/kg` matched plasma **half-life** (not free exposure $c_{\mathrm{free}}(t)/K_d$) and compares two inhibitor classes rather than an isolated $k_{\mathrm{off}}$ perturbation. **Open prediction (`K3c`/`K3e`)**: slowly tapering `ELV-3111` clearance quenches normal-tissue rebound to baseline. |
| **4. JAK2 Ruxolitinib vs CHZ868** | `Tvorogov 2018 Sci. Adv. PMC6261652`; `Gurevic 2025 PLoS One PMC12169581`; `Tefferi 2011`; `Meyer 2015` | `K1`, `K3c`/`K3e`, `K3d` | **Falsifies `K1`; Breaks `K3d` Premise; `K3c` Undecided** | Same-readout `pSTAT5` washout surge above vehicle after static suppression strictly falsifies `K1`; ruxolitinib shields `pJAK2` Tyr1007/1008 (`20 h` vs `2 h` basal) whereas Type II `CHZ868` gives zero rebound. Crucially, `pJAK2` decays monotonically from $t=0$ while downstream `pSTAT1/2/3/5` peaks near `60 min` — multi-step cascade dynamics **break single-channel memoryless $\Phi$**, explicitly forbidding `K3d` residence-time inversion from `pSTAT`. Clinical tapering qualitatively mitigates withdrawal flares, but quantitative `K3c`/`K3e` peak ratios remain **undecided**. |

---

## 3. APS PRL Manuscript & Reproducibility

- **Main Letter (4 pp.)**: [`manuscript/main.pdf`](manuscript/main.pdf) ([`manuscript/main.tex`](manuscript/main.tex)) — 24/24 verified references in strict visual order, 0 warnings/overfulls
- **Supplemental Material (6 pp.)**: [`manuscript/supplemental.pdf`](manuscript/supplemental.pdf) ([`manuscript/supplemental.tex`](manuscript/supplemental.tex)) — complete `K3e` Kamke proof and honest audit tables
- **Machine-Checked Lean 4.16.0 Proofs (14 theorems)**: [`../lean/KineticMonotoneBridge.lean`](../lean/KineticMonotoneBridge.lean)
- **Interactive Parameter Explorer (Tab 2)**: [`../interactive/prl1_prl2_parameter_explorer.html`](../interactive/prl1_prl2_parameter_explorer.html)

From the repository root:

```bash
# 1. Verify all 24 Lean 4.16.0 theorems (10 PRL #1 + 14 PRL #2, 0 sorry, standard axioms only)
make lean

# 2. Run PRL #2 unit tests (K1a-K4c analytical laws, stiff ODEs, 4-cohort empirical invariants)
make test-python

# 3. Audit interactive HTML parameter explorer math against kinetic_bridge_core.py
make test-explorer
```

Archived data & vector figures:
- `manuscript/figures/fig{1,2,3}_*.{pdf,svg}`
- `data/published_washout_cohorts.tsv` & `results/real_washout_timeseries_audit.tsv`
- `results/{kinetic_bridge_4panel.{png,svg}, karoulia_dual_readout_audit.tsv, rebinding_phase_grid.tsv, braf_5class_falsification_matrix.tsv}`
