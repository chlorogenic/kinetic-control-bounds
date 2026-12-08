# Kinetic Control Bounds — Machine-Checked PRL Trilogy (#1 · #2 · #3)

[![Verify PRL #1, #2 & #3 (Lean 4.16.0 + Tests)](https://github.com/chlorogenic/kinetic-control-bounds/actions/workflows/verify_prl_trilogy.yml/badge.svg)](https://github.com/chlorogenic/kinetic-control-bounds/actions/workflows/verify_prl_trilogy.yml)

**Live GitHub Pages Portal & Interactive Simulators**: https://chlorogenic.github.io/kinetic-control-bounds/

Clean, self-contained companion repository bundling **three 4-page APS PRL manuscripts**, **40 machine-checked Lean 4.16.0 declarations** (34 top-level theorems + 6 foundational cascade lemmas; **0 `sorry`**, **0 warnings**, standard axioms `[propext, Classical.choice, Quot.sound]` only), **17 reproducible Python ODE & empirical audit tests**, an interactive **3-tab parameter explorer**, and an interactive **trilogy theorem map**.

> **中文简介**：本仓库完整收录三篇自洽理论物理短文（PRL #1 / #2 / #3）及全部 40 条 Lean 4.16.0 机器证明，刻画开放生化网络在未知单调非线性传感器 $\Phi$ 与任意 $N$ 级低通滤波级联下的精确控制边界——涵盖静态有向顶点割与双汇相带（PRL #1）、非自治开关 $\Phi$-不变二分法与有限 $r$ 淬灭界 `K3e`（PRL #2），以及有限带宽级联下有序 $k_{\mathrm{el}}\to 0^+$ 双边夹逼 `C4e` 与量词反序坍塌 `C4d`（PRL #3）。欢迎直接访问 [在线展示页与交互参数模拟器](https://chlorogenic.github.io/kinetic-control-bounds/)。

---

## Quick Links

- **Live Portal (Bilingual EN / 中文)**: https://chlorogenic.github.io/kinetic-control-bounds/ ([`index.html`](index.html))
- **Interactive 3-Tab Parameter Explorer (PRL #1 · #2 · #3)**: [Launch Online](https://chlorogenic.github.io/kinetic-control-bounds/interactive/prl_trilogy_parameter_explorer.html) | [`interactive/prl_trilogy_parameter_explorer.html`](interactive/prl_trilogy_parameter_explorer.html)
- **Interactive Trilogy Theorem Map (40 Lean Decls)**: [Launch Online](https://chlorogenic.github.io/kinetic-control-bounds/interactive/trilogy_theorem_map.html) | [`interactive/trilogy_theorem_map.html`](interactive/trilogy_theorem_map.html)
- **PRL #1 — Directed Vertex Cuts & Linear Subadditivity in Open-System Biological Control**
  - Main Letter (4 pp.): [`prl1_vertex_cuts/manuscript/main.pdf`](prl1_vertex_cuts/manuscript/main.pdf) | Supplemental Material (16 pp.): [`prl1_vertex_cuts/manuscript/supplemental.pdf`](prl1_vertex_cuts/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (10 theorems): [`lean/OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean)
- **PRL #2 — Nonautonomous Kinetic Bounds & Monotone-Invariant Mechanism Identifiability in Driven Biochemical Switches**
  - Main Letter (4 pp.): [`prl2_kinetic_bridge/manuscript/main.pdf`](prl2_kinetic_bridge/manuscript/main.pdf) | Supplemental Material (6 pp.): [`prl2_kinetic_bridge/manuscript/supplemental.pdf`](prl2_kinetic_bridge/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (14 theorems): [`lean/KineticMonotoneBridge.lean`](lean/KineticMonotoneBridge.lean)
- **PRL #3 — Slow-Clearance Mechanism Separation Without Residence-Time Readout Across Arbitrary Linear Signaling Cascades**
  - Main Letter (4 pp.): [`prl3_cascade_bounds/manuscript/main.pdf`](prl3_cascade_bounds/manuscript/main.pdf) | Supplemental Material (7 pp.): [`prl3_cascade_bounds/manuscript/supplemental.pdf`](prl3_cascade_bounds/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (16 declarations = 6 cascade lemmas + 10 theorems): [`lean/CascadeFilteredBounds.lean`](lean/CascadeFilteredBounds.lean)

---

## What Is Proved (40 Machine-Checked Lean 4.16.0 Declarations)

### Part 1 · Static Axis — Directed Vertex Cuts & Two-Sink Subadditivity ([`lean/OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean), 10 Theorems)

| # | Lean 4 Declaration | Core Mathematical Statement |
| :-: | :--- | :--- |
| 1 | `open_system_matrix_resolvent_wellposed` | $L^1$ coercivity, invertibility, and unique steady state of $\mathbf{M} = \gamma\mathbf{I} - \mathbf{W} + \operatorname{diag}(\mathbf{r})$ |
| 2 | `open_system_resolvent_exact_horizon` | Exact resolvent floor and monotonicity under diagonal clearance |
| 3 | `finite_time_horizon_flow_and_scale_monotonicity` | Finite-time flow monotonicity and rate-scale ordering |
| 4 | `two_axis_orthogonality_and_off_on_duality` | Two-axis orthogonality and OFF vs. ON movable-cut duality ($\mathcal{H}^{\mathrm{ss}} = p_O/(1+\mathrm{Da})$) |
| 5 | `matrix_dark_channel_invariance_and_pathway_horizon` | Dark-channel invariance and pathway horizon bounds |
| 6 | `two_threshold_cell_fate_dichotomy_and_persister_trap` | Two-threshold fate dichotomy and persister-floor trap |
| 7 | `directed_vertex_cut_horizon_iff_and_bounds` | $\lim_{c\to\infty} A(c) = \mathcal{H}^\infty(S) = 0 \iff S$ cuts all $\operatorname{supp}\mathbf{b}\to\operatorname{supp}\mathbf{a}$ directed walks |
| 8 | `rank1_cut_drop_and_universal_submodularity` | Rank-1 Schur drop $\Delta_S(v) = h_v^{(S)}x_v^{(S)}/G_{vv}^{(S)}$ and universal linear submodularity $\Sigma_S(v_1,v_2) \le 0$ |
| 9 | `network_composition_feedback_and_sensitivity_laws` | Network composition, feedback, and exact sensitivity identities |
| 10 | `finite_rate_resolvent_dissipation_and_poisson_cme` | Finite-rate two-sink phase band $\max(0, u_1+u_2-1) \le u_{12} \le \min(u_1, u_2)$ and open-CME product-Poisson lift |

### Part 2 · Dynamic Five-Condition Corner — $\Phi$-Invariant Switch Identifiability ([`lean/KineticMonotoneBridge.lean`](lean/KineticMonotoneBridge.lean), 14 Theorems)

| Group | Lean 4 Declarations | Core Mathematical Statement |
| :--- | :--- | :--- |
| **K1** | `theorem_K1a`, `theorem_K1b`, `theorem_K1c` | Independent two-site dimers remain on the binomial manifold for any nonautonomous $c(t) \ge 0$, pinning $\max_t Y(t) \equiv \Phi(1/2)$ regardless of $k_{\mathrm{off}}$ or washout speed |
| **K2** | `theorem_K2a`, `theorem_K2b`, `theorem_K2c` | Cooperative dimer static peak $P_{\mathrm{ss}}(\alpha) = (1+\sqrt{\alpha})^{-1}$; washout exceeds static peak **iff $\alpha < 1$** for any strictly increasing $\Phi$; uniform off-rate scaling invariance |
| **K3** | `theorem_K3a`, `theorem_K3b`, `theorem_K3c`, `theorem_K3d`, `theorem_K3e` | Primed nonequilibrium latch: strict $k_{\mathrm{off}}$ monotonicity, Lyapunov re-binding ceiling, rapid-equilibrium ceiling $P_{\mathrm{QE}}(\nu) < \nu/e$, logarithmic-mean peak-time bracket $2/(k_{\mathrm{off}}+k_{\mathrm{deact}}) < t^* < (k_{\mathrm{off}}k_{\mathrm{deact}})^{-1/2}$, and universal finite-$r$ slow-taper quenching $L_A(t) \le \frac{\nu}{1 + \nu/\max(1,r)} < \nu$ |
| **K4** | `theorem_K4a`, `theorem_K4b`, `theorem_K4c` | Monomer–dimer disruptor wall $f_{\mathrm{dis}} \ge (1+K_A)/2$ abolishing paradoxical activation and preserving $\Phi$-invariant crossover doses $c_{\mathrm{cross}}$ |

### Part 3 · Finite-Bandwidth Low-Pass Cascades — Ordered $k_{\mathrm{el}} \to 0^+$ Separation & Quantifier Sharpness ([`lean/CascadeFilteredBounds.lean`](lean/CascadeFilteredBounds.lean), 16 Declarations)

| Group | Lean 4 Declarations | Core Mathematical Statement |
| :--- | :--- | :--- |
| **Cascade Core** | `filter_Linf_contraction`, `filter_nonneg_on`, `filter_dwell_lower_bound`, `cascade_Linf_contraction`, `cascade_nonneg_on`, `cascade_dwell_lower_bound` | Inductive $L^\infty$-contraction ($A \le M \Rightarrow z_N \le M$), positivity preservation, and explicit $N$-stage dwell-window lower bounds |
| **C1a–C1** | `theorem_C1a`, `theorem_C1` | Protocol-independent latch telescoping conservation ledger, monotone $\mathrm{pJAK2} = L_B + L_A$ decay, and filtered latch triple ceiling $\min(\min_j k_j/k_{\mathrm{deact}}, P_{\mathrm{inst}}(r), C(r,\gamma)) < \gamma$ |
| **C2–C2b** | `theorem_C2`, `theorem_C2b` | Survival of independent & $\alpha \ge 1$ static ceilings vs. dynamic unpinning ($\alpha = 1$) and two-sided $\alpha < 1$ washout-excess split under linear filtering |
| **C3** | `theorem_C3` | Exact $c \equiv 0$ 3-pole washout certification, pointwise $k_{\mathrm{off}} \leftrightarrow k_z$ symmetry (erasing washout $k_{\mathrm{off}}$ inversion), and strict delay $t_z^* > \max t_{\mathrm{Bat}}$ explaining JAK2 $\mathrm{pJAK2}\downarrow \to \mathrm{pSTAT}$ 60 min peak |
| **C4–C4e** | `theorem_C4`, `theorem_C4b`, `theorem_C4c`, `theorem_C4d`, `theorem_C4e` | Ordered limit (fix $(N, k_j)$ first, then $k_{\mathrm{el}} \to 0^+$) pinches cooperative dimers two-sidedly into $(P_{\mathrm{ss}}(\alpha)-\varepsilon, P_{\mathrm{ss}}(\alpha)+\varepsilon]$ and glues with latch quenching for $\Phi$-invariant separation (`C4e`); reversed order $k_z/k_{\mathrm{el}} \to 0$ collapses dimers beneath $(4/\sqrt{\alpha})(k_z/k_{\mathrm{el}}) \to 0$ (`C4d`) |

---

## Reproducible Verification

Verify all **40 Lean 4.16.0 declarations** (standard-axiom whitelist, 0 `sorry`, 0 warnings), all **17 Python unit tests** (8 PRL #2 + 9 PRL #3), and the **Node.js interactive HTML math & ODE audit** (`< 1e-12` closed-form + SciPy Radau check):

```bash
make verify
```

---

## Acknowledgments / 致谢

- **Gemini**: Gratefully acknowledged for sustained collaboration across the theoretical framing, all 40 machine-checked Lean 4.16.0 formal proofs, automated numerical & CI auditing, and interactive visualization engineering.
- **Grok**: Gratefully acknowledged for incisive adversarial stress-testing, counterexample discovery (including quantifier-order sharpness `C4d` and waveform-fiber limits), and crisp theorem-splitting critique.
- **致谢（中文）**：衷心感谢 **Gemini** 在整体理论架构推进、40 条 Lean 4.16.0 形式化证明工程、自动化审计与交互可视化中的持续协助，以及 **Grok** 在反例试错、边界尖锐性审视与核心定理拆分上的敏锐洞察。

---

## Repository Layout

```text
kinetic-control-bounds/
├── index.html                                     # Bilingual EN/中文 GitHub Pages landing page
├── Makefile                                       # One-command 40-decl Lean + 17 Python + JS audit
├── .github/workflows/verify_prl_trilogy.yml       # CI workflow (Lean 4.16.0 + Python + Node)
├── lean/
│   ├── lean-toolchain                             # leanprover/lean4:v4.16.0
│   ├── lakefile.lean & lake-manifest.json         # Pinned Mathlib v4.16.0
│   ├── OpenSystemKineticHorizon.lean              # PRL #1 (10 theorems)
│   ├── KineticMonotoneBridge.lean                 # PRL #2 (14 theorems)
│   └── CascadeFilteredBounds.lean                 # PRL #3 (16 decls: 6 lemmas + 10 theorems)
├── prl1_vertex_cuts/                              # PRL #1 4p Letter + 16p SM + figures + audits
├── prl2_kinetic_bridge/                           # PRL #2 4p Letter + 6p SM + data + 8 tests
├── prl3_cascade_bounds/                           # PRL #3 4p Letter + 7p SM + figures + 9 tests
└── interactive/
    ├── prl_trilogy_parameter_explorer.html        # Unified 3-tab PRL #1/#2/#3 parameter simulator
    ├── trilogy_theorem_map.html                   # Interactive 40-declaration theorem dependency map
    ├── prl1_prl2_parameter_explorer.html          # Seamless redirect preserving earlier shared links
    └── audit_explorer_math.py                     # Automated Node.js + Python + SciPy exactness check
```
