#!/usr/bin/env python3
"""
Layer 1 (Microscopic Sequence/Crystal/Free-Energy) x Layer 2 (Macroscopic Open-System Control)
Pullback Jacobian Audit — Strictly Drug-Free Coordinates, Zero Target Leakage, Zero Synthetic Data.

Tests the exact chain-rule bridge between:
  - Layer 1 (base feat/prl-submission-v3 @ 97041d8):
      Weng 2024 drug-free ddG (folding, RAF1, DARPin_K55 [ON], DARPin_K27 [OFF], SOS1),
      Weng 2024 drug-free NF1-GAP (delta_gap_fit), and
      WT crystal contacts (GDP_Nucleotide, RMC7977_CYPA, BI2865, Sotorasib_AMG510, Adagrasib_MRTX849)
  - Layer 2 (active open-system resolvent Eq. 1):
      Four genome-scale KRAS DMS screens across modalities:
        1. ON-state reversible glue: Aronchik 2026 RMC-7977 (note: empirical 10 uM residuals are non-zero: 8.3% G12D, 19.6% Q61L)
        2. OFF-state reversible (intermediate dose): Kim 2023 BI-2865
        3. OFF-state covalent (lower k_trap = 0.0153 s^-1): Feng 2022 Sotorasib (750 nM)
        4. OFF-state covalent (higher k_trap = 0.0214 s^-1): Feng 2022 Adagrasib (300 nM)
      Plus the FULL 12-dose steady-state sweep (0.1 nM -> 10,000 nM, T = 5 d = 5.5 t1/2):
        5. Kohsaka 2025 Table S7 BI-2865 MANO viability across transforming single missense variants.
"""

from __future__ import annotations

import csv
import math
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np
from scipy import stats

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "universal_theory" / "src"))
import kras_kinetic_horizon_audit as ka  # noqa: E402


def sigmoid(x: float) -> float:
    if x >= 0:
        z = math.exp(-x)
        return 1.0 / (1.0 + z)
    z = math.exp(x)
    return z / (1.0 + z)


def auprc_and_auroc(scores: np.ndarray, labels: np.ndarray) -> tuple[float, float, float]:
    """Return (AUROC, Average Precision, AP / base_rate)."""
    scores = np.asarray(scores, dtype=float)
    labels = np.asarray(labels, dtype=int)
    n_pos = int(labels.sum())
    n_neg = len(labels) - n_pos
    if n_pos == 0 or n_neg == 0:
        return np.nan, np.nan, np.nan
    pos_s = scores[labels == 1]
    neg_s = scores[labels == 0]
    u, _ = stats.mannwhitneyu(pos_s, neg_s, alternative="two-sided")
    auroc = float(u / (n_pos * n_neg))

    order = np.argsort(-scores, kind="mergesort")
    y_sorted = labels[order]
    tp = np.cumsum(y_sorted)
    prec = tp / np.arange(1, len(labels) + 1)
    ap = float(np.sum(prec[y_sorted == 1]) / n_pos)
    base = n_pos / len(labels)
    return auroc, ap, ap / base


def load_layer1_drug_free():
    # 1. Weng 2024 drug-free ddG (folding, RAF1, K55 [ON], K27 [OFF], SOS1)
    ddg = {}
    with open(REPO / "data/kras_l4/weng2024_ddg_single.tsv") as f:
        for r in csv.DictReader(f, delimiter="\t"):
            key = (int(r["pos"]), r["mt_aa"].strip())
            vals = {}
            for col in ["folding", "RAF1", "DARPin_K55", "DARPin_K27", "SOS1"]:
                vals[col] = float(r[col]) if r[col] not in ("", "NA") else np.nan
            ddg[key] = vals

    # 2. Weng 2024 drug-free NF1-GAP fitness perturbation
    gap = {}
    with open(REPO / "data/route2_blind_benchmarks/weng2024_undrugged_gap.tsv") as f:
        for r in csv.DictReader(f, delimiter="\t"):
            if r["mt_aa"].strip() != "*" and r["delta_gap_fit"] not in ("", "NA"):
                gap[(int(r["pos"]), r["mt_aa"].strip())] = float(r["delta_gap_fit"])

    # 3. WT crystal contacts (<= 4.5 A) per modality + drug-free GDP_Nucleotide
    contacts = defaultdict(dict)  # modality -> {pos: min_any_dist}
    with open(REPO / "data/route2_blind_benchmarks/parental_contacts_all_modalities.tsv") as f:
        for r in csv.DictReader(f, delimiter="\t"):
            contacts[r["modality_id"].strip()][int(r["pos"])] = float(r["min_any_dist"])

    return ddg, gap, contacts


