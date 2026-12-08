# Empirical Kill-Test of the Pre-Contact Kinetic Horizon ($\mathcal{H}_{\mathrm{kin}}$), Two-Axis Escape Separation, and Four Combination Strategies in KRAS

> **Branch**: `feat/universal-escape-physics` (baseline `feat/prl-submission-v3` untouched)
> **Reproducible audit script**: [`kras_kinetic_horizon_audit.py`](src/kras_kinetic_horizon_audit.py) (exit code 0, zero synthetic data; all 6 primary datasets downloaded directly from Springer Nature OA CDN and EBI Europe PMC supplementary endpoints)
> **Epistemic rule**: Brutal scientific honesty. Every quantitative discrepancy, scale mismatch, double-mutant epistasis anomaly, mechanistic falsification, and exterior boundary of the mother object is reported upfront alongside confirmations.

---

## 0. The Reduced Mother Object Under Test

Stripped by Occam's razor to its irreducible relational operator (open-system target birth–conformational-cycling–turnover resolvent vs cellular death/survival threshold):

$$A(c) = \gamma S_{\mathrm{tot}}\,\mathbf{a}^\top \Big(\gamma\mathbf{I} - \mathbf{W}_{\mathrm{conf}}(c) + \mathbf{R}_{\mathrm{drug}}(c;\,\mathbf{E}_{\mathrm{mach}})\Big)^{-1}\mathbf{p}, \qquad A(c) \lessgtr A_{\mathrm{crit}}$$

Specializing to the minimal 2-state active/inactive target (`ON` $\equiv O$, `OFF` $\equiv C$) with unmeasured nascent de novo GTP-loading fraction $p_O \in (0, 1]$ (distinct from drug-free steady-state occupancy $O_0 = (\gamma p_O + k_+)/(\gamma + k_- + k_+)$), turnover rate $\gamma = \ln 2 / t_{1/2,\mathrm{turnover}} = 5.251 \times 10^{-4}\,\mathrm{min}^{-1}$ ($t_{1/2} = 22\,\mathrm{h}$), effective live-cell hydrolysis rate $k_-^{\mathrm{eff}}$, nucleotide exchange rate $k_+$, and OFF-state trapping (reversible $K_{\mathrm{eff}}$ or covalent $k_{\mathrm{inact}}$):

1. **Steady-State Pre-Contact Kinetic Horizon ($c \to \infty$, $T \gg 1/\gamma$)**:
   $$\frac{\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}}{p_O} \equiv \frac{1}{p_O}\lim_{c \to \infty} \frac{O_{\mathrm{ss}}(c)}{S_{\mathrm{tot}}} = \frac{1}{1 + k_-^{\mathrm{eff}}/\gamma}$$
2. **Finite-Time Assay Horizon at Duration $T$**:
   $$\frac{O_\infty(T)}{O(0)} = \frac{\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}}{O(0)} + \left(1 - \frac{\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}}{O(0)}\right)e^{-(k_-^{\mathrm{eff}} + \gamma)T}$$
3. **Two-Axis Separation ($\mathrm{IC}_{50}^{\mathrm{app}}$ vs Floor)**:
   $$\mathrm{IC}_{50}^{\mathrm{app}} = \frac{K_{\mathrm{eff}}}{1 + \mathrm{Da}_{\mathrm{cov}}}\left(1 + \frac{k_+}{k_-^{\mathrm{eff}} + \gamma}\right), \qquad \mathrm{Da}_{\mathrm{cov}} = \frac{k_{\mathrm{inact}}}{\gamma}$$
   - **Axis 1 ($k_-^{\mathrm{eff}} \downarrow$ to $\lesssim \gamma$)**: Raises the **uninhibitable high-dose floor** $\mathcal{H}_{\mathrm{kin}}$ even as $c \to \infty$, independent of $K_{\mathrm{eff}}$ or $k_+$.
   - **Axis 2 ($k_+ \uparrow$ with $k_-^{\mathrm{eff}} \gg \gamma$)**: Right-shifts $\mathrm{IC}_{50}^{\mathrm{app}}$ linearly in $k_+$, **without** raising the saturating floor ($\mathcal{H}_{\mathrm{kin}} \approx 0$); reversed by cutting $k_+$ (serum deprivation / `SHP2i`) or increasing covalent trapping $k_{\mathrm{trap}} = (k_{\mathrm{inact}}/K_I)c \gg k_+$.
   - **OFF $\to$ ON Modality Inversion**: Switching to an ON-state trap eliminates the $k_+$-driven escape axis (even flipping hyper-exchange alleles to hypersensitive).

---

## 1. Executive Kill-Test Scorecard

