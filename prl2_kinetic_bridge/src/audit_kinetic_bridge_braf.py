"""
Direction 1 x Direction 2 Kinetic-Monotone Bridge & BRAF Dimer-Disruptor Falsification Audit
============================================================================================
Runs:
  1. Real OA dual-readout audit on Karoulia 2016 / Mendiratta & Stites 2023 (eLife e82739 / PMC10627510)
     9-RAF-inhibitor SK-MEL-2 dataset (`pMEK/MEK` vs `pERK/MEK`), verifying:
       - Severe nonlinear Φ-compression of fold-change (up to 4.2x on GDC)
       - High single-channel rank concordance & Φ-invariance of PA crossover dose `c_cross`
       - Static-only inverse-problem failure (AZ/LY inverted to f > 3.6, PB inverted to Kd = 402 uM)
  2. Quantitative 2D (k_off/k_deact, k_el/k_deact) re-binding latch phase grid verifying
     both exact analytical ceilings P <= min(P_inst(r), P_QE(gamma, u0)) and slow-PK quenching.
  3. 6-state unified RAF kinetic washout benchmark contrasting Type II dimer-inducer (LY3009120),
     Type I.5 negative-coop (VEM), BRAF dimer-disruptor (PLX8394 on BRAF vs CRAF homodimer, Yao 2019),
     and slow-off vs fast-off dynamics (Adamopoulos 2021 PMC8295204).
  4. Saves TSV tables and a publication-grade 4-panel figure (PNG + SVG) to `results/`.
"""

from __future__ import annotations

import gzip
import json
import pathlib
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.stats import kendalltau, spearmanr

SRC_DIR = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(SRC_DIR))

from fetch_karoulia_data import DATA_DIR, fetch_all
from kinetic_bridge_core import (
    PHI_TRANSFORMS,
    UnifiedRAFParams,
    qe_pk_peak,
    solve_cooperative_dimer_pk_decay,
    solve_rebinding_latch_exp_pk,
    solve_unified_raf_equilibrium,
    solve_unified_raf_washout_ode,
    static_dimer_peak,
    washout_peak,
)

RESULTS_DIR = SRC_DIR.parent / "results"
RESULTS_DIR.mkdir(parents=True, exist_ok=True)


def _crossover_dose(doses: np.ndarray, y_norm: np.ndarray) -> float:
    """Log-linear dose where signal crosses back below baseline 1.0 after peak."""
    pk = int(np.argmax(y_norm))
    for i in range(pk, len(y_norm) - 1):
        if y_norm[i] >= 1.0 and y_norm[i + 1] < 1.0:
            frac = (y_norm[i] - 1.0) / (y_norm[i] - y_norm[i + 1])
            if doses[i] > 0.0:
                return float(doses[i] * ((doses[i + 1] / doses[i]) ** frac))
            return float(doses[i + 1])
    return float("nan")


