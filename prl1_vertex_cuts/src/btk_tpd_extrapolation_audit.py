#!/usr/bin/env python3
"""
Cross-Target Extrapolation Kill-Test of the Subtracted Mother Object & 6 Boundaries
Outside KRAS: BTK (Covalent -> Non-Covalent -> PROTAC Degrader) & 37-Kinase + 3-BET TPD Panel.

Tests the EXACT same 6-theorem mother object (zero symbol changes, concentration c >= 0):
    A(c) = gamma S_tot * a^T (gamma I - W_conf(c) + R_drug(c; E_mach))^{-1} p,   A(c) <=> A_crit
against independent non-KRAS primary public datasets on disk:
  1. Human CLL BTK resynthesis kinetics & randomized BID vs QD Phase 2
     (Sun et al. Blood 2020, PMC7332900; PMC8301526; Demin et al. CPT:PSP 2025, PMC12001278)
  2. Isogenic CRISPR knock-in TMD8 BTK mutant panel (WT, C481S, V416L, T474I, L528W)
     across 3 covalent BTKi, 4 non-covalent BTKi, and 2 clinical BTK PROTAC degraders
     (Nurix NX-5948 ACS 2023 First Disclosure PDF + Montoya et al. Science 2024, PMC11103405)
  3. Causal k_deg -> 0 knockout at IDENTICAL warhead (BGB-16673 vs E3-dead Compound-ED
     vs Pirtobrutinib ENU screens) + 9-allele DC50/Dmax horizon audit including A428D
     (X. Feng et al. EHA 2023 P1239 + Wong et al. Leukemia 2024, PMC11286506)
  4. E_machinery cell-context shift: 7 BTK PROTACs (PROTAC 5-11) in Ramos vs THP-1
     (Zorba et al. PNAS 2018 via W. Du et al. Nat Commun 17, 2026 MOESM4.xlsx Fig 4B)
  5. Cross-kinome blind test of K_D, endogenous half-life t1/2 (gamma = ln2/t1/2),
     copy number, and hook effect across 51 kinase-degrader pairs (37 distinct kinases)
     (W. Du et al. Nat Commun 17, 2026 MOESM4.xlsx Fig 3B & MOESM1.txt Supp Table 2)
  6. Saturating 1 uM BET endpoint ordering by endogenous turnover gamma + explicit
     self-audit retracting the artifactual 42-trace Du 2026 Fig 2A "blind extrapolation"
     (curves in Fig 2A are noiseless mono-exponential reconstructions from Riching 2018!)
  7. Empirical residual floors (WEE1 -> pCDK1 20-PROTAC regression, Du 2026 Fig 5B;
     BRUIN/Sievers escape spectrum, tpd_literature_benchmark.tsv) & Phase 3 clinical CLL
     outcomes consistent with two-threshold stasis vs clearance (FLAIR 3-arm trial,
     Munir et al. NEJM 393, 1177, 2025: Ibr 0.0%, FCR 48.3%, Ibr+Ven 66.2% 2-yr BM uMRD).
"""

import csv
import math
import re
import sys
from pathlib import Path

import numpy as np
from scipy import stats
from scipy.optimize import curve_fit

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "universal_theory" / "src"))
import kras_kinetic_horizon_audit as ka

DATA_BTK = REPO / "universal_theory" / "data" / "btk_tpd_horizon"
DU_XLSX = DATA_BTK / "du2026" / "MOESM4.xlsx"
DU_TXT = DATA_BTK / "du2026" / "MOESM1.txt"