| # | Prediction / Mechanism Tested | Primary Public Dataset(s) | Quantitative Result | Verdict |
|---|---|---|---|---|
| **M1** | Purified $k_-^{\mathrm{intr}}$ vs live-cell $k_-^{\mathrm{eff}}$ scale check | Lito *Nature* 2024 (`MOESM10`, 12 alleles) + Kim *Nature* 2023 (`Fig. 4c`) | Purified $k_-^{\mathrm{intr}}$ is **8.2×–158.8× slower** than live-cell $k_-^{\mathrm{cell}}$ (`G12V` 158.8×, `Q61H` 96.9×, `G12C` 49.6×); rank order preserved ($\rho = -0.825, p = 0.0018$) | **SCALE REFINED** (composite `37°C + NF1/RASA1 + RGS3 + assay` gap, never bare $k_-^{\mathrm{intr}}$) |
| **M2** | Causal $k_-$ knockout (`+A59G`) at identical $K_d$ | Kim *Nature* 2023 (`ED Fig. 2f/2g`, `ED Fig. 9i` 72 h) | 6/6 alleles: 2 h GTP floor `5.04% → 80.45%` (exact two-sided Wilcoxon $p = 0.0312$, one-sided $0.0156$); 72 h ($3.27\,t_{1/2}$) viability `18.3% → 75.2–79.7%` | **CONFIRMED** (single `A59G` epistasis anomaly resolved) |
| **M3** | Two-axis separation ($k_- \downarrow$ [floor] vs $k_+ \uparrow$ [$\mathrm{IC}_{50}$ only]) | Kim 2023 (`Fig. 4b`, `3c`, `4a`) + Kohsaka *Cancer Res. Commun.* 2025 (`Table S7`, 119 variants, 5 d viability) | Post-classification of pre-labeled hydrolysis-dead alleles (no paired live-cell $k_-$): **AUROC = 1.000** in `Kim 4b` ($n=4$ vs $13$, exact two-sided $p=0.00084$), `Kim 4a` ($n=3$ vs $21$, exact two-sided $p=9.88\times 10^{-4}$, one-sided $4.94\times 10^{-4}$; normal-approx $0.0034$), and `Kohsaka 5d` ($n=4$ vs $17$ curated, exact two-sided $p=0.00033$; vs all 115 remaining `AUROC = 0.859`, exact $p = 0.011$; cycling viability median `0.059` is `6.6–8.7×` above cycling-group GTP `0.68–0.89%`); 5/5 `G4/G5` mutants shift $\mathrm{IC}_{50}$ up to **34×** at `2.0–4.9%` floor | **CONFIRMED (POST-CLASSIFICATION)** (plus WT KRAS nonlinear cascade `pERK 63.6% vs 6.0%`, AUROC = 0.984, exact permutation two-sided $p = 6.82 \times 10^{-9}$, asymp. $1.07 \times 10^{-6}$, separate `HRAS/NRAS` paralogs) |
| **M4** | Covalent kinetic competition ($k_{\mathrm{trap}}$ vs $k_+^{\mathrm{EGF}}$) & serum deprivation | Zhang *Cancer Discov.* 2024 (`PMC11372373`, 5 G12Ci) + Kim 2023 (`ED Fig. 9e`, 8 lines) | $k_{\mathrm{inact}}/K_I$ vs H358 2 h $\mathrm{IC}_{50}$: $\rho = -0.900$ ($p = 0.0374$); `D3S-001` saturates capture (`97%`, hits hydrolysis ceiling $t_{1/2} = 5.8\,\mathrm{min}$); 0% FBS sensitizes **7/7** cycling lines `3.5×–323×` vs **`CALU6 (Q61K)` 1.0×** even at 5 d | **CONFIRMED** |
| **M5** | OFF $\to$ ON DMS inversion, Sotorasib vs Adagrasib, & `RMC-7977` GAP twist | Kim 2023 (`ED Fig. 4c–d`), Aronchik 2026 (`RMC-7977`), Feng *PNAS* 2022 (`Table S1/S4`), Lito 2024 (`Fig. 5d`) | OFF $\to$ ON hyper-exchange collapse ($n=240$, $p = 6.81 \times 10^{-27}$; 10-allele sign flip $p = 0.0039$); Sotorasib > Adagrasib kinetic shift; **Twist & Residual**: `RMC-7977` accelerates purified `G12D` hydrolysis **26.8× in vitro** (`1.65×` vs live-cell `k_cell`), yet retains **`8.3%`** on `G12D` (`IC50 = 3.9 nM`, `~2,560× IC50`) and **`19.6%`** on `Q61L` at `10 μM` (not an ideal $\mathcal{H}=0$ cut; `+A59G` lifts `G12D` `8.3% → 39.9%`) | **CONFIRMED + 3 REFINEMENTS** (double-mutant epistasis; in-vitro vs live-cell GAP ratio; non-zero ON residual) |
| **M6** | `SHP2i` (`11a-1`) allelic decoupling via SOS1 leverage | Gebregiworgis *Nat. Commun.* 2021 (`Fig. 2d` NMR + `Fig. 1b` $\mathrm{IC}_{50}$) | SOS1 fold-acceleration: `WT 20.4×, G12V 8.7×, G12D 5.1×, G12C 2.3×` vs **`Q61H 0.93×`** → `OCIP236 (Q61H)` $\mathrm{IC}_{50} = 79.6\,\mu\mathrm{M}$ (**7.2× resistant** vs `P411T1 G12V` $11.1\,\mu\mathrm{M}$) | **CONFIRMED** (sharp allele boundary) |
| **M7** | Four combinations: `SHP2i`, `CDK4/6i`, `eIF4Ai`, `ER-stress/UPR` | `PMC8560773`, `PMC12847887` (Dec 2025), `PMC10425214` (*JCI* 2023), `PMC10720158` (*Science*) | `SHP2i`: confirmed w/ allele boundary; `CDK4/6i`: in vitro cytostasis, **fails in vivo KPC**; `eIF4Ai`: **0% effect on KRAS/p-ERK** (acts on `BCL-2/MCL1` $A_{\mathrm{crit}}^{\mathrm{death}}$); `ER-stress`: **naive agonism inverted** (need **`IRE1α` inhibition**) | **2 CONFIRMED w/ BOUNDARIES; 2 MECHANISTICALLY FALSIFIED / INVERTED** |

---

## 2. Detailed Quantitative Audit & Honest Discrepancy Analysis

### 2.1 Module 1 — The 8.2×–158.8× In Vitro vs Live-Cell Hydrolysis Scale Gap (`37°C` + `NF1` + `RGS3` + Assay Context)

Raw 0–90 min orthophosphate-sensor GTP hydrolysis curves from Lito *Nature* 2024 (`MOESM10`, Extended Data Fig. 3b, room temperature) compared directly against Kim *Nature* 2023 (`Fig. 4c`) live-cell split-luciferase inactivation rates $k_-^{\mathrm{cell}}$ and turnover $\gamma = 5.251 \times 10^{-4}\,\mathrm{min}^{-1}$. Because nascent loading $p_O \in (0, 1]$ is unmeasured and distinct from drug-free steady occupancy $O_0$, the table reports the **parameter-free normalized horizon** $\mathcal{H}_{\mathrm{ss}}/p_O = (1 + k_-/\gamma)^{-1}$:

