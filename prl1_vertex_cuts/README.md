# Note I · Directed Vertex Cuts and Linear Subadditivity in Open-System Biological Control

4-page working manuscript (two-column letter draft; unpublished), 16-page Supplemental Material, 10 Lean 4.16.0 formalized theorems, and numerical audit scripts.

---

## Contents

- **4-Page Working Manuscript & 16-Page Supplemental Material**:
  - [`manuscript/main.pdf`](manuscript/main.pdf) ([`manuscript/main.tex`](manuscript/main.tex)) — 4 pages, 2 vector figures:
    - Fig. 1: Directed vertex cuts (Theorem 6), finite-rate two-sink subadditive phase band $\max(0, u_1+u_2-1) \le u_{12} \le \min(u_1, u_2)$ (Corollary 6a, Theorem 8), and minimal 3-state movable cut $(O, C, B)$ with normalized floor $\mathcal{H}^{\mathrm{ss}}/p_O = (1+\mathrm{Da})^{-1}$.
    - Fig. 2: Live-cell KRAS movable-cut causal audit (`+A59G` rate shift & `OFF→ON` hyper-exchange cut swap).
  - [`manuscript/supplemental.pdf`](manuscript/supplemental.pdf) ([`manuscript/supplemental.tex`](manuscript/supplemental.tex)) — 16 pages, derivations of Theorems 0–8 & Corollary 6a, Lean 4 axiom audit, Boundary Inventory Table SI, Figs. S1–S5, and Tables SII–SXIV.
  - Vector figures: [`manuscript/figures/`](manuscript/figures/).
- **Lean 4.16.0 Formalized Proofs (10 Theorems, 0 `sorry`, Standard Axioms Only)**:
  - [`../lean/OpenSystemKineticHorizon.lean`](../lean/OpenSystemKineticHorizon.lean) — type-checked via `make lean` from repository root.
- **Empirical Audits & Figure Scripts**:
  - [`KRAS_KINETIC_HORIZON_AUDIT.md`](KRAS_KINETIC_HORIZON_AUDIT.md) + [`src/kras_kinetic_horizon_audit.py`](src/kras_kinetic_horizon_audit.py)
  - [`BTK_TPD_EXTRAPOLATION_AUDIT.md`](BTK_TPD_EXTRAPOLATION_AUDIT.md) + [`src/btk_tpd_extrapolation_audit.py`](src/btk_tpd_extrapolation_audit.py) + [`tpd_literature_benchmark.tsv`](tpd_literature_benchmark.tsv)
  - [`src/fetch_public_data.py`](src/fetch_public_data.py), [`src/layer1_layer2_pullback_audit.py`](src/layer1_layer2_pullback_audit.py), [`src/multiclass_breadth_audit.py`](src/multiclass_breadth_audit.py), [`src/generate_manuscript_figures.py`](src/generate_manuscript_figures.py)
- **Interactive Parameter Simulator**:
  - [`../interactive/prl_trilogy_parameter_explorer.html`](../interactive/prl_trilogy_parameter_explorer.html) (Tab 1: Two-sink phase band & Damköhler movable-cut floor).

---

## Reproducible Verification

From the repository root:

```bash
make lean           # Type-checks all 40 Lean 4.16.0 declarations across Notes I–III
make test-explorer  # Audits the interactive HTML parameter explorer via Node.js
```