def audit_karoulia_dual_readout() -> pd.DataFrame:
    """Audit real SK-MEL-2 9-RAFi dual-readout (pMEK vs pERK) + static fit inversions."""
    json_path = DATA_DIR / "karoulia_2016_skmel2_extracted.json"
    gz_path = DATA_DIR / "SKMEL2_Karoulia_2_9Dec21.gz"
    if not json_path.exists() or not gz_path.exists():
        fetch_all()

    raw_obj = json.loads(json_path.read_text(encoding="utf-8"))
    drugnames = raw_obj["drugnames"]
    doses = np.array(raw_obj["drugvals"], dtype=float)
    rawinpdata = raw_obj["rawinpdata"]

    with gzip.open(gz_path, "rt", encoding="utf-8") as fh:
        df_fit = pd.read_csv(fh, sep="\t")
    minerr = float(df_fit["fitmetric"].min())
    top10 = df_fit[df_fit["fitmetric"] < 1.1 * minerr]
    med_fit = top10.groupby("drug")[["Kd", "f", "g", "KA"]].median()

    # Known biochemical ground-truth classifications (Karoulia 2016, Yao 2019, Adamopoulos 2021)
    true_meta = {
        "AZ": ("Type II (aC-IN/DFG-OUT)", "Dimer inducer (f < 1)", "Equipotent (g ~ 1)"),
        "TAK": ("Type II (aC-IN/DFG-OUT)", "Dimer inducer (f < 1)", "Equipotent / slow-off"),
        "LY": ("Type II (aC-IN/DFG-OUT)", "Dimer inducer (f < 1)", "Equipotent (g ~ 1)"),
        "SB": ("Type I (aC-IN/DFG-IN)", "Strong dimer inducer (f << 1)", "Moderate NC"),
        "GDC": ("Type I (aC-IN/DFG-IN)", "Strong dimer inducer (f << 1)", "Moderate NC"),
        "DAB": ("Type I.5 (aC-OUT/DFG-IN)", "Weak dimer inducer", "Strong NC, slow-off"),
        "AZ-VEM": ("Type I.5 (aC-OUT/DFG-IN)", "Weak dimer inducer", "Strong NC"),
        "VEM": ("Type I.5 (aC-OUT/DFG-IN)", "Weak dimer inducer", "Strong NC, fast-off"),
        "PB": ("Paradox Breaker (PLX7904)", "BRAF dimer disruptor (f >> 1)", "Spares CRAF homodimer"),
    }

    rows = []
    for name, block in zip(drugnames, rawinpdata):
        pmek = np.array(block[0], dtype=float) / np.array(block[2], dtype=float)
        perk = np.array(block[1], dtype=float) / np.array(block[2], dtype=float)
        pmek /= pmek[0]
        perk /= perk[0]

        rho_s, _ = spearmanr(pmek, perk)
        tau_k, _ = kendalltau(pmek, perk)
        cstar_mek = float(doses[int(np.argmax(pmek))])
        cstar_erk = float(doses[int(np.argmax(perk))])
        cx_mek = _crossover_dose(doses, pmek)
        cx_erk = _crossover_dose(doses, perk)

        fit_kd = float(med_fit.loc[name, "Kd"])
        fit_f = float(med_fit.loc[name, "f"])
        fit_g = float(med_fit.loc[name, "g"])
        cls, dim_truth, coop_truth = true_meta[name]

        # Flag published static-only parameter inversions
        inversion_flag = "OK"
        if name in ("AZ", "LY") and fit_f > 1.0:
            inversion_flag = f"STATIC_INVERSION: known dimer-inducer fit as disruptor (f={fit_f:.2f}, g={fit_g:.0f})"
        elif name == "PB" and fit_kd > 100.0:
            inversion_flag = f"STATIC_INVERSION: nM BRAF disruptor fit as dead inducer (Kd={fit_kd:.0f}uM, f={fit_f:.3f})"

        rows.append(
            {
                "drug": name,
                "biochemical_class": cls,
                "true_dimer_action": dim_truth,
                "true_coop_kinetics": coop_truth,
                "fc_pMEK": round(float(pmek.max()), 3),
                "fc_pERK": round(float(perk.max()), 3),
                "fc_compression_ratio": round(float(pmek.max() / perk.max()), 3),
                "c_peak_pMEK_uM": cstar_mek,
                "c_peak_pERK_uM": cstar_erk,
                "c_cross_pMEK_uM": round(cx_mek, 4) if not np.isnan(cx_mek) else np.nan,
                "c_cross_pERK_uM": round(cx_erk, 4) if not np.isnan(cx_erk) else np.nan,
                "spearman_pMEK_pERK": round(float(rho_s), 4),
                "kendall_pMEK_pERK": round(float(tau_k), 4),
                "static_fit_Kd_uM": round(fit_kd, 4),
                "static_fit_f": round(fit_f, 5),
                "static_fit_g": round(fit_g, 2),
                "static_identifiability_status": inversion_flag,
            }
        )

    df_out = pd.DataFrame(rows)
    df_out.to_csv(RESULTS_DIR / "karoulia_dual_readout_audit.tsv", sep="\t", index=False)
    return df_out