| Allele | $k_-^{\mathrm{intr}}$ ($\mathrm{min}^{-1}$) | $k_-^{\mathrm{intr}}/\gamma$ | $\mathcal{H}_{\mathrm{ss}}/p_O$ (intr) | Live-cell $k_-^{\mathrm{cell}}$ ($\mathrm{min}^{-1}$) | Cell / Intr | $\mathcal{H}_{\mathrm{ss}}/p_O$ (cell) | $k_{\mathrm{CYPA:TCI}}$ ($\mathrm{min}^{-1}$) | TCI / Intr | TCI / Cell |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `G13C` | `0.01012` | `19.27` | `4.9%` | `0.08330` | **8.2×** | `0.63%` | `0.03065` | `3.03×` | `0.37×` |
| `WT` | `0.00729` | `13.89` | `6.7%` | `0.21130` | **29.0×** | `0.25%` | `0.01602` | `2.20×` | `0.08×` |
| `K117N` | `0.00408` | `7.78` | `11.4%` | — | — | — | `0.01768` | `4.33×` | — |
| `G12D` | `0.00383` | `7.30` | `12.0%` | `0.06230` | **16.2×** | `0.84%` | `0.10274` | **26.80×** | **1.65×** |
| `G12C` | `0.00118` | `2.25` | `30.8%` | `0.05854` | **49.6×** | `0.89%` | `0.00725` | `6.14×` | `0.12×` |
| `Q61H` | `0.00077` | `1.46` | `40.7%` | `0.07420` | **96.9×** | `0.70%` | `0.00024` | `0.31×` | `0.00×` |
| `G12A` | `0.00066` | `1.26` | `44.2%` | — | — | — | `0.03419` | `51.51×` | — |
| `G12V` | `0.00049` | `0.92` | `52.0%` | `0.07702` | **158.8×** | `0.68%` | `0.00670` | `13.82×` | `0.09×` |
| `G12S` | `0.00035` | `0.66` | `60.2%` | — | — | — | `0.01478` | `42.66×` | — |
| `A59T` | `0.00021` | `0.39` | `71.9%` | — | — | — | `0.00000` | `0.00×` | — |
| `Q61L` | `0.00020` | `0.37` | `72.8%` | — | — | — | `0.00004` | `0.21×` | — |
| `G12R` | `<0.00021`* | `<0.40` | `71–100%` | — | — | — | `0.00371` | — | — |

*\*`G12R` raw DMSO release over 90 min is flat near assay noise (start `0.0118` → end `0.0309`, net `1.9%`, linear bound $\le 2.1 \times 10^{-4}\,\mathrm{min}^{-1}$, exponential fit `0.0000`). Note also `G13D` (present in Kim Fig. 4c, absent in Lito MOESM10): $k_-^{\mathrm{cell}} = 0.05344\,\mathrm{min}^{-1}$ ($t_{1/2} = 13.0\,\mathrm{min}$, $\mathcal{H}_{\mathrm{ss}}/p_O = 0.97\%$). Live-cell `D3S-001` saturation on H358 `G12C` (`PMC11372373`) gives $\max k_{\mathrm{obs}} = 0.120\,\mathrm{min}^{-1}$ ($t_{1/2} = 5.8\,\mathrm{min}$).*

**Brutal Discrepancy & Structural Resolution**:
- **What fails naively**: Plugging purified room-temperature $k_-^{\mathrm{intr}}$ directly into $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}/p_O = 1/(1 + k_-/\gamma)$ spans `4.9–60.2%` across the 7 cycling/hyper-exchange alleles (`G13C 4.9%`, `G12D 12.0%`, `G12C 30.8%`, `Q61H 40.7%`, `G12A 44.2%`, `G12V 52.0%`, `G12S 60.2%`; Switch-II `A59T` is `71.9%`)—far above observed `2 h` GTP residuals on slow-hydrolysis alleles (`0.1–9.5%`, `G12V 22.7%`).
- **Physical cause**: The rate entering $\mathbf{W}_{\mathrm{conf}}$ in a live cell is **not** bare purified $k_-^{\mathrm{intr}}(25^\circ\mathrm{C})$, but the composite live-cell inactivation rate incorporating `37°C` temperature, canonical GAPs (`NF1/RASA1`), non-canonical GAP **`RGS3`** (Li et al., *Science* 2021, `PMC9295010`), and assay platform differences (NOT `RGS3` alone):
  $$k_-^{\mathrm{eff}} = k_-^{\mathrm{intr}}(37^\circ\mathrm{C}) + k_-^{\mathrm{NF1/RASA1}} + k_-^{\mathrm{RGS3}}$$
  This yields $k_-^{\mathrm{cell}} \approx 0.053\text{–}0.120\,\mathrm{min}^{-1}$ ($k_-^{\mathrm{cell}}/\gamma \approx 100\text{–}230 \implies \mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}/p_O \le 0.97\%$). Note honestly that 5-day cellular viability on cycling alleles in Kohsaka 2025 has median `0.059` (`6.6–8.7×` higher than cycling-group paired live-cell GTP $\mathcal{H}^{\mathrm{ss}}/p_O = 0.68\text{–}0.89\%$), because viability is a time-integrated cell-fate observable rather than direct $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}$; moreover, `G12R`, `Q61K/L/R` lack paired Kim Fig. 4c live-cell $k_-$ measurements.
- **Resolving the `Q61H` puzzle**: `Q61H` is *not* hydrolysis-dead — its intrinsic $k_-^{\mathrm{intr}}$ (`0.00077 min⁻¹`) exceeds `G12V` (`0.00049 min⁻¹`) and its live-cell $k_-^{\mathrm{cell}}$ (`0.0742 min⁻¹`) matches `G12V` (`0.0770 min⁻¹`).

