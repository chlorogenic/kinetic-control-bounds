# Kinetic Control Bounds (PRL #1 & PRL #2)

[![Verify PRL #1 & PRL #2 (Lean 4.16.0 + Tests)](https://github.com/chlorogenic/kinetic-control-bounds/actions/workflows/verify_prl1_prl2.yml/badge.svg)](https://github.com/chlorogenic/kinetic-control-bounds/actions/workflows/verify_prl1_prl2.yml)

Clean, self-contained companion repository bundling **two 4-page APS PRL manuscripts**, **24 machine-checked Lean 4.16.0 theorems (0 `sorry`, standard axioms `[propext, Classical.choice, Quot.sound]` only)**, reproducible Python audit scripts, and an **interactive closed-form parameter explorer**.

---

## Quick Links

- **Interactive Parameter Explorer (HTML, offline & GitHub Pages ready)**: [`interactive/prl1_prl2_parameter_explorer.html`](interactive/prl1_prl2_parameter_explorer.html) (landing page: [`index.html`](index.html))
- **PRL #1 — Directed Vertex Cuts & Linear Subadditivity in Open-System Biological Control**
  - Main Letter (4 pp.): [`prl1_vertex_cuts/manuscript/main.pdf`](prl1_vertex_cuts/manuscript/main.pdf) | Supplemental Material (16 pp.): [`prl1_vertex_cuts/manuscript/supplemental.pdf`](prl1_vertex_cuts/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (10 theorems): [`lean/OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean)
- **PRL #2 — Nonautonomous Kinetic Bounds & Monotone-Invariant Mechanism Identifiability in Driven Biochemical Switches**
  - Main Letter (4 pp.): [`prl2_kinetic_bridge/manuscript/main.pdf`](prl2_kinetic_bridge/manuscript/main.pdf) | Supplemental Material (6 pp.): [`prl2_kinetic_bridge/manuscript/supplemental.pdf`](prl2_kinetic_bridge/manuscript/supplemental.pdf)
  - Lean 4.16.0 Formalization (14 theorems): [`lean/KineticMonotoneBridge.lean`](lean/KineticMonotoneBridge.lean)

---

## What Is Proved (24 Machine-Checked Lean 4.16.0 Theorems)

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

---

## Reproducible Verification

Verify all 24 Lean 4.16.0 proofs (positive standard-axiom whitelist, 0 `sorry`, 0 warnings), all PRL #2 Python unit tests, and the interactive HTML JavaScript exactness check (`< 1e-12`):

```bash
make verify
```

Individual targets:
- `make lean` — compiles both `lean/OpenSystemKineticHorizon.lean` (10/10) and `lean/KineticMonotoneBridge.lean` (14/14)
- `make test-python` — runs the 8 PRL #2 ODE & empirical audit unit tests (`prl2_kinetic_bridge/tests/test_kinetic_bridge.py`)
- `make test-explorer` — executes the inline JavaScript of `interactive/prl1_prl2_parameter_explorer.html` in Node.js and cross-checks against Python closed forms

---

## Repository Layout

```text
kinetic-control-bounds/
├── index.html                                     # GitHub Pages landing page
├── Makefile                                       # One-command 24-theorem + Python + JS audit
├── .github/workflows/verify_prl1_prl2.yml         # CI workflow (Lean 4.16.0 + Python + Node)
├── lean/
│   ├── lean-toolchain                             # leanprover/lean4:v4.16.0
│   ├── lakefile.lean & lake-manifest.json         # Pinned Mathlib v4.16.0
│   ├── OpenSystemKineticHorizon.lean              # PRL #1 (10 theorems)
│   └── KineticMonotoneBridge.lean                 # PRL #2 (14 theorems)
├── prl1_vertex_cuts/                              # PRL #1 4p Letter + 16p SM + figures + audits
├── prl2_kinetic_bridge/                           # PRL #2 4p Letter + 6p SM + data + tests
└── interactive/
    ├── prl1_prl2_parameter_explorer.html          # Self-contained interactive parameter simulator
    └── audit_explorer_math.py                     # Automated Node.js + Python exactness check
```
