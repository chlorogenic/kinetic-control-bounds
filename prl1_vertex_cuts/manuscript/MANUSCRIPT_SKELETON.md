# 4-Page PRL Manuscript Blueprint: "Breakdown-as-Wedge" Architecture (Synced to `main.tex`)

> **Status**: Implemented verbatim in [`main.tex`](main.tex) → [`main.pdf`](main.pdf) (exact **4 pages**, 0 warnings, 0 overfull hboxes) and [`supplemental.tex`](supplemental.tex) → [`supplemental.pdf`](supplemental.pdf) (**6 pages**, 0 warnings, 0 overfull hboxes).
> **Title**: *Nonequilibrium Horizons and Structural Breakdowns of Open-System Biological Control*
> **Design Principle**: Every empirical breakdown and exterior boundary sits upfront in the 4-page main text as the physical wedge (`楔子`) forcing the operator geometry and its six sharp boundaries (`B1–B6`) into view. Zero falsifications are hidden in Supplemental Material.

---

## Core Architecture (3 Wedges → 6 Lean 4 Theorems → 6 Boundaries)

1. **Eq. (1) Reduced Mother Object** (unified concentration symbol $c \ge 0$, reconciled with Layer 1 in SM Table SX):
   $$A(c) = \gamma S_{\mathrm{tot}}\,\mathbf{a}^\top \Big(\gamma\mathbf{I} - \mathbf{W}_{\mathrm{conf}}(c) + \mathbf{R}_{\mathrm{drug}}(c;\,\mathbf{E}_{\mathrm{mach}})\Big)^{-1}\mathbf{p} \;\lessgtr\; A_{\mathrm{crit}}^{\mathrm{death}} < A_{\mathrm{crit}}^{\mathrm{prolif}}.$$
2. **Six Machine-Checked Lean 4 Theorems** ([`OpenSystemKineticHorizon.lean`](../lean/OpenSystemKineticHorizon.lean), Mathlib `v4.16.0`, 0 errors, 0 warnings, 0 `sorryAx`):
   - **Thm 0 (`open_system_matrix_resolvent_wellposed`)**: General $N$-state matrix operator $\mathbf{M}=\gamma\mathbf{I}-\mathbf{W}_{\mathrm{conf}}+\mathrm{diag}(\mathbf{r})$ obeys $\|\mathbf{M}^{-1}\|_{1\to 1}\le 1/\gamma$, strict invertibility ($\det\mathbf{M}\neq 0$), M-matrix inverse-positivity, mass balance, and automatic dark-block injectivity.
   - **Thm 1 (`open_system_resolvent_exact_horizon`)**: Exact 3-state Schur horizon $\mathcal{H}^{\mathrm{ss}}=p_O/(1+k/\gamma)$, universal finite-$c$ lower bound, $c\to\infty$ limit, fixed-$K_{\mathrm{eff}}$ scaling $1+\mathrm{Da}_{\mathrm{cov}}$, and exact fixed-$(k_{\mathrm{on}},k_{\mathrm{off}})$ covalent gain.
   - **Thm 2 (`finite_time_horizon_flow_and_scale_monotonicity`)**: Exact ODE $u(t)=\mathcal{H}^{\mathrm{ss}}+(u_0-\mathcal{H}^{\mathrm{ss}})e^{-(\gamma+k)t}$, de novo birth floor at $k=0$, strict antitonicity in $k$.
   - **Thm 3 (`two_axis_orthogonality_and_off_on_duality`)**: Orthogonal $k_-$ vs $k_+$ axes, `SHP2i` ratio, exact 3-state ON-state derivation & half-max identity, OFF↔ON sign inversion, and $\Delta k_-(c)>0$ pharmacological GAP twist.
   - **Thm 4 (`matrix_dark_channel_invariance_and_pathway_horizon`)**: $N$-state dark-subspace invariance and single-target blindness.
   - **Thm 5 (`two_threshold_cell_fate_dichotomy_and_persister_trap`)**: Cytostatic persister window, exact iff eradication criterion $\mathcal{H}_{\mathrm{tot}}'<A_{\mathrm{death}}'$, persister-trap necessity split & right-hand sufficiency, and finite-time non-extinction.
3. **Three-Figure "Contrast = Physics" Realization** ([`generate_manuscript_figures.py`](../src/generate_manuscript_figures.py)):
   - **Fig. 1**: Causal rate perturbations (KRAS `+A59G` 2h/72h, exact two-sided $p=0.031$; BTK `BGB-16673` vs `Compound-ED` ENU BTK-mutant share `100% → 12.7%`, $p=1.97\times 10^{-29}$) + KRAS two-axis plane (post-classification `AUROC=1.000`, OFF→ON flip) + BTK cross-family twin (`M437R` 2% vs `A428D` 38%, `Ramos→THP-1` 7/7 floor / 6/6 quant. `DC50`, `C481S` 357× vs 1.3×, slide-read $\mathrm{GI}_{50}$).
   - **Fig. 2**: (a) Wedge 2 bare-constant breakdown (51 kinase–PROTAC pairs $\rho=-0.081$, exact OLS line, `4/45` Hook rebounds; KRAS composite `8.2–158.8×` cellular-vs-intrinsic inset); (b) Raw-data Layer 1 ↔ Layer 2 pullback dose-sweep (strict distal $>4.5\,\text{Å}$, `Kohsaka 2025` $n=69$: `K27−RAF1` peaks `500 nM` $\rho=+0.316, p=0.008 \to +0.039$ qualitatively compatible with $\chi_K(c)$, yeast `NF1-GAP` [$n=53$] $\to -0.099$; distal DMS probe swap & canonical $V_0\ge 0.5$ `GDP` sign flip); (c) Wedge 3A empirical residual floors (`WEE1 → pCDK1` `31.2%` OLS intercept [candidate `PKMYT1` unperturbed], WT KRAS `63.6%` nonlinear `p-ERK` via `HRAS/NRAS` paralogs) + Falsification #1 (`Ibrutinib 1 nM V416L`, `Acala 17 nM L528W`).
   - **Fig. 3**: (a) Wedge 3B two-threshold fate dichotomy (KRAS 4-combo audit + 3-arm Phase 3 `FLAIR` *NEJM* 2025 `0.0%` vs `66.2%` 2-yr BM uMRD [`FCR` `48.3%`], MRD-guided stopping, OS `HR=0.41`, + exploratory `GLOW` *Lancet Oncol.* 2023 MRD+ `n=14/16` overlapping CIs); (b) Eq. (1) operator core bounded by exterior walls `B1–B6` (Table I on Page 4, incl. `RMC-7977` `26.8×` vitro / `1.65×` live-cell GAP and `8.3–19.6%` residuals at `10 μM`).

*Self-audit note*: Reconstructed 42-trace BET curves (`W. Du 2026 Fig. 2A`) were explicitly audited and excluded from time-series extrapolation claims; `Sun 2020` LN occupancy (`12/24/36 h`) is framed strictly as first-order exponential self-consistency paired with the randomized `BID` vs `QD` clinical outcome.