def load_layer2_dms():
    # 1. Aronchik 2026 RMC-7977 (ON-state reversible glue)
    rmc = {}
    with open(REPO / "data/route2_blind_benchmarks/aronchik2026_rmc7977_dms_variants.tsv") as f:
        for r in csv.DictReader(f, delimiter="\t"):
            key = (int(r["pos"]), r["mt_aa"].strip())
            rmc[key] = (float(r["delta_lfc"]), int(r["is_hit_2sd"]))

    # 2. Kim 2023 BI-2865 (OFF-state reversible, intermediate dose)
    bi = {}
    with open(REPO / "data/route2_blind_benchmarks/kim2023_bi2865_dms_variants.tsv") as f:
        for r in csv.DictReader(f, delimiter="\t"):
            key = (int(r["pos"]), r["mt_aa"].strip())
            bi[key] = (float(r["krasi_dmso_lfc"]), int(r["is_hit"]))

    # 3 & 4. Feng 2022 Sotorasib (750 nM) & Adagrasib (300 nM) (OFF-state covalent in G12C)
    soto_raw, ada_raw = ka.parse_feng2022_table_s1()
    # Define consistent 2SD hit label matching Aronchik (Z >= mean + 2*SD, i.e. top escape tail)
    s_vals = np.array(list(soto_raw.values()))
    a_vals = np.array(list(ada_raw.values()))
    s_thr = float(np.mean(s_vals) + 2.0 * np.std(s_vals))
    a_thr = float(np.mean(a_vals) + 2.0 * np.std(a_vals))
    soto = {k: (v, int(v >= s_thr)) for k, v in soto_raw.items()}
    ada = {k: (v, int(v >= a_thr)) for k, v in ada_raw.items()}

    return {
        "RMC-7977 (ON glue)": (rmc, "RMC7977_CYPA"),
        "BI-2865 (OFF rev)": (bi, "BI2865"),
        "Sotorasib (OFF cov, low k_trap)": (soto, "Sotorasib_AMG510"),
        "Adagrasib (OFF cov, hi k_trap)": (ada, "Adagrasib_MRTX849"),
    }


# Canonical Layer 1 undrugged thermodynamic constants (src/blind_escape_predictor.py:48-50, 93-99)
RT_PHYS = 0.6163             # kcal/mol at 310.15 K
DG_FOLD_WT_BUFFER = -2.20    # native KRAS folding free energy at 37 C (kcal/mol)
DG_RAF1_WT_BUFFER = -1.20    # basal RAF1 signaling saturation buffer (kcal/mol)


def compute_layer1_features(key, ddg, gap, contacts):
    pos, _ = key
    d = ddg[key]
    df, dr, dk55, dk27, dsos = d["folding"], d["RAF1"], d["DARPin_K55"], d["DARPin_K27"], d["SOS1"]
    if any(math.isnan(x) for x in (df, dr, dk55, dk27)):
        return None
    # Canonical Layer 1 undrugged viability V_0(m) = p_fold * p_raf (zero drug info!)
    v0 = sigmoid(-(DG_FOLD_WT_BUFFER + df) / RT_PHYS) * sigmoid(-(DG_RAF1_WT_BUFFER + dr) / RT_PHYS)
    # Axis A1: ON-state equilibrium shear (K55 - RAF1, Layer 1 signature!)
    shear_k55 = max(0.0, dk55 - dr) * v0
    # Axis A2: OFF-state equilibrium shear (K27 - RAF1, GDP-state DARPin probe!)
    shear_k27 = max(0.0, dk27 - dr) * v0
    # Axis B1: Drug-free GDP nucleotide-pocket contact (strictly <= 4.5 A to GDP)
    gdp_dist = contacts["GDP_Nucleotide"].get(pos, 99.0)
    gdp_contact = (1.0 if gdp_dist <= 4.5 else 0.0) * v0
    gdp_invdist = (1.0 / gdp_dist if gdp_dist <= 4.5 else 0.0) * v0
    # Axis B2: Drug-free SOS1 interface shear
    shear_sos1 = max(0.0, dsos - dr) * v0 if not math.isnan(dsos) else np.nan
    # Axis C: Drug-free canonical NF1-GAP disruption
    gap_disrupt = gap.get(key, np.nan)
    return {
        "pos": pos,
        "v0": v0,
        "shear_k55": shear_k55,
        "shear_k27": shear_k27,
        "gdp_contact": gdp_contact,
        "gdp_invdist": gdp_invdist,
        "gdp_bin": 1 if gdp_dist <= 4.5 else 0,
        "shear_sos1": shear_sos1,
        "gap_disrupt": gap_disrupt,
    }