def compute_rebinding_phase_grid() -> Tuple[np.ndarray, np.ndarray, np.ndarray, pd.DataFrame]:
    """Compute 2D (r = k_off/k_deact, gamma = k_el/k_deact) re-binding latch peak grid
    at fixed Kd (u0 = c0/Kd = 100), verifying both ceilings P <= min(P_inst(r), P_QE(gamma, u0))."""
    r_vals = np.geomspace(0.05, 50.0, 21)
    g_vals = np.geomspace(0.03, 30.0, 21)
    u0 = 100.0
    Z = np.zeros((len(g_vals), len(r_vals)), dtype=float)
    records = []
    for ig, gamma in enumerate(g_vals):
        b_qe = qe_pk_peak(float(gamma), u0=u0)
        for ir, r in enumerate(r_vals):
            res = solve_rebinding_latch_exp_pk(
                k_off=float(r), k_on=float(r), k_deact=1.0, k_el=float(gamma), c0=u0
            )
            pk = res["peak_LA"]
            b_inst = washout_peak(float(r))
            Z[ig, ir] = pk
            records.append(
                {
                    "r_koff_over_kdeact": round(float(r), 5),
                    "gamma_kel_over_kdeact": round(float(gamma), 5),
                    "peak_LA": round(pk, 6),
                    "ceiling_P_inst": round(b_inst, 6),
                    "ceiling_P_QE_u0": round(b_qe, 6),
                    "ceiling_gamma_over_e": round(float(gamma / np.e), 6),
                    "slack_min_ceiling": round(min(b_inst, b_qe) - pk, 6),
                }
            )
    df_grid = pd.DataFrame(records)
    df_grid.to_csv(RESULTS_DIR / "rebinding_phase_grid.tsv", sep="\t", index=False)
    return r_vals, g_vals, Z, df_grid