---

### 2.2 Module 2 — Causal Knockout of $k_-$ at Identical $K_d$ (`+A59G`, Steady-State Check)

Kim *Nature* 2023 (`ED Fig. 2g`) proved that introducing `A59G` into KRAS leaves `BI-2865` binding affinity ($K_d$) unchanged while abolishing GTP hydrolysis (both intrinsic and `RGS3`, Li *Science* 2021).

1. **Acute 2 h GTP floor (`ED Fig. 2f`, 10 μM `BI-2865`)**: Across **6/6 cycling alleles** (`G12C, G12D, G12V, G13C, G13D, Q61H`), `+A59G` lifts the residual KRAS-GTP floor from median **`5.04%`** (`0.40–22.69%`) to **`80.45%`** (`60.51–121.36%`; $\Delta = +56.5\%$ to $+98.7\%$; exact two-sided Wilcoxon $p = 0.0312$ [$1/32$], one-sided $p = 0.0156$; paired $t = 12.49$, $p = 6.0 \times 10^{-5}$).
2. **Steady-state 72 h growth (`ED Fig. 9i`, H358 dox-inducible `G12C/A59G`)**: At $T = 72\,\mathrm{h} = 3.27\,t_{1/2,\mathrm{turnover}}$, only $e^{-\gamma T} = 10.3\%$ of pre-existing KRAS survives; ~90% of cellular KRAS is newly synthesized under continuous drug. At `10 μM`, parental `G12C` (`0 ng/mL` dox) drops to **`18.3%`** viability while `G12C/A59G` (`1 / 2.5 / 5 ng/mL` dox) remains at **`75.2% / 79.5% / 79.7%`**, consistent with persistent de novo signaling beyond a 2 h transient.
3. **Honest anomaly resolved (Single `A59G` vs Double `G12X/A59G`)**: In Kohsaka 2025 (`Table S7`), single-mutant `A59G` is *sensitive* (`0.063` at 10 μM; `A59S = 0.063`, `A59T = 0.126`, `A59E = 0.319`). Why? Westover lab (*Biochemistry*, `PMC8691853`) showed that **single `KRAS A59G`** retains WT-like intrinsic hydrolysis *and* loses SOS1-catalyzed exchange; only when paired with a GAP-dead `G12X/G13X/Q61H` background does `A59G` abolish both intrinsic and `RGS3` catalysis (`PMC9295010`).

---

### 2.3 Module 3 — Two-Axis Separation Across Four Independent Datasets (Post-Classification & Observable Distinction)

| Dataset & Readout | Pre-Labeled Hydrolysis-Dead ($k_- \downarrow$: `G12R, Q61K/L/R`) | Hyper-Exchange ($k_+ \uparrow$: `G13X, L19F, K117N, A146X`) | Cycling `G12X + Q61H` | Post-Classification Separation (Exact Two-Sided MWU) |
|---|---|---|---|---|
| **Kim 2023 `Fig. 4b`** (24 alleles, 2 h HEK293, `10 μM` GTP) | med **`104.1%`** (`44.4–124.3%`, $n=4$) | med **`0.3%`** (`0.1–9.8%`, $n=6$, $p=0.0095$) | med **`7.6%`** (`0.1–22.7%`, $n=7$, $p=0.0061$) | $n=4$ vs $13$: **AUROC = 1.000** (exact two-sided $p = 0.00084$, one-sided $0.00042$) |
| **Kim 2023 `Fig. 3c`** (Isogenic `G12C` + 5 `G4/G5` mutants) | — | All 5 shift $\mathrm{IC}_{50}$ right (up to **34×**, `K117Y: 5.5 → 185.6 nM`), yet ALL 5 hit **`2.0–4.9%`** at `1 μM` | `G12C`: `9.8%`, $\mathrm{IC}_{50} = 5.5\,\mathrm{nM}$ | **Low floor** despite 34× $\mathrm{IC}_{50}$ shift |
| **Kim 2023 `Fig. 4a`** (39 endogenous cancer lines, `10 μM` GTP) | **`77.3%`** (`PSN1 81.5%, PATC50 37.5%, CALU6 77.3%`, $n=3$) | Included in cycling MT (`DLD1, LOVO, HCT116, C125PM, WIL2NS, LS1034`) | med **`1.47%`** (`0.0–12.6%`, $n=21$) | $n=3$ vs $21$: **AUROC = 1.000** (exact two-sided $p = 9.88\times 10^{-4}$, one-sided $1/\binom{24}{3}=4.94\times 10^{-4}$; normal-approx $0.0034$) |
| **Kohsaka 2025 `Table S7`** (119 variants, **5 d = $5.5\,t_{1/2}$** 3T3 viability) | med **`0.611`** (`G12R 0.520, Q61R 0.586, Q61L 0.636, Q61K 0.713`, $n=4$) | med **`0.098`** (`0.026–0.141`, $n=10$, $p=0.0020$) | med **`0.059`** (`0.050–0.091`, `Q61H=0.088`, $n=7$, $p=0.0061$) | Curated $4$ vs $17$: **AUROC = 1.000** (exact two-sided $p = 0.00033$, one-sided $0.00017$); all $4$ vs $115$: `AUROC = 0.859` (exact $p = 0.011$) |