def test1_cross_modality_pullback(ddg, gap, contacts, dms_dict):
    print("=" * 96)
    print("TEST 1: LAYER 1 x LAYER 2 PULLBACK FILTER ACROSS 4 KRAS MODALITIES (~2,900 VARIANTS EACH)")
    print("  All Layer 1 predictors are 100% DRUG-FREE (Weng 2024 ddG + WT GDP crystal contacts).")
    print("  Canonical Layer 1 viability V_0(m) uses DG_fold=-2.20, DG_raf1=-1.20, RT=0.6163 kcal/mol.")
    print("=" * 96)

    for subset_name, distal_only in [
        ("ALL SHARED VARIANTS", False),
        ("DISTAL NON-CONTACT VARIANTS (>4.5 A from drug crystal)", True),
    ]:
        print(f"\n--- [{subset_name}] ---")
        print(
            f"{'Modality (n, hits)':<38} | {'K55-RAF1 (ON)':>14} | {'K27-RAF1 (OFF)':>14} | "
            f"{'GDP pocket':>14} | {'NF1-GAP':>14} | {'Drug contact':>13}"
        )
        print("-" * 124)
        for mname, (dms, cmod) in dms_dict.items():
            c_set = {p for p, dist in contacts[cmod].items() if dist <= 4.5}
            rows = []
            for key, (score_l2, hit) in dms.items():
                if key not in ddg:
                    continue
                if distal_only and key[0] in c_set:
                    continue
                feat = compute_layer1_features(key, ddg, gap, contacts)
                if feat is None:
                    continue
                feat["l2"] = score_l2
                feat["hit"] = hit
                feat["drug_c"] = (1.0 if key[0] in c_set else 0.0) * feat["v0"]
                rows.append(feat)

            y = np.array([r["hit"] for r in rows])
            lbl = f"{mname} ({len(rows)}, {int(y.sum())})"

            def fmt_pred(col):
                vals = np.array([r[col] for r in rows])
                ok = ~np.isnan(vals)
                auc, ap, lift = auprc_and_auroc(vals[ok], y[ok])
                return f"{auc:.3f} ({lift:4.1f}x)"

            s_k55 = fmt_pred("shear_k55")
            s_k27 = fmt_pred("shear_k27")
            s_gdp = fmt_pred("gdp_invdist")
            s_gap = fmt_pred("gap_disrupt")
            s_dc = "   (excluded)" if distal_only else fmt_pred("drug_c")
            print(f"{lbl:<38} | {s_k55:>14} | {s_k27:>14} | {s_gdp:>14} | {s_gap:>14} | {s_dc:>13}")

    # Direct sign-inversion check on WT GDP-contacting residues (excluding direct drug-pocket contacts)
    for filter_lbl, v_thr in [
        ("DISTAL VIABLE SUBSET (canonical Layer 1 V_0 >= 0.5, excludes misfolded/dead variants)", 0.5),
        ("ALL DISTAL VARIANTS UNFILTERED (V_0 >= 0.0, includes misfolded GDP-pocket dead mutants)", 0.0),
    ]:
        print(f"\n--- [SIGNED PULLBACK ON DRUG-FREE GDP-POCKET RESIDUES: {filter_lbl}] ---")
        for mname, (dms, cmod) in dms_dict.items():
            c_set = {p for p, dist in contacts[cmod].items() if dist <= 4.5}
            gdp_l2, non_l2, n_tot = [], [], 0
            for key, (score_l2, _) in dms.items():
                if key not in ddg or key[0] in c_set:
                    continue
                feat = compute_layer1_features(key, ddg, gap, contacts)
                if feat is None:
                    continue
                n_tot += 1
                if feat["v0"] < v_thr:
                    continue
                if feat["gdp_bin"] == 1:
                    gdp_l2.append(score_l2)
                else:
                    non_l2.append(score_l2)
            u, p = stats.mannwhitneyu(gdp_l2, non_l2, alternative="two-sided")
            diff = float(np.median(gdp_l2) - np.median(non_l2))
            kept_pct = 100.0 * (len(gdp_l2) + len(non_l2)) / max(1, n_tot)
            sign_str = "POSITIVE (resistance)" if diff > 0 else "NEGATIVE (sensitized)"
            print(
                f"  {mname:<34}: kept={kept_pct:5.1f}% | GDP (n={len(gdp_l2):3d}) med={np.median(gdp_l2):+.3f} vs "
                f"non-GDP (n={len(non_l2):4d}) med={np.median(non_l2):+.3f} | delta={diff:+.3f} (MWU p={p:.2e}) -> {sign_str}"
            )