def export_5class_falsification_matrix() -> pd.DataFrame:
    """Export the complete 5-class Φ-invariant kinetic x static falsification matrix
    with verified literature anchors."""
    rows = [
        {
            "class_id": "Class I",
            "mechanism": "Symmetric independent dimer (alpha=1, f=1)",
            "static_PA": "Yes (peak = Phi(0.5))",
            "wash_gt_static_fast_off": "No (identically equal = Phi(0.5))",
            "fast_koff_amplifies_wash": "No (strictly invariant)",
            "slow_PK_taper_quenches_to_baseline": "No (stays at Phi(0.5))",
            "tau_inc_amplifies_wash": "No (fast equilibration)",
            "dimer_disruptor_PLX8394_blocks": "Yes (breaks dimer reservoir)",
            "verified_anchors": "Dilute-limit IRE1a / ideal non-cooperative homodimer (Lean K1a-K1c)",
        },
        {
            "class_id": "Class II",
            "mechanism": "Cooperative fixed-pool dimer (Type I.5 neg coop alpha<1, pure off-rate)",
            "static_PA": "Yes (peak = Phi(1/(1+sqrt(alpha))))",
            "wash_gt_static_fast_off": "YES (P_wash(2/alpha) > P_ss(alpha) — honest catch!)",
            "fast_koff_amplifies_wash": "No (invariant to scaling (k_off1, k_off2) by lambda)",
            "slow_PK_taper_quenches_to_baseline": "No (converges to Phi(P_ss(alpha)) > Phi(0))",
            "tau_inc_amplifies_wash": "No (fast binding)",
            "dimer_disruptor_PLX8394_blocks": "Yes on BRAF; fails on CRAF homodimer",
            "verified_anchors": "Vemurafenib / Dabrafenib / Encorafenib (Karoulia 2016; Adamopoulos 2021 PMC8295204; Lean K2a-K2c)",
        },
        {
            "class_id": "Class III",
            "mechanism": "Monomer-dimer coupled inducer (Type I/II: f << 1, g ~ 1)",
            "static_PA": "Weak/narrow (Type II) or strong (Type I)",
            "wash_gt_static_fast_off": "Yes if k_off > k_dissoc (huge D2 reservoir unmasked!)",
            "fast_koff_amplifies_wash": "Yes (ratio k_off / k_dissoc controls unmasking)",
            "slow_PK_taper_quenches_to_baseline": "No (converges to static peak >= baseline)",
            "tau_inc_amplifies_wash": "Moderate (dimer assembly timescale)",
            "dimer_disruptor_PLX8394_blocks": "Yes (disrupts BRAF-BRAF & BRAF-CRAF)",
            "verified_anchors": "LY3009120, AZ628, TAK-632, RAF709, Regorafenib, Belvarafenib (Karoulia 2016; PMC8295204; Lean K4b)",
        },
        {
            "class_id": "Class IV",
            "mechanism": "BRAF Dimer-Disruptor / Paradox Breaker (f >= (1+KA)/2 on BRAF)",
            "static_PA": "NO (Phi(A(x)) < Phi(A(0)) for all x>0, any g>0!)",
            "wash_gt_static_fast_off": "No (D2(0) -> 0: monotone recovery even at fast k_off)",
            "fast_koff_amplifies_wash": "No (no trapped dimer reservoir)",
            "slow_PK_taper_quenches_to_baseline": "N/A (no overshoot at any k_el)",
            "tau_inc_amplifies_wash": "No (unless CRAF homodimer or EGFR/DUSP feedback)",
            "dimer_disruptor_PLX8394_blocks": "Self-disrupting on BRAF; CRAF Y340D/Y341D rescues",
            "verified_anchors": "PLX8394 (plixorafenib), PLX7904 (PB) (Yao 2019 PMC6404779; Adamopoulos 2021 PMC8295204; Lean K4a-K4b)",
        },
        {
            "class_id": "Class V",
            "mechanism": "Non-equilibrium PTM / conformational / feedback latch with re-binding",
            "static_PA": "No (monotone suppression at constant c)",
            "wash_gt_static_fast_off": "Yes (transient burst up to min(P_inst(r), P_QE(gamma)))",
            "fast_koff_amplifies_wash": "YES (strictly increasing in k_off/k_deact, any Phi)",
            "slow_PK_taper_quenches_to_baseline": "YES (P_QE(gamma) < gamma/e -> 0 as k_el -> 0!)",
            "tau_inc_amplifies_wash": "YES (strictly increasing in 1 - exp(-k_latch * tau_inc))",
            "dimer_disruptor_PLX8394_blocks": "NO (orthogonal to BRAF dimerization: JAK2 pY1007/1008, DUSP/SPRY)",
            "verified_anchors": "Ruxolitinib/JAK2 vs Type II CHZ868 (Tvorogov 2018 PMC6261652; PMC12208895); ELV-3111; CRC feedback (PMC7456617); Lean K3a-K3c",
        },
    ]
    df = pd.DataFrame(rows)
    df.to_csv(RESULTS_DIR / "braf_5class_falsification_matrix.tsv", sep="\t", index=False)
    return df