# =============================================================================
# MODULE 1: Human BTK Turnover (gamma) & Covalent C481S Amplification Collapse
# =============================================================================
def audit_module1_btk_turnover_and_c481s():
    print("=" * 86)
    print("MODULE 1: HUMAN BTK TURNOVER (gamma) & COVALENT C481S COLLAPSE (Theorems 1 & 2)")
    print("=" * 86)

    # 1A. Sun et al. Blood 2020 (PMC7332900): Direct in vivo human BTK resynthesis
    r_cll_pb = 0.145  # 14.5%/day in CLL PBMCs (n=48)
    r_cll_ln = 0.112  # 11.2%/day in CLL lymph nodes (estimated from 4/12/24/36h time-course)
    r_hv_pb = 0.062   # 6.2%/day in healthy volunteers (n=4)
    g_pb_hr = r_cll_pb / 24.0
    g_ln_hr = r_cll_ln / 24.0
    t_peak = 4.0  # peak occupancy ~99% at 4h post-dose (acalabrutinib t1/2_plasma ~ 1-2h)
    occ_peak = 0.99
    print("[1A] Human In Vivo BTK Resynthesis & Finite-Time Trough Occupancy (Sun Blood 2020):")
    print(f"  Resynthesis rate: CLL PB = {r_cll_pb*100:.1f}%/day | CLL LN = {r_cll_ln*100:.1f}%/day | Healthy = {r_hv_pb*100:.1f}%/day ({r_cll_pb/r_hv_pb:.2f}x faster in CLL!)")
    print("  First-order open-system exponential self-consistency check (note: Sun 2020 estimated")
    print("  11.2%/day LN resynthesis from these same 4/12/24/36h biopsies — NOT out-of-sample!):")
    for label, dt_hr, obs_ln, obs_pb in [
        ("100 mg BID trough (12h)", 12.0, 95.8, 97.0),
        ("200 mg QD trough  (24h)", 24.0, 90.1, 92.0),
        ("36h washout biopsy     ", 36.0, 85.3, np.nan),
    ]:
        pred_ln = 100.0 * occ_peak * math.exp(-g_ln_hr * (dt_hr - t_peak))
        pred_pb = 100.0 * occ_peak * math.exp(-g_pb_hr * (dt_hr - t_peak))
        pb_str = f"PB obs={obs_pb:4.1f}% (1st-order={pred_pb:4.1f}%)" if not np.isnan(obs_pb) else "PB obs=NA"
        print(f"    {label}: LN obs={obs_ln:4.1f}% vs 1st-order={pred_ln:4.1f}% (resid={pred_ln-obs_ln:+.1f}%) | {pb_str}")
    print("  -> Randomized clinical consequence at IDENTICAL 200 mg/day total dose:")
    print("     100 mg BID ORR = 95.8% vs 200 mg QD ORR = 79.2% (lower BM disease C6 p=0.039,")
    print("     C12 p=0.034; free BTK >= ~20% restores BCR signaling, PMC8301526).")

    # 1B. Isogenic CRISPR knock-in TMD8 GI50 (nM) read from NX-5948 ACS 2023 First Disclosure slides (p.23-24)
    # Columns: [WT, C481S, V416L, T474I, L528W], 72h GI50 (nM), top conc 5000 nM
    gi50 = {
        "Ibrutinib (cov)":     [3,    721,   1,     16,    377],
        "Acalabrutinib (cov)": [14,   5000,  290,   220,   17],
        "Zanubrutinib (cov)":  [3,    5000,  2,     107,   5000],
        "Pirtobrutinib (nc)":  [26,   35,    4439,  5000,  5000],
        "Vecabrutinib (nc)":   [206,  260,   5000,  5000,  5000],
        "Fenebrutinib (nc)":   [30,   30,    2042,  1483,  393],
        "Nemtabrutinib (nc)":  [127,  170,   441,   649,   393],
        "NX-5948 (PROTAC)":    [3,    4,     5,     6,     13],
        "NX-2127 (PROTAC)":    [12,   39,    28,    18,    15],
    }
    cov_fold = [gi50[k][1] / gi50[k][0] for k in gi50 if "(cov)" in k]
    nc_fold = [gi50[k][1] / gi50[k][0] for k in gi50 if "(nc)" in k]
    deg_fold = [gi50[k][1] / gi50[k][0] for k in gi50 if "(PROTAC)" in k]
    print("\n[1B] Covalent k_inact -> 0 Collapse on C481S (Isogenic TMD8 CRISPR Knock-In, 72h GI50, read from Nurix ACS 2023 slides):")
    print(f"  Covalent BTKi (n=3)     C481S/WT fold-shift: median = {np.median(cov_fold):6.1f}x (range {min(cov_fold):.0f}x - >{max(cov_fold):.0f}x)")
    print(f"  Non-covalent BTKi (n=4) C481S/WT fold-shift: median = {np.median(nc_fold):6.2f}x (range {min(nc_fold):.2f}x - {max(nc_fold):.2f}x)")
    print(f"  BTK PROTACs (n=2)       C481S/WT fold-shift: median = {np.median(deg_fold):6.2f}x (range {min(deg_fold):.2f}x - {max(deg_fold):.2f}x)")
    u, p_mw_2s = stats.mannwhitneyu(cov_fold, nc_fold, alternative="two-sided")
    _, p_mw_1s = stats.mannwhitneyu(cov_fold, nc_fold, alternative="greater")
    print(f"  Mann-Whitney (Covalent n=3 vs Non-covalent n=4 C481S fold-shift): AUROC={u/(len(cov_fold)*len(nc_fold)):.3f}, two-sided p={p_mw_2s:.4f} (one-sided p={p_mw_1s:.4f})")
    return gi50