def test2_kohsaka_dose_sweep_filter(ddg, gap, contacts):
    print("\n" + "=" * 96)
    print("TEST 2: LAYER-2 DOSE-SWEEP FILTER ON LAYER-1 AXES (Kohsaka 2025, 5-day T = 5.5 t1/2)")
    print("  Same transforming single-AA KRAS variants swept across BI-2865 from 10 nM -> 10,000 nM.")
    print("  Note: Across-mutant Spearman rho(c) is qualitatively compatible with a bandpass filter, not a direct measurement of single-curve chi_K(c).")
    print("=" * 96)
    rows_k = ka.read_xlsx_sheet(
        ka.DATA_H / "kohsaka2025" / "crc-25-0188_supplementary_table_s7_suppst7.xlsx",
        "Supplementary Table S7",
    )
    hdr_k = rows_k[4]
    doses = [float(rows_k[r][1]) for r in range(5, 17)]  # 0 .. 10000 nM
    single_muts = []
    bi_c = {p for p, dist in contacts["BI2865"].items() if dist <= 4.5}
    gdp_c = {p for p, dist in contacts["GDP_Nucleotide"].items() if dist <= 4.5}
    hydro_dead_set = {"G12R", "Q61K", "Q61L", "Q61R"}
    # Aligned exactly with kras_kinetic_horizon_audit.py (n=10 curated hyper-exchange alleles)
    hyper_exch_set = {"G13C", "G13D", "G13R", "G13V", "V14I", "L19F", "K117N", "A146P", "A146T", "A146V"}
    cyc_set = {"G12A", "G12C", "G12D", "G12F", "G12S", "G12V", "Q61H"}

    for ci in range(2, len(hdr_k)):
        al = hdr_k[ci].strip()
        m = re.match(r"^([A-Z])(\d+)([A-Z])$", al)
        if not m:
            continue
        pos, mt = int(m.group(2)), m.group(3)
        vals = [
            float(rows_k[r][ci]) if ci < len(rows_k[r]) and rows_k[r][ci] != "" else np.nan
            for r in range(5, 17)
        ]
        if any(np.isnan(vals)):
            continue
        key = (pos, mt)
        feat = compute_layer1_features(key, ddg, gap, contacts) if key in ddg else None
        single_muts.append({
            "al": al, "pos": pos, "vals": vals, "feat": feat,
            "is_bi_c": int(pos in bi_c), "is_gdp_c": int(pos in gdp_c),
            "grp": "dead" if al in hydro_dead_set else ("exch" if al in hyper_exch_set else ("cyc" if al in cyc_set else "other")),
        })

    print(f"Loaded n = {len(single_muts)} single-AA missense KRAS variants with full 12-dose 5-day viability curves.")
    print(f"Subgroups: Hydrolysis-dead (n={sum(x['grp']=='dead' for x in single_muts)}), Hyper-exchange (n={sum(x['grp']=='exch' for x in single_muts)}), Cycling G12X+Q61H (n={sum(x['grp']=='cyc' for x in single_muts)}).")

    print("\n[2A] Exact Dose Trajectory of Subgroup Median Viability (5-day saturating separation of Hydro-Dead vs Exch/Cyc):")
    print(f"  {'Dose (nM)':>10} | {'Cycling G12X+Q61H':>18} | {'Hyper-Exch (k+ up)':>19} | {'Hydro-Dead (k- dn)':>19} | {'Exch - Cyc':>11} | {'Dead - Exch':>12}")
    print("  " + "-" * 102)
    for ri in [4, 5, 6, 7, 8, 9, 10, 11]:  # 5 nM -> 10,000 nM
        d_nm = doses[ri]
        m_cyc = float(np.median([x["vals"][ri] for x in single_muts if x["grp"] == "cyc"]))
        m_exc = float(np.median([x["vals"][ri] for x in single_muts if x["grp"] == "exch"]))
        m_ded = float(np.median([x["vals"][ri] for x in single_muts if x["grp"] == "dead"]))
        print(f"  {d_nm:10.0f} | {m_cyc:18.3f} | {m_exc:19.3f} | {m_ded:19.3f} | {m_exc - m_cyc:+11.3f} | {m_ded - m_exc:+12.3f}")

    # Test Layer-1 drug-free predictors across dose sweep: BOTH strict distal (>4.5 A) AND all shared
    with_f_all = [x for x in single_muts if x["feat"] is not None]
    with_f_dist = [x for x in with_f_all if x["is_bi_c"] == 0]
    for sub_lbl, sub_list in [
        (f"STRICT DISTAL >4.5 A FROM BI-2865 (n = {len(with_f_dist)}; NF1-GAP non-NaN n = {sum(not math.isnan(x['feat']['gap_disrupt']) for x in with_f_dist)})", with_f_dist),
        (f"ALL SHARED VARIANTS INCL. {len(with_f_all)-len(with_f_dist)} POCKET CONTACTS (n = {len(with_f_all)}; NF1-GAP n = {sum(not math.isnan(x['feat']['gap_disrupt']) for x in with_f_all)})", with_f_all),
    ]:
        print(f"\n[2B] Layer-1 Drug-Free Predictors Across BI-2865 Dose Sweep — {sub_lbl}:")
        print(f"  {'Dose (nM)':>10} | {'K55-RAF1 rho (p)':>18} | {'K27-RAF1 rho (p)':>18} | {'GDP-pkt rho (p)':>18} | {'NF1-GAP rho (p)':>18} | {'BI-pkt rho (p)':>17}")
        print("  " + "-" * 112)
        for ri in [5, 6, 7, 8, 9, 10, 11]:  # 10 nM -> 10,000 nM
            d_nm = doses[ri]
            yv = np.array([x["vals"][ri] for x in sub_list])

            def rstr(vec):
                ok = ~np.isnan(vec)
                if ok.sum() < 5 or np.std(vec[ok]) == 0:
                    return "       (excluded)"
                r, p = stats.spearmanr(vec[ok], yv[ok])
                return f"{r:+.3f} ({p:.3f})"

            v_k55 = np.array([x["feat"]["shear_k55"] for x in sub_list])
            v_k27 = np.array([x["feat"]["shear_k27"] for x in sub_list])
            v_gdp = np.array([x["feat"]["gdp_invdist"] for x in sub_list])
            v_gap = np.array([x["feat"]["gap_disrupt"] for x in sub_list])
            v_bi = np.array([float(x["is_bi_c"]) for x in sub_list])
            print(f"  {d_nm:10.0f} | {rstr(v_k55):>18} | {rstr(v_k27):>18} | {rstr(v_gdp):>18} | {rstr(v_gap):>18} | {rstr(v_bi):>17}")