**Three Honest Checks on Module 3**:
1. **Unbiased census of ALL 45 transforming (`Focus ≥ 3`) single missense variants in Kohsaka 2025 `Table S7`**: Only 8/45 exceed `0.30` at `10 μM`: `G13P` (`0.719`, P-loop proline kink), `Q61K` (`0.713`), `Q61R` (`0.586`), `G12R` (`0.520`), `T58I` (`0.429`, Switch-II catalytic loop adjacent to A59/Q61), `G12W` (`0.415`, bulky Trp steric block), `K117T` (`0.397`), and `A59E` (`0.319`). Checking the `5 μM` dose reveals that `K117T` (`0.195` at `5 μM`) and `T58I` (`0.159` at `5 μM`) actually drop low at `5 μM` before rebounding at `10 μM` (pooled barcode denominator jitter), whereas `G12R` (`0.603 → 0.520`), `Q61K` (`0.823 → 0.713`), `Q61L` (`0.783 → 0.636`), `Q61R` (`0.686 → 0.586`), and `G13P` (`0.781 → 0.719`) maintain true high floors across both `5 μM` and `10 μM`. (The top 15 overall survivors in Table S7 are all Switch-II `50–75` and P-loop `9–13` tandem duplications/insertions, e.g. `A66_G75dup = 1.262`, which directly deform the Switch-II pocket/catalytic loop.)
2. **Observable distinction & cross-lab rank correlation**: First, 5-day cellular viability (`0.059` median on cycling alleles) is a time-integrated cell-fate observable, `6.6–8.7×` higher than the cycling-group normalized GTP floor (`0.68–0.89%`), and is **not** equated to $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}$. Second, raw 21-allele Spearman between Kim 2 h GTP and Kohsaka 5 d viability is only $\rho = +0.293$ ($p = 0.198$) because 17/21 cycling alleles compress into the low-signal regime and the two assays measure distinct observables (2 h biochemical GTP vs 5 d cellular viability; e.g., `G12V` is `22.7%` in 2 h GTP and `0.051` in 5 d viability, NOT a single $u(t)$ trajectory).
3. **Parallel-Isoform Empirical Readout (Kim `Fig. 4a`)**: In **15/15** `KRAS WT / UAWT` cancer lines, `10 μM BI-2865` crushes KRAS-GTP to median **`2.29%`**, yet downstream nonlinear MAPK cascade **`p-ERK`** remains at median **`63.6%`** (vs **`6.0%`** in 21 cycling KRAS-mutant lines; **AUROC = 0.984**, exact tie-aware permutation two-sided $p = 6.82 \times 10^{-9}$ [`38/C(36,15)`], asymptotic two-sided $p = 1.07 \times 10^{-6}$). Note carefully: `p-ERK` is a nonlinear cascade readout (not a direct linear projection $\mathbf{a}^\top \mathbf{x}$) and `HRAS/NRAS` are separate paralogous proteins outside the single-KRAS Markov generator (requiring an enlarged multi-paralog state space in Theorem 4).

---

### 2.4 Module 4 — Covalent Trapping Competition ($k_{\mathrm{trap}}$ vs $k_+^{\mathrm{EGF}}$) & Serum Deprivation

1. **Covalent kinetic competition (`PMC11372373`, Zhang et al. *Cancer Discov.* 2024)**: Across 5 clinical/tool G12C covalent inhibitors (`ARS-853`, `ARS-1620`, `Sotorasib`, `Adagrasib`, `D3S-001`), SPR $k_{\mathrm{inact}}/K_I$ spans **2,260-fold** (`6.33×10²` → `1.43×10⁶ M⁻¹s⁻¹`) and correlates strongly with NCI-H358 2 h $\mathrm{IC}_{50}$ (**Spearman $\rho = -0.900$, $p = 0.0374$**). Under EGF stimulation ($k_+^{\mathrm{EGF}} \sim 5 \times 10^{-3}\,\mathrm{s}^{-1}$):
   - At `100 nM`, `Sotorasib` ($k_{\mathrm{trap}} = 2.0 \times 10^{-3}\,\mathrm{s}^{-1}$, $P_{\mathrm{cap}} \approx 29\%$) and `Adagrasib` ($7.1 \times 10^{-3}\,\mathrm{s}^{-1}$, $P_{\mathrm{cap}} \approx 59\%$) lose the kinetic race against EGF-driven $k_+$, causing active KRAS rebound (`12% → 60%` and `43% → 87%`).
   - `D3S-001` ($k_{\mathrm{trap}} = 0.143\,\mathrm{s}^{-1} \gg k_+^{\mathrm{EGF}}$, $P_{\mathrm{cap}} \approx 97\%$) eliminates EGF rebound (`2% → 1%`) and slams directly into the **cellular hydrolysis ceiling** $\max k_{\mathrm{obs}} = 2.0 \times 10^{-3}\,\mathrm{s}^{-1}$ ($t_{1/2} = 5.8\,\mathrm{min}$).
2. **Serum deprivation (`10% → 0% FBS`, cutting $k_+$, Kim `ED Fig. 9e`)**: **7/7** cycling/hyper-exchange lines sensitize **`3.5×–322.6×`** (`LOVO G13D 100×`, `DLD1 G13D 11×`, `H460 Q61H 25×`, `CAPAN1 G12V 3.5×`, `HCT116 G13D 12×`, `A549 G12S 100×`, `PANC1 G12D 323×`). In sharp contrast, hydrolysis-dead **`CALU6 (Q61K)` shows `1.0×` shift** (remains $>10\,\mu\mathrm{M}$ even after 5 days in `0% FBS`), consistent with lowering $k_+$ failing to rescue a broken $k_-^{\mathrm{eff}} \lesssim \gamma$ horizon.

---

### 2.5 Module 5 — OFF vs ON Inversion, `Feng 2022` Trapping Hierarchy, & `RMC-7977` GAP / Residual Check