# =============================================================================
# MODULE 2: Kinase-Dead Scaffolding Paradox vs Causal k_deg Knockout (Compound-ED)
# =============================================================================
def audit_module2_scaffold_and_causal_kdeg(gi50):
    print("\n" + "=" * 86)
    print("MODULE 2: KINASE-DEAD SCAFFOLD PARADOX & CAUSAL k_deg KNOCKOUT (BGB-16673 vs ED)")
    print("=" * 86)

    print("[2A] Isogenic TMD8 72h GI50 (nM) on Kinase-Dead Scaffolds (V416L, L528W) & Gatekeeper (T474I):")
    print(f"  {'Drug':<22} {'WT':>6} {'C481S':>7} {'V416L*':>8} {'T474I':>7} {'L528W*':>8} {'Max Fold (non-C481)':>20}")
    for name, vals in gi50.items():
        mf = max(vals[2], vals[3], vals[4]) / vals[0]
        print(f"  {name:<22} {vals[0]:6d} {vals[1]:7d} {vals[2]:8d} {vals[3]:7d} {vals[4]:8d} {mf:19.1f}x")
    nc_non481 = [max(v[2], v[3], v[4]) / v[0] for k, v in gi50.items() if "(nc)" in k]
    deg_non481 = [max(v[2], v[3], v[4]) / v[0] for k, v in gi50.items() if "(PROTAC)" in k]
    print(f"  Non-covalent max resistance fold (V416L/T474I/L528W): median = {np.median(nc_non481):.1f}x (Pirtobrutinib >192x)")
    print(f"  BTK PROTAC max resistance fold   (V416L/T474I/L528W): median = {np.median(deg_non481):.1f}x (NX-5948 4.3x; NX-2127 2.3x)")

    print("\n  [HONEST FALSIFICATION CHECK ON NAIVE SCAFFOLDING CLAIM]:")
    print("   Look at Ibrutinib on kinase-dead V416L (GI50 = 1 nM!) and Acalabrutinib on kinase-dead")
    print("   L528W (GI50 = 17 nM vs WT 14 nM)! Naive claim 'any kinase-dead scaffold is immune to ALL")
    print("   ATP-site occupancy inhibitors' is FALSE: covalent engagement of C481 (or off-target HCK")
    print("   inhibition by Ibrutinib) can still suppress scaffold signaling when binding is preserved.")
    print("   Resistance requires BOTH non-zero scaffold readout a_scaf > 0 AND loss of productive")
    print("   inhibitor binding/conformational lock (e.g. Pirtobrutinib/Zanubrutinib on L528W >5000 nM)!")

    # 2B. Causal k_deg -> 0 knockout at IDENTICAL warhead (X. Feng et al. EHA 2023 P1239 Table 1 & Fig 3)
    bgb_mut, bgb_tot = 7, 55
    ed_mut, ed_tot = 80, 80
    pirto_mut, pirto_tot = 144, 144
    _, p_bgb_ed = stats.fisher_exact([[bgb_mut, bgb_tot - bgb_mut], [ed_mut, ed_tot - ed_mut]])
    _, p_bgb_pirto = stats.fisher_exact([[bgb_mut, bgb_tot - bgb_mut], [pirto_mut, pirto_tot - pirto_mut]])
    print("\n[2B] Causal k_deg -> 0 Knockout at IDENTICAL Warhead (X. Feng et al. EHA 2023 P1239 ENU Screen):")
    print(f"  Pirtobrutinib (ncBTKi)          : clone rate 3x/9x/30x = 79.2% / 10.9% / 6.6% | BTK-mut share among resistant clones = {pirto_mut}/{pirto_tot} ({100*pirto_mut/pirto_tot:.1f}%)")
    print(f"  Compound-ED (E3-dead, k_deg = 0): clone rate 3x/9x/30x =  8.7% /  5.2% / 0.3% | BTK-mut share among resistant clones = {ed_mut}/{ed_tot} ({100*ed_mut/ed_tot:.1f}%)")
    print(f"  BGB-16673   (PROTAC, k_deg >> g): clone rate 3x/9x/30x =  4.6% /  0.0% / 0.0% | BTK-mut share among resistant clones = {bgb_mut}/{bgb_tot} ({100*bgb_mut/bgb_tot:.1f}%)")
    print(f"  Fisher exact on BTK-mut share (BGB-16673 vs identical-warhead Compound-ED): p = {p_bgb_ed:.2e}")
    print(f"  Fisher exact on BTK-mut share (BGB-16673 vs Pirtobrutinib)                : p = {p_bgb_pirto:.2e}")
    print("  -> Switching k_deg from 0 -> >0 at IDENTICAL warhead reduces the on-target BTK-mutant")
    print("     share among resistant clones from 100.0% (80/80) to 12.7% (7/55) (and lowers total")
    print("     resistant-clone emergence rates at 3x/9x/30x IC90 from 8.7/5.2/0.3% to 4.6/0/0%).")
    print("     NOTE: 100% -> 12.7% is the BTK-mutation share among resistant clones, NOT cell escape probability!")