def _run_cv_linear(X: np.ndarray, y: np.ndarray, y_bin: np.ndarray, groups: np.ndarray | None = None):
    """5-fold OLS CV: residue-grouped (GroupKFold by pos) if groups is provided, else variant-level."""
    rng = np.random.default_rng(42)
    preds = np.zeros_like(y)
    if groups is not None:
        uniq = np.array(sorted(set(groups.tolist())))
        perm = rng.permutation(uniq)
        pos_to_fold = {int(p): int(i % 5) for i, p in enumerate(perm)}
        fold_ids = np.array([pos_to_fold[int(g)] for g in groups])
    else:
        idx = rng.permutation(len(y))
        fold_ids = np.empty(len(y), dtype=int)
        for f in range(5):
            fold_ids[idx[f::5]] = f
    for fold in range(5):
        val_m = fold_ids == fold
        tr_m = ~val_m
        mu, sd = X[tr_m].mean(axis=0), X[tr_m].std(axis=0) + 1e-8
        Xtr = np.c_[np.ones(tr_m.sum()), (X[tr_m] - mu) / sd]
        Xva = np.c_[np.ones(val_m.sum()), (X[val_m] - mu) / sd]
        w, _, _, _ = np.linalg.lstsq(Xtr, y[tr_m], rcond=None)
        preds[val_m] = Xva @ w
    r2 = 1.0 - float(np.sum((preds - y) ** 2) / np.sum((y - y.mean()) ** 2))
    rho, _ = stats.spearmanr(preds, y)
    auc, _ap, lift = auprc_and_auroc(preds, y_bin)
    return r2, float(rho), float(auc), float(lift)


