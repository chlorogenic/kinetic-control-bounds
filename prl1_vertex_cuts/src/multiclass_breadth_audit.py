#!/usr/bin/env python3
"""
Cross-Superfamily Open-System Breadth & Direct Linear 2-Sink Resolvent Audit
============================================================================
100% primary public Open-Access Springer Nature Source Data (zero synthetic points,
zero assay welding, strict separation of linear protein-abundance readouts `a^T x`
from nonlinear downstream signaling endpoints):

  Module 1 — SWI/SNF Chromatin Remodeler (SMARCA4, Dual-E3 Monovalent Molecular Glues):
      V. A. Spiteri et al., Nat. Chem. Biol. 22, 1666-1675 (2026), PMC13612222.
      Direct linear abundance test on endogenous SMARCA4-HiBiT across 4 isogenic genotypes
      (WT, DCAF16 KO, FBXO22 KO, DKO; n=6 bio reps/genotype across 2 dilution series,
      18 doses total, 11 active doses with Delta_12 > 10%):
        * Descriptive active-dose comparison of single-pool harmonic u_res=(u1^-1+u2^-1-1)^-1
          vs Bliss u1*u2 with exact delta-method SE propagation from all 4 genotypes (including
          shared DKO denominator covariance); no pseudo-independent dose-level p-value claimed
        * Explicit audit of u_12 < min(u_1, u_2): Cpd 2 @ 10 uM gives u_12 = 0.075 >= u_2 = 0.069,
          precluding H_s > 0 confirmation
        * Live-cell kinetics (Figs. 1g, 4g): 24 h endpoint vs 64-139 h primary t_1/2 (~2.4
          effective half-lives at 1 uM Cpd 2 -> B2 finite-time approach caveat)

  Module 2 — ncBAF Chromatin Remodeler (BRD9, Reversible-Covalent DCAF16 Glue AMPTX-1):
      S. J. Hughes et al., Nat. Commun. 16, 8516 (2025), PMC12559202.
      6h BRD9-HiBiT Hook rebound (B4), MLN4924/BTZ/POI-ligand cut deletion, MCF-7 DCAF16-WT
      vs KO sink deletion, and 24h live-cell kinetics (N_t = 289).

  Module 3 — HAT Transcriptional Coactivators (p300 / CBP, Paralog-Selective vs Dual PROTACs):
      M. S. Asem et al., Nat. Commun. 17, 6111 (2026), PMC13358106.
      p300-HiBiT Hook rebound (B4), paralog CBP sparing vs dual Degrader 28, downstream
      H3K27Ac (histone modification mark, NOT target abundance a^T x; B3 paralog floor),
      MG132/GNE-781/Pomalidomide rescue, and ubiquitination selectivity (B1).

  Module 4 — Outer Mitochondrial Membrane Anti-Apoptotics (BCL-xL / BCL-2, VHL PROTACs):
      D. Nayak et al., Nat. Commun. 15, 2743 (2024), PMC10979003;
      T. Mathieson et al., Nat. Commun. 9, 689 (2018), PMC5814408.
      Live-cell 0-8h HEK293T HiBiT kinetics (3 active BCL-2 traces, R^2=0.783-0.992, inferred
      t_1/2,eff=5.27h) contrasted against primary-cell endogenous BCL2 t_1/2=156.7h (30x B1
      cell-context turnover divergence, NOT physiological Theorem 2 validation).

  Module 5 — 7-TM Membrane GPCRs (AT1R, RXFP1, CCR6, Antibody Trafficking Degraders GTACs):
      K. Rhee et al., Nature 659, 816-826 (2026), PMC13632652.
      Nonzero cell-surface residuals across 31 active constructs (incomplete depletion only;
      does NOT test the directed vertex-cut iff condition) and off-diagonal trafficking /
      signaling decoupling (B4) on nonlinear cAMP/NFAT endpoints.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from scipy import stats
from scipy.optimize import curve_fit

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "universal_theory" / "src"))
import kras_kinetic_horizon_audit as ka  # noqa: E402

DATA_M = REPO / "universal_theory" / "data" / "multiclass_breadth"


def _f(val: str) -> float | None:
    s = str(val).strip().rstrip("*").strip()
    if not s or s in {"-", "#N/A", "NA", "N/A", "nan"}:
        return None
    try:
        return float(s)
    except ValueError:
        return None


def _mean_reps(row: list[str], c0: int, n: int) -> np.ndarray:
    vals = []
    for c in range(c0, min(c0 + n, len(row))):
        v = _f(row[c])
        if v is not None:
            vals.append(v)
    return np.array(vals, dtype=float)


# =============================================================================
# MODULE 1: SPITERI 2026 (SMARCA4-HiBiT Dual-E3 Parallel-Sink Resolvent Test)
# =============================================================================
def load_spiteri2026() -> dict:
    base = DATA_M / "spiteri2026"
    out: dict = {"compounds": {}, "kinetics": {}, "l59w": [], "ub_ed2d": {}}

    for label, fn, sh in [
        ("Compound 1", "MOESM8_Fig1.xlsx", "1f"),
        ("Compound 2", "MOESM13_Fig4.xlsx", "4f"),
    ]:
        rows = ka.read_xlsx_sheet(base / fn, sh)
        pts = []
        for r in rows[2:]:
            if not r or not _f(r[0]):
                continue
            dose = float(r[0])
            wt = _mean_reps(r, 1, 6)
            d16_ko = _mean_reps(r, 7, 6)   # FBXO22 sink only -> u2
            f22_ko = _mean_reps(r, 13, 6)  # DCAF16 sink only -> u1
            dko = _mean_reps(r, 19, 6)     # 0 sinks baseline

            # Raw independent genotype means & SEs (n=6 biological replicates each)
            y0, se0 = float(np.mean(dko)), float(np.std(dko, ddof=1) / math.sqrt(len(dko)))
            y1, se1 = float(np.mean(f22_ko)), float(np.std(f22_ko, ddof=1) / math.sqrt(len(f22_ko)))
            y2, se2 = float(np.mean(d16_ko)), float(np.std(d16_ko, ddof=1) / math.sqrt(len(d16_ko)))
            y12, se12 = float(np.mean(wt)), float(np.std(wt, ddof=1) / math.sqrt(len(wt)))

            u1 = y1 / y0
            u2 = y2 / y0
            u12 = y12 / y0
            # Ratio SEs accounting for DKO denominator SE
            u1_se = float(math.sqrt((se1 / y0) ** 2 + (y1 * se0 / y0**2) ** 2))
            u2_se = float(math.sqrt((se2 / y0) ** 2 + (y2 * se0 / y0**2) ** 2))
            u12_se = float(math.sqrt((se12 / y0) ** 2 + (y12 * se0 / y0**2) ** 2))
            u12_sem_raw = se12 / y0  # fixed-DKO SEM (reported previously)

            # Linear drops & 2-sink interaction Sigma = Delta_12 - (Delta_1 + Delta_2) = (y1+y2-y12)/y0 - 1
            sigma = u1 + u2 - u12 - 1.0
            # Exact delta-method SE of Sigma = (y1 + y2 - y12)/y0 - 1 wrt independent (y1, y2, y12, y0)
            dsig_dy0 = -(y1 + y2 - y12) / (y0**2)
            se_sig = float(
                math.sqrt(
                    (se1 / y0) ** 2
                    + (se2 / y0) ** 2
                    + (se12 / y0) ** 2
                    + (dsig_dy0 * se0) ** 2
                )
            )

            # Exact single-pool harmonic resolvent u_res = (y0/y1 + y0/y2 - 1)^-1 and Bliss u1*u2
            u_res = 1.0 / (1.0 / u1 + 1.0 / u2 - 1.0)
            u_bliss = u1 * u2
            u_lin = max(0.0, u1 + u2 - 1.0)

            # Exact delta-method SE of u_res wrt independent (y1, y2, y0)
            du_res_dy1 = (u_res**2) * y0 / (y1**2)
            du_res_dy2 = (u_res**2) * y0 / (y2**2)
            du_res_dy0 = -(u_res**2) * (1.0 / y1 + 1.0 / y2)
            u_res_se = float(
                math.sqrt(
                    (du_res_dy1 * se1) ** 2
                    + (du_res_dy2 * se2) ** 2
                    + (du_res_dy0 * se0) ** 2
                )
            )

            # Exact delta-method SE of u_bliss = y1*y2/y0^2 wrt independent (y1, y2, y0)
            u_bliss_se = float(
                math.sqrt(
                    (y2 / y0**2 * se1) ** 2
                    + (y1 / y0**2 * se2) ** 2
                    + (-2.0 * y1 * y2 / y0**3 * se0) ** 2
                )
            )

            # Exact delta-method SE of residual delta = u12 - u_res (shared DKO covariance included!)
            ddelta_dy0 = -y12 / (y0**2) - du_res_dy0
            err_res = u12 - u_res
            err_res_se = float(
                math.sqrt(
                    (se12 / y0) ** 2
                    + (du_res_dy1 * se1) ** 2
                    + (du_res_dy2 * se2) ** 2
                    + (ddelta_dy0 * se0) ** 2
                )
            )

            pts.append(
                {
                    "compound": label,
                    "dose_uM": dose,
                    "u1_dcaf16": u1,
                    "u1_se": u1_se,
                    "u2_fbxo22": u2,
                    "u2_se": u2_se,
                    "u12_wt": u12,
                    "u12_sem": u12_se,
                    "u12_sem_raw": u12_sem_raw,
                    "u_res": u_res,
                    "u_res_se": u_res_se,
                    "u_bliss": u_bliss,
                    "u_bliss_se": u_bliss_se,
                    "u_lin": u_lin,
                    "sigma": sigma,
                    "sigma_se": se_sig,
                    "err_res": err_res,
                    "err_res_se": err_res_se,
                    "err_bliss": u12 - u_bliss,
                    "below_min_arm": bool(u12 < min(u1, u2)),
                }
            )
        out["compounds"][label] = pts

    # Live-cell kinetics (1g & 4g)
    for label, fn, sh in [
        ("Cpd 1 (Fig 1g)", "MOESM8_Fig1.xlsx", "1g"),
        ("Cpd 2 1uM (Fig 4g)", "MOESM13_Fig4.xlsx", "4g"),
    ]:
        rows = ka.read_xlsx_sheet(base / fn, sh)
        hdr = rows[1]
        t = np.array([float(r[0]) for r in rows[2:] if r and _f(r[0]) is not None])
        traces = {}
        for j, name in [(j, x.strip()) for j, x in enumerate(hdr) if x and j > 0]:
            y = np.array(
                [float(np.mean(_mean_reps(r, j, 3))) for r in rows[2:] if r and _f(r[0]) is not None]
            )
            popt, _ = curve_fit(
                lambda tt, H, u0, lam: H + (u0 - H) * np.exp(-lam * (tt - t[0])),
                t,
                y,
                p0=[min(max(y[-1], 0.01), 1.2), y[0], 0.1],
                bounds=([0.0, 0.4, 1e-4], [1.5, 1.5, 5.0]),
            )
            yhat = popt[0] + (popt[1] - popt[0]) * np.exp(-popt[2] * (t - t[0]))
            r2 = float(1.0 - np.sum((y - yhat) ** 2) / np.sum((y - np.mean(y)) ** 2))
            traces[name] = {
                "n_pts": len(t),
                "t_span_h": (float(t[0]), float(t[-1])),
                "y_start": float(y[0]),
                "y_end": float(y[-1]),
                "H_fit": float(popt[0]),
                "lam_h": float(popt[2]),
                "lam_H": float(popt[2] * popt[0]),
                "r2": r2,
            }
        out["kinetics"][label] = traces

    # Fig 5b: DCAF16 L59W gain-of-function E3 mutant with Compound 2
    r5b = ka.read_xlsx_sheet(base / "MOESM14_Fig5.xlsx", "5b")
    for r in r5b[2:]:
        if not r or not _f(r[0]):
            continue
        dose = float(r[0])
        wt = float(np.mean(_mean_reps(r, 1, 6)))
        dko = float(np.mean(_mean_reps(r, 7, 6)))
        dko_wt = float(np.mean(_mean_reps(r, 13, 6)))
        dko_l59w = float(np.mean(_mean_reps(r, 19, 6)))
        out["l59w"].append(
            {
                "dose_uM": dose,
                "wt": wt,
                "dko": dko,
                "dko_dcaf16_wt": dko_wt,
                "dko_dcaf16_l59w": dko_l59w,
            }
        )

    # ED Fig 2d: NanoBRET ubiquitination across 4 E3 genotypes
    red2d = ka.read_xlsx_sheet(base / "MOESM18_EDFig2.xlsx", "EDF 2d")
    for r in red2d[2:]:
        if r and r[0]:
            out["ub_ed2d"][r[0].replace("\xa0", " ").strip()] = float(np.mean(_mean_reps(r, 4, 3)))

    return out


# =============================================================================
# MODULE 2: HUGHES 2025 (BRD9-HiBiT Covalent DCAF16 Molecular Glue AMPTX-1)
# =============================================================================
def load_hughes2025() -> dict:
    path = DATA_M / "hughes2025" / "MOESM8_SourceData.xlsx"
    r3 = ka.read_xlsx_sheet(path, "Figure 3")
    fig3a = []
    fig3d = []
    for row in r3[1:11]:
        c3a = _f(row[1]) if len(row) > 1 else None
        if c3a is not None:
            fig3a.append(
                {
                    "conc_nM": c3a,
                    "dmso": float(np.mean(_mean_reps(row, 2, 4))),
                    "mln4924": float(np.mean(_mean_reps(row, 6, 4))),
                    "poi_ligand": float(np.mean(_mean_reps(row, 10, 4))),
                    "btz": float(np.mean(_mean_reps(row, 14, 4))),
                }
            )
        c3d = _f(row[32]) if len(row) > 32 else None
        if c3d is not None:
            fig3d.append(
                {
                    "conc_nM": c3d,
                    "dcaf16_wt": float(np.mean(_mean_reps(row, 33, 4))),
                    "dcaf16_ko": float(np.mean(_mean_reps(row, 37, 4))),
                }
            )

    r2 = ka.read_xlsx_sheet(path, "Figure 2")
    hdr2 = r2[0]
    doses_2c = [(j, hdr2[j].replace("\xa0", " ").strip()) for j in range(9, 36, 3) if j < len(hdr2) and hdr2[j]]
    t_vals = []
    series = {name: [] for _, name in doses_2c}
    for row in r2[1:]:
        if len(row) <= 9:
            continue
        tv = _f(row[8])
        if tv is None:
            continue
        t_vals.append(tv)
        for j, name in doses_2c:
            vals = _mean_reps(row, j, 3)
            series[name].append(float(np.mean(vals)) if len(vals) else float("nan"))
    t_arr = np.array(t_vals, dtype=float)
    kin = {}
    for _, name in doses_2c:
        y = np.array(series[name], dtype=float)
        idx_min = int(np.nanargmin(y))
        kin[name] = {
            "n_pts": len(t_arr),
            "t_nadir_h": float(t_arr[idx_min]),
            "y_nadir": float(y[idx_min]),
            "y_24h": float(y[-1]),
        }
    return {"fig3a": fig3a, "fig3d": fig3d, "fig2c_kinetics": kin}


# =============================================================================
# MODULE 3: ASEM 2026 (p300 / CBP Paralog-Selective vs Dual PROTACs)
# =============================================================================
def load_asem2026() -> dict:
    path = DATA_M / "p300_cbp2026" / "MOESM6_SourceData.xlsx"
    r2a = ka.read_xlsx_sheet(path, "Fig. 2a")
    fig2a = {"Degrader 25": [], "Degrader 26": [], "Degrader 27": []}
    for row in r2a[3:]:
        c = _f(row[0]) if row else None
        if c is None:
            continue
        for deg, c0 in [("Degrader 25", 1), ("Degrader 26", 7), ("Degrader 27", 13)]:
            fig2a[deg].append(
                {
                    "conc_uM": c,
                    "p300": float(np.mean(_mean_reps(row, c0, 2))),
                    "cbp": float(np.mean(_mean_reps(row, c0 + 2, 2))),
                    "brd4": float(np.mean(_mean_reps(row, c0 + 4, 2))),
                }
            )

    r2d = ka.read_xlsx_sheet(path, "Fig. 2d")
    fig2d = {"Degrader 25": [], "Degrader 26": [], "Degrader 27": []}
    for row in r2d[3:]:
        c = _f(row[0]) if row else None
        if c is None:
            continue
        for deg, c0 in [("Degrader 25", 1), ("Degrader 26", 5), ("Degrader 27", 9)]:
            h3 = _mean_reps(row, c0, 2)
            ac = _mean_reps(row, c0 + 2, 2)
            if len(ac):
                fig2d[deg].append(
                    {
                        "conc_uM": c,
                        "h3": float(np.mean(h3)) if len(h3) else float("nan"),
                        "h3k27ac": float(np.mean(ac)),
                    }
                )

    r2e = ka.read_xlsx_sheet(path, "Fig. 2e")
    rescues_25 = []
    for row in r2e[2:]:
        c = _f(row[0]) if row else None
        if c is None:
            continue
        rescues_25.append(
            {
                "conc_uM": c,
                "deg25": float(np.mean(_mean_reps(row, 1, 2))),
                "mg132": float(np.mean(_mean_reps(row, 3, 2))),
                "gne781": float(np.mean(_mean_reps(row, 5, 2))),
                "pom": float(np.mean(_mean_reps(row, 7, 2))),
            }
        )

    # Supp Fig 2c, d: Dual Degrader 28 vs Selective Degrader 27 (3 bio reps x 3 tech reps)
    rs2 = ka.read_xlsx_sheet(path, "Supplementary Fig. 2c, d")
    dual28 = {"p300": {}, "cbp": {}}
    for target, start_rows in [("p300", [4, 15, 26]), ("cbp", [38, 49, 60])]:
        by_dose: dict[float, list[float]] = {}
        for sr in start_rows:
            for k in range(10):
                if sr + k >= len(rs2):
                    continue
                row = rs2[sr + k]
                c = _f(row[1]) if len(row) > 1 else None
                if c is None:
                    continue
                vals = _mean_reps(row, 11, 3)  # Degrader 28 col 11..13
                if len(vals):
                    ck = round(c, 6)
                    by_dose.setdefault(ck, []).extend(vals.tolist())
        dual28[target] = {k: float(np.mean(v)) for k, v in sorted(by_dose.items(), reverse=True)}

    # Fig 3e: cellular ubiquitination selectivity (WT p300 vs WT CBP)
    r3e = ka.read_xlsx_sheet(path, "Fig. 3e")
    ub3e = {}
    if len(r3e) >= 9:
        ub3e = {
            "p300_dmso": float(np.mean(_mean_reps(r3e[2], 1, 9))),
            "p300_deg27": float(np.mean(_mean_reps(r3e[3], 1, 9))),
            "p300_deg28": float(np.mean(_mean_reps(r3e[4], 1, 9))),
            "cbp_dmso": float(np.mean(_mean_reps(r3e[6], 1, 9))),
            "cbp_deg27": float(np.mean(_mean_reps(r3e[7], 1, 9))),
            "cbp_deg28": float(np.mean(_mean_reps(r3e[8], 1, 9))),
        }

    return {"fig2a": fig2a, "fig2d": fig2d, "rescues_25": rescues_25, "dual28": dual28, "ub3e": ub3e}


# =============================================================================
# MODULE 4: NAYAK 2024 (BCL-xL / BCL-2 HiBiT Kinetics) + MATHIESON 2018 t_1/2
# =============================================================================
def load_nayak2024_and_mathieson2018() -> dict:
    p_nayak = DATA_M / "bclxl2024" / "MOESM4_SourceData.xlsx"
    kinetics = {}
    for target, sh in [("BCL-xL", "Fig. 4c"), ("BCL-2", "Fig. 4d")]:
        rows = ka.read_xlsx_sheet(p_nayak, sh)
        t_min = np.array([float(x) for x in rows[50][2:11]])
        t_h = t_min / 60.0
        conds = {}
        for r_idx in [51, 53, 55, 57]:
            cond = rows[r_idx][1].strip()
            y1 = np.array([float(x) for x in rows[r_idx][2:11]]) / 100.0
            y2 = np.array([float(x) for x in rows[r_idx + 1][2:11]]) / 100.0
            y = 0.5 * (y1 + y2)
            # Fit Theorem 2 saturating flow u(t) = H + (u0 - H)*exp(-lam*t)
            popt, _ = curve_fit(
                lambda tt, H, u0, lam: H + (u0 - H) * np.exp(-lam * tt),
                t_h,
                y,
                p0=[max(0.05, y[-1]), y[0], 0.5],
                bounds=([0.0, 0.7, 1e-3], [1.2, 1.2, 10.0]),
            )
            yhat = popt[0] + (popt[1] - popt[0]) * np.exp(-popt[2] * t_h)
            r2 = float(1.0 - np.sum((y - yhat) ** 2) / np.sum((y - np.mean(y)) ** 2))
            conds[cond] = {
                "t_h": t_h.tolist(),
                "y_mean": y.tolist(),
                "y_6h": float(y[-2]),
                "y_8h": float(y[-1]),
                "H_fit": float(popt[0]),
                "u0_fit": float(popt[1]),
                "lam_h": float(popt[2]),
                "gamma_eff_h": float(popt[2] * popt[0]),
                "t_half_eff_h": float(math.log(2.0) / (popt[2] * popt[0])) if popt[2] * popt[0] > 0 else float("inf"),
                "r2": r2,
            }
        kinetics[target] = conds

    # Mathieson 2018 endogenous primary-cell protein half-lives
    p_math = DATA_M / "mathieson2018" / "MOESM5_SuppData2.xlsx"
    rm = ka.read_xlsx_sheet(p_math, "protein half lives high qual")
    wanted = {"SMARCA4", "SMARCA2", "BRD9", "EP300", "CREBBP", "BCL2L1", "BCL2", "BTK", "KRAS", "BRD4"}
    t_halves = {}
    for row in rm[1:]:
        if not row or row[0] not in wanted:
            continue
        gene = row[0]
        # Columns: 1=Bcell r1, 4=Bcell r2, 7=NK r1, 10=NK r2, 13=Hep r1, 16=Hep r2, 19=Mono r1, 22=Mono r2
        entries = {}
        for cell, c1, c2 in [
            ("Bcells", 1, 4),
            ("NKcells", 7, 10),
            ("Hepatocytes", 13, 16),
            ("Monocytes", 19, 22),
        ]:
            vals = [v for v in (_f(row[c1]) if c1 < len(row) else None, _f(row[c2]) if c2 < len(row) else None) if v is not None]
            if vals:
                entries[cell] = vals
        t_halves[gene] = entries

    return {"kinetics": kinetics, "mathieson_t_half": t_halves}


# =============================================================================
# MODULE 5: RHEE 2026 (7-TM GPCR Antibody Trafficking Degraders GTACs)
# =============================================================================
def load_rhee2026() -> dict:
    base = DATA_M / "gpcr_gtac2026"
    out = {}

    # AT1R
    r_at = ka.read_xlsx_sheet(base / "MOESM3_AT1R.xlsx", "Sheet1")
    at_list = []
    for row in r_at[2:9]:
        dep = _f(row[1]) if len(row) > 1 else None
        inh = _f(row[3]) if len(row) > 3 else None
        if dep is not None:
            at_list.append(
                {
                    "id": row[0].strip(),
                    "max_dep_pct": dep,
                    "surface_floor_pct": 100.0 - dep,
                    "dep_ic50_nM": _f(row[2]),
                    "max_inh_pct": inh,
                    "inh_ic50_nM": _f(row[4]) if len(row) > 4 else None,
                }
            )
    out["AT1R"] = at_list

    # RXFP1
    r_rx = ka.read_xlsx_sheet(base / "MOESM4_RXFP1.xlsx", "Sheet1")
    rx_list = []
    for row in r_rx[2:]:
        if not row or not row[0]:
            continue
        dep = _f(row[1]) if len(row) > 1 else None
        inh = _f(row[3]) if len(row) > 3 else None
        if dep is not None:
            rx_list.append(
                {
                    "id": row[0].strip(),
                    "max_dep_pct": dep,
                    "surface_floor_pct": 100.0 - dep,
                    "dep_ic50_nM": _f(row[2]),
                    "max_inh_pct": inh,
                    "inh_ic50_nM": _f(row[4]) if len(row) > 4 else None,
                }
            )
    out["RXFP1"] = rx_list

    # CCR6
    r_cc = ka.read_xlsx_sheet(base / "MOESM5_CCR6.xlsx", "Sheet1")
    cc_list = []
    for row in r_cc[1:]:
        if not row or not row[0]:
            continue
        dep = _f(row[1]) if len(row) > 1 else None
        if dep is not None:
            cc_list.append(
                {
                    "id": row[0].strip(),
                    "max_dep_pct": dep,
                    "surface_floor_pct": 100.0 - dep,
                    "dep_ic50_nM": _f(row[2]),
                }
            )
    out["CCR6"] = cc_list
    return out


def compute_spiteri_summary(sp: dict) -> dict:
    all_pts = sp["compounds"]["Compound 1"] + sp["compounds"]["Compound 2"]
    y_obs = np.array([p["u12_wt"] for p in all_pts])
    y_res = np.array([p["u_res"] for p in all_pts])
    y_bls = np.array([p["u_bliss"] for p in all_pts])

    rmse_res = float(np.sqrt(np.mean((y_obs - y_res) ** 2)))
    mae_res = float(np.mean(np.abs(y_obs - y_res)))
    r2_res = float(1.0 - np.sum((y_obs - y_res) ** 2) / np.sum((y_obs - np.mean(y_obs)) ** 2))

    rmse_bls = float(np.sqrt(np.mean((y_obs - y_bls) ** 2)))
    mae_bls = float(np.mean(np.abs(y_obs - y_bls)))
    r2_bls = float(1.0 - np.sum((y_obs - y_bls) ** 2) / np.sum((y_obs - np.mean(y_obs)) ** 2))

    # Active-dose subset (Delta_12 > 10%, i.e. u12 < 0.90; n=11 doses across 2 correlated dilution series)
    act = [p for p in all_pts if p["u12_wt"] < 0.90]
    a_obs = np.array([p["u12_wt"] for p in act])
    a_res = np.array([p["u_res"] for p in act])
    a_bls = np.array([p["u_bliss"] for p in act])
    err_r = np.abs(a_obs - a_res)
    err_b = np.abs(a_obs - a_bls)

    # Dual-active doses (u1<0.5 & u2<0.5) — check both u_12 vs u_res AND u_12 < min(u_1, u_2)
    sat_pts = [p for p in all_pts if p["u1_dcaf16"] < 0.50 and p["u2_fbxo22"] < 0.50]

    per_cpd = {}
    for name, pts in sp["compounds"].items():
        yo = np.array([p["u12_wt"] for p in pts])
        yr = np.array([p["u_res"] for p in pts])
        yb = np.array([p["u_bliss"] for p in pts])
        per_cpd[name] = {
            "rmse_res": float(np.sqrt(np.mean((yo - yr) ** 2))),
            "mae_res": float(np.mean(np.abs(yo - yr))),
            "rmse_bliss": float(np.sqrt(np.mean((yo - yb) ** 2))),
            "mae_bliss": float(np.mean(np.abs(yo - yb))),
            "min_sigma": min(pts, key=lambda p: p["sigma"]),
        }

    return {
        "n_doses": len(all_pts),
        "rmse_res": rmse_res,
        "mae_res": mae_res,
        "r2_res": r2_res,
        "rmse_bliss": rmse_bls,
        "mae_bliss": mae_bls,
        "r2_bliss": r2_bls,
        "n_active": len(act),
        "active_mae_res": float(np.mean(err_r)),
        "active_mae_bliss": float(np.mean(err_b)),
        "active_rmse_res": float(np.sqrt(np.mean(err_r**2))),
        "active_rmse_bliss": float(np.sqrt(np.mean(err_b**2))),
        "active_wins": int(np.sum(err_r < err_b)),
        "sat_pts": sat_pts,
        "per_cpd": per_cpd,
    }


def main() -> None:
    print("=" * 84)
    print("CROSS-CLASS SUPPLEMENTARY AUDIT & LINEAR 2-SINK SMARCA4-HiBiT ANALYSIS")
    print("=" * 84)

    # --- MODULE 1: SPITERI 2026 ---
    sp = load_spiteri2026()
    ss = compute_spiteri_summary(sp)
    print("\n[MODULE 1] SWI/SNF Chromatin Remodeler SMARCA4 (Spiteri et al., Nat Chem Biol 2026)")
    print(f"  Active doses (Delta_12 > 10%, n={ss['n_active']} doses across 2 dilution series, descriptive):")
    print(f"    Single-pool u_res=(u1^-1+u2^-1-1)^-1 : MAE={ss['active_mae_res']:.4f}, RMSE={ss['active_rmse_res']:.4f}")
    print(f"    Bliss multiplicative null u1*u2      : MAE={ss['active_mae_bliss']:.4f}, RMSE={ss['active_rmse_bliss']:.4f}")
    print(f"    Descriptive comparison: closer on {ss['active_wins']}/{ss['n_active']} active doses (2 correlated dilution curves; no independent-sample p claimed)")
    print(f"  All {ss['n_doses']} doses (incl. 7 low doses near 1 where models coincide): Res RMSE={ss['rmse_res']:.4f} (MAE={ss['mae_res']:.4f}) vs Bliss RMSE={ss['rmse_bliss']:.4f} (MAE={ss['mae_bliss']:.4f})")
    for cpd, info in ss["per_cpd"].items():
        ms = info["min_sigma"]
        print(
            f"  {cpd}: Res RMSE={info['rmse_res']:.4f} vs Bliss RMSE={info['rmse_bliss']:.4f} | "
            f"Min Sigma={ms['sigma']:+.3f} +/- {ms['sigma_se']:.3f} at {ms['dose_uM']} uM"
        )
    print("  Dual-active doses (u1<0.5 & u2<0.5) — propagated SE & u_12 < min(u_1, u_2) check:")
    for p in ss["sat_pts"]:
        min_arm = min(p["u1_dcaf16"], p["u2_fbxo22"])
        flag = "OK (< min arm)" if p["below_min_arm"] else f"VIOLATES < min arm ({min_arm:.3f}); cannot confirm H_s>0"
        print(
            f"    {p['compound']} @ {p['dose_uM']:5g} uM: u1={p['u1_dcaf16']:.3f}+/-{p['u1_se']:.3f}, u2={p['u2_fbxo22']:.3f}+/-{p['u2_se']:.3f} | "
            f"WT={p['u12_wt']:.3f}+/-{p['u12_sem']:.3f} vs Res={p['u_res']:.3f}+/-{p['u_res_se']:.3f} "
            f"(delta={p['err_res']:+.3f}+/-{p['err_res_se']:.3f}) | Bliss={p['u_bliss']:.3f} | {flag}"
        )
    print("  Live-cell kinetics (Figs. 1g, 4g; 24 h endpoint timescale check [B2]):")
    for kname, trs in sp["kinetics"].items():
        for gname, d in trs.items():
            nhalf_24h = d["lam_h"] * 24.0 / math.log(2.0)
            print(f"    {kname} | {gname:10s}: n={d['n_pts']}, y={d['y_start']:.2f}->{d['y_end']:.2f}, H={d['H_fit']:.3f}, lam={d['lam_h']:.4f}/h (~{nhalf_24h:.1f} t1/2_eff in 24h), lam*H={d['lam_H']:.4f}/h, R^2={d['r2']:.4f}")
    top5b = sp["l59w"][0]
    print(
        f"  Fig 5b DCAF16 L59W gain-of-function (Cpd 2 @ {top5b['dose_uM']} uM): "
        f"DKO={top5b['dko']:.2f}, DKO+DCAF16_WT={top5b['dko_dcaf16_wt']:.3f}, DKO+DCAF16_L59W={top5b['dko_dcaf16_l59w']:.3f}, WT={top5b['wt']:.3f}"
    )

    # --- MODULE 2: HUGHES 2025 ---
    hg = load_hughes2025()
    print("\n[MODULE 2] ncBAF Chromatin Remodeler BRD9 (Hughes et al., Nat Commun 2025, AMPTX-1)")
    nadir_3a = min(hg["fig3a"], key=lambda p: p["dmso"])
    top_3a = hg["fig3a"][0]
    print(
        f"  Fig 3a 6h HiBiT (n=4): nadir={nadir_3a['dmso']:.1f}% @ {nadir_3a['conc_nM']} nM -> "
        f"Hook rebound to {top_3a['dmso']:.1f}% @ {top_3a['conc_nM']} nM (+{top_3a['dmso']-nadir_3a['dmso']:.1f} pp, B4)"
    )
    print(
        f"  Fig 3a cut deletion @ {top_3a['conc_nM']} nM: DMSO={top_3a['dmso']:.1f}%, "
        f"MLN4924={top_3a['mln4924']:.1f}%, BTZ={top_3a['btz']:.1f}%, POI_ligand={top_3a['poi_ligand']:.1f}%"
    )
    nadir_wt = min(hg["fig3d"], key=lambda p: p["dcaf16_wt"])
    print(
        f"  Fig 3d MCF-7 DCAF16-KO (n=4) @ {nadir_wt['conc_nM']} nM: "
        f"WT={nadir_wt['dcaf16_wt']:.1f}% -> DCAF16-KO={nadir_wt['dcaf16_ko']:.1f}% (E_mach cut loss)"
    )
    k1000 = hg["fig2c_kinetics"]["1000 nM"]
    k250 = hg["fig2c_kinetics"]["250 nM"]
    print(
        f"  Fig 2c live-cell kinetics (N_t={k1000['n_pts']}): "
        f"1000 nM nadir={k1000['y_nadir']*100:.1f}% @ {k1000['t_nadir_h']:.1f}h -> 24h={k1000['y_24h']*100:.1f}%; "
        f"250 nM nadir={k250['y_nadir']*100:.1f}% @ {k250['t_nadir_h']:.1f}h -> 24h={k250['y_24h']*100:.1f}%"
    )

    # --- MODULE 3: ASEM 2026 ---
    as26 = load_asem2026()
    print("\n[MODULE 3] HAT Coactivators p300/CBP (Asem et al., Nat Commun 2026)")
    d27 = as26["fig2a"]["Degrader 27"]
    d27_min = min(d27, key=lambda p: p["p300"])
    d27_top = d27[0]
    print(
        f"  Fig 2a Degrader 27 (p300-selective): p300 nadir={d27_min['p300']:.1f}% @ {d27_min['conc_uM']:.2f} uM "
        f"(CBP={d27_min['cbp']:.1f}%, BRD4={d27_min['brd4']:.1f}%) -> Hook rebound to {d27_top['p300']:.1f}% @ {d27_top['conc_uM']:.0f} uM "
        f"(+{d27_top['p300']-d27_min['p300']:.1f} pp, B4)"
    )
    for deg in ["Degrader 25", "Degrader 26"]:
        arr = as26["fig2d"][deg]
        mn = min(arr, key=lambda p: p["h3k27ac"])
        tp = max(arr, key=lambda p: p["conc_uM"])
        print(
            f"  Fig 2d {deg} downstream H3K27Ac (histone mark, NOT a^T x; CBP spared, B3): nadir={mn['h3k27ac']:.1f}% @ {mn['conc_uM']:.2f} uM "
            f"-> {tp['h3k27ac']:.1f}% @ {tp['conc_uM']:.0f} uM (H3={mn['h3']:.1f}%)"
        )
    p300_28 = min(as26["dual28"]["p300"].items(), key=lambda kv: kv[1])
    cbp_28 = min(as26["dual28"]["cbp"].items(), key=lambda kv: kv[1])
    print(
        f"  Supp Fig 2c-d Dual Degrader 28 (cuts BOTH paralogs): "
        f"p300 nadir={p300_28[1]:.1f}% @ {p300_28[0]:.3f} uM, CBP nadir={cbp_28[1]:.1f}% @ {cbp_28[0]:.3f} uM"
    )
    r25_top = as26["rescues_25"][0]
    print(
        f"  Fig 2e Degrader 25 rescue @ 10 uM: alone={r25_top['deg25']:.1f}%, +MG132={r25_top['mg132']:.1f}%, "
        f"+GNE-781={r25_top['gne781']:.1f}%, +Pom={r25_top['pom']:.1f}%"
    )
    ub = as26["ub3e"]
    print(
        f"  Fig 3e ubiquitination selectivity (B1): Deg 27 p300={ub['p300_deg27']:.1f} vs CBP={ub['cbp_deg27']:.2f}; "
        f"Dual Deg 28 p300={ub['p300_deg28']:.1f} vs CBP={ub['cbp_deg28']:.1f}"
    )

    # --- MODULE 4: NAYAK 2024 + MATHIESON 2018 ---
    nm = load_nayak2024_and_mathieson2018()
    print("\n[MODULE 4] Outer Mitochondrial Membrane BCL-xL/BCL-2 (Nayak 2024) + Primary-Cell t_1/2 (Mathieson 2018)")
    bcl2_gammas = []
    for target in ["BCL-xL", "BCL-2"]:
        for cond, d in nm["kinetics"][target].items():
            print(
                f"  {target:6s} | {cond:13s}: 6h={d['y_6h']*100:4.1f}%, 8h={d['y_8h']*100:4.1f}% | "
                f"H={d['H_fit']:.3f}, lam={d['lam_h']:.3f}/h, lam*H={d['gamma_eff_h']:.4f}/h "
                f"(t1/2_eff={d['t_half_eff_h']:.2f}h), R^2={d['r2']:.4f}"
            )
            if target == "BCL-2" and cond != "753b 10 nM":
                bcl2_gammas.append(d["gamma_eff_h"])
    print(
        f"  BCL-2 HEK293T 3-trace fit (WH244 100/10 nM, 753b 100 nM; R^2=0.783-0.992): "
        f"lam*H = {np.mean(bcl2_gammas):.4f} +/- {np.std(bcl2_gammas, ddof=1):.4f} h^-1 "
        f"(CV={np.std(bcl2_gammas, ddof=1)/np.mean(bcl2_gammas)*100:.1f}%, inferred t1/2_eff={math.log(2)/np.mean(bcl2_gammas):.2f}h -> 30x faster than primary B-cell BCL2 156.7h [B1])"
    )
    print("  Mathieson 2018 primary human cell endogenous t_1/2 (h) [B1 cell-context reference]:")
    for gene in ["SMARCA4", "SMARCA2", "BRD9", "EP300", "CREBBP", "BCL2L1", "BCL2", "BTK", "KRAS", "BRD4"]:
        if gene in nm["mathieson_t_half"]:
            print(f"    {gene:8s}: {nm['mathieson_t_half'][gene]}")

    # --- MODULE 5: RHEE 2026 GPCR GTACs ---
    rh = load_rhee2026()
    print("\n[MODULE 5] 7-TM Membrane GPCRs AT1R / RXFP1 / CCR6 (Rhee et al., Nature 2026, GTACs)")
    tot_n = 0
    for rec, arr in rh.items():
        floors = [x["surface_floor_pct"] for x in arr]
        tot_n += len(arr)
        print(
            f"  {rec:5s}: n={len(arr):2d} active GTACs | surface residual = "
            f"{min(floors):.1f}%--{max(floors):.1f}% (median {np.median(floors):.1f}%)"
        )
    rx16 = [x for x in rh["RXFP1"] if x["id"] == "16"][0]
    rx18 = [x for x in rh["RXFP1"] if x["id"] == "18"][0]
    print(
        f"  Total active GPCR GTAC constructs = {tot_n} (nonzero surface residual only; does NOT test vertex-cut iff) | "
        f"B4 trafficking/signaling decoupling (RXFP1): "
        f"#18 {rx18['max_dep_pct']:.0f}% surf dep / {rx18['max_inh_pct']:.1f}% cAMP block vs "
        f"#16 {rx16['max_dep_pct']:.0f}% surf dep / {rx16['max_inh_pct']:.0f}% cAMP block"
    )
    print("=" * 84)


if __name__ == "__main__":
    main()
