# Note III — Cascade-Filtered Nonautonomous Separation Bounds (`C1a–C4e`)

Standalone module formalizing the survival, split, and breakdown of Note II bounds when the memoryless sensor $Y(t) = \Phi(A(t))$ is replaced by a **fixed** $N$-stage linear downstream cascade ($z_0 = A$, $\dot z_j = k_j(z_{j-1} - z_j)$, $Y(t) = \Phi(z_N(t))$).

**Surviving Ordered-Limit Theorem (`C4e`)**: Fix $(N \ge 1,\ k_1,\dots,k_N > 0)$ and any strictly increasing $\Phi$ *first*, then let $\gamma = k_{\mathrm{el}}/k_{\mathrm{deact}} \to 0^+$: slow exponential clearance quenches every finite-$r$ latch below $\varepsilon$, drives every finite-$k_{\mathrm{off},1}$ cooperative dimer peak two-sidedly into $(P_{\mathrm{ss}}(\alpha)-\varepsilon,\ P_{\mathrm{ss}}(\alpha)+\varepsilon]$, and preserves the independent-dimer ceiling $\le \Phi(1/2)$ (inequality only; dynamic pinning equality is lost). If $k_z$ scales down with $k_{\mathrm{el}}$ ($k_z/k_{\mathrm{el}} \to 0$), cooperative dimers also quench (`C4d`).

## Contents

- [`../lean/CascadeFilteredBounds.lean`](../lean/CascadeFilteredBounds.lean): Self-contained Lean 4.16.0 formalization of **16 declarations** (6 helper cascade lemmas + 10 top-level theorems `C1a`, `C1`, `C2`, `C2b`, `C3`, `C4`, `C4b`, `C4c`, `C4d`, `C4e`):
  - `C1a`: Protocol-independent latch telescoping conservation ledger, `pJAK2` ($L_B+L_A$) monotonicity, & stage-bottleneck ceiling $k_j/k_{\mathrm{deact}}$ for ANY drug protocol $u(t)$ (explicitly including $u \equiv 0$ washout).
  - `C1`: Exponential-clearance specialization ($u(t)=u_0 e^{-k_{\mathrm{el}} t},\ u_0 \ge 1/\gamma$) adding the 2D Metzler slow-taper triple ceiling $< \gamma$.
  - `C2` & `C2b`: `K1b` ceiling survival vs. dynamic unpinning under washout filtering (static steady-state pinning survives); `K2b` preservation of Note II's $\alpha \ge 1$ upstream bound (`C2(2)`) vs. two-sided $\alpha < 1$ split (slow filtering quenches below $P_{\mathrm{ss}}$, fast cascades still transmit excess).
  - `C3`: Exact $c \equiv 0$ washout ODE certification with explicit `AntitoneOn (LB + LA) (Ici 0)`, pointwise $k_{\mathrm{off}} \leftrightarrow k_z$ symmetry, & strict delay past all 3 pairwise Bateman peak times.
  - `C4`, `C4b`, `C4c`: Cumulative dimer Metzler lag ledger, explicit separation threshold $k_{\mathrm{el}}^*$, and exact two-sided slow-taper convergence to $(P_{\mathrm{ss}}(\alpha)-\varepsilon,\ P_{\mathrm{ss}}(\alpha)+\varepsilon]$ for fixed $(N, k_j > 0)$.
  - `C4d`: Quantifier-order sharpness ($z_1(t) \le \frac{4}{\sqrt{\alpha}}\frac{k_z}{k_{\mathrm{el}}}$ for QE cooperative dimer, proving quenching if $k_z / k_{\mathrm{el}} \to 0$).
  - `C4e`: Direct gluing corollary combining `C1` + `C4c` into one theorem: simultaneous latch quenching ($<\varepsilon$), cooperative-dimer two-sided pinch into $(P_{\mathrm{ss}}-\varepsilon, P_{\mathrm{ss}}+\varepsilon]$, and strict $\Phi$-separation for $\varepsilon \le P_{\mathrm{ss}}(\alpha)/2$.
- [`src/cascade_filtered_core.py`](src/cascade_filtered_core.py): Stiff Radau ODE solvers and analytical bound evaluators.
- [`tests/test_cascade_filtered.py`](tests/test_cascade_filtered.py): 9-test randomized ODE and $\Phi$-invariance stress suite covering `C1a–C4e`.
- [`src/generate_prl_figure.py`](src/generate_prl_figure.py): Generates the 2-panel figure [`manuscript/figures/fig1_cascade_c4e_c4d.pdf`](manuscript/figures/fig1_cascade_c4e_c4d.pdf) (`.svg`, `.png`) showing `C4e` two-sided pinch + latch quenching and `C4d` joint-scaling dimer collapse.
- [`manuscript/main.pdf`](manuscript/main.pdf) (4 pp., unpublished draft) & [`manuscript/supplemental.pdf`](manuscript/supplemental.pdf) (7 pp.): 4-page working manuscript and 7-page Supplemental Material (`main.tex`, `supplemental.tex`, `author_meta.tex`, `references.bib`).
- [`src/generate_cascade_figure.py`](src/generate_cascade_figure.py): 3-panel exploratory figure [`results/figC_cascade_filtered_separation.pdf`](results/figC_cascade_filtered_separation.pdf) (`.svg`, `.png`).
- [`docs/CASCADE_FILTERED_SEPARATION_NOTE.md`](docs/CASCADE_FILTERED_SEPARATION_NOTE.md): Concise standalone note with the `Survives / Splits / Dies` table, two-ledger proofs, quantifier-order analysis, and the explicit `pJAK2 = L_B + L_A` condition.

## Reproducibility

From the repository root:

```bash
# 1. Type-check all 40 Lean 4.16.0 declarations (including all 16 Note III declarations, 0 sorry, 0 Lean warnings)
make lean

# 2. Run Note III randomized Python ODE & Φ-invariance stress tests (9/9)
python3 -m unittest discover -s prl3_cascade_bounds/tests -v

# 3. Regenerate 2-panel figure
python3 prl3_cascade_bounds/src/generate_prl_figure.py
```