1. **OFF $\to$ ON hyper-exchange inversion**:
   - `Kim ED Fig. 4c–d` (12 `G4/G5/α5` hyper-exchange sites, $n = 240$ variants): OFF mean **`+0.363`** vs ON (`G12C(ON)i`) mean **`-0.217`** (Wilcoxon $p = 6.81 \times 10^{-27}$); the OFF-resistant subset ($\mathrm{LFC} > 0.5$, $n=117$) collapses from **`+1.059` → `+0.009`**.
   - Local 10-allele hyper-exchange benchmark (`BI-2865` OFF vs `Aronchik 2026 RMC-7977` ON): median LFC flips sign from **`+1.257`** (`10/10` positive) to **`-1.152`** (`8/10` negative; Wilcoxon $p = 0.0039$).
2. **`Feng 2022 PNAS` (`Sotorasib 750 nM` vs `Adagrasib 300 nM`, Table S4-verified, $n = 3,539 / 3,542$)**:
   - At their assay concentrations, `Adagrasib` has a higher trapping rate ($300\,\mathrm{nM} \times 7.14 \times 10^4 = 0.0214\,\mathrm{s}^{-1}$) than `Sotorasib` ($750\,\mathrm{nM} \times 2.04 \times 10^4 = 0.0153\,\mathrm{s}^{-1}$). Accordingly, **both** Switch-II `A59` (`+1.41` vs `+0.72`) and hyper-exchange (`+1.30` vs `+0.47`) variants enrich more strongly under `Sotorasib` than `Adagrasib` (whereas pocket mutations `R68/H95/Y96/Q99` are stronger under `Adagrasib`, `+2.36` vs `+0.92`, reflecting distinct S-IIP contacts).
   - **Honest double-mutant epistasis caveat**: In the `G12C` *cis*-background, `Q61L` enriches (`+1.24 / +0.86`), whereas `G12C+Q61K` (`-0.63 / -0.43`) and `G12C+Q61R` (`+0.23 / +0.35`) do **not** strongly enrich in H358 or Kim 2023 G12C DMS (unlike single-mutant `Q61K/Q61R`). Steric/catalytic fitness epistasis between adjacent `Cys12` and bulky positively charged `Lys61/Arg61` violates naive additive superposition of mutation effects.
3. **Crucial operator & observable refinements — `RMC-7977` on `G12D` and `Q61L` (`Lito 2024 Fig. 5d`)**:
   - **In vitro vs live-cell denominator**: In purified *in vitro* orthophosphate assays (`MOESM10`), `CYPA:RMC-7977` accelerates `G12D` hydrolysis **26.8×** over bare intrinsic $k_-^{\mathrm{intr}}$ (`0.00383 → 0.10274 min⁻¹`), but relative to live-cell $k_-^{\mathrm{cell}}$ (`0.06230 min⁻¹`, Kim Fig. 4c) the ratio is only **`1.65×`** (so `26.8×` must NOT be quoted as an in-cell operator factor!). Adding `A59G` still shifts `RMC-7977` on `G12D` from $\mathrm{IC}_{50} = 3.9\,\mathrm{nM}$ (`@10 μM = 8.3%`) to $\mathrm{IC}_{50} = 373.6\,\mathrm{nM}$ (`@10 μM = 39.9%`), whereas on `Q61L` (`k_TCI = 0.00004 min⁻¹`) `+A59G` has minimal effect (`19.6% → 23.9%`).
   - **Non-zero high-dose ON residual**: At `10 μM RMC-7977`, parental `G12D` (`IC50 = 3.9 nM`, `~2,560× IC50`, where an ideal zero-floor hyperbola would be `~0.04%`) still retains **`8.3%`**, and `Q61L` retains **`19.6%`**—demonstrating that real reversible ON-state glues do NOT achieve an ideal $\mathcal{H}=0$ cut at `10 μM` (Boundary 4).

---

### 2.6 Modules 6 & 7 — Four-Combination Empirical Kill-Test (Two Major Self-Corrections!)

| Combination | Initial Mother-Object Hypothesis | Primary Experimental Evidence | Empirical Verdict |
|---|---|---|---|
| **1. `SHP2i`** (`11a-1`, `SHP099`, `TNO155`) | Cuts SOS1-driven $k_+$ | Gebregiworgis *Nat. Commun.* 2021 (`PMC8560773`): NMR SOS1 fold-acceleration is `WT 20.4×, G12V 8.7×, G12D 5.1×, Q61L 3.3×, G12C 2.3×, G13D 1.85×`, **`Q61H 0.93×`** (zero SOS1 coupling) → `OCIP236 (Q61H)` $\mathrm{IC}_{50} = 79.6 \pm 8.4\,\mu\mathrm{M}$ vs `P411T1 (G12V)` $11.1 \pm 1.3\,\mu\mathrm{M}$ (**7.2× resistant**). Also fails on autonomous `G13D/K117N` and `EMT/PI3K` bypass. | **CONFIRMED** — with an exact, quantifiable allele-coupling boundary ($\partial k_+ / \partial [\mathrm{SOS1}]$). |
| **2. `CDK4/6i`** (`Palbociclib`) | Lowers proliferative survival threshold downstream of MAPK | Paulsohn *Cell Death Dis.* Dec 2025 (`PMC12847887`): `RB1/p27`-dependent G1 arrest in vitro & organoids, **zero survival or tumor-weight advantage** over `MRTX1133` alone in immunocompetent KPC PDAC mice (+ toxicity + elevated `CD31` angiogenesis). Nardi *JCI* 2023 `Fig. 6C`: pure cytostasis (`0%` net cell loss). | **PARTIAL / IN VIVO FAILURE** — enforces cytostasis ($A_{\mathrm{crit}}^{\mathrm{prolif}}$), not apoptosis ($A_{\mathrm{crit}}^{\mathrm{death}}$), and fails in immunocompetent KPC stroma. |
| **3. `eIF4Ai`** (`eFT226` / Zotatifin) | *Prior guess*: cuts de novo KRAS birth flux $s_{\mathrm{syn}}$ | Nardi *JCI* 2023 (`PMC10425214`) `Fig. 1D & 5A`: **`eFT226` has ZERO effect on KRAS, RTK, or p-ERK protein levels!** Instead, it co-depletes short-lived anti-apoptotic proteins `MCL1 / BCL-xL / BCL-2`, unleashing KRASi-accumulated `BIM/BAX` → **`60–90%` net cell death** and **`50–90%` PDX tumor regression**. | **MECHANISM FALSIFIED / EFFICACY CONFIRMED** — does NOT touch $S_{\mathrm{tot}}$ or $A(c)$ at all; it moves the **right-hand death threshold $A_{\mathrm{crit}}^{\mathrm{death}}$**! |
| **4. `ER-stress agonist / UPR`** | *Prior guess*: global translation shutdown ($s_{\mathrm{syn}} \downarrow$) or lethal UPR | *Science* (`PMC10720158`, KRASi proteostasis): Acute sotorasib **already collapses `IRE1α` and HSR**, causing proteotoxic protein aggregates; KRASi-induced `p-eIF2α / ATF4` is driven by **`GCN2`**, **NOT `PERK`**! Acquired resistant tumors survive by **reactivating protective `IRE1α / XBP1s`** — so **`IRE1α` INHIBITION** (not global ER-stress agonism!) overcomes resistance! | **NAIVE AGONISM INVERTED!** Adding a generic ER-stress agonist risks engaging adaptive `IRE1α/XBP1s` survival; the true lethal lever is **`IRE1α` inhibition** (collapsing the adaptive proteostasis buffer). |