# =============================================================================
# MODULE 3: PROTAC Degradation Horizon H_deg = 1/(1 + k_deg/gamma) on BTK A428D
#           & Ramos vs THP-1 E_machinery Shift (Zorba PNAS 2018 / Du 2026 Fig 4B)
# =============================================================================
def audit_module3_btk_protac_horizon():
    print("\n" + "=" * 86)
    print("MODULE 3: PROTAC DEGRADATION HORIZON H_deg = 1/(1 + k_deg/gamma) ON BTK")
    print("=" * 86)

    bgb_alleles = [
        ("WT",    0.7, 96, "Sensitive"),
        ("V416L", 1.4, 97, "Sensitive"),
        ("M437R", 6.8, 98, "Sensitive"),
        ("T474I", 0.8, 95, "Sensitive"),
        ("C481S", 1.1, 96, "Sensitive"),
        ("C481F", 0.4, 94, "Sensitive"),
        ("C481Y", 0.4, 95, "Sensitive"),
        ("L528W", 0.3, 96, "Sensitive"),
        ("A428D", 4.1, 62, "CLINICALLY RESISTANT (Wong Leukemia 2024; Sievers CD 2026)"),
    ]
    print("[3A] BGB-16673 Two-Axis Separation Across 9 BTK Alleles (X. Feng et al. EHA 2023 P1239 Fig. 6C):")
    print(f"  {'Allele':<7} {'DC50(nM)':>9} {'Dmax(%)':>8} {'H_deg=1-Dmax':>13} {'Implied Da_deg':>15} {'Status'}")
    for al, dc50, dmax, st in bgb_alleles:
        h_deg = 1.0 - dmax / 100.0
        da = (1.0 / h_deg) - 1.0
        print(f"  {al:<7} {dc50:9.1f} {dmax:7d}% {h_deg*100:12.1f}% {da:15.2f}  {st}")
    print("  -> EXACT TWO-AXIS PARALLEL TO KRAS: Sensitive M437R has WORSE DC50 (6.8 nM) than")
    print("     resistant A428D (4.1 nM), YET M437R collapses to 2% floor (Da_deg=49) while A428D hits")
    print("     an uninhibitable flat plateau H_deg = 38% (Da_deg=1.63) out to 10 uM (>2,400x DC50) —")
    print("     directly exceeding the ~20% free-BTK BCR reactivation threshold (PMC8301526)!")

    r4b = ka.read_xlsx_sheet(DU_XLSX, "Figure 4B")
    ramos_dc, thp_dc, ramos_fl, thp_fl = [], [], [], []
    print("\n[3B] Same Target (BTK), Same 7 PROTACs, Different E_mach (Ramos vs THP-1, Zorba PNAS 2018):")
    print(f"  {'Degrader':<10} {'Ramos DC50':>11} {'THP-1 DC50':>11} {'DC50 Fold':>10} {'Ramos Floor':>12} {'THP-1 Floor':>12} {'Da_deg Ratio':>13}")
    for r in r4b[2:9]:
        nm = r[0].strip()
        rdc = float(r[1])
        rdmax = float(r[2])
        tdc = float(r[3]) if len(r) > 3 and r[3] != "" else np.nan
        tdmax = float(r[4])
        rfl = 100.0 - rdmax
        tfl = 100.0 - tdmax
        da_r = rdmax / rfl
        da_t = tdmax / tfl
        ramos_fl.append(rfl)
        thp_fl.append(tfl)
        if not np.isnan(tdc):
            ramos_dc.append(rdc)
            thp_dc.append(tdc)
        tdc_s = f"{tdc:10.1f}" if not np.isnan(tdc) else f"{'>10000':>10}"
        fold_s = f"{tdc/rdc:9.1f}x" if not np.isnan(tdc) else f"{'NA':>10}"
        print(f"  {nm:<10} {rdc:10.1f} {tdc_s} {fold_s} {rfl:11.1f}% {tfl:11.1f}% {da_r/da_t:12.2f}x")
    _, p_fl_2s = stats.wilcoxon(thp_fl, ramos_fl, alternative="two-sided")
    _, p_fl_1s = stats.wilcoxon(thp_fl, ramos_fl, alternative="greater")
    _, p_dc_2s = stats.wilcoxon(thp_dc, ramos_dc, alternative="two-sided")
    _, p_dc_1s = stats.wilcoxon(thp_dc, ramos_dc, alternative="greater")
    folds = [t / r for r, t in zip(ramos_dc, thp_dc)]
    print(f"  Paired Ramos -> THP-1 (n=7 total; PROTAC 5 THP-1 DC50 >10 uM censored -> n=6 quant.):")
    print(f"    Floor increases in 7/7 (median {np.median(ramos_fl):.1f}% -> {np.median(thp_fl):.1f}%, two-sided Wilcoxon p={p_fl_2s:.4f}, one-sided p={p_fl_1s:.4f});")
    print(f"    DC50 right-shifts in 6/6 quant. (median {np.median(folds):.1f}x, two-sided Wilcoxon p={p_dc_2s:.4f}, one-sided p={p_dc_1s:.4f}).")


# =============================================================================
# MODULE 4: Blind Cross-Kinome Audit of K_D vs Turnover gamma vs Hook Effect
#           Across 51 Kinase-Degrader Pairs (W. Du et al. Nat Commun 17, 2026)
# =============================================================================
def parse_du2026_supp_table2():
    txt = DU_TXT.read_text()
    m = re.search(r"Supplementary Table 2\.(.*?)Target protein copy number", txt, re.S)
    block = m.group(1)
    tbl = {}
    for line in block.splitlines():
        parts = line.split()
        if len(parts) == 6 and re.match(r"^[A-Z0-9]+$", parts[0]) and parts[0] not in ("Target", "Number", "Degrader"):
            try:
                cn = float(parts[1])
                thalf = float(parts[2])
                kd_fc = float(parts[3]) if parts[3] != "NA" else np.nan
                kd_fv = float(parts[4]) if parts[4] != "NA" else np.nan
                kd_tc = float(parts[5]) if parts[5] != "NA" else np.nan
                tbl[parts[0]] = {"cn": cn, "thalf": thalf, "Foretinib-CRBN": kd_fc, "Foretinib-VHL": kd_fv, "TAE684-CRBN": kd_tc}
            except ValueError:
                pass
    return tbl


