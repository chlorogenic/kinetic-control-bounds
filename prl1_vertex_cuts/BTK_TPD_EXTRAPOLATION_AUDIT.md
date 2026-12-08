# Cross-Target Extrapolation Kill-Test: Testing the Reduced Mother Object & Six Validity Boundaries Outside KRAS (BTK & 37-Kinase + 3-BET TPD Landscape)

> **Branch**: `feat/universal-escape-physics` (baseline `feat/prl-submission-v3` untouched)
> **Reproducible audit scripts**: [`fetch_public_data.py`](src/fetch_public_data.py) + [`btk_tpd_extrapolation_audit.py`](src/btk_tpd_extrapolation_audit.py) (exit code 0, zero synthetic data; all 12 primary public Open-Access files fetched directly from Springer Nature CDN & Europe PMC OA REST API `supplementaryFiles` into gitignored `universal_theory/data/`)
> **Lean 4 kernel under test**: [`OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean) (6 machine-checked theorems including general $N$-state matrix resolvent well-posedness / M-matrix inverse-positivity, Mathlib `v4.16.0`, 0 errors, 0 warnings, 0 `sorryAx`)
> **Epistemic rule**: Brutal scientific honesty. We freeze the exact mother object, its machine-checked Lean 4 theorems, and its 6 structural boundaries from [`KRAS_KINETIC_HORIZON_AUDIT.md`](KRAS_KINETIC_HORIZON_AUDIT.md) **without changing a single symbol** (concentration unified to $c \ge 0$ across Layer 1 and Layer 2), test them against unrelated target biology (**BTK** across covalent → non-covalent → PROTAC degraders, **37-kinase / 51-pair TPD proteomics**, **20 WEE1 PROTACs**, and **Phase 3 human CLL trials**), and report every confirmation, falsification, and **explicit self-audit retraction** upfront.

---

## 0. Exact Symbol-for-Symbol Mapping (Zero New Parameters)

The reduced mother object proved in [`OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean) is:

$$A(c) = \gamma S_{\mathrm{tot}}\,\mathbf{a}^\top \Big(\gamma\mathbf{I} - \mathbf{W}_{\mathrm{conf}}(c) + \mathbf{R}_{\mathrm{drug}}(c;\,\mathbf{E}_{\mathrm{mach}})\Big)^{-1}\mathbf{p}, \qquad A(c) \lessgtr A_{\mathrm{crit}}^{\mathrm{death}} < A_{\mathrm{crit}}^{\mathrm{prolif}}$$

To test *"relations prior to objects"* (`关系先于对象`) strictly—without retrofitting a bespoke model—every symbol maps identically from KRAS onto BTK and Targeted Protein Degradation (TPD):

| Mother-Object Symbol | KRAS (Small GTPase) | BTK Occupancy (Covalent / Non-Covalent) | PROTAC / TPD (BTK, BET, Kinome, WEE1) |
|---|---|---|---|
| $\gamma$ | KRAS turnover (`~22 h`) | Human CLL BTK resynthesis (`11.2–14.5%/day`, 2.34× healthy) | Endogenous protein turnover $\gamma = \ln 2 / t_{1/2}$ (`2.7 h` [`WEE1`] – `189.4 h` [`CDK5`]) |
| $p_O$ | Unmeasured nascent GTP birth fraction $p_O \in (0, 1]$ (distinct from steady $O_0$) | Newly synthesized unengaged BTK (`1.0`) | Newly synthesized undegraded POI (`1.0`) |
| $k_-^{\mathrm{eff}}$ | Effective live-cell hydrolysis (`37°C + NF1 + RGS3 + assay`) | Conformational/active-site cycling | **Catalytic degradation rate** $k_{\mathrm{deg}}^{\mathrm{eff}}(c;\,\mathbf{E}_{\mathrm{mach}})$ |
| $\mathrm{Da}_{\mathrm{cov}} = k_{\mathrm{inact}} / \gamma$ | Covalent G12Ci potency gain (`Sotorasib / Adagrasib / D3S-001`) | Covalent `C481` potency gain (`Ibrutinib / Acalabrutinib / Zanubrutinib`) | Replaced by catalytic Damköhler $\mathrm{Da}_{\mathrm{deg}} = k_{\mathrm{deg}}^{\max}/\gamma$ |
| **Horizon $\mathcal{H}^{\mathrm{ss}}$** (`horizonSS`) | $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}} = \frac{p_O}{1 + k_-^{\mathrm{eff}}/\gamma}$ | Rebound between doses $1 - e^{-\gamma\Delta t}$ (`BID` vs `QD`) | $\mathcal{H}_{\mathrm{deg}}^{\mathrm{ss}} = \frac{1}{1 + k_{\mathrm{deg}}^{\max}/\gamma}$ (exact `horizonSS γ 1 k_deg`!) |
| **Finite-Time Flow** (`finiteTimeHorizonFlow`) | $u(t) = \mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}} + (u_0 - \mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}})e^{-(\gamma + k_-)t}$ | Trough occupancy decay $\mathrm{Occ}(t) = \mathrm{Occ}_0\,e^{-\gamma_{\mathrm{LN}}(t-t_0)}$ | $u(t) = \mathcal{H}_{\mathrm{deg}}^{\mathrm{ss}} + (1 - \mathcal{H}_{\mathrm{deg}}^{\mathrm{ss}})e^{-(\gamma + k_{\mathrm{deg}})t}$ (identical ODE!) |
| **Empirical Residual Floor / Bypass** | WT KRAS nonlinear `p-ERK` (`63.6%`, separate `HRAS/NRAS` paralogs), `EGFR/FGFR1` | Kinase-dead scaffold readout (`a_scaf > 0` when binding lost) + `BRUIN` `24%` other genes (apoptotic `TP53` + bypass `PLCG2`) | `WEE1` → `pCDK1` `31.2%` OLS intercept (candidate `PKMYT1`, unperturbed here) + `PLCG2/CARD11` (`1/5`) |
| **Machinery Factor** $\mathbf{E}_{\mathrm{mach}}$ | `CYPA` (molecular glue `RMC-7977`), `RGS3` | — | E3 ligase / CRL machinery (`CRBN`, `VHL`, `DCAF1`, Ramos vs THP-1, ploidy/LOH) |
| **Right-Hand Threshold** $A_{\mathrm{crit}}^{\mathrm{death}}$ | `eIF4Ai` (`MCL1/BCL-xL`) & `IRE1α` inhibition (`50–90%` PDX regression) | **Venetoclax (`BCL-2i`) + Ibrutinib** (`FLAIR` 3-arm *NEJM* 2025: `Ibr 0.0%`, `FCR 48.3%`, MRD-guided `Ibr+Ven 66.2%` 2-yr BM uMRD) | Same apoptotic barrier separation (cytostasis vs irreversible eradication) |