> **Meta-lesson from Combinations #2, #3, #4**: Why did `CDK4/6i` stall at cytostasis while `eIF4Ai` achieved `50–90%` regression and `IRE1α` inhibition broke acquired resistance? Because the mother inequality $A(c) \lessgtr A_{\mathrm{crit}}$ actually splits into **two distinct biological thresholds**:
> $$A_{\mathrm{crit}}^{\mathrm{death}} \;\ll\; A_{\mathrm{crit}}^{\mathrm{prolif}}$$
> Crushing $A(c)$ below $A_{\mathrm{crit}}^{\mathrm{prolif}}$ (via KRASi or `CDK4/6i`) only buys **reversible dormancy (persisters)** inside the finite organismal lifespan; achieving irreversible eradication requires either eliminating the dark channel in $A(c)$ **or** raising $A_{\mathrm{crit}}^{\mathrm{death}}$ above $A(c)$ (`eIF4Ai` lowering the `BCL-2/MCL1` apoptotic barrier; `IRE1α` inhibition collapsing the proteotoxic buffer).

---

## 3. Exact Validity Boundaries of the Subtracted Mother Object

Responding directly to the foundational question — *"where exactly does the mother object hold, and where are its sharp exterior boundaries?"* — the empirical kill-test fixes **six necessary and sufficient structural boundary conditions** (relations prior to objects; finite organismal time $T_{\mathrm{obs}} < \infty$):

1. **Boundary 1 — Effective Cellular Operator, Not Test-Tube Constants**:
   $\mathbf{W}_{\mathrm{conf}}$ must denote the **in-cell composite Markov generator** including `37°C` thermodynamics, canonical GAPs (`NF1/RASA1`), non-canonical `RGS3`, `SOS1`, and assay context, never bare purified in vitro rates. Substituting bare $k_-^{\mathrm{intr}}$ fails by 8.2×–158.8× (Module 1).
2. **Boundary 2 — Finite-Time vs Steady-State Regime Separation ($T$ vs $1/(k_-^{\mathrm{eff}} + \gamma)$)**:
   - When $(k_-^{\mathrm{eff}} + \gamma)T \gg 1$ (e.g., 72–120 h = $3.3\text{–}5.5\,t_{1/2,\mathrm{turnover}}$), the pre-existing pool $e^{-(k_-+\gamma)T} \to 0$ and the steady-state birth horizon $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}} = p_O/(1 + k_-^{\mathrm{eff}}/\gamma)$ governs target GTP (while cellular viability integrates downstream fate).
   - When $T \ll 1/\gamma$ (e.g., acute 2 h GTP assays or finite dosing intervals $\Delta t$), transient pre-existing retention $(u_0 - \mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}})e^{-(k_-^{\mathrm{eff}}+\gamma)T}$ adds to $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}$ for a single tracked observable (distinct assays such as 2 h GTP and 5 d viability are NOT joined into one $u(t)$ decay curve).
3. **Boundary 3 — Single-Target Completeness vs Parallel Topological Channels ($\mathbf{a}^\top$ Blindness)**:
   The single-target resolvent predicts target engagement (`KRAS-GTP`), **not** nonlinear pathway shutdown (`p-ERK`), whenever separate paralogs (`HRAS/NRAS`, Module 3C, AUROC = 0.984, exact permutation two-sided $p=6.82\times 10^{-9}$, asymp. $1.07\times 10^{-6}$) or bypass RTKs (`EGFR` in CRC, `FGFR1`-amp in `CR6927`, `PI3K/EMT`) operate outside the single-KRAS generator.
4. **Boundary 4 — Diagonal vs Off-Diagonal Drug Action & Non-Zero ON Residuals ($\mathbf{R}_{\mathrm{drug}}$ vs $\Delta\mathbf{W}_{\mathrm{conf}}(c)$)**:
   Simple orthosteric/allosteric sequestration enters diagonally in $\mathbf{R}_{\mathrm{drug}}$. Molecular glues like `RMC-7977` on `G12D` accelerate purified hydrolysis `26.8×` in vitro (`1.65×` vs live-cell `k_cell`, Module 5D) while still retaining `8.3%` (`G12D`) and `19.6%` (`Q61L`) residual signal at `10 μM` (not an ideal $\mathcal{H}=0$ cut).