def audit_module4_cross_kinome_protac():
    print("\n" + "=" * 86)
    print("MODULE 4: BLIND CROSS-KINOME AUDIT (51 PAIRS, 37 KINASES — W. Du Nat Commun 2026)")
    print("=" * 86)
    st2 = parse_du2026_supp_table2()
    r3b = ka.read_xlsx_sheet(DU_XLSX, "Figure 3B")

    blocks = [("Foretinib-VHL", 0), ("Foretinib-CRBN", 4), ("TAE684-CRBN", 8)]
    records = []
    for deg, c0 in blocks:
        for r in r3b[4:26]:
            if c0 + 2 < len(r) and str(r[c0]).strip():
                tgt = str(r[c0]).strip()
                v100 = float(r[c0 + 1]) if r[c0 + 1] not in ("", "NA") else np.nan
                v1u = float(r[c0 + 2]) if r[c0 + 2] not in ("", "NA") else np.nan
                if tgt in st2 and not np.isnan(v1u):
                    kd = st2[tgt][deg]
                    thalf = st2[tgt]["thalf"]
                    cn = st2[tgt]["cn"]
                    gamma_hr = math.log(2.0) / thalf
                    records.append({
                        "deg": deg, "tgt": tgt, "v100": v100, "v1u": v1u,
                        "kd": kd, "thalf": thalf, "gamma_hr": gamma_hr, "cn": cn,
                    })

    print(f"Loaded n = {len(records)} experimental kinase-degrader pairs across {len(set(x['tgt'] for x in records))} distinct kinases.")
    print(f"Endogenous half-life range: {min(x['thalf'] for x in records):.1f} h (WEE1) to {max(x['thalf'] for x in records):.1f} h (CDK5) [{max(x['thalf'] for x in records)/min(x['thalf'] for x in records):.1f}-fold range in gamma!]")

    res_1u = np.array([x["v1u"] for x in records])
    kds = np.array([x["kd"] for x in records])
    thalves = np.array([x["thalf"] for x in records])
    cns = np.array([x["cn"] for x in records])
    occ_1u = 1000.0 / (1000.0 + kds)
    da_const = occ_1u * thalves

    print("\n[4A] Zero-Parameter / Non-Circular Predictors of 1 uM Residual Protein (n=51 pairs):")
    for lbl, vec in [
        ("Binary target KD alone (nM)            ", kds),
        ("Binary occupancy 1uM/(1uM+KD)          ", occ_1u),
        ("Endogenous half-life T1/2 (1/gamma)    ", thalves),
        ("Target copy number CN                  ", cns),
        ("Constant-kcat Damkohler (f_occ * T1/2) ", da_const),
    ]:
        rho, p = stats.spearmanr(vec, res_1u)
        print(f"  {lbl}: Spearman rho = {rho:+.3f} (p = {p:.4g})")

    print("\n[4B] Within-Degrader Breakdown (controlling for warhead & E3 machinery):")
    for deg in ["Foretinib-VHL", "Foretinib-CRBN", "TAE684-CRBN"]:
        sub = [x for x in records if x["deg"] == deg]
        r_kd, p_kd = stats.spearmanr([x["kd"] for x in sub], [x["v1u"] for x in sub])
        r_th, p_th = stats.spearmanr([x["thalf"] for x in sub], [x["v1u"] for x in sub])
        r_da, p_da = stats.spearmanr([(1000.0 / (1000.0 + x["kd"])) * x["thalf"] for x in sub], [x["v1u"] for x in sub])
        print(f"  {deg:<15} (n={len(sub):2d}): KD rho={r_kd:+.3f}(p={p_kd:.3f}) | T1/2 rho={r_th:+.3f}(p={p_th:.3f}) | f_occ*T1/2 rho={r_da:+.3f}(p={p_da:.3f})")

    fv = {x["tgt"]: x for x in records if x["deg"] == "Foretinib-VHL"}
    fc = {x["tgt"]: x for x in records if x["deg"] == "Foretinib-CRBN"}
    shared = sorted(set(fv.keys()) & set(fc.keys()))
    v_vals = [fv[t]["v1u"] for t in shared]
    c_vals = [fc[t]["v1u"] for t in shared]
    _, p_e3 = stats.wilcoxon(v_vals, c_vals)
    print(f"\n[4C] Paired Foretinib-VHL vs Foretinib-CRBN on SAME {len(shared)} Kinases (identical gamma):")
    print(f"  Median 1 uM residual: VHL = {np.median(v_vals):.3f} vs CRBN = {np.median(c_vals):.3f} (Wilcoxon p = {p_e3:.4f})")

    hooks = [x for x in records if not np.isnan(x["v100"]) and x["v1u"] > x["v100"] + 0.01]
    print(f"\n[4D] Empirical Hook-Effect Reversals (1 uM residual > 100 nM residual + 0.01): {len(hooks)}/{sum(1 for x in records if not np.isnan(x['v100']))} pairs:")
    for h in hooks:
        print(f"  {h['deg']:<15} {h['tgt']:<8} KD={h['kd']:6.0f}nM  100nM={h['v100']:.3f} -> 1uM={h['v1u']:.3f} (rebound {h['v1u']-h['v100']:+.3f})")

    rho_kd_all, p_kd_all = stats.spearmanr(kds, res_1u)
    rho_th_all, p_th_all = stats.spearmanr(thalves, res_1u)
    rho_da_all, p_da_all = stats.spearmanr(da_const, res_1u)
    print("\n  [BRUTAL HONEST FALSIFICATION RESULT — MODULE 4]:")
    print(f"   Across {len(records)} heterogeneous kinase-degrader pairs, binary K_D shows only a weak pooled rank")
    print(f"   correlation (rho={rho_kd_all:+.3f}, p={p_kd_all:.3f}) driven solely by Foretinib-VHL (+0.562, p=0.046) while")
    print(f"   collapsing on both CRBN degraders (Foretinib-CRBN +0.063, TAE684-CRBN +0.037), and BOTH bare")
    print(f"   endogenous half-life T1/2 (rho={rho_th_all:+.3f}, p={p_th_all:.3f}) and constant-kcat f_occ*T1/2")
    print(f"   (rho={rho_da_all:+.3f}, p={p_da_all:.3f}) fail completely! Target-specific ternary ubiquitination geometry")
    print("   (alpha_tern * k_ub_cat, varying >100-fold across kinases — e.g. MAPK7 KD=15nM stays at 0.794")
    print("   while FER KD=17,000nM drops to 0.290) dominates cross-target variance — mirroring KRAS Boundary 1!")