def make_4panel_figure(
    df_karoulia: pd.DataFrame,
    r_vals: np.ndarray,
    g_vals: np.ndarray,
    Z_grid: np.ndarray,
) -> None:
    """Generate clean, publication-grade 4-panel verification figure."""
    plt.rcParams.update(
        {
            "font.size": 9.5,
            "axes.titlesize": 10.5,
            "axes.titleweight": "bold",
            "axes.labelsize": 9.5,
            "xtick.labelsize": 8.5,
            "ytick.labelsize": 8.5,
            "legend.fontsize": 7.8,
            "axes.spines.top": False,
            "axes.spines.right": False,
        }
    )

    fig, axes = plt.subplots(2, 2, figsize=(12.8, 9.6), dpi=220)
    fig.subplots_adjust(hspace=0.34, wspace=0.28, left=0.07, right=0.96, top=0.92, bottom=0.07)

    # ------------------------------------------------------------------
    # Panel A: Cooperative Dimer Dichotomy (K2b) + Slow-PK Taper Separator (K3c)
    # ------------------------------------------------------------------
    ax = axes[0, 0]
    alphas = np.geomspace(0.02, 50.0, 300)
    p_ss = np.array([static_dimer_peak(a) for a in alphas])
    p_w = np.array([washout_peak(2.0 / a) for a in alphas])

    ax.plot(alphas, p_ss, color="#1f77b4", lw=2.2, label=r"Static peak $P_{\mathrm{ss}}(\alpha) = \frac{1}{1+\sqrt{\alpha}}$")
    ax.plot(alphas, p_w, color="#d62728", lw=2.2, ls="--", label=r"Washout peak $P_{\mathrm{wash}}(2/\alpha)$ ($\rho_{\mathrm{on}}=1$)")
    ax.fill_between(alphas, p_ss, p_w, where=(alphas < 1.0), color="#ff9896", alpha=0.35, label=r"$\alpha<1$: $P_{\mathrm{wash}}>P_{\mathrm{ss}}$ (Type I$\frac{1}{2}$ catch)")
    ax.fill_between(alphas, p_ss, p_w, where=(alphas > 1.0), color="#aec7e8", alpha=0.35, label=r"$\alpha>1$: $P_{\mathrm{wash}}<P_{\mathrm{ss}}$")
    ax.scatter([1.0], [0.5], color="black", s=45, zorder=5)
    ax.annotate("Symmetric dimer\n($\\alpha=1, P\\equiv 0.5$)\nNo-Go (Thm K1)", xy=(1.0, 0.5), xytext=(0.07, 0.36),
                arrowprops=dict(arrowstyle="->", color="black", lw=1.0), fontsize=7.6, fontweight="bold")
    ax.set_xscale("log")
    ax.set_ylim(0.0, 1.02)
    ax.set_xlabel(r"Thermodynamic cooperativity $\alpha = K_{d,1}/K_{d,2}$")
    ax.set_ylabel("Peak active fraction $A^*$")
    ax.set_title("A. Cooperative Dimer Exact Dichotomy (Thm K1–K2)")
    ax.legend(loc="lower left", frameon=True, framealpha=0.94, fontsize=7.3)

    # Inset: Slow-PK taper (k_el -> 0) cleanly separates Latch from ALL Equilibrium Dimers!
    ax_in = ax.inset_axes([0.53, 0.54, 0.44, 0.41])
    kel_scan = np.geomspace(0.02, 20.0, 22)
    sym_pks = [solve_cooperative_dimer_pk_decay(1.0, 1.0, float(k), u0=100.0)["peak_D1"] for k in kel_scan]
    neg_pks = [solve_cooperative_dimer_pk_decay(1.0, 4.0, float(k), u0=100.0)["peak_D1"] for k in kel_scan]
    lat_pks = [solve_rebinding_latch_exp_pk(5.0, 5.0, 1.0, float(k), 100.0)["peak_LA"] for k in kel_scan]
    ax_in.plot(kel_scan, sym_pks, color="black", lw=1.5, label="Sym dimer")
    ax_in.plot(kel_scan, neg_pks, color="#d62728", lw=1.5, label="Coop ($\\alpha$=0.25)")
    ax_in.plot(kel_scan, lat_pks, color="#2ca02c", lw=1.8, label="Latch (quenches!)")
    ax_in.set_xscale("log")
    ax_in.set_ylim(0.0, 0.85)
    ax_in.set_xlabel(r"$k_{\mathrm{el}}/k_{\mathrm{deact}}$", fontsize=7.2, labelpad=1)
    ax_in.set_ylabel("Peak", fontsize=7.2, labelpad=1)
    ax_in.set_title("Slow-PK taper test", fontsize=7.5, pad=2)
    ax_in.tick_params(labelsize=6.8)
    ax_in.minorticks_off()
    ax_in.legend(loc="center right", bbox_to_anchor=(1.0, 0.34), fontsize=6.2, frameon=False)

    # ------------------------------------------------------------------
    # Panel B: 2D Re-Binding Latch Phase Map & Two-Bottleneck Ceiling (K3)
    # ------------------------------------------------------------------
    ax = axes[0, 1]
    X, Y = np.meshgrid(r_vals, g_vals)
    pcm = ax.pcolormesh(X, Y, Z_grid, shading="auto", cmap="viridis", vmin=0.0, vmax=0.85)
    cs = ax.contour(X, Y, Z_grid, levels=[0.05, 0.15, 0.30, 0.50, 0.70], colors="white", linewidths=1.0, alpha=0.9)
    ax.clabel(cs, fmt="%.2f", fontsize=7.5, inline=True)
    ax.plot([0.05, 30.0], [0.05, 30.0], color="#ffdd57", ls=":", lw=1.4, label=r"$k_{\mathrm{off}} = k_{\mathrm{el}}$")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel(r"Drug dissociation ratio $r = k_{\mathrm{off}}/k_{\mathrm{deact}}$")
    ax.set_ylabel(r"PK clearance ratio $\gamma = k_{\mathrm{el}}/k_{\mathrm{deact}}$")
    ax.set_title("B. Re-Binding Latch Two-Bottleneck Phase Map (Thm K3)")
    cb = fig.colorbar(pcm, ax=ax, pad=0.02)
    cb.set_label(r"Transient peak $\max_t L_A(t)$", fontsize=8.5)
    ax.text(0.08, 12.0, "Off-rate limited\n$P \\leq P_{\\mathrm{inst}}(r)$", color="white", fontsize=8.0, fontweight="bold",
            bbox=dict(boxstyle="round,pad=0.25", fc="black", alpha=0.45, ec="none"))
    ax.text(2.8, 0.055, "PK / re-binding limited\n$P \\leq P_{\\mathrm{QE}}(\\gamma) < \\gamma/e$\n(Ruxolitinib taper zone)",
            color="white", fontsize=7.6, fontweight="bold",
            bbox=dict(boxstyle="round,pad=0.25", fc="black", alpha=0.52, ec="none"))
    ax.text(4.8, 8.5, "Pulse window\n(ELV-3111 / abrupt\nruxolitinib stop)", color="#111111", fontsize=7.6, fontweight="bold",
            bbox=dict(boxstyle="round,pad=0.25", fc="#fff3b0", alpha=0.88, ec="none"))

    # ------------------------------------------------------------------
    # Panel C: 6-State Unified RAF Kinetic Washout (BRAF Dimer-Disruptor Falsification, K4a-K4b)
    # ------------------------------------------------------------------
    ax = axes[1, 0]
    scenarios = [
        ("Type II inducer (LY-like, fast $k_{\\mathrm{off}}$)\n$f=0.05, g=1, k_{\\mathrm{off}} \\gg f k_{\\mathrm{dissoc}}$",
         UnifiedRAFParams(f=0.05, g=1.0), 2.0, "#1f77b4", "-"),
        ("Type II inducer (TAK-like, ultra-slow $k_{\\mathrm{off}}$)\n$f=0.05, g=1, k_{\\mathrm{off}} < f k_{\\mathrm{dissoc}}$",
         UnifiedRAFParams(f=0.05, g=1.0), 0.004, "#17becf", ":"),
        ("Type I$\\frac{1}{2}$ neg-coop (VEM-like)\n$f=0.3, g=50$, fast $k_{\\mathrm{off}}$",
         UnifiedRAFParams(f=0.3, g=50.0), 2.0, "#d62728", "-"),
        ("BRAF disruptor PLX8394 ($f=50 \\geq (1+K_A)/2$)\n$g=50$, fast $k_{\\mathrm{off}}$: $D_2(0)\\approx 0 \\Rightarrow$ NO spike!",
         UnifiedRAFParams(f=50.0, g=50.0), 2.0, "#2ca02c", "-"),
        ("PLX8394 on CRAF homodimer (Yao 2019)\n$f_{\\mathrm{CRAF}}=0.6 < (1+K_A)/2, g=50$",
         UnifiedRAFParams(f=0.6, g=50.0), 2.0, "#ff7f0e", "--"),
    ]
    for label, params, koff, color, ls in scenarios:
        res = solve_unified_raf_washout_ode(
            params, x0=100.0, k_off=koff, k_dissoc=0.2, k_auto=0.5, k_el=50.0, t_end=22.0, n_pts=1000
        )
        ax.plot(res["t"], res["active_norm"], color=color, ls=ls, lw=2.0, label=label)
    ax.axhline(1.0, color="gray", ls="-.", lw=1.0, alpha=0.8)
    ax.text(16.6, 1.25, "Baseline $A(0)=1$", color="gray", fontsize=7.6)
    ax.set_xlim(0, 22)
    ax.set_ylim(-0.2, 9.8)
    ax.set_xlabel(r"Time after washout ($t \cdot k_{\mathrm{dissoc}} / 0.2$)")
    ax.set_ylabel(r"Normalized active RAF $A(t) / A(0)$")
    ax.set_title("C. Unified RAF Washout: Dimer-Disruptor Falsification (Thm K4)")
    ax.legend(loc="upper right", frameon=True, framealpha=0.94, fontsize=7.0)

    # ------------------------------------------------------------------
    # Panel D: Real Karoulia 2016 SK-MEL-2 Dual Readout (pMEK vs pERK) & Static Fit Failure
    # ------------------------------------------------------------------
    ax = axes[1, 1]
    drugs = df_karoulia["drug"].tolist()
    x_idx = np.arange(len(drugs))
    w = 0.36
    ax.bar(x_idx - w / 2, df_karoulia["fc_pMEK"], width=w, color="#2b5c8f", label="pMEK/MEK max FC")
    ax.bar(x_idx + w / 2, df_karoulia["fc_pERK"], width=w, color="#e67e22", label="pERK/MEK max FC ($\\Phi$-compressed)")
    ax.axhline(1.0, color="gray", ls="--", lw=1.0)

    for i, row in df_karoulia.iterrows():
        ytop = max(row["fc_pMEK"], row["fc_pERK"])
        if row["drug"] in ("AZ", "LY"):
            ax.text(i, ytop + 0.35, f"Static fit\nf={row['static_fit_f']:.1f}!", ha="center", va="bottom",
                    fontsize=7.0, color="#c0392b", fontweight="bold")
        elif row["drug"] == "PB":
            ax.text(i, ytop + 0.35, "PB flat\n(Kd=402µM!)", ha="center", va="bottom",
                    fontsize=7.0, color="#27ae60", fontweight="bold")
        elif row["drug"] == "GDC":
            ax.text(i, ytop + 0.28, f"{row['fc_compression_ratio']:.1f}x\n$\\Phi$-comp.", ha="center", va="bottom",
                    fontsize=7.2, color="#2b5c8f", fontweight="bold")

    ax.set_xticks(x_idx)
    ax.set_xticklabels(
        ["AZ\n(II)", "TAK\n(II)", "LY\n(II)", "SB\n(I)", "GDC\n(I)", "DAB\n(I.5)", "AZ-V\n(I.5)", "VEM\n(I.5)", "PB\n(Disr.)"],
        fontsize=7.8,
    )
    ax.set_ylim(0, 13.5)
    ax.set_ylabel("Max paradoxical activation fold-change")
    ax.set_title("D. Real SK-MEL-2 9-RAFi Dual-Readout & Static-Fit Inversion")
    ax.legend(loc="upper left", frameon=True, framealpha=0.94, fontsize=7.5)

    # Clean inset showing Φ-invariant c_cross (pMEK vs pERK) agreement
    sub = df_karoulia.dropna(subset=["c_cross_pMEK_uM", "c_cross_pERK_uM"])
    ax_in2 = ax.inset_axes([0.64, 0.56, 0.33, 0.35])
    ax_in2.scatter(sub["c_cross_pMEK_uM"], sub["c_cross_pERK_uM"], color="#8e44ad", s=38, zorder=4)
    offsets = {"LY": (4, -4), "AZ": (4, 2), "SB": (4, 2), "TAK": (-18, -11)}
    for _, r in sub.iterrows():
        dx, dy = offsets.get(r["drug"], (3, 2))
        ax_in2.annotate(r["drug"], (r["c_cross_pMEK_uM"], r["c_cross_pERK_uM"]), xytext=(dx, dy),
                        textcoords="offset points", fontsize=6.8, fontweight="bold")
    lim = [0.15, 4.2]
    ax_in2.plot(lim, lim, color="gray", ls="--", lw=1.0)
    ax_in2.set_xscale("log")
    ax_in2.set_yscale("log")
    ax_in2.set_xlim(lim)
    ax_in2.set_ylim(lim)
    ax_in2.set_xticks([0.2, 1.0, 3.0])
    ax_in2.set_xticklabels(["0.2", "1", "3"], fontsize=6.5)
    ax_in2.set_yticks([0.2, 1.0, 3.0])
    ax_in2.set_yticklabels(["0.2", "1", "3"], fontsize=6.5)
    ax_in2.minorticks_off()
    ax_in2.set_xlabel("$c_{\\mathrm{cross}}$ pMEK (µM)", fontsize=6.8, labelpad=1)
    ax_in2.set_ylabel("$c_{\\mathrm{cross}}$ pERK (µM)", fontsize=6.8, labelpad=1)
    ax_in2.set_title("$\\Phi$-invariant $c_{\\mathrm{cross}}$", fontsize=7.3, pad=2)

    fig.suptitle(
        "Direction 1 × Direction 2 Bridge: Non-Autonomous Kinetic Overshoot, Φ-Invariant Identifiability & BRAF Dimer-Disruptor Falsification",
        fontsize=11.5,
        fontweight="bold",
        y=0.97,
    )

    for ext in ("png", "svg"):
        out = RESULTS_DIR / f"kinetic_bridge_4panel.{ext}"
        fig.savefig(out, dpi=220)
        print(f"[saved] {out}")
    plt.close(fig)