---

## 1. Master Cross-Target Isomorphism, Retractions & Falsification Table

### 1A. Do the Machine-Checked Lean 4 Theorems Survive Outside KRAS?

| Lean 4 Theorem ([`OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean)) | KRAS Verification | BTK / 37-Kinase + 3-BET TPD Extrapolation Result | Status |
|---|---|---|---|
| **Thm 0**: [`open_system_matrix_resolvent_wellposed`](lean/OpenSystemKineticHorizon.lean) | Exact $N$-state resolvent invertibility (`IsUnit M`, `det ≠ 0`), $L^1$ bound $\|M^{-1}\|_{1\to 1}\le 1/\gamma$, M-matrix positivity, mass conservation, and automatic dark-block injectivity | Identical linear-operator well-posedness for every finite-state BTK and TPD kinetic scheme ($\gamma > 0$, column-conservative $\mathbf{W}_{\mathrm{conf}}$, diagonal sink $\mathbf{r} \ge 0$). | **PROVED FOR ALL FINITE $N$** |
| **Thm 1**: [`open_system_resolvent_exact_horizon`](lean/OpenSystemKineticHorizon.lean) | `BI-2865` / `G12Ci` hyperbolic floor + exact covalent potency gain | **Covalent `C481S` collapse** (slide-read $\mathrm{GI}_{50}$): $k_{\mathrm{inact}} \to 0$ shifts covalent BTKi ($n=3$) median **`357.1×`** (`240×` to `>1667×`) vs non-covalent ($n=4$) **`1.30×`** (**AUROC = 1.000**, two-sided $p = 0.057$, one-sided $p = 0.029$). **PROTAC horizon**: `BGB-16673` on 8 sensitive BTK alleles gives $\mathcal{H}_{\mathrm{deg}} = 2\text{–}6\%$ ($\mathrm{Da}_{\mathrm{deg}} = 15.7\text{–}49.0$), while resistant **`A428D`** hits a flat **`38.0%`** plateau ($\mathrm{Da}_{\mathrm{deg}} = 1.63$) out to `10 μM` ($>2,400\times \mathrm{DC}_{50}$). | **CONFIRMED** (zero symbol change) |
| **Thm 2**: [`finite_time_horizon_flow_and_scale_monotonicity`](lean/OpenSystemKineticHorizon.lean) | `G12C/A59G` 72 h ($3.3\,t_{1/2}$) viability (`75–80%`); composite `8.2–158.8×` cellular gap (noting `2 h` GTP & `5 d` viability are distinct observables) | **Human CLL BTK turnover (`Sun Blood 2020`)**: CLL PB/LN resynthesis (`14.5% / 11.2%/day`, `2.34×` healthy) obeys single-rate exponential trough decay (`95.8/90.1/85.3%`, within `±0.4%`, first-order self-consistency—*not* out-of-sample) and drives randomized `100 mg BID` vs `200 mg QD` ORR (`95.8% vs 79.2%`, BM $p=0.039/0.034$). **Saturating `1 μM dBET1` BET endpoints (`Riching 2018`)**: order strictly by independent $\gamma$ (`BRD2 0.141 > BRD4 0.072 > BRD3 0.063`) with a constant `4.86–5.20×` HEK293-vs-HeLa offset (**42-trace Du 2026 Fig. 2A "blind extrapolation" RETRACTED**, see Module 5). | **CONFIRMED w/ HONEST RETRACTION & SCALE OFFSET** |
| **Thm 3**: [`two_axis_orthogonality_and_off_on_duality`](lean/OpenSystemKineticHorizon.lean) | Post-classification $k_- \downarrow$ vs $k_+ \uparrow$ (AUROC = 1.000); OFF↔ON flip ($p = 6.8 \times 10^{-27}$); `RMC-7977` GAP twist (`26.8×` vitro / `1.65×` cell) & `8.3–19.6%` residuals | **Exact two-axis separation on `BGB-16673`**: sensitive **`M437R`** has *worse* potency (`DC50 = 6.8 nM`) than clinically resistant **`A428D`** (`DC50 = 4.1 nM`), YET `M437R` collapses to **`2%` floor** ($\mathrm{Da}_{\mathrm{deg}}=49$) while `A428D` stalls at **`38%` floor** ($\mathrm{Da}_{\mathrm{deg}}=1.63$, above the ~20% BCR reactivation threshold). **Causal $k_{\mathrm{deg}} \to 0$ knockout** (`BGB-16673` vs identical-warhead `Compound-ED`, `X. Feng EHA 2023 P1239`): on-target BTK-mutant **share among resistant ENU clones** plunges **`100% (80/80) → 12.7% (7/55)`**, Fisher $p = 1.97 \times 10^{-29}$ (with lower total clone emergence rates). | **STRONGLY CONFIRMED** (exact two-axis isomorphism) |
| **Thm 4**: [`matrix_dark_channel_invariance_and_pathway_horizon`](lean/OpenSystemKineticHorizon.lean) | WT KRAS nonlinear `p-ERK` (`63.6%` vs `6.0%`, AUROC = 0.984, exact permutation two-sided $p=6.82\times 10^{-9}$, asymp. $1.07\times 10^{-6}$, separate `HRAS/NRAS` paralogs) | **`WEE1` PROTACs ($n=20$)**: OLS `pCDK1(%) = 31.2% + 0.493 * WEE1(%)` ($\rho = +0.829, p = 6.34 \times 10^{-6}$) — empirical **`31.2%`** intercept (consistent with parallel `PKMYT1`, requiring direct `PKMYT1` perturbation to prove attribution). **BTK clinical escape (`BRUIN`, $n=88$, `Brown Blood 2026`)**: `44%` acquired `BTK`, `24%` other-gene alterations (including apoptotic `TP53` [death-threshold side] and downstream bypass `PLCG2`), `32%` no detectable acquired mutations; `1/5` `PLCG2/CARD11` degrader relapses (`Sievers 2026`). **Kinase-dead scaffold**: real on `Pirtobrutinib/Zanubrutinib` (`>5000 nM` on `L528W`), **but naive blanket slogan FALSIFIED** (Falsification #1). | **EMPIRICALLY COMPATIBLE w/ HONEST FALSIFICATION OF NAIVE SCAFFOLD SLOGAN** |
| **Thm 5**: [`two_threshold_cell_fate_dichotomy_and_persister_trap`](lean/OpenSystemKineticHorizon.lean) | Preclinical only: `CDK4/6i` cytostasis fails KPC; `eIF4Ai` moves $A_{\mathrm{crit}}^{\mathrm{death}}$ (`50–90%` PDX regression) | **3-ARM HUMAN PHASE 3 CLINICAL PATTERN (`FLAIR`, Munir *et al.*, *NEJM* 393, 1177, 2025, $N=786$)** (noting `uMRD` is a disease-burden endpoint, not $A(c)$): continuous `Ibrutinib` (`0.0%` [0/263] 2-yr BM uMRD; `Sun 2020` Acala `2.1%`), `FCR` (`48.3%` [127/263]), and MRD-guided `Ibr+Ven` (`66.2%` [172/260], $p<0.001$); 5-yr PFS `93.9%` vs `79.0%` (`Ibr`, `HR=0.29`) and `58.1%` (`FCR`); all-cause deaths `4.2%` vs `9.9%` (`Ibr`, OS `HR=0.41`, `59%` hazard drop / `58%` crude diff.) and `14.8%` (`FCR`), confounded by MRD-guided stopping & `8/4/3` sudden deaths. | **QUALITATIVELY CONSISTENT IN PHASE 3** (confounders & `GLOW` CI overlap disclosed) |

### 1B. Do the 6 Structural Validity Boundaries Hold Outside KRAS?

| Validity Boundary (from `KRAS_KINETIC_HORIZON_AUDIT.md`) | KRAS Manifestation | Non-KRAS (BTK / 37-Kinase + 3-BET TPD) Manifestation | Boundary Verdict |
|---|---|---|---|
| **Boundary 1** *(Effective in-cell operator, never bare test-tube constants)* | Purified $k_-^{\mathrm{intr}}$ misses live-cell composite rate (`37°C + NF1 + RGS3 + assay`) by **8.2×–158.8×**. | **BRUTAL FALSIFICATION #2 (Module 4)**: Across 51 kinase–PROTAC pairs (`37 kinases`, $t_{1/2}$ `2.7–189.4 h`), binary $K_D$ shows only a weak pooled rank correlation ($\rho = +0.302, p=0.031$, driven solely by `Foretinib-VHL` $+0.562$ while both CRBN degraders collapse to $+0.037\text{–}+0.063$), and bare $t_{1/2}$ ($\rho = +0.176, p = 0.218$) plus constant-$k_{\mathrm{cat}}$ $f_{\mathrm{occ}}\cdot t_{1/2}$ ($\rho = -0.081, p = 0.573$) **FAIL COMPLETELY** because ternary ubiquitination geometry ($\alpha_{\mathrm{tern}} k_{\mathrm{ub,cat}}$) varies $>100\times$ across target surfaces (`WEE1` $K_D = 935\,\mathrm{nM}, t_{1/2} = 2.7\,\mathrm{h} \to 0.175$ vs `MAPK7` $K_D = 15\,\mathrm{nM}, t_{1/2} = 56.5\,\mathrm{h} \to 0.794$)! Plus **Module 5B**: HEK293 `dBET1` 5 h endpoints show a constant **`4.86×–5.20×`** offset from HeLa SILAC $t_{1/2}$. Plus **Module 3B**: `Ramos → THP-1` $\mathbf{E}_{\mathrm{mach}}$ shift doubles floor in `7/7` PROTACs (`15% → 30%`, exact two-sided $p=0.016$) and shifts quantifiable `DC50` `20.8×` (`6/6`, $p=0.031$; `PROTAC 5 >10 μM`). | **RECONFIRMED & SHARPENED** — Boundary 1 is the single strongest universal boundary in drug pharmacology! |
| **Boundary 2** *(Finite-time $T$ vs steady-state $1/(k+\gamma)$ + dosing period $\Delta t$)* | `G12C/A59G` 72 h ($3.3\,t_{1/2}$); acute `2 h` GTP vs separate `5 d` viability assays (distinct observables). | **1)** Human CLL BTK rebound over dosing interval $\Delta t$ (`12h BID` `95.8%` vs `24h QD` `90.1%` → randomized ORR `95.8% vs 79.2%`, BM $p=0.034$). **2)** PK $t_{1/2}$ nuance (`Joseph eLife 2024`): long-$t_{1/2}$ covalent drugs (`zanubrutinib/tirabrutinib`) suppress `C481S` reversibly between doses and select `L528W` instead of `C481S`. | **RECONFIRMED + PK-INTERVAL GENERALIZATION** |
| **Boundary 3** *(Single-target completeness vs parallel pathways & ploidy)* | WT KRAS nonlinear `p-ERK` (`63.6%`, `HRAS/NRAS` paralogs), `EGFR`, `FGFR1`. | `WEE1` → `pCDK1` `31.2%` OLS intercept (candidate `PKMYT1`, unperturbed); `BRUIN` (`Brown Blood 2026`): `44%` `BTK`, `24%` other genes (incl. apoptotic `TP53` + bypass `PLCG2`), `32%` none; `1/5` `PLCG2/CARD11` degrader (`Sievers 2026`); **plus TPD genetic-topology refinement** (`Sievers 2026` vs `Schroder 2024`): X-linked 1-hit `BTK A428D` (`2/5`) precedes autosomal 2-hit recessive `CRBN` loss (`0/5`) in human CLL, whereas LOH-unstable TMD8 loses `CRBN` and is rescued by pan-essential `DCAF1` (`DBt-10`). | **RECONFIRMED + PLOIDY/E3 DIMENSION** |
| **Boundary 4** *(Diagonal sequestration vs off-diagonal catalysis, incomplete ON lock, & Hook effect)* | `RMC-7977` `26.8×` purified in vitro (`1.65×` live-cell) GAP on `G12D` & `8.3–19.6%` non-zero `10 μM` residuals. | **1)** Hybrid-warhead `WEE1 PROTAC #8` (`WEE1 = 108%` undegraded yet `pCDK1 = 80%` via ATP-site inhibition). **2)** `Ibrutinib`/`Acalabrutinib` killing kinase-dead `V416L`/`L528W` via conformational/C481/HCK lock (`1 nM` / `17 nM`) — falsifying naive pure-catalytic assumptions. **3)** Non-monotonic **Hook effect** in ternary TPD: $k_{\mathrm{deg}}(c)$ peaks and bends down at high $c$ (`4/45` kinase pairs rebound from `100 nM → 1 μM`, up to `+0.100` on `PIP4K2C`). | **RECONFIRMED + NON-MONOTONIC HOOK EXTENSION** |
| **Boundary 5** *(Nonlinear cis-epistasis in genotype → rate map)* | `A59G` single vs `G12X/A59G`; `G12C+Q61K/R` epistasis. | Compound/cis BTK mutants (`C481S+T474I`, `L528W+C481S`, `A428D` off-drug fitness cost in `Sievers 2026`) and steric/electrostatic specificity (`A428D` introduces a buried negative charge at the P-loop/hinge interface that selectively crushes ternary $k_{\mathrm{deg}}^{\max}$ while keeping `DC50 = 4.1 nM`, whereas neighboring `M437R` shifts `DC50 = 6.8 nM` yet preserves `Dmax = 98%`!). | **RECONFIRMED** |
| **Boundary 6** *(Target flux $A(c)$ vs death threshold $A_{\mathrm{crit}}^{\mathrm{death}}$, stopping rules, & regrowth rate $g$)* | `eIF4Ai` (`MCL1/BCL-xL`) & `IRE1α` inhibition; `CDK4/6i` KPC in vivo failure. | **3-arm `FLAIR` (*NEJM* 2025)**: `Ibrutinib` `0.0%`, `FCR` `48.3%`, MRD-guided `Ibr+Ven` `66.2%` 2-yr BM uMRD (5-yr PFS `79.0% / 58.1% / 93.9%`; deaths `9.9% / 14.8% / 4.2%`; OS `HR = 0.41`, confounded by MRD stopping & `8/4/3` sudden deaths). **Exploratory `GLOW` (*Lancet Oncol.* 2023)**: `IGHV-mutated` CLL had lower overall uMRD (`41%` vs `60%`) yet `92.3%` ($n=14$, 95% CI `56.6–98.9%`) vs `67.0%` ($n=16$, `37.9–84.7%`) 2-yr post-EOT MRD+ PFS — overlapping CIs and binary MRD cannot separately identify $N_0$ and $g$, but remain qualitatively consistent with slower `IGHV-m` growth. | **QUALITATIVELY CONSISTENT w/ CLINICAL CONFOUNDERS DISCLOSED** |

---

## 2. Executive 7-Module Quantitative Scorecard

| Module | Non-KRAS System & Primary Public Data | Headline Quantitative Result | Verdict |
|---|---|---|---|
| **M1** | Human CLL BTK resynthesis (`Sun Blood 2020`, `PMC7332900`) + isogenic TMD8 CRISPR `C481S` panel (`Nurix ACS 2023` slides, 9 drugs) | CLL BTK turnover **2.34×** healthy (`14.5%` vs `6.2%/day`); first-order LN relaxation matches 12/24/36 h biopsies (`±0.4%`, self-consistency) and drives randomized `BID` ORR `95.8%` vs `QD` `79.2%` (BM $p=0.039/0.034$). `C481S` shift: covalent ($n=3$) **`357.1×`** vs non-covalent ($n=4$) **`1.30×`** (**AUROC = 1.000**, two-sided $p = 0.057$, one-sided $p = 0.029$). | **CONFIRMED** |
| **M2** | Kinase-dead scaffolds (`V416L, L528W`, `Montoya Science 2024`, `Nurix 2023` slides) + causal $k_{\mathrm{deg}} \to 0$ knockout (`X. Feng EHA 2023 P1239`: `BGB-16673` vs `Compound-ED`) | Non-covalent max resistance median **`46.2×`** (`Pirtobrutinib >192×`) vs PROTAC **`3.3×`**. Switching $k_{\mathrm{deg}}: 0 \to >0$ at **identical warhead** cuts the **BTK-mutant share among resistant ENU clones** **`100% (80/80) → 12.7% (7/55)`** ($p = 1.97 \times 10^{-29}$, alongside lower total clone emergence rates). **Falsification #1**: `Ibrutinib` kills `V416L` (`1 nM`) and `Acalabrutinib` kills `L528W` (`17 nM`)! | **CAUSAL $k_{\mathrm{deg}}$ CONFIRMED / NAIVE SCAFFOLD SLOGAN FALSIFIED** |
| **M3** | `BGB-16673` 9-allele HTRF horizon (`X. Feng EHA 2023 P1239 Fig. 6C`, `Wong Leukemia 2024`) + 7 BTK PROTACs Ramos vs THP-1 (`Zorba PNAS 2018` via `W. Du 2026 Fig. 4B`) | Sensitive `M437R` (`DC50 = 6.8 nM`, floor **`2%`**) vs resistant `A428D` (`DC50 = 4.1 nM`, flat floor **`38% > 20%`** BCR threshold). Ramos → THP-1: floor doubles in **`7/7`** (`15% → 30%`, exact two-sided $p = 0.016$), quantifiable `DC50` shifts **`20.8×`** in **`6/6`** ($p = 0.031$; `PROTAC 5 >10 μM`). | **STRONGLY CONFIRMED** |
| **M4** | Blind cross-kinome proteomics (`W. Du Nat Commun 17, 2026 Fig. 3B` & `Supp. Table 2`: **51 kinase–PROTAC pairs, 37 kinases**, $t_{1/2}$ `2.7–189.4 h`) | Binary $K_D$ gives only weak pooled $\rho = +0.302$ ($p = 0.031$, driven solely by `Foretinib-VHL` $+0.562$; both CRBN degraders $+0.037\text{–}+0.063$), while bare $t_{1/2}$ ($\rho = +0.176, p = 0.218$) and constant-$k_{\mathrm{cat}}$ $f_{\mathrm{occ}}\cdot t_{1/2}$ ($\rho = -0.081, p = 0.573$) **FAIL COMPLETELY**. `WEE1` (`935 nM, 2.7 h`) → `0.175` vs `MAPK7` (`15 nM, 56.5 h`) → `0.794`! Hook reversals in `4/45` pairs. | **BRUTAL FALSIFICATION #2 (BOUNDARY 1 CONFIRMED!)** |
| **M5** | BET saturating endpoints (`Riching 2018` via `W. Du 2026 Fig. 2A`, `1 μM dBET1/MZ1`) + **self-audit retraction** | **RETRACTED**: 42-trace `t ≤ 1.5 h → 5.0 h` extrapolation (`Du 2026 Fig. 2A` curves are noiseless mono-exponential reconstructions: free-plateau `R² = 0.999999`, naive 1.5 h baseline $\rho = +0.987$, Wilcoxon $p = 2^{-42}$). **RETAINED**: saturating `1 μM dBET1` published endpoints order strictly by independent $\gamma$ (`BRD2 0.141 > BRD4 0.072 > BRD3 0.063`) with constant **`4.86–5.20×`** HEK293-vs-HeLa offset (`Boundary 1`, using exact Riching $k_{\mathrm{deg}}=(1-h_\infty)\lambda$). | **42-TRACE FIT RETRACTED / ENDPOINT ORDERING & OFFSET RETAINED** |
| **M6** | 20 `WEE1` PROTACs (`W. Du 2026 Fig. 5B`) + BTK clinical/preclinical escape topology (`Sievers Cancer Discov. 2026`, `Schroder Nat. Commun. 2024`, `Brown Blood 2026`) | `WEE1` vs `pCDK1`: $\rho = +0.829$ ($p = 6.34 \times 10^{-6}$), empirical **`31.2%` OLS intercept** (candidate `PKMYT1` floor, unperturbed here); `BRUIN` (`n=88`): `44%` `BTK`, `24%` other genes (`TP53`/`PLCG2`/`PIK3CA`), `32%` none; `1/5` `PLCG2/CARD11` degrader; X-linked 1-hit `BTK A428D` (`2/5`) vs autosomal 2-hit `CRBN` (`0/5`). | **CONSISTENT (ATTRIBUTIONS QUALIFIED)** |
| **M7** | Randomized Human Phase 3 CLL trials (`FLAIR` 3-arm *NEJM* 393, 1177, 2025; `CAPTIVATE` *Blood* 139, 3278, 2022; `GLOW` *Lancet Oncol.* 24, 1423, 2023; `Sun 2020`) | `FLAIR`: `Ibr` mono **`0.0%` (`0/263`)**, `FCR` **`48.3%` (`127/263`)**, MRD-guided `Ibr+Ven` **`66.2%` (`172/260`)** 2-yr BM uMRD; 5-yr PFS `93.9%` vs `79.0%` (`Ibr`, `HR=0.29`) and `58.1%` (`FCR`); deaths `4.2%` vs `9.9%` (`Ibr`, OS `HR=0.41`, `59%` hazard drop / `58%` crude diff.) and `14.8%` (`FCR`), `8/4/3` sudden deaths. `GLOW` MRD+ ($n=14$ vs $16$): `92.3%` vs `67.0%` (overlapping 95% CIs `56.6–98.9%` vs `37.9–84.7%`, exploratory). | **CLINICAL PATTERN CONSISTENT (CONFOUNDERS DISCLOSED)** |

---

## 3. Detailed Quantitative Audit, Honest Falsifications & Explicit Self-Audit Retractions

### 3.1 Module 1 — Human BTK Resynthesis ($\gamma$) & Covalent `C481S` Collapse

1. **Human In Vivo BTK Resynthesis (`Sun et al. Blood 2020`, `PMC7332900`)**:
   Using direct human CLL patient biopsies on acalabrutinib (plasma $t_{1/2} \approx 1\text{–}2\,\mathrm{h}$, peak occupancy `99%` at `4 h`), malignant CLL cells resynthesize BTK **2.34× faster** than healthy human B cells (`14.5%/day` CLL PB, `11.2%/day` CLL lymph node vs `6.2%/day` healthy PB). Because `Sun et al.` estimated the `11.2%/day` LN rate directly from the `4/12/24/36 h` occupancy trajectory, plugging $\gamma_{\mathrm{LN}} = 11.2\%/\mathrm{day}$ into $\mathrm{Occ}(t) = 99\%\,e^{-\gamma_{\mathrm{LN}}(t - 4\mathrm{h})}$ is a **first-order open-system exponential self-consistency check** (*not* an out-of-sample prediction), confirming that single-rate open resynthesis tracks the human LN trough profile to `±0.4%`:

   | Clinical Sampling Window | Observed Human LN Occupancy | First-Order Open Exp. $\mathrm{Occ}_0 e^{-\gamma_{\mathrm{LN}}(t-4\mathrm{h})}$ | Residual | Observed PB Occupancy |
   |---|---:|---:|---:|---:|
   | `100 mg BID` trough (`12 h`) | `95.8%` | `95.4%` | `-0.4%` | `97.0%` |
   | `200 mg QD` trough (`24 h`) | `90.1%` | `90.2%` | `+0.1%` | `92.0%` |
   | `36 h` washout biopsy | `85.3%` | `85.3%` | `0.0%` | NA |

   The **independent randomized clinical test** at the **exact same `200 mg/day` total dose** confirms the physical consequence of $\gamma_{\mathrm{LN}}\Delta t$: halving the dosing interval (`100 mg BID` vs `200 mg QD`) raised clinical ORR from **`79.2% → 95.8%`** and significantly deepened bone marrow clearance (`C6 p = 0.039`, `C12 p = 0.034`), consistent with the `~20%` free-BTK threshold required to restore BCR signaling (`PMC8301526`).

2. **Covalent Amplification Collapse on `C481S` (visually read from published `Nurix ACS 2023 First Disclosure` slides p. 23–24)**:
   In Theorem 1 (`open_system_resolvent_exact_horizon` part 4b), mutating `Cys481 → Ser481` sets $k_{\mathrm{inact}} \to 0$ at fixed reversible binding kinetics $(k_{\mathrm{on}}, k_{\mathrm{off}})$, stripping away the exact covalent potency gain $(\gamma+k_{\mathrm{off}})(\gamma+k_{\mathrm{inact}})/[\gamma(\gamma+k_{\mathrm{off}}+k_{\mathrm{inact}})] \approx 1 + k_{\mathrm{inact}}/\gamma$ (for $k_{\mathrm{off}} \gg k_{\mathrm{inact}}$). Across isogenic CRISPR knock-in TMD8 cells (72 h `GI50`, top `5000 nM`):
   - **Covalent BTKi ($n = 3$)**: `C481S/WT` fold-shift median **`357.1×`** (`Ibrutinib 3 → 721 nM [240×]`, `Acalabrutinib 14 → >5000 nM [>357×]`, `Zanubrutinib 3 → >5000 nM [>1667×]`).
   - **Non-covalent BTKi ($n = 4$)**: median **`1.30×`** (`1.00×–1.35×`; Mann-Whitney vs covalent **AUROC = 1.000, two-sided $p = 0.0571$, one-sided $p = 0.0286$**).
   - **BTK PROTACs ($n = 2$)**: median **`2.29×`** (`NX-5948: 3 → 4 nM [1.33×]`, `NX-2127: 12 → 39 nM [3.25×]`).
   - **Boundary 2 PK Nuance (`Joseph et al. eLife 2024`, `PMC11677227`)**: In patients, whether `C481S` or `L528W` emerges depends on plasma PK exposure relative to $K_i^{\mathrm{rev}}$: short-$t_{1/2}$ `ibrutinib/acalabrutinib` select `C481S`, whereas longer-exposure `zanubrutinib/tirabrutinib` maintain enough reversible trough occupancy on `C481S` to select `L528W` instead.

---

### 3.2 Module 2 — Kinase-Dead Scaffolding Paradox, Causal $k_{\mathrm{deg}}$ Knockout, & **Brutal Falsification #1**

| Drug (TMD8 CRISPR 72 h `GI50`, nM; slide-read) | `WT` | `C481S` | `V416L*` (kinase-dead) | `T474I` (gatekeeper) | `L528W*` (kinase-dead) | Max Fold (non-`C481`) |
|---|---:|---:|---:|---:|---:|---:|
| `Ibrutinib` (cov) | `3` | `721` | **`1`** | `16` | `377` | `125.7×` |
| `Acalabrutinib` (cov) | `14` | `>5000` | `290` | `220` | **`17`** | `20.7×` |
| `Zanubrutinib` (cov) | `3` | `>5000` | **`2`** | `107` | `>5000` | `>1667×` |
| `Pirtobrutinib` (nc) | `26` | `35` | `4439` | `>5000` | `>5000` | **`>192.3×`** |
| `Vecabrutinib` (nc) | `206` | `260` | `>5000` | `>5000` | `>5000` | `>24.3×` |
| `Fenebrutinib` (nc) | `30` | `30` | `2042` | `1483` | `393` | `68.1×` |
| `Nemtabrutinib` (nc) | `127` | `170` | `441` | `649` | `393` | `5.1×` |
| **`NX-5948` (PROTAC)** | `3` | `4` | **`5`** | **`6`** | **`13`** | **`4.3×`** |
| **`NX-2127` (PROTAC)** | `12` | `39` | **`28`** | **`18`** | **`15`** | **`2.3×`** |

1. **BRUTAL FALSIFICATION #1 (Naive Kinase-Dead Scaffolding Slogan Refuted)**:
   The blanket claim that kinase-dead BTK mutants (`V416L, L528W`, `<1%` $k_{\mathrm{cat}}/K_m$, `Montoya Science 2024`, `PMC11103405`) automatically defeat *all* occupancy inhibitors is **directly falsified**: `Ibrutinib` kills `V416L` at **`1 nM`**, `Zanubrutinib` kills `V416L` at **`2 nM`**, and `Acalabrutinib` kills `L528W` at **`17 nM`**! Resistance requires **both** nonzero scaffold readout $a_{\mathrm{scaf}} > 0$ **and** loss of productive conformational lock (`Pirtobrutinib` `4439–>5000 nM`, `Zanubrutinib` on `L528W` `>5000 nM`).

2. **Causal $k_{\mathrm{deg}} \to 0$ Knockout at IDENTICAL Warhead (`X. Feng et al. EHA 2023 P1239`, Table 1 & Fig. 3)**:
   *(Note: `100%` vs `12.7%` is the **on-target BTK-mutant share among resistant clones**, not cellular escape probability; resistant-clone emergence rates at `3×/9×/30× IC90` are reported separately in column 2.)*

   | Agent (ENU Mutagenesis Screen in TMD8) | Resistant-Clone Emergence Rate (`3× / 9× / 30× IC90`) | BTK-Mutant Share Among Resistant Clones | Fisher Exact vs `BGB-16673` |
   |---|---|---|---|
   | `Pirtobrutinib` (non-covalent BTKi, $k_{\mathrm{deg}} = 0$) | `79.2% / 10.9% / 6.6%` | **`144 / 144` (`100.0%`)** | **$p = 5.51 \times 10^{-39}$** |
   | `Compound-ED` (**identical warhead**, E3-dead, $k_{\mathrm{deg}} = 0$) | `8.7% / 5.2% / 0.3%` | **`80 / 80` (`100.0%`)** | **$p = 1.97 \times 10^{-29}$** |
   | **`BGB-16673`** (PROTAC, $k_{\mathrm{deg}} \gg \gamma$) | **`4.6% / 0.0% / 0.0%`** | **`7 / 55` (`12.7%`)** | — |

---

### 3.3 Module 3 — Exact Two-Axis PROTAC Horizon on `BTK A428D` & Machinery Shift $\mathbf{E}_{\mathrm{mach}}$

1. **Exact Two-Axis Isomorphism with KRAS (`X. Feng et al. EHA 2023 P1239 Fig. 6A/6C`)**:

   | BTK Allele (24 h HTRF, `BGB-16673`) | `DC50` (nM) | `Dmax` (%) | Horizon $\mathcal{H}_{\mathrm{deg}} = 1 - D_{\max}$ | Implied $\mathrm{Da}_{\mathrm{deg}} = k_{\mathrm{deg}}^{\max}/\gamma$ | Clinical Status |
   |---|---:|---:|---:|---:|---|
   | `WT` | `0.7` | `96%` | `4.0%` | `24.00` | Sensitive |
   | `V416L` | `1.4` | `97%` | `3.0%` | `32.33` | Sensitive |
   | **`M437R`** | **`6.8`** *(9.7× worse!)* | **`98%`** | **`2.0%`** | **`49.00`** | **Sensitive** |
   | `T474I` | `0.8` | `95%` | `5.0%` | `19.00` | Sensitive |
   | `C481S / F / Y` | `0.4–1.1` | `94–96%` | `4.0–6.0%` | `15.7–24.0` | Sensitive |
   | `L528W` | `0.3` | `96%` | `4.0%` | `24.00` | Sensitive |
   | **`A428D`** | **`4.1`** *(tighter than `M437R`!)* | **`62%`** | **`38.0%`** | **`1.63`** | **CLINICALLY RESISTANT** (`Wong Leukemia 2024`; `Sievers Cancer Discov. 2026` 2/5 pts) |

2. **Cell-Context Machinery Shift $\mathbf{E}_{\mathrm{mach}}$ (`Zorba PNAS 2018` via `W. Du 2026 Fig. 4B`)**:
   Across the exact same 7 BTK PROTACs (`PROTAC 5–11`) in **Ramos vs THP-1**: floor rises in **`7/7`** (median **`15.0% → 30.0%`**, exact two-sided Wilcoxon **$p = 0.0156$**) and quantifiable `DC50` right-shifts in **`6/6`** degraders (median **`20.8×`**, exact two-sided Wilcoxon **$p = 0.0312$**; `PROTAC 5` THP-1 `>10 μM` censored).

---

### 3.4 Module 4 — **BRUTAL FALSIFICATION #2**: Blind 51-Pair Cross-Kinome Proteomics Audit (`W. Du Nat Commun 17, 2026`)

| Zero-Parameter / Non-Circular Predictor vs Observed `1 μM` Residual ($n = 51$ pairs) | Spearman $\rho$ | $p$-value | Within-Degrader Breakdown (`Foretinib-VHL` / `Foretinib-CRBN` / `TAE684-CRBN`) | Verdict |
|---|---:|---:|---|---|
| Binary target $K_D$ alone (nM) | `+0.302` | `0.0314` | `+0.562 (p=0.046)` / **`+0.063 (p=0.816)`** / **`+0.037 (p=0.871)`** | **Weak pooled; collapses in 2/3 degraders** |
| Endogenous half-life $t_{1/2} = \ln 2 / \gamma$ alone | **`+0.176`** | **`0.2175`** | `-0.193` / `+0.382` / `+0.090` | **DECISIVELY FALSIFIED** |
| Target copy number (`CN`) | `-0.195` | `0.1694` | — | **FAILS** |
| Constant-$k_{\mathrm{cat}}$ Damköhler ($f_{\mathrm{occ}} \cdot t_{1/2}$) | **`-0.081`** | **`0.5727`** | `-0.501 (p=0.081)` / **`+0.112`** / **`+0.028`** | **DECISIVELY FALSIFIED** |
| Paired `Foretinib-VHL` vs `Foretinib-CRBN` on same 11 kinases | Med `0.750` vs `0.680` | `0.5332` | Target-by-target E3 preference flips wildly | **Ternary specificity dominates** |

- **Kill examples**: Under `TAE684-CRBN`, weak-binding fastest-turnover `WEE1` ($K_D=935\,\mathrm{nM}, t_{1/2}=2.7\,\mathrm{h}$) degrades to **`0.175`**, whereas 62× tighter, 21× slower `MAPK7` ($15\,\mathrm{nM}, 56.5\,\mathrm{h}$) stalls at **`0.794`** (and under `Foretinib-CRBN`, `FER`, $K_D=17\,\mu\mathrm{M}$, reaches **`0.290`**).
- **Hook reversals (`1 μM > 100 nM + 0.01`)**: **`4/45`** pairs (`EPHB4 +0.020`, `PIP4K2C +0.100`, `AURKB +0.020`, `CDK7 +0.043`), confirming **Boundary 4**.

---

### 3.5 Module 5 — **EXPLICIT SELF-AUDIT RETRACTION** of 42-Trace BET Fit & Retained Endpoint Ordering (`Riching 2018` / `W. Du 2026 Fig. 2A`)

> **ADVERSARIAL AUDIT RETRACTION**: An earlier draft claimed that fitting `k_deg` on `t ≤ 1.5 h` and predicting `t = 5.0 h` across the 42 curves in `W. Du et al. (2026) MOESM4.xlsx Fig. 2A` constituted a blind ODE extrapolation (`R² = 0.872`, Wilcoxon `p = 2.27 × 10⁻¹³`). Direct diagnostic inspection reveals this test is **artifactual and is hereby retracted**:
> 1. `Du 2026 Fig. 2A` curves are **noiseless mono-exponential trajectories reconstructed from Riching et al. (2018)'s published fit parameters**, not raw experimental traces: a 2-parameter free-plateau mono-exponential fit on `t ≤ 1.5 h → 5.0 h` achieves **`R² = 0.99999859` (`max |err| = 9.44 × 10⁻⁴`)**!
> 2. A zero-parameter `"last 1.5 h value"` baseline already attains **Spearman $\rho = +0.9869$**, and `p = 2.27 × 10⁻¹³` is identically **$2^{-42}$** because closed decay ($\gamma = 0$) systematically underpredicts any positive plateau.

**What DOES survive cleanly (non-circular comparison of published Riching 2018 saturating `1 μM` endpoints & exact mono-exponential $k_{\mathrm{deg}} = (1 - h_\infty)\lambda$ vs independent Zecha 2018 HeLa SILAC $t_{1/2}$)**:

| `1 μM` Saturating Endpoint | $t_{1/2}$ (HeLa SILAC) | Riching $k_{\mathrm{deg}}$ ($\mathrm{h}^{-1}$) | $\mathcal{H}_{\mathrm{deg}}^{\mathrm{ss}}$ (HeLa $\gamma$) | Riching `@5h` | Ratio `Obs@5h / H_deg^ss` |
|---|---:|---:|---:|---:|---:|
| `dBET1` — `BRD2` | `20.8 h` | `1.195` | `0.027` | **`0.141`** | **`5.20×`** |
| `dBET1` — `BRD4` | `41.0 h` | `1.125` | `0.015` | **`0.072`** | **`4.86×`** |
| `dBET1` — `BRD3` | `52.2 h` | `1.081` | `0.012` | **`0.063`** | **`5.19×`** |
| `MZ1` — `BRD2` | `20.8 h` | `2.147` | `0.015` | `0.050` | `3.27×` |
| `MZ1` — `BRD3` | `52.2 h` | `1.482` | `0.009` | `0.050` | `5.63×` |
| `MZ1` — `BRD4` | `41.0 h` | `2.093` | `0.008` | `0.040` | `4.99×` |

Under saturating `1 μM dBET1` (shared $\alpha_{\mathrm{tern}}=0.2$ and Riching $k_{\mathrm{deg}}=1.08\text{–}1.20\,\mathrm{h}^{-1}$), published Riching 2018 residuals order strictly by independent endogenous $\gamma = \ln 2/t_{1/2}$ (`BRD2 0.141 > BRD4 0.072 > BRD3 0.063`) while exposing a constant **`4.86×–5.20×`** HEK293-vs-HeLa cell-context scale offset (**Boundary 1**).

---

### 3.6 Module 6 — Empirical Residual Floors (`WEE1 → pCDK1`, `BRUIN`) & Ploidy-Governed E3 Escape

1. **Empirical Linear-Regression Intercept (`W. Du 2026 Fig. 5B`, $n = 20$ `WEE1` PROTACs)**:
   $\mathrm{pCDK1}(\%) = \mathbf{31.2\%} + 0.493 \times \mathrm{WEE1}(\%)$ (**Spearman $\rho = +0.829, p = 6.34 \times 10^{-6}$**, Pearson $r = +0.785$), leaving `38–39%` `pCDK1` even when `WEE1 = 21–23%` (plus hybrid-warhead `#8`: `WEE1 = 108%` undegraded yet `pCDK1 = 80%`). *Attribution note*: `31.2%` is an empirical OLS intercept consistent with parallel CDK1 phosphorylation (`PKMYT1` hypothesized in literature), but direct `PKMYT1` perturbation is required to prove causal attribution.
2. **Clinical vs Cell-Line Escape Topology (`Sievers Cancer Discov. 2026`, `Schroder Nat. Commun. 2024`, `Brown Blood 2026`)**:
   - In `BRUIN` Ph1/2 (`n=88` paired baseline/PD, `Brown Blood 147(1):24, 2026`, `PMC12824664`): `44%` acquired `BTK` mutations, `24%` acquired **other-gene alterations** (including `TP53`, `PLCG2`, `PIK3CA`), and `32%` had no detectable acquired mutations. Crucially, `TP53` acts on apoptotic/death thresholds rather than forming a dark subspace of the BTK Markov generator, whereas `PLCG2` (and `1/5` `PLCG2/CARD11` in `Sievers 2026`) represents a downstream BCR bypass.
   - Ploidy asymmetry: X-linked 1-hit `BTK A428D` (`2/5`) outpaces autosomal 2-hit recessive `CRBN` (`0/5`) in human CLL, whereas LOH-unstable TMD8 cells lose `CRBN` (`100×` shift) and are rescued by pan-essential `DCAF1` (`DBt-10`).

---

### 3.7 Module 7 — Phase 3 Human CLL Clinical Patterns (`FLAIR` 3-Arm *NEJM* 2025) & Exploratory `GLOW` Caveat (*Lancet Oncol.* 2023)

*(Observable note: Clinical `uMRD` is a disease-burden threshold endpoint, NOT a direct measurement of linear resolvent $A(c)$.)*

| Clinical Trial / Arm | Clinical Regimen / Context | CR | Undetectable MRD (uMRD) | Reported Outcome & Confounders |
|---|---|---:|---:|---|
| `Sun Blood 2020` (`Acalabrutinib` mono, $n=48$) | Continuous BTKi | `8.3%` | `2.1%` | `89.6%` (2-yr, continuous drug) |
| **`FLAIR` Phase 3** (`Ibrutinib` mono, $n=263$; Munir *NEJM* 393, 1177, 2025) | Continuous BTKi arm | Low | **`0.0%` (`0/263`, 2-yr BM)** | `79.0%` 5-yr PFS \| Deaths `9.9%` (`26/263`; `8` sudden deaths) |
| **`FLAIR` Phase 3** (`FCR`, $n=263$; Munir *NEJM* 393, 1177, 2025) | Chemoimmunotherapy comparator arm | High | **`48.3%` (`127/263`, 2-yr BM)** | `58.1%` 5-yr PFS \| Deaths `14.8%` (`39/263`; `4` sudden deaths) |
| **`FLAIR` Phase 3** (`Ibrutinib + Venetoclax`, $n=260$; Munir *NEJM* 393, 1177, 2025) | **MRD-guided** BTKi + `BCL-2i` | High | **`66.2%` (`172/260`, 2-yr BM)** | `93.9%` 5-yr PFS (`HR=0.29` vs Ibr, `0.13` vs FCR) \| Deaths `4.2%` (`HR = 0.41` vs Ibr, `0.26` vs FCR; `3` sudden deaths) |
| `CAPTIVATE FD` (`Ibr + Ven`, $n=159$; Tam *Blood* 139, 3278, 2022) | Fixed-duration BTKi + `BCL-2i` | `55–56%` | `60% BM / 77% PB` | `95%` 2-yr PFS \| `98%` OS (fixed-duration) |
| `GLOW` Phase 3 (`Ibr + Ven`, $n=106$; Niemann *Lancet Oncol.* 24, 1423, 2023) | Fixed-duration BTKi + `BCL-2i` | High | `55% PB` (EOT+3m) | Exploratory MRD+ 2-yr post-EOT PFS: `IGHV-m` `92.3%` ($n=14$) vs `IGHV-u` `67.0%` ($n=16$) |

- **Qualitatively Consistent Phase 3 Pattern (`FLAIR`, $N = 786$ 3-arm trial)**: Continuous `Ibrutinib` yielded `0.0%` (`0/263`) 2-yr BM uMRD, `FCR` yielded `48.3%` (`127/263`), and MRD-guided `Ibrutinib + Venetoclax` yielded `66.2%` (`172/260`, $P < 0.001$); 5-yr PFS was `93.9%` vs `79.0%` (`Ibr`, `HR = 0.29`) and `58.1%` (`FCR`, `HR = 0.13`); all-cause deaths were `4.2%` (`11/260`) vs `9.9%` (`26/263`, OS `HR = 0.41`, `59%` relative hazard reduction `1 − HR` / `58%` crude relative difference) and `14.8%` (`39/263`, `HR = 0.26`). *Confounders explicitly disclosed*: `FLAIR` uses MRD-guided stopping (not fixed-duration occupancy holding), and overall mortality includes sudden cardiac deaths (`8` on continuous ibrutinib vs `4` on FCR vs `3` on I+V).
- **Exploratory Clinical Observation (`GLOW`, Niemann *et al.*, *Lancet Oncol.* 24, 1423, 2023)**: Among patients remaining MRD+ at 3 mo post-EOT, `IGHV-mutated` CLL had `92.3%` 2-yr post-EOT PFS ($n=14$, 95% CI `56.6–98.9%`) vs `67.0%` in `IGHV-unmutated` ($n=16$, 95% CI `37.9–84.7%`) despite lower overall uMRD (`41%` vs `60%`). Overlapping CIs and binary MRD status cannot separately identify initial burden $N_0$ and regrowth rate $g$; this is an exploratory observation consistent with slower growth of `IGHV`-mutated CLL (known since 1999), not a quantitative proof of $N(T)=N_0 e^{gT}$.

---

## 4. Final Verdict on *"Relations Prior to Objects"* (`关系先于对象`)

1. **What IS truly universal across unrelated protein families (zero new target-specific parameters)**:
   - The **exact same 6 relational laws** in [`OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean)—$N$-state open resolvent well-posedness and inverse-positivity (`open_system_matrix_resolvent_wellposed`), hyperbolic horizon (`horizonSS`), finite-time flow (`finiteTimeHorizonFlow`), two-axis potency-vs-floor orthogonality (`ic50OFF` vs `horizonSS`), dark-subspace invariance (`matrix_dark_channel_invariance_and_pathway_horizon`), and the two-threshold cytostasis-vs-death dichotomy (`two_threshold_cell_fate_dichotomy_and_persister_trap`)—apply cleanly as algebraic/analytic operator laws across a **small GTPase (`KRAS`)**, a **Tec-family tyrosine kinase (`BTK`)**, **bromodomain readers (`BRD2/3/4`)**, and a **cell-cycle kinase (`WEE1`)**, provided clinical/cellular observables (viability, `p-ERK`, `uMRD`, mutation shares) are kept strictly distinct from linear resolvent coordinates.
2. **What is strictly object-specific (and why the 6 boundaries are indispensable)**:
   - **Boundary 1 rules every target family**: Bare test-tube constants ($k_-^{\mathrm{intr}}$ in KRAS; binary $K_D$ or HeLa SILAC $t_{1/2}$ in TPD) fail across targets because composite in-cell catalytic/machinery operators (`37°C + NF1 + RGS3` in KRAS; ternary $\alpha_{\mathrm{tern}} k_{\mathrm{ub,cat}}$ & $\mathbf{E}_{\mathrm{mach}}$ in TPD) vary by `2–3` orders of magnitude.
   - **Operational sharp edges** revealed across families: (i) **incomplete ON blockade & non-monotonic Hook effect** (Boundary 4), (ii) **gene ploidy / X-linkage vs autosomal 2-hit recessiveness** governing target-vs-E3 escape order (Boundary 3), and (iii) **clinical stopping rules, cardiotoxicity, and clonal regrowth rate $g$** separating clinical endpoints from linear target occupancy (Boundary 6).