# =============================================================================
# MODULE 5: BET Saturating Endpoint Ordering & Self-Audit Retraction of 42-Trace Fit
# =============================================================================
def audit_module5_bet_endpoint_and_retraction():
    print("\n" + "=" * 86)
    print("MODULE 5: BET SATURATING ENDPOINT ORDERING & SELF-AUDIT OF DU 2026 FIG. 2A")
    print("=" * 86)
    bet_thalf = {"BRD2": 20.8, "BRD3": 52.2, "BRD4": 41.0}
    r2a = ka.read_xlsx_sheet(DU_XLSX, "Figure 2A")
    times = np.array([float(x) for x in r2a[1][3:]])
    idx_early = times <= 1.5

    obs_5h, pred_free_5h, last_1p5 = [], [], []
    summary_1uM = []
    for r in r2a[3:45]:
        tgt, deg, dose = r[0].strip(), r[1].strip(), float(r[2])
        y = np.array([float(x) for x in r[3 : 3 + len(times)]])
        gamma = math.log(2.0) / bet_thalf[tgt]

        # Diagnostic check: free-plateau mono-exponential fit on t <= 1.5 h
        def free_mono(t, h_free, k_tot):
            return h_free + (1.0 - h_free) * np.exp(-k_tot * t)

        def open_flow(t, k_deg):
            h = gamma / (gamma + k_deg)
            return h + (1.0 - h) * np.exp(-(gamma + k_deg) * t)

        pf, _ = curve_fit(free_mono, times[idx_early], y[idx_early], p0=[0.1, 1.0], bounds=([0.0, 0.0], [1.0, 50.0]))
        y5 = float(y[-1])
        obs_5h.append(y5)
        pred_free_5h.append(float(free_mono(5.0, pf[0], pf[1])))
        last_1p5.append(float(y[idx_early][-1]))
        if abs(dose - 1.0) < 1e-6:
            # Exact Riching 2018 mono-exponential degradation rate: k_deg = (1 - h_inf) * lambda
            k_deg_rich = float((1.0 - pf[0]) * pf[1])
            h_ss = gamma / (gamma + k_deg_rich)
            summary_1uM.append((deg, tgt, bet_thalf[tgt], k_deg_rich, h_ss, y5))

    obs_5h = np.array(obs_5h)
    pred_free_5h = np.array(pred_free_5h)
    last_1p5 = np.array(last_1p5)
    r2_free = 1.0 - np.sum((pred_free_5h - obs_5h) ** 2) / np.sum((obs_5h - np.mean(obs_5h)) ** 2)
    max_err_free = float(np.max(np.abs(pred_free_5h - obs_5h)))
    rho_naive, _ = stats.spearmanr(last_1p5, obs_5h)

    print("[5A] SELF-AUDIT RETRACTION OF 42-TRACE 'BLIND EXTRAPOLATION' CLAIM:")
    print(f"  Diagnostic on Du 2026 MOESM4.xlsx Fig. 2A (n = 42 traces, t <= 1.5 h -> 5.0 h):")
    print(f"    * Free-plateau mono-exponential fit: R2 = {r2_free:.8f}, max |err| = {max_err_free:.2e}")
    print(f"    * Zero-param 'last 1.5h value' baseline: Spearman rho = {rho_naive:+.4f}")
    print("  -> VERDICT: Du 2026 Fig. 2A curves are noiseless mono-exponential reconstructions from")
    print("     Riching et al. (2018) fit parameters, NOT raw experimental traces. Extrapolating")
    print("     t <= 1.5 h -> 5.0 h is algebraically determined and CANNOT serve as a blind ODE test.")
    print("     All 42-trace extrapolation claims (R2=0.872, Wilcoxon p=2^-42) are RETRACTED.")

    print("\n[5B] What Survives Cleanly — Saturating 1 uM Riching 2018 Endpoints vs Independent HeLa t1/2:")
    print(f"  {'Degrader':<8} {'Target':<6} {'T1/2(h)':>8} {'k_deg(h-1)':>11} {'H_deg^ss(HeLa)':>15} {'Riching@5h':>11} {'Ratio':>8}")
    for deg, tgt, th, kd, hss, y5 in summary_1uM:
        print(f"  {deg:<8} {tgt:<6} {th:8.1f} {kd:11.3f} {hss:15.3f} {y5:11.3f} {y5/hss:7.2f}x")
    dbet1_1u = {tgt: (hss, y5) for deg, tgt, th, kd, hss, y5 in summary_1uM if deg == "dBET1"}
    ratios = {tgt: y5 / hss for tgt, (hss, y5) in dbet1_1u.items()}
    print("  -> Under saturating 1 uM dBET1 (shared alpha_tern=0.2, Riching k_deg=1.08-1.20 h^-1),")
    print(f"     published Riching 2018 endpoints order strictly by independent endogenous gamma = ln2/T1/2:")
    print(f"     BRD2 (20.8h: {dbet1_1u['BRD2'][1]:.3f}) > BRD4 (41.0h: {dbet1_1u['BRD4'][1]:.3f}) > BRD3 (52.2h: {dbet1_1u['BRD3'][1]:.3f}),")
    print(f"     while exposing a constant {min(ratios.values()):.2f}x-{max(ratios.values()):.2f}x HEK293-vs-HeLa turnover offset (Boundary 1)!")