def main() -> None:
    print("=== 1. Auditing Karoulia 2016 / Mendiratta & Stites 2023 Real 9-RAFi Dual Readout ===")
    df_k = audit_karoulia_dual_readout()
    print(df_k[["drug", "fc_pMEK", "fc_pERK", "c_cross_pMEK_uM", "c_cross_pERK_uM",
                "spearman_pMEK_pERK", "static_fit_Kd_uM", "static_fit_f", "static_identifiability_status"]].to_string(index=False))

    print("\n=== 2. Computing 2D (r, gamma) Re-Binding Latch Phase Grid ===")
    r_vals, g_vals, Z_grid, df_grid = compute_rebinding_phase_grid()
    print(f"Grid points: {len(df_grid)}, min(min(P_inst, P_QE) - peak_LA) = {df_grid['slack_min_ceiling'].min():+.6f}")

    print("\n=== 3. Exporting 5-Class Φ-Invariant Falsification Matrix ===")
    df_mat = export_5class_falsification_matrix()
    print(df_mat[["class_id", "static_PA", "wash_gt_static_fast_off", "fast_koff_amplifies_wash", "slow_PK_taper_quenches_to_baseline"]].to_string(index=False))

    print("\n=== 4. Verifying Φ-Invariance Across 5 Nonlinear Transforms ===")
    for name, phi in PHI_TRANSFORMS.items():
        # Negative coop dichotomy at alpha=0.25
        assert phi(washout_peak(8.0)) > phi(static_dimer_peak(0.25)), f"Failed K2b under {name}"
        # Positive coop dichotomy at alpha=4.0
        assert phi(washout_peak(0.5)) < phi(static_dimer_peak(4.0)), f"Failed K2b(+) under {name}"
        # Latch strict k_off monotonicity
        assert phi(washout_peak(0.5)) < phi(washout_peak(2.0)) < phi(washout_peak(10.0)), f"Failed K3a under {name}"
        # Slow-PK taper strict monotonicity
        assert phi(qe_pk_peak(0.1)) < phi(qe_pk_peak(1.0)) < phi(qe_pk_peak(10.0)), f"Failed K3c under {name}"
        # Dimer disruptor global no-paradox (f = 5 >= (1 + 2.912)/2 = 1.956, even with g = 500!)
        p_dis = UnifiedRAFParams(f=5.0, g=500.0)
        a0 = solve_unified_raf_equilibrium(0.0, p_dis)["active"]
        for x in [0.01, 0.1, 1.0, 10.0, 100.0]:
            ax_val = solve_unified_raf_equilibrium(x, p_dis)["active"]
            assert phi(ax_val) < phi(a0), f"Failed K4a under {name} at x={x}"
    print("All 5 nonlinear Φ transforms passed 100% of Theorem K1-K4 order checks!")

    print("\n=== 5. Generating 4-Panel Verification Figure ===")
    make_4panel_figure(df_k, r_vals, g_vals, Z_grid)


if __name__ == "__main__":
    main()
