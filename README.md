# Kinetic Control Bounds — Three 4-Page Working Notes & Lean 4.16.0 Formalizations

[![Verify Lean 4.16.0 Proofs & Numerical Audits](https://github.com/chlorogenic/kinetic-control-bounds/actions/workflows/verify_prl_trilogy.yml/badge.svg)](https://github.com/chlorogenic/kinetic-control-bounds/actions/workflows/verify_prl_trilogy.yml)

**Live GitHub Pages Portal & Interactive Parameter Explorer**: https://chlorogenic.github.io/kinetic-control-bounds/

Self-contained companion repository bundling **three unpublished 4-page working manuscripts** (formatted in two-column 4-page letter layout; not submitted or peer-reviewed), **40 Lean 4.16.0 formalized declarations** (34 named `theorem`s + 6 helper `lemma`s, no `sorryAx`, Lean's standard axioms `[propext, Classical.choice, Quot.sound]` only, zero Lean compiler warnings), **17 Python unit tests**, an interactive **3-tab parameter explorer**, and a **theorem dependency map**.

> **中文简介**：本仓库包含两篇配套的 4 页未投稿工作稿（及一篇稳态网络拓扑附录工作稿）与 40 条 Lean 4.16.0 形式化声明（无 `sorry`，仅用标准公理）。核心工作聚焦于时变药代浓度 $c(t)$ 下的细胞读出问题：在不拟合未知单调非线性读出 $\Phi$ 与下游多级级联速率的前提下，刻画协同二聚体洗脱反超的精确分界（$\alpha<1$）、非平衡开关在缓慢清除下的衰减上界（`K3e`），以及经过任意 $N$ 级低通级联后的有序慢撤药分离（`C4e`）与低带宽假阴性坍塌（`C4d`）；另附开放网络稳态有向顶点割与双汇相带（Note I）。在线主页、交互图与 PDF 入口见 https://chlorogenic.github.io/kinetic-control-bounds/ 。

> **Verification scope**: Lean 4.16.0 checks that the formalized matrix/ODE propositions follow deductively from their stated hypotheses; it does not validate biological truth or automatically certify prose-to-formal equivalence in the manuscripts. Numerical consistency and literature-table invariants are tested separately by the 17 Python unit tests and Node.js JS-vs-Python audit (not counted among the 40 Lean declarations).
>
> **Empirical caveats & open tests (kept explicit in the manuscripts)**:
> - **Note I (`B1`)**: The KRAS movable-cut causal audit explicitly flags caveat `B1` — effective cellular inactivation rates can differ from purified biochemical hydrolysis constants by 1–2 orders of magnitude.
> - **Note II (`undecided`)**: Four published datasets are scored boundary-by-boundary; the quantitative PLX8394 disruptor wall ($f \ge (1+K_A)/2$) is marked *undecided* because $K_A$ was not measured, and slow-taper quenching (`K3c`/`K3e`) remains an open test.
> - **Note III (`open`)**: Monotone `pJAK2` decay vs. delayed ~60 min `pSTAT` peak lies in the convolution fiber and rules out memoryless $Y = \Phi(A)$; same-compound, free-exposure-matched fast-vs-slow withdrawal tests (`C4e`) remain open.

---

## Quick Links

- **Live Portal (Bilingual EN / 中文)**: https://chlorogenic.github.io/kinetic-control-bounds/ ([`index.html`](index.html))
- **Interactive 3-Tab Parameter Explorer**: [Launch Online](https://chlorogenic.github.io/kinetic-control-bounds/interactive/prl_trilogy_parameter_explorer.html) | [`interactive/prl_trilogy_parameter_explorer.html`](interactive/prl_trilogy_parameter_explorer.html)
- **Interactive Theorem Dependency Map**: [Launch Online](https://chlorogenic.github.io/kinetic-control-bounds/interactive/trilogy_theorem_map.html) | [`interactive/trilogy_theorem_map.html`](interactive/trilogy_theorem_map.html)
- **Note I (`prl1_vertex_cuts/`) — Directed Vertex Cuts & Linear Subadditivity in Open-System Biological Control**
  - Working Draft (4 pp.): [`prl1_vertex_cuts/manuscript/main.pdf`](prl1_vertex_cuts/manuscript/main.pdf) | Supplemental Material (16 pp.): [`prl1_vertex_cuts/manuscript/supplemental.pdf`](prl1_vertex_cuts/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (10 theorems): [`lean/OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean)
- **Note II (`prl2_kinetic_bridge/`) — Nonautonomous Kinetic Bounds & Monotone-Invariant Mechanism Identifiability in Driven Biochemical Switches**
  - Working Draft (4 pp.): [`prl2_kinetic_bridge/manuscript/main.pdf`](prl2_kinetic_bridge/manuscript/main.pdf) | Supplemental Material (6 pp.): [`prl2_kinetic_bridge/manuscript/supplemental.pdf`](prl2_kinetic_bridge/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (14 theorems): [`lean/KineticMonotoneBridge.lean`](lean/KineticMonotoneBridge.lean)
- **Note III (`prl3_cascade_bounds/`) — Slow-Clearance Mechanism Separation Without Residence-Time Readout Across Arbitrary Linear Signaling Cascades**
  - Working Draft (4 pp.): [`prl3_cascade_bounds/manuscript/main.pdf`](prl3_cascade_bounds/manuscript/main.pdf) | Supplemental Material (7 pp.): [`prl3_cascade_bounds/manuscript/supplemental.pdf`](prl3_cascade_bounds/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (16 declarations = 6 helper lemmas + 10 theorems): [`lean/CascadeFilteredBounds.lean`](lean/CascadeFilteredBounds.lean)

---

## Formalized Declarations (40 Lean 4.16.0 Declarations)

### Note I · Steady-State Network Topology — Directed Vertex Cuts & Two-Sink Subadditivity ([`lean/OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean), 10 Theorems)

| # | Lean 4 Declaration | Formalized Mathematical Statement |
| :-: | :--- | :--- |
| 1 | `open_system_matrix_resolvent_wellposed` | $L^1$ coercivity, invertibility, and unique steady state of $\mathbf{M} = \gamma\mathbf{I} - \mathbf{W} + \operatorname{diag}(\mathbf{r})$ |
| 2 | `open_system_resolvent_exact_horizon` | Exact resolvent lower bound and monotonicity under diagonal clearance |
| 3 | `finite_time_horizon_flow_and_scale_monotonicity` | Finite-time flow monotonicity and rate-scale ordering |
| 4 | `two_axis_orthogonality_and_off_on_duality` | Two-axis orthogonality and OFF vs. ON state-dependent clearance cut duality ($\mathcal{H}^{\mathrm{ss}} = p_O/(1+\mathrm{Da})$) |
| 5 | `matrix_dark_channel_invariance_and_pathway_horizon` | Dark-channel invariance and pathway asymptotic lower bounds |
| 6 | `two_threshold_cell_fate_dichotomy_and_persister_trap` | Two-threshold fate dichotomy and residual-survival lower bound |
| 7 | `directed_vertex_cut_horizon_iff_and_bounds` | $\lim_{c\to\infty} A(c) = \mathcal{H}^\infty(S) = 0 \iff S$ forms a directed vertex cut separating $\operatorname{supp}\mathbf{b}\to\operatorname{supp}\mathbf{a}$ |
| 8 | `rank1_cut_drop_and_universal_submodularity` | Rank-1 Schur-complement reduction $\Delta_S(v) = h_v^{(S)}x_v^{(S)}/G_{vv}^{(S)}$, submodularity of clearance gain, and linear subadditivity $\Sigma_S(v_1,v_2) \le 0$ |
| 9 | `network_composition_feedback_and_sensitivity_laws` | Network composition, feedback, and exact sensitivity identities |
| 10 | `finite_rate_resolvent_dissipation_and_poisson_cme` | Finite-rate two-sink survival phase band $\max(0, u_1+u_2-1) \le u_{12} \le \min(u_1, u_2)$ and extension to the open chemical master equation |

### Note II · Nonautonomous Switch Identifiability — Monotone Readout Invariance ([`lean/KineticMonotoneBridge.lean`](lean/KineticMonotoneBridge.lean), 14 Theorems)

| Group | Lean 4 Declarations | Formalized Mathematical Statement |
| :--- | :--- | :--- |
| **K1** | `theorem_K1a`, `theorem_K1b`, `theorem_K1c` | Independent two-site dimers preserve the binomial manifold for any nonautonomous $c(t) \ge 0$, pinning $\max_t Y(t) \equiv \Phi(1/2)$ regardless of $k_{\mathrm{off}}$ or washout speed |
| **K2** | `theorem_K2a`, `theorem_K2b`, `theorem_K2c` | Cooperative dimer static peak $P_{\mathrm{ss}}(\alpha) = (1+\sqrt{\alpha})^{-1}$; drug washout exceeds the static peak **iff $\alpha < 1$** under any strictly increasing observation map $\Phi$; uniform off-rate scaling invariance |
| **K3** | `theorem_K3a`, `theorem_K3b`, `theorem_K3c`, `theorem_K3d`, `theorem_K3e` | Primed two-state nonequilibrium switch (kinetic latch): strict $k_{\mathrm{off}}$ monotonicity, Lyapunov re-binding upper bound, rapid-equilibrium upper bound $P_{\mathrm{QE}}(\nu) < \nu/e$, logarithmic-mean peak-time bracket $2/(k_{\mathrm{off}}+k_{\mathrm{deact}}) < t^* < (k_{\mathrm{off}}k_{\mathrm{deact}})^{-1/2}$, and finite-$r$ slow-clearance attenuation $L_A(t) \le \frac{\nu}{1 + \nu/\max(1,r)} < \nu$ |
| **K4** | `theorem_K4a`, `theorem_K4b`, `theorem_K4c` | Monomer–dimer disruption threshold $f_{\mathrm{dis}} \ge (1+K_A)/2$ abolishing paradoxical activation and preserving $\Phi$-invariant crossover doses $c_{\mathrm{cross}}$ |

### Note III · Finite-Bandwidth Low-Pass Cascades — Ordered $k_{\mathrm{el}} \to 0^+$ Separation & Limit-Order Sharpness ([`lean/CascadeFilteredBounds.lean`](lean/CascadeFilteredBounds.lean), 16 Declarations)

| Group | Lean 4 Declarations | Formalized Mathematical Statement |
| :--- | :--- | :--- |
| **Cascade Core** | `filter_Linf_contraction`, `filter_nonneg_on`, `filter_dwell_lower_bound`, `cascade_Linf_contraction`, `cascade_nonneg_on`, `cascade_dwell_lower_bound` | Inductive $L^\infty$-contraction ($A \le M \Rightarrow z_N \le M$), positivity preservation, and explicit $N$-stage dwell-window lower bounds |
| **C1a–C1** | `theorem_C1a`, `theorem_C1` | Protocol-independent latch telescoping conservation ledger, monotone $\mathrm{pJAK2} = L_B + L_A$ decay, and filtered latch triple upper bound $\min(\min_j k_j/k_{\mathrm{deact}}, P_{\mathrm{inst}}(r), C(r,\gamma)) < \gamma$ |
| **C2–C2b** | `theorem_C2`, `theorem_C2b` | Survival of independent & $\alpha \ge 1$ static upper bounds vs. dynamic unpinning ($\alpha = 1$) and two-sided $\alpha < 1$ washout-excess split under linear filtering |
| **C3** | `theorem_C3` | Exact $c \equiv 0$ 3-pole washout certification, pointwise $k_{\mathrm{off}} \leftrightarrow k_z$ symmetry in the convolution fiber (erasing washout $k_{\mathrm{off}}$ inversion), and strict delay $t_z^* > \max t_{\mathrm{Bat}}$ |
| **C4–C4e** | `theorem_C4`, `theorem_C4b`, `theorem_C4c`, `theorem_C4d`, `theorem_C4e` | Ordered limit (fix $(N, k_j)$ first, then $k_{\mathrm{el}} \to 0^+$) brackets cooperative dimers two-sidedly in $(P_{\mathrm{ss}}(\alpha)-\varepsilon, P_{\mathrm{ss}}(\alpha)+\varepsilon]$ and combines with latch attenuation for $\Phi$-invariant separation (`C4e`); reversed limit order $k_z/k_{\mathrm{el}} \to 0$ suppresses dimers beneath $(4/\sqrt{\alpha})(k_z/k_{\mathrm{el}}) \to 0$ (`C4d`) |

---

## Model Invocation & Citation

Install the lightweight Python facade (`kinetic_bounds.py`, ~48 KB wheel, depends only on `numpy` and `scipy`) directly from GitHub:

```bash
pip install "git+https://github.com/chlorogenic/kinetic-control-bounds.git"
```

Minimal example evaluating exact analytical bounds and $N$-stage filtered ODE trajectories under decaying pharmacokinetic exposure $c(t) = c_0 e^{-k_{\mathrm{el}} t}$:

```python
import numpy as np
import kinetic_bounds as kb

p_ss   = kb.static_dimer_peak(alpha=0.25)
cap    = kb.latch_triple_ceiling(k_off=2.0, k_deact=1.0, k_el=0.03, k_rates=[0.4, 0.4])
k_star = kb.explicit_slow_taper_threshold(
    k_off1=2.0, rho_on=1.0, rho_off=4.0, k_deact=1.0, k_rates=[0.4, 0.4]
)
dimer = kb.solve_filtered_dimer_ode(
    k_off1=2.0, rho_on=1.0, rho_off=4.0, k_el=0.02, k_rates=[0.4, 0.4]
)
latch = kb.solve_filtered_latch_ode(
    k_off=2.0, k_deact=1.0, k_el=0.02, k_rates=[0.4, 0.4]
)
print(f"P_ss={p_ss:.3f}, dimer_peak={np.max(dimer['z'][-1]):.3f}, "
      f"latch_peak={np.max(latch['z'][-1]):.3f} <= cap={cap:.3f}, k_el*={k_star:.4f}")
```

**Citation** (see also [`CITATION.cff`](CITATION.cff)):

```bibtex
@misc{kinetic_control_bounds_2026,
  author       = {chlorogenic},
  title        = {Kinetic Control Bounds: Nonautonomous Switch Identifiability Under Unknown Monotone Readouts and Linear Signaling Cascades},
  year         = {2026},
  howpublished = {Working manuscripts, Lean 4.16.0 formalization, and Python code repository},
  url          = {https://github.com/chlorogenic/kinetic-control-bounds}
}
```

---

## Reproducible Local & CI Checks

Run Lean 4.16.0 type-checking and standard-axiom whitelist auditing (0 `sorry`, 0 Lean compiler warnings), all 17 Python unit tests (8 for Note II + 9 for Note III), and the Node.js JS-vs-Python numerical audit:

```bash
make verify
```

---

## Acknowledgments & AI Assistance Disclosure / 致谢与 AI 辅助说明

- **Gemini**: Assisted with theoretical structuring, Lean 4.16.0 formalization, automated numerical & CI checks, and interactive visualizations.
- **Grok**: Assisted with adversarial stress-testing, counterexample construction (including limit-order sharpness `C4d` and convolution-fiber limits), and critique of theorem splits.
- **Responsibility**: The author takes full responsibility for all mathematical statements, formalizations, and manuscript content.
- **中文说明**：感谢 **Gemini** 协助理论结构梳理、Lean 4.16.0 形式化代码编写、数值与 CI 脚本测试及交互可视化实现，感谢 **Grok** 协助反例构造、极限次序尖锐性检验与命题拆解审视。所有数学命题、形式化表述与文稿内容均由作者最终核定并承担全部责任。

---

## Repository Layout

```text
kinetic-control-bounds/
├── index.html                                     # Academic GitHub Pages companion page
├── kinetic_bounds.py & pyproject.toml             # Installable Python API facade (numpy + scipy)
├── CITATION.cff                                   # Machine-readable citation metadata
├── Makefile                                       # One-command Lean + 17 Python + JS audit
├── .github/workflows/verify_prl_trilogy.yml       # CI workflow (Lean 4.16.0 + Python + Node)
├── lean/
│   ├── lean-toolchain                             # leanprover/lean4:v4.16.0
│   ├── lakefile.lean & lake-manifest.json         # Pinned Mathlib v4.16.0
│   ├── OpenSystemKineticHorizon.lean              # Steady-state appendix note (10 theorems)
│   ├── KineticMonotoneBridge.lean                 # Primary draft (14 theorems)
│   └── CascadeFilteredBounds.lean                 # Cascade extension (16 decls: 6 lemmas + 10 theorems)
├── prl1_vertex_cuts/                              # Steady-state 4p draft + 16p SM + figures + audits
├── prl2_kinetic_bridge/                           # Primary 4p draft + 6p SM + data + 8 tests
├── prl3_cascade_bounds/                           # Cascade 4p draft + 7p SM + figures + 9 tests
└── interactive/
    ├── prl_trilogy_parameter_explorer.html        # Unified 3-tab parameter simulator
    ├── trilogy_theorem_map.html                   # Interactive 40-declaration dependency map
    ├── prl1_prl2_parameter_explorer.html          # Redirect preserving earlier URL
    └── audit_explorer_math.py                     # Automated Node.js + Python + SciPy check
```