5. **Boundary 5 — Nonlinear Cis-Epistasis at the Active Site**:
   The resolvent governs **given** an allele's physical rate tuple $(k_-^{\mathrm{eff}}, k_+, K_C, k_{\mathrm{inact}})$, but the map from double-mutation genotype to rate tuple is **not additive** (`A59G` single vs `G12X/A59G` double; `Q61K/R` single vs `G12C+Q61K/R` cis-epistasis in `Feng 2022`).
6. **Boundary 6 — Separation of $A(c)$ (Target Flux) from $A_{\mathrm{crit}}^{\mathrm{death}}$ (Cell-Fate & Microenvironment Threshold)**:
   Because biological organisms live for finite time and die via discrete state transitions (apoptosis/necrosis vs reversible G1 arrest), `A(c)` alone never determines durable cure. Interventions that leave `A(c)` untouched can still drive `50–90%` regression by shifting $A_{\mathrm{crit}}^{\mathrm{death}}$ (`eIF4Ai` via `MCL1/BCL-xL`, `IRE1α` inhibition via proteotoxic collapse), while interventions that succeed in 2D/organoids (`CDK4/6i`) can fail across the in vivo tumor-microenvironment boundary (immunocompetent KPC stroma & angiogenesis).

---

## 4. Machine-Checked Lean 4 Formalization (Post-Kill-Test Minimal Kernel)

Following strict empirics-first and Occam's-razor discipline, **only the 6 irreducible structural laws** directly backing Eq. (1) and the 6-dataset empirical kill-test above have been formalized in [`OpenSystemKineticHorizon.lean`](lean/OpenSystemKineticHorizon.lean) (Lean 4 / Mathlib `v4.16.0`, **0 errors, 0 warnings, 0 `sorryAx`, 0 custom axioms** — kernel `#print axioms` depends strictly on `[propext, Classical.choice, Quot.sound]`):

0. **`open_system_matrix_resolvent_wellposed`**: Direct $N$-state matrix-operator well-posedness for $\mathbf{M} = \gamma\mathbf{I} - \mathbf{W}_{\mathrm{conf}} + \mathrm{diag}(\mathbf{r})$ ($\gamma > 0$, column-conservative Markov generator $\mathbf{W}_{\mathrm{conf}}$, $\mathbf{r} \ge 0$): proves exact $L^1$ coercivity $\|\mathbf{M}^{-1}\|_{1\to 1}\le 1/\gamma$, strict invertibility (`IsUnit M`, `M.det ≠ 0`), unique steady state, M-matrix inverse-positivity (`b ≥ 0 → x ≥ 0`), exact mass conservation, and automatic dark-block injectivity.
1. **`open_system_resolvent_exact_horizon`**: Exact Schur-complement reduction of the 3-state open-system master equation (`O, C, B`, reversible or covalent `k_inact`) to the hyperbolic Pre-Contact Kinetic Horizon $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}} = \frac{\gamma p_O}{\gamma + k_-}$, universal strict lower bound $\forall c \ge 0$, `Filter.Tendsto` $c \to \infty$ limit, fixed-$K_{\mathrm{eff}}$ scaling $(1 + \mathrm{Da}_{\mathrm{cov}})$, and exact fixed-$(k_{\mathrm{on}}, k_{\mathrm{off}})$ covalent amplification ratio leaving $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}$ invariant.
2. **`finite_time_horizon_flow_and_scale_monotonicity`**: Exact `HasDerivAt` ODE solution $u(t) = \mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}} + (u_0 - \mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}})e^{-(\gamma + k_-)t}$, `Filter.Tendsto` $t \to \infty$ convergence, nonzero de novo birth persistence at $k_- = 0$, and strict antitonicity of $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}$ in $k_-$ (Boundary 1: composite 8.2×–158.8× cellular scale gap).
3. **`two_axis_orthogonality_and_off_on_duality`**: Exact two-axis separation ($k_- \downarrow$ unrescuable by $k_+ \to 0$; $k_+ \uparrow$ shifts $\mathrm{IC}_{50}^{\mathrm{OFF}}$ linearly while preserving $\mathcal{H}_{\mathrm{kin}}^{\mathrm{ss}}$), exact `SHP2i` SOS1-decoupling ratio (`Q61H`), exact **OFF $\leftrightarrow$ ON duality** ($\mathrm{IC}_{50}^{\mathrm{OFF}} \propto 1 + \frac{k_+}{\gamma + k_-}$ vs $\mathrm{IC}_{50}^{\mathrm{ON}} \propto 1 + \frac{k_-}{\gamma + k_+}$) proving hyper-exchange sign inversion (`BI-2865` vs `RMC-7977`), and the pharmacological-GAP twist ($\Delta k_-(c) > 0$, Boundary 4).
4. **`matrix_dark_channel_invariance_and_pathway_horizon`**: Direct linear-algebraic dark-subspace invariance on the general $N$-state mother operator $(M + R(c))x = b$, total pathway horizon lower bound $A_{\mathrm{path}}(c) \ge \mathcal{H}_{\mathrm{kin}}^{\mathrm{intra}} + \mathcal{H}_{\mathrm{kin}}^{\parallel}$, `Filter.Tendsto` limit, and single-target blindness theorem (Boundary 3: `HRAS/NRAS`, `EGFR`, `FGFR1`).
5. **`two_threshold_cell_fate_dichotomy_and_persister_trap`**: Exact three-phase trichotomy under ordered biological thresholds $A_{\mathrm{crit}}^{\mathrm{death}} < A_{\mathrm{crit}}^{\mathrm{prolif}}$, strict cytostatic-to-lethal dose gap $c_{\mathrm{prolif}} < c_{\mathrm{death}}$, exact necessary-and-sufficient split into Left-Hand horizon collapse vs Right-Hand death-threshold elevation at invariant $A(c)$ (`eIF4Ai` via `MCL1/BCL-xL`; `IRE1α` inhibition), and finite-time non-extinction of cytostatic persisters (`CDK4/6i`, Boundary 6).