def test3_seam_residual_audit(ddg, gap, contacts, dms_dict):
    print("\n" + "=" * 96)
    print("TEST 3: HONEST SEAM-THICKNESS AUDIT (Strictly Separated Distal-Only vs All-Variant Residue-Grouped CV)")
    print("  Primary CV: 5-fold GroupKFold by residue position (eliminates position-level feature leakage).")
    print("  Features (distal): folding, RAF1, K55, K27, SOS1, K55-RAF1, K27-RAF1, GDP_invdist, NF1-GAP.")
    print("  Features (all-variant): adds WT crystal drug-contact indicator (<=4.5 A).")
    print("=" * 96)
    for mode_lbl, distal_only in [
        ("DISTAL ONLY (>4.5 A from drug, ZERO drug-contact feature)", True),
        ("ALL VARIANTS (includes <=4.5 A drug-contact indicator)", False),
    ]:
        print(f"\n--- [{mode_lbl}] ---")
        for mname, (dms, cmod) in dms_dict.items():
            c_set = {p for p, dist in contacts[cmod].items() if dist <= 4.5}
            X, y, y_bin, pos_arr = [], [], [], []
            for key, (score_l2, hit) in dms.items():
                if key not in ddg:
                    continue
                if distal_only and key[0] in c_set:
                    continue
                d = ddg[key]
                feat = compute_layer1_features(key, ddg, gap, contacts)
                if feat is None or math.isnan(d["SOS1"]):
                    continue
                g_val = gap.get(key, 0.0)
                row = [
                    d["folding"], d["RAF1"], d["DARPin_K55"], d["DARPin_K27"], d["SOS1"],
                    feat["shear_k55"], feat["shear_k27"], feat["gdp_invdist"], g_val,
                ]
                if not distal_only:
                    row.append(1.0 if key[0] in c_set else 0.0)
                X.append(row)
                y.append(score_l2)
                y_bin.append(hit)
                pos_arr.append(key[0])
            X = np.array(X)
            y = np.array(y)
            y_bin = np.array(y_bin)
            pos_arr = np.array(pos_arr)
            r2_g, rho_g, auc_g, lift_g = _run_cv_linear(X, y, y_bin, groups=pos_arr)
            r2_v, rho_v, auc_v, lift_v = _run_cv_linear(X, y, y_bin, groups=None)
            print(
                f"  {mname:<34} (n={len(y):4d}, hits={int(y_bin.sum()):3d}) | "
                f"GroupKFold: R2={r2_g:+.3f}, rho={rho_g:+.3f}, AUROC={auc_g:.3f} ({lift_g:3.1f}x) | "
                f"VarCV: R2={r2_v:+.3f}, AUROC={auc_v:.3f} ({lift_v:3.1f}x)"
            )


if __name__ == "__main__":
    ddg, gap, contacts = load_layer1_drug_free()
    dms_dict = load_layer2_dms()
    test1_cross_modality_pullback(ddg, gap, contacts, dms_dict)
    test2_kohsaka_dose_sweep_filter(ddg, gap, contacts)
    test3_seam_residual_audit(ddg, gap, contacts, dms_dict)
    print("\n" + "=" * 96)
    print("LAYER 1 x LAYER 2 PULLBACK AUDIT COMPLETED SUCCESSFULLY.")
    print("=" * 96)