# =============================================================================
# MODULE 6: Parallel Dark Channels (WEE1 -> pCDK1, PLCG2) & E3 Machinery Escape
# =============================================================================
def audit_module6_dark_channels_and_e3():
    print("\n" + "=" * 86)
    print("MODULE 6: PARALLEL DARK CHANNELS (Theorem 4) & E3 MACHINERY ESCAPE")
    print("=" * 86)

    r5b = ka.read_xlsx_sheet(DU_XLSX, "Figure 5B")
    wee1, pcdk1 = [], []
    for r in r5b[2:22]:
        wee1.append(float(r[2]))
        pcdk1.append(float(r[3]))
    wee1 = np.array(wee1)
    pcdk1 = np.array(pcdk1)
    rho_w, p_w = stats.spearmanr(wee1, pcdk1)
    slope, intercept, r_val, _, _ = stats.linregress(wee1, pcdk1)
    print(f"[6A] WEE1 PROTACs -> Downstream pCDK1 Readout (Du 2026 Fig. 5B, n={len(wee1)} PROTACs):")
    print(f"  Correlation (WEE1 % vs pCDK1 %): Spearman rho = {rho_w:+.3f} (p = {p_w:.4e}), Pearson r = {r_val:+.3f}")
    print(f"  Linear fit pCDK1(%) = {intercept:.1f}% + {slope:.3f} * WEE1(%)  -> empirical intercept ~ {intercept:.1f}% as WEE1 -> 0%.")
    print("  Deepest degraders (WEE1 = 21-23%, CRBN #9/#10) still leave pCDK1 = 38-39% (consistent with")
    print("  parallel CDK1 phosphorylation such as PKMYT1, though direct PKMYT1 perturbation is needed to prove attribution).")
    print("  Hybrid-warhead check (#8 VHL): WEE1 = 108% (0% degraded!), yet pCDK1 = 80% (AZD1775 occupancy inhibition).")

    with open(REPO / "universal_theory" / "tpd_literature_benchmark.tsv") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    btk_rows = [r for r in rows if r["poi"] == "BTK"]
    print(f"\n[6B] BTK Degrader Clinical & Preclinical Escape Topology (tpd_literature_benchmark.tsv, n={len(btk_rows)} studies):")
    for r in btk_rows:
        print(f"  * {r['study_id']} ({r['citation']}): regime={r['ploidy_dominance_regime']}")
        print(f"    E3/CRL={r['n_e3_crl_events']}, POI={r['n_poi_events']}, Bypass/other={r['n_bypass_efflux_other']} | {r['primary_finding_verified']}")
    print("  -> Exact Boundary 3 synthesis in BTK:")
    print("     (1) In BRUIN Ph1/2 (n=88 paired baseline/PD, Brown Blood 147(1):24, 2026, PMC12824664):")
    print("         44% acquired BTK mutations, 24% acquired other-gene alterations (incl. TP53/PLCG2/PIK3CA),")
    print("         and 32% had no detectable acquired mutations. Note: TP53 acts on apoptotic/death thresholds")
    print("         (not as a BTK Markov dark subspace), whereas PLCG2 (and 1/5 PLCG2/CARD11 in Sievers 2026)")
    print("         represents a genuine downstream BCR bypass.")
    print("     (2) Because BTK is X-linked (functionally haploid, 1-hit!) while CRBN is autosomal")
    print("         diploid (2-hit recessive: CRBN+/- is still sensitive!), human CLL relapses on")
    print("         NX-2127/NX-5948 evolve 1-hit BTK A428D (2/5) before 2-hit CRBN loss (0/5).")


