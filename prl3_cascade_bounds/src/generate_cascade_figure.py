"""
Generate Publication-Grade 3-Panel Figure (`figC_cascade_filtered_separation`)
==============================================================================
Produces APS/PRL-style white-background vector/raster figures (`.pdf`, `.svg`, `.png`)
illustrating Theorems C1–C4b for an arbitrary N-stage linear downstream cascade:
  (a) JAK2 pJAK2 -> pSTAT washout: monotone upstream S(t) = L_B + L_A (C1),
      delayed pSTAT peak t_z* > max t_Bat (C3), and exact pointwise k_off <-> k_z swap.
  (b) K2b survival/death split (C2): α ≥ 1 survives under filtering, whereas α < 1
      washout-exceeds-static strictly dies under slow filtering via z_1 ≤ k_z / k_off1.
  (c) Cascade-invariant slow-taper separation across N = 1, 2, 3 slow stages (C1 & C4):
      finite-r latches quench under min(k_j/k_deact, C(r, γ)) < γ while cooperative
      dimers remain above the proved C4 Metzler dwell lower bound.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

SRC_DIR = Path(__file__).resolve().parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from cascade_filtered_core import (
    bateman_peak_time,
    dimer_cascade_dwell_lower_bound,
    filtered_washout_exact,
    finite_r_taper_ceiling,
    solve_filtered_dimer_ode,
    solve_filtered_latch_ode,
    static_dimer_peak,
)


def configure_aps_style() -> None:
    plt.rcParams.update(
        {
            "figure.facecolor": "white",
            "axes.facecolor": "white",
            "savefig.facecolor": "white",
            "font.family": "serif",
            "font.serif": ["DejaVu Serif", "Times New Roman", "serif"],
            "mathtext.fontset": "cm",
            "font.size": 8.5,
            "axes.titlesize": 9.0,
            "axes.labelsize": 8.5,
            "xtick.labelsize": 7.8,
            "ytick.labelsize": 7.8,
            "legend.fontsize": 7.2,
            "axes.linewidth": 0.8,
            "xtick.direction": "out",
            "ytick.direction": "out",
            "xtick.major.width": 0.75,
            "ytick.major.width": 0.75,
            "xtick.minor.width": 0.55,
            "ytick.minor.width": 0.55,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "pdf.fonttype": 42,
            "svg.fonttype": "none",
        }
    )


def generate_figure(out_dir: Path) -> None:
    configure_aps_style()
    out_dir.mkdir(parents=True, exist_ok=True)

    # Colorblind-safe Okabe-Ito / APS palette
    c_charcoal = "#222222"
    c_blue = "#0072B2"
    c_vermilion = "#D55E00"
    c_teal = "#009E73"
    c_purple = "#7A4988"
    c_gray = "#6E6E6E"

    fig, axes = plt.subplots(1, 3, figsize=(11.0, 3.45), dpi=300)
    plt.subplots_adjust(left=0.058, right=0.985, bottom=0.165, top=0.88, wspace=0.28)

    # -----------------------------------------------------------------------
    # Panel (a): JAK2 pJAK2 -> pSTAT Washout & Exact k_off <-> k_z Symmetry
    # -----------------------------------------------------------------------
    ax = axes[0]
    k_off = 0.060   # min^-1
    k_deact = 0.030 # min^-1
    k_z = 0.015     # min^-1
    t_a = np.linspace(0.0, 220.0, 1200)

    res_orig = solve_filtered_latch_ode(
        k_off=k_off, k_deact=k_deact, k_el=float("inf"), k_rates=[k_z], u0=0.0, t_eval=t_a
    )
    z_swap = filtered_washout_exact(k_z, k_deact, k_off, t_a)

    t_bat_12 = bateman_peak_time(k_off, k_deact)
    t_bat_13 = bateman_peak_time(k_off, k_z)
    t_bat_23 = bateman_peak_time(k_deact, k_z)
    t_bat_max = max(t_bat_12, t_bat_13, t_bat_23)
    t_z_peak = float(t_a[int(np.argmax(res_orig["z_last"]))])
    z_peak = float(np.max(res_orig["z_last"]))

    ax.plot(t_a, res_orig["S"], color=c_charcoal, lw=1.6, label=r"Total $S = L_B + L_A$ (pJAK2)")
    ax.plot(t_a, res_orig["LA"], color=c_blue, lw=1.35, ls="--", label=r"Active $L_A(t)$")
    ax.plot(t_a, res_orig["z_last"], color=c_vermilion, lw=1.7, label=r"Filtered $z_1(t)$ (pSTAT)")

    # Overlay swapped (k_off <-> k_z) as crisp open markers proving exact pointwise identity
    idx_mark = np.linspace(25, len(t_a) - 35, 17, dtype=int)
    ax.plot(
        t_a[idx_mark],
        z_swap[idx_mark],
        ls="none",
        marker="o",
        ms=3.6,
        mfc="white",
        mec=c_charcoal,
        mew=0.85,
        label=r"Swapped $(k_{\mathrm{off}}\!\leftrightarrow\!k_z)$",
        zorder=5,
    )

    # Mark max pairwise Bateman peak time vs true delayed peak t_z*
    ax.axvline(t_bat_max, color=c_gray, lw=0.85, ls=":")
    ax.axvline(t_z_peak, color=c_vermilion, lw=0.85, ls=":")
    ax.scatter([t_z_peak], [z_peak], color=c_vermilion, s=18, zorder=6)

    ax.annotate(
        r"$\max\,t_{\mathrm{Bat}}$",
        xy=(t_bat_max, 0.72),
        xytext=(t_bat_max + 12.0, 0.70),
        fontsize=7.3,
        color=c_gray,
        arrowprops=dict(arrowstyle="-|>", color=c_gray, lw=0.65, shrinkA=1, shrinkB=2),
    )
    ax.annotate(
        rf"$t_z^* = {t_z_peak:.0f}\,\mathrm{{min}}$",
        xy=(t_z_peak, z_peak),
        xytext=(t_z_peak + 20.0, z_peak + 0.14),
        fontsize=7.5,
        color=c_vermilion,
        arrowprops=dict(arrowstyle="-|>", color=c_vermilion, lw=0.7, shrinkA=1, shrinkB=3),
    )

    ax.set_xlim(0.0, 220.0)
    ax.set_ylim(0.0, 1.05)
    ax.set_xlabel(r"Washout time $t$ (min)")
    ax.set_ylabel("Normalized fraction")
    ax.set_title("(a) JAK2 washout & swap symmetry (C1, C3)", loc="left", fontsize=8.6, pad=7)
    ax.legend(frameon=False, loc="upper right", handlelength=1.8, borderaxespad=0.3)

    # -----------------------------------------------------------------------
    # Panel (b): Split of K2b Under Downstream Filtering (C2)
    # -----------------------------------------------------------------------
    ax = axes[1]
    k_off1 = 1.0
    kz_grid = np.logspace(-1.5, 1.5, 42)

    # Off-rate cooperativity (rho_on = 1, rho_off = 1 / alpha) matching PRL #2 K2b:
    #   alpha = 0.25 -> rho_off = 4.0  (washout exceeds P_ss=2/3 at fast k_z, quenched below at slow k_z)
    #   alpha = 1.0  -> rho_off = 1.0  (independent dimer, always <= 1/2 per K1b survival)
    #   alpha = 4.0  -> rho_off = 0.25 (positive cooperativity, always <= P_ss=1/3 per K2b survival)
    alpha_specs = [
        (0.25, 1.0, 4.00, c_vermilion, "-", r"$\alpha = 0.25$ ($P_{\mathrm{ss}}=2/3$)"),
        (1.00, 1.0, 1.00, c_blue, "-", r"$\alpha = 1.0$ ($P_{\mathrm{ss}}=1/2$)"),
        (4.00, 1.0, 0.25, c_teal, "-", r"$\alpha = 4.0$ ($P_{\mathrm{ss}}=1/3$)"),
    ]

    for alpha, rho_on, rho_off, col, ls, lab in alpha_specs:
        peaks = []
        for kz in kz_grid:
            res = solve_filtered_dimer_ode(
                k_off1=k_off1,
                rho_on=rho_on,
                rho_off=rho_off,
                k_el=float("inf"),
                k_rates=[float(kz)],
                n_pts=900,
            )
            peaks.append(res["peak_zN"])
        p_ss = static_dimer_peak(alpha)
        ax.plot(kz_grid / k_off1, peaks, color=col, lw=1.65, ls=ls, label=lab)
        ax.axhline(p_ss, color=col, lw=0.8, ls=":", alpha=0.85)

    # Exact C2 washout ledger ceiling z_1 <= k_z / k_off1
    kz_ledger = np.logspace(-1.5, 0.0, 80)
    ax.plot(
        kz_ledger,
        kz_ledger,
        color=c_charcoal,
        lw=1.15,
        ls="--",
        label=r"C2 ledger $z_1 \leq k_z / k_{\mathrm{off},1}$",
    )

    # Highlight the α = 0.25 crossing where K2b's converse dies
    ax.annotate(
        r"$K2\mathrm{b}$ converse dies" + "\n" + r"($z_1 < P_{\mathrm{ss}}$ for slow $k_z$)",
        xy=(0.55, 0.27),
        xytext=(1.6, 0.06),
        fontsize=7.1,
        color=c_vermilion,
        arrowprops=dict(arrowstyle="-|>", color=c_vermilion, lw=0.7, shrinkA=1, shrinkB=2),
    )

    ax.set_xscale("log")
    ax.set_xlim(kz_grid[0], kz_grid[-1])
    ax.set_ylim(0.0, 0.84)
    ax.set_xlabel(r"Downstream filter ratio $k_z / k_{\mathrm{off},1}$")
    ax.set_ylabel(r"Filtered washout peak $\max_t z_1(t)$")
    ax.set_title("(b) K2b survival vs. converse death (C2)", loc="left", fontsize=8.6, pad=7)
    ax.legend(frameon=False, loc="upper left", handlelength=1.7, borderaxespad=0.25)

    # -----------------------------------------------------------------------
    # Panel (c): Cascade-Invariant Slow-Taper Separation Across N = 1, 2, 3
    # -----------------------------------------------------------------------
    ax = axes[2]
    k_deact_c = 1.0
    k_off_c = 2.0      # finite r = 2 latch
    k_off1_c = 1.0
    rho_on_c = 1.0
    rho_off_c = 1.0    # α = 1.0 => P_ss = 0.50 (even independent dimer separates!)
    k_stage = 0.10     # slow downstream filter rate k_j / k_deact = 0.10
    u0_c = 200.0
    gamma_grid = np.logspace(-2.7, 0.0, 26)

    n_styles = {
        1: ("-", 1.65, 1.0),
        2: ("-.", 1.35, 0.85),
        3: (":", 1.55, 0.95),
    }

    for n_st in (1, 2, 3):
        k_vec = [k_stage] * n_st
        dimer_peaks = []
        latch_peaks = []
        for g in gamma_grid:
            kel = g * k_deact_c
            u0_eff = max(u0_c, 2.5 / g)
            res_d = solve_filtered_dimer_ode(
                k_off1=k_off1_c,
                rho_on=rho_on_c,
                rho_off=rho_off_c,
                k_el=kel,
                k_rates=k_vec,
                u0=u0_eff,
                m=2.0,
                n_pts=800,
            )
            res_l = solve_filtered_latch_ode(
                k_off=k_off_c,
                k_deact=k_deact_c,
                k_el=kel,
                k_rates=k_vec,
                u0=u0_eff,
                n_pts=800,
            )
            dimer_peaks.append(res_d["peak_zN"])
            latch_peaks.append(res_l["peak_zN"])

        ls, lw, alpha_line = n_styles[n_st]
        lbl_d = r"Dimer ($N=1,2,3$)" if n_st == 1 else None
        lbl_l = r"Latch ($r=2;\,N=1,2,3$)" if n_st == 1 else None
        ax.plot(gamma_grid, dimer_peaks, color=c_blue, ls=ls, lw=lw, alpha=alpha_line, label=lbl_d)
        ax.plot(gamma_grid, latch_peaks, color=c_vermilion, ls=ls, lw=lw, alpha=alpha_line, label=lbl_l)

    # Proved C4 analytical lower bound for worst-case N = 3 (m = 2)
    gamma_fine = np.logspace(-2.7, 0.0, 200)
    c4_lower = np.array(
        [
            dimer_cascade_dwell_lower_bound(
                k_off1=k_off1_c,
                rho_on=rho_on_c,
                rho_off=rho_off_c,
                k_el=g * k_deact_c,
                k_rates=[k_stage] * 3,
                m=2.0,
            )["lower_zN"]
            for g in gamma_fine
        ]
    )
    mask_pos = c4_lower > 1e-3
    ax.plot(
        gamma_fine[mask_pos],
        c4_lower[mask_pos],
        color=c_purple,
        lw=1.35,
        ls="--",
        label=r"C4 bound ($N=3,\,m=2$)",
    )

    # Proved C1 upper ceiling: min(k_j/k_deact, C(r, γ))
    c1_upper = np.array(
        [min(k_stage / k_deact_c, finite_r_taper_ceiling(k_off_c / k_deact_c, g)) for g in gamma_fine]
    )
    ax.plot(
        gamma_fine,
        c1_upper,
        color=c_charcoal,
        lw=1.15,
        ls="--",
        label=r"C1 ceiling $\min(k_j/k_{\mathrm{deact}},\,C)$",
    )

    # Subtle vertical band indicator of the Φ-invariant separation gap at small γ
    g_ann = 4.8e-3
    y_bot = finite_r_taper_ceiling(k_off_c / k_deact_c, g_ann) * 1.15
    y_top = 0.36
    ax.annotate(
        "",
        xy=(g_ann, y_top),
        xytext=(g_ann, y_bot),
        arrowprops=dict(arrowstyle="<->", color=c_charcoal, lw=0.8),
    )
    ax.text(
        g_ann * 1.25,
        math.sqrt(y_bot * y_top),
        r"$\Phi$-invariant" + "\nseparation\n" + r"($\forall N,k_j,\Phi$)",
        fontsize=6.9,
        va="center",
        ha="left",
        color=c_charcoal,
    )

    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlim(gamma_grid[0], gamma_grid[-1])
    ax.set_ylim(1.2e-3, 1.05)
    ax.set_xlabel(r"Clearance taper ratio $\gamma = k_{\mathrm{el}} / k_{\mathrm{deact}}$")
    ax.set_ylabel(r"Terminal cascade peak $\max_t z_N(t)$")
    ax.set_title("(c) Slow-taper separation (C1, C4)", loc="left", fontsize=8.6, pad=7)
    ax.legend(
        frameon=True,
        facecolor="white",
        edgecolor="none",
        framealpha=0.92,
        loc="lower right",
        fontsize=6.8,
        handlelength=1.55,
        borderaxespad=0.25,
    )

    for ext in ("pdf", "svg", "png"):
        out_path = out_dir / f"figC_cascade_filtered_separation.{ext}"
        fig.savefig(out_path, dpi=300 if ext == "png" else None)
    plt.close(fig)
    print(f"Saved figure set to {out_dir}")


if __name__ == "__main__":
    module_root = Path(__file__).resolve().parents[1]
    generate_figure(module_root / "results")