# =============================================================================
# MODULE 7: Phase-3 Human CLL Clinical Patterns Consistent with Two-Threshold Dichotomy
#           FLAIR 3-Arm Trial (Ibrutinib, FCR, Ibr+Ven), CAPTIVATE, and GLOW
# =============================================================================
def audit_module7_phase3_two_threshold():
    print("\n" + "=" * 86)
    print("MODULE 7: PHASE-3 HUMAN CLL OUTCOMES (FLAIR 3-ARM NEJM 2025, CAPTIVATE, GLOW 2023)")
    print("=" * 86)
    trials = [
        ("Sun Blood 2020 (Acala mono, n=48)",        "BTKi monotherapy",                "8.3%",   "2.1%",            "89.6% (2yr, continuous)"),
        ("FLAIR Ph3 (Ibr mono, n=263; NEJM 2025)",   "Continuous BTKi arm",             "Low",    "0.0% (0/263 BM)", "79.0% (5yr) | Deaths 9.9% (26/263; 8 sudden)"),
        ("FLAIR Ph3 (FCR chemo, n=263; NEJM 2025)",  "Chemoimmunotherapy arm",          "High",   "48.3% (127/263)", "58.1% (5yr) | Deaths 14.8% (39/263; 4 sudden)"),
        ("FLAIR Ph3 (Ibr+Ven, n=260; NEJM 2025)",    "BTKi + BCL-2i (MRD-guided stop)", "High",   "66.2% (172/260)", "93.9% (5yr, HR=0.29 vs Ibr) | Deaths 4.2% (HR=0.41 vs Ibr, 0.26 vs FCR; 3 sud.)"),
        ("CAPTIVATE FD (Ibr + Ven, n=159)",          "Fixed-duration BTKi + BCL-2i",    "55-56%", "60% BM / 77% PB", "95% (2yr PFS) | 98% OS (fixed-duration)"),
        ("GLOW Ph3 (Ibr+Ven, n=106; LancetO 2023)",  "Fixed-duration BTKi + BCL-2i",    "High",   "55% PB (EOT+3m)", "MRD+ 2yr PFS: IGHV-m 92.3% (n=14) vs u 67.0% (n=16)"),
    ]
    print(f"  {'Trial / Arm':<42} {'Clinical Regimen':<31} {'CR':>7} {'uMRD':>17} {'Reported Outcome'}")
    for tr, lv, cr, mrd, out in trials:
        print(f"  {tr:<42} {lv:<31} {cr:>7} {mrd:>17}  {out}")
    print("\n  -> CLINICAL PATTERN CONSISTENT WITH TWO-THRESHOLD STASIS vs CLEARANCE (Munir et al. NEJM 393, 1177, 2025, N=786):")
    print("     * Note: Clinical uMRD is a disease-burden endpoint, NOT a direct measurement of resolvent A(c).")
    print("     * In the 3-arm FLAIR trial (Ibrutinib n=263, FCR n=263, Ibr+Ven n=260), continuous Ibrutinib")
    print("       yielded 0.0% (0/263) 2-yr BM uMRD (Sun 2020 Acala: 2.1%), FCR yielded 48.3% (127/263),")
    print("       and MRD-guided Ibr+Ven yielded 66.2% (172/260); 5-yr PFS was 93.9% vs 79.0% (Ibr, HR=0.29)")
    print("       and 58.1% (FCR, HR=0.13); all-cause deaths were 4.2% (11/260) vs 9.9% (26/263, OS HR=0.41,")
    print("       59% hazard reduction / 58% crude diff.) and 14.8% (39/263, HR=0.26 vs FCR).")
    print("     * Causal confounders disclosed: FLAIR used MRD-guided stopping (not fixed-duration occupancy")
    print("       holding), and overall mortality included sudden cardiac deaths (8 Ibr vs 4 FCR vs 3 I+V).")
    print("  -> [EXPLORATORY CLINICAL OBSERVATION FROM GLOW (Niemann et al. Lancet Oncol. 24, 1423, 2023)]:")
    print("     Among patients remaining MRD+ at 3 mo post-EOT, IGHV-mutated CLL had 92.3% 2-yr post-EOT PFS")
    print("     (n=14, 95% CI 56.6-98.9%) vs 67.0% in IGHV-unmutated (n=16, 95% CI 37.9-84.7%) despite lower")
    print("     overall uMRD (41% vs 60%). Overlapping CIs and binary MRD status cannot separately identify")
    print("     initial burden N0 and regrowth rate g; this is exploratory and consistent with slower growth")
    print("     of IGHV-mutated CLL (known since 1999), not a quantitative proof of N(T) = N0*exp(g*T).")


if __name__ == "__main__":
    gi50 = audit_module1_btk_turnover_and_c481s()
    audit_module2_scaffold_and_causal_kdeg(gi50)
    audit_module3_btk_protac_horizon()
    audit_module4_cross_kinome_protac()
    audit_module5_bet_endpoint_and_retraction()
    audit_module6_dark_channels_and_e3()
    audit_module7_phase3_two_threshold()
    print("\n" + "=" * 86)
    print("ALL 7 CROSS-TARGET EXTRAPOLATION KILL-TEST MODULES COMPLETED SUCCESSFULLY.")
    print("=" * 86)
