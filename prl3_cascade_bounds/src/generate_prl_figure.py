"""
Generate Two-Panel PRL Figure (`fig1_cascade_c4e_c4d`)
======================================================
Produces a publication-grade, two-column APS/PRL figure (7.0 in x 3.05 in)
matching the sole surviving theorem (`C4e`) and its quantifier-order converse (`C4d`):

  (a) Fixed cascade (N = 2, k_1, k_2 fixed first), then slow clearance (gamma -> 0+):
      Every finite-r kinetic latch collapses linearly beneath z_N < gamma -> 0,
      while cooperative dimers pinch two-sidedly onto P_ss(alpha) = (1 + sqrt(alpha))^-1
      (from above for alpha < 1 and from below for alpha >= 1) inside P_ss(alpha) +/- eps.

  (b) Reversed quantifier order (k_z shrinking jointly with k_el, k_z / k_el -> 0):
      Cooperative dimer peaks collapse linearly beneath the exact proved C4d barrier
      z_1(t) <= (4 / sqrt(alpha)) (k_z / k_el) -> 0, whereas large k_z / k_el >> 1
      recovers the fixed-cascade P_ss(alpha) plateaus of panel (a).
"""

from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Sequence

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from scipy.integrate import solve_ivp

SRC_DIR = Path(__file__).resolve().parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from cascade_filtered_core import (
    solve_filtered_dimer_ode,
    solve_filtered_latch_ode,
    static_dimer_peak,
)


def configure_aps_prl_style() -> None:
    plt.rcParams.update(
        {
            "figure.facecolor": "white",
            "axes.facecolor": "white",
            "savefig.facecolor": "white",
            "font.family": "serif",
            "font.serif": ["DejaVu Serif", "Times New Roman", "serif"],
            "mathtext.fontset": "cm",
            "font.size": 8.2,
            "axes.titlesize": 8.5,
            "axes.labelsize": 8.4,
            "xtick.labelsize": 7.6,
            "ytick.labelsize": 7.6,
            "legend.fontsize": 6.9,
            "axes.linewidth": 0.8,
            "xtick.direction": "in",
            "ytick.direction": "in",
            "xtick.top": True,
            "ytick.right": True,
            "xtick.major.width": 0.75,
            "ytick.major.width": 0.75,
            "xtick.minor.width": 0.5,
            "ytick.minor.width": 0.5,
            "pdf.fonttype": 42,
            "svg.fonttype": "none",
        }
    )


def fast_dimer_peak_tau(
    k_off1: float,
    rho_on: float,
    rho_off: float,
    k_el: float,
    k_rates: Sequence[float],
    u0: float,
    z_init_zero: bool = False,
) -> float:
    """Exact-Jacobian BDF solver in scaled time tau = k_el * t for N-stage filtered dimer."""
    n = len(k_rates)
    alpha = rho_on / rho_off
    inv_kel = 1.0 / k_el
    k_scaled = [kj * inv_kel for kj in k_rates]
    k1 = k_off1 * inv_kel
    k2_on = rho_on * k1
    k2_off = 2.0 * rho_off * k1

    denom0 = 1.0 + 2.0 * u0 + alpha * (u0 ** 2)
    y0 = np.zeros(3 + n, dtype=float)
    y0[0] = 1.0 / denom0
    y0[1] = (2.0 * u0) / denom0
    y0[2] = (alpha * (u0 ** 2)) / denom0
    for j in range(n):
        y0[3 + j] = 0.0 if z_init_zero else y0[1]

    tau_res = max(0.0, math.log(u0 * math.sqrt(alpha)))
    tau_end = tau_res + 14.0
    tau_eval = np.unique(
        np.concatenate(
            [
                np.linspace(0.0, tau_end, 360),
                np.linspace(max(0.0, tau_res - 3.5), min(tau_end, tau_res + 8.0), 360),
            ]
        )
    )

    def rhs(tau: float, y: np.ndarray) -> np.ndarray:
        u = u0 * math.exp(-tau)
        d0, d1, d2 = y[0], y[1], y[2]
        out = np.empty_like(y)
        out[0] = -2.0 * k1 * u * d0 + k1 * d1
        out[1] = 2.0 * k1 * u * d0 - (k1 + k2_on * u) * d1 + k2_off * d2
        out[2] = k2_on * u * d1 - k2_off * d2
        prev = d1
        for j in range(n):
            zj = y[3 + j]
            out[3 + j] = k_scaled[j] * (prev - zj)
            prev = zj
        return out

    def jac(tau: float, y: np.ndarray) -> np.ndarray:
        u = u0 * math.exp(-tau)
        J = np.zeros((3 + n, 3 + n), dtype=float)
        J[0, 0] = -2.0 * k1 * u
        J[0, 1] = k1
        J[1, 0] = 2.0 * k1 * u
        J[1, 1] = -(k1 + k2_on * u)
        J[1, 2] = k2_off
        J[2, 1] = k2_on * u
        J[2, 2] = -k2_off
        for j in range(n):
            row = 3 + j
            col_prev = 1 if j == 0 else (3 + j - 1)
            J[row, col_prev] = k_scaled[j]
            J[row, row] = -k_scaled[j]
        return J

    sol = solve_ivp(rhs, (0.0, tau_end), y0, method="BDF", jac=jac, t_eval=tau_eval, rtol=1e-9, atol=1e-11)
    return float(np.max(sol.y[-1]))


def fast_latch_peak_tau(
    k_off: float,
    k_deact: float,
    k_el: float,
    k_rates: Sequence[float],
    u0: float,
) -> float:
    """Exact-Jacobian BDF solver in scaled time tau = k_el * t for N-stage filtered latch."""
    n = len(k_rates)
    inv_kel = 1.0 / k_el
    ko = k_off * inv_kel
    kd = k_deact * inv_kel
    k_scaled = [kj * inv_kel for kj in k_rates]

    y0 = np.zeros(2 + n, dtype=float)
    y0[0] = 1.0

    tau_peak_est = max(0.0, math.log(max(u0, 2.0)))
    tau_end = tau_peak_est + max(12.0, 12.0 * k_el / min([k_off, k_deact] + list(k_rates)))
    tau_eval = np.unique(
        np.concatenate(
            [
                np.linspace(0.0, tau_end, 400),
                np.linspace(max(0.0, tau_peak_est - 6.0), min(tau_end, tau_peak_est + 6.0), 400),
            ]
        )
    )

    def rhs(tau: float, y: np.ndarray) -> np.ndarray:
        u = u0 * math.exp(-tau)
        lb, la = y[0], y[1]
        out = np.empty_like(y)
        out[0] = -ko * lb + ko * u * la
        out[1] = ko * lb - (kd + ko * u) * la
        prev = la
        for j in range(n):
            zj = y[2 + j]
            out[2 + j] = k_scaled[j] * (prev - zj)
            prev = zj
        return out

    def jac(tau: float, y: np.ndarray) -> np.ndarray:
        u = u0 * math.exp(-tau)
        J = np.zeros((2 + n, 2 + n), dtype=float)
        J[0, 0] = -ko
        J[0, 1] = ko * u
        J[1, 0] = ko
        J[1, 1] = -(kd + ko * u)
        for j in range(n):
            row = 2 + j
            col_prev = 1 if j == 0 else (2 + j - 1)
            J[row, col_prev] = k_scaled[j]
            J[row, row] = -k_scaled[j]
        return J

    sol = solve_ivp(rhs, (0.0, tau_end), y0, method="BDF", jac=jac, t_eval=tau_eval, rtol=1e-9, atol=1e-11)
    return float(np.max(sol.y[-1]))


def solve_qe_dimer_filtered_peak(alpha: float, ratio_kz_kel: float, u0_factor: float = 40.0) -> float:
    """Exact peak of dz1/dtau = ratio * (D1_ss(u(tau)) - z1), z1(0) = 0, tau = k_el * t."""
    u0 = u0_factor / math.sqrt(alpha)
    tau_peak_u = math.log(u0 * math.sqrt(alpha))
    tau_end = tau_peak_u + 14.0
    tau_grid = np.unique(
        np.concatenate(
            [
                np.linspace(0.0, tau_end, 360),
                np.linspace(max(0.0, tau_peak_u - 3.5), min(tau_end, tau_peak_u + 8.0), 360),
            ]
        )
    )

    def rhs(tau: float, y: np.ndarray) -> np.ndarray:
        u = u0 * math.exp(-tau)
        d1_ss = (2.0 * u) / (1.0 + 2.0 * u + alpha * (u ** 2))
        return np.array([ratio_kz_kel * (d1_ss - y[0])])

    def jac(tau: float, y: np.ndarray) -> np.ndarray:
        return np.array([[-ratio_kz_kel]])

    sol = solve_ivp(rhs, (0.0, tau_end), np.array([0.0]), method="BDF", jac=jac, t_eval=tau_grid, rtol=1e-9, atol=1e-11)
    return float(np.max(sol.y[0]))


def generate_prl_figure(out_dir: Path) -> None:
    configure_aps_prl_style()
    out_dir.mkdir(parents=True, exist_ok=True)

    # Sanity-check fast tau-scaled solvers against reference core solvers (< 5e-5 agreement)
    ref_d = solve_filtered_dimer_ode(1.0, 1.0, 4.0, 0.05, [8.0, 12.0], u0=80.0, n_pts=900)["peak_zN"]
    chk_d = fast_dimer_peak_tau(1.0, 1.0, 4.0, 0.05, [8.0, 12.0], u0=80.0)
    assert abs(ref_d - chk_d) < 5e-5, f"Dimer solver mismatch: {ref_d} vs {chk_d}"
    ref_l = solve_filtered_latch_ode(2.0, 1.0, 0.05, [8.0, 12.0], u0=60.0, n_pts=900)["peak_zN"]
    chk_l = fast_latch_peak_tau(2.0, 1.0, 0.05, [8.0, 12.0], u0=60.0)
    assert abs(ref_l - chk_l) < 5e-5, f"Latch solver mismatch: {ref_l} vs {chk_l}"

    # Colorblind-safe Okabe-Ito palette consistent across both panels
    c_vermilion = "#D55E00"  # alpha = 0.25 (negatively cooperative, P_ss = 2/3)
    c_blue = "#0072B2"       # alpha = 1.0  (independent dimer, P_ss = 1/2)
    c_teal = "#009E73"       # alpha = 4.0  (positively cooperative, P_ss = 1/3)
    c_charcoal = "#222222"   # analytic barriers / reference lines
    c_slate = "#595959"      # latch r = 2
    c_purple = "#7A4988"     # latch r = 10
    c_amber = "#B87333"      # latch r = 0.5

    fig, axes = plt.subplots(1, 2, figsize=(7.0, 3.05), dpi=300)
    plt.subplots_adjust(left=0.078, right=0.985, bottom=0.165, top=0.895, wspace=0.25)

    # =========================================================================
    # Panel (a): Fixed Cascade (N = 2), Slow Taper (gamma -> 0+) — Theorem C4e
    # =========================================================================
    ax = axes[0]
    k_deact = 1.0
    k_off1 = 1.0
    # Fixed N = 2 cascade: fast enough for alpha = 0.25 to visibly overshoot 2/3 at fast gamma
    # (pinching DOWNWARD into P_ss +/- eps), while alpha = 1.0 and 4.0 visibly climb UPWARD.
    k_fixed = [8.0, 12.0]
    eps_band = 0.03
    gamma_grid = np.logspace(-3.0, 0.95, 28)

    dimer_specs = [
        (0.25, 1.0, 4.00, c_vermilion, r"$\alpha=0.25$ ($P_{\mathrm{ss}}=\frac{2}{3}$)"),
        (1.00, 1.0, 1.00, c_blue,      r"$\alpha=1.0$ ($P_{\mathrm{ss}}=\frac{1}{2}$)"),
        (4.00, 1.0, 0.25, c_teal,      r"$\alpha=4.0$ ($P_{\mathrm{ss}}=\frac{1}{3}$)"),
    ]

    for alpha, rho_on, rho_off, col, lab in dimer_specs:
        p_ss = static_dimer_peak(alpha)
        ax.axhspan(p_ss - eps_band, p_ss + eps_band, color=col, alpha=0.08, lw=0)
        ax.axhline(p_ss, color=col, lw=0.75, ls=":", alpha=0.85)
        peaks = [
            fast_dimer_peak_tau(
                k_off1=k_off1,
                rho_on=rho_on,
                rho_off=rho_off,
                k_el=float(g * k_deact),
                k_rates=k_fixed,
                u0=max(80.0, 8.0 / math.sqrt(alpha)),
            )
            for g in gamma_grid
        ]
        ax.plot(gamma_grid, peaks, color=col, lw=1.65, label=lab, zorder=4)

    latch_specs = [
        (10.0, c_purple, "-",  1.45, r"Latch $r=10$"),
        (2.0,  c_slate,  "-.", 1.30, r"Latch $r=2$"),
        (0.5,  c_amber,  ":",  1.35, r"Latch $r=0.5$"),
    ]
    for r_val, col, ls, lw, lab in latch_specs:
        l_peaks = [
            fast_latch_peak_tau(
                k_off=r_val * k_deact,
                k_deact=k_deact,
                k_el=float(g * k_deact),
                k_rates=k_fixed,
                u0=max(60.0, 2.5 / g),
            )
            for g in gamma_grid
        ]
        ax.plot(gamma_grid, l_peaks, color=col, lw=lw, ls=ls, label=lab, zorder=3)

    g_line = np.logspace(-3.0, -0.08, 120)
    ax.plot(g_line, g_line, color=c_charcoal, lw=1.1, ls="--", label=r"Ceiling $z_N<\gamma$", zorder=5)
    ax.axhspan(0.0, eps_band, color=c_charcoal, alpha=0.07, lw=0)

    ax.annotate(
        r"Slow taper ($\gamma \to 0^+$)",
        xy=(1.2e-3, 0.79),
        xytext=(1.7e-2, 0.79),
        fontsize=6.8,
        color=c_charcoal,
        va="center",
        arrowprops=dict(arrowstyle="-|>", color=c_charcoal, lw=0.75, shrinkA=1, shrinkB=1),
    )
    ax.text(1.3e-3, 0.008, r"$z_N < \varepsilon$", fontsize=6.5, color=c_charcoal, va="bottom")
    ax.text(1.3e-3, 0.708, r"$P_{\mathrm{ss}}\!\pm\!\varepsilon$", fontsize=6.7, color=c_vermilion)

    ax.set_xscale("log")
    ax.set_xlim(1.0e-3, 9.0)
    ax.set_ylim(0.0, 0.85)
    ax.set_xlabel(r"Clearance ratio $\gamma = k_{\mathrm{el}} / k_{\mathrm{deact}}$")
    ax.set_ylabel(r"Filtered peak $\max_{t\geq 0} z_N(t)$")
    ax.set_title(r"(a) Fixed cascade ($N=2$), $\gamma \to 0^+$", loc="left", fontsize=8.4, pad=5)
    # Placed in the 100% curve-free lower-left band between z_N < eps (0.03) and alpha=4 (0.333)
    ax.legend(
        frameon=True,
        facecolor="white",
        framealpha=0.92,
        edgecolor="none",
        loc="lower left",
        bbox_to_anchor=(0.01, 0.08),
        ncol=2,
        fontsize=6.0,
        columnspacing=0.65,
        handlelength=1.25,
        handletextpad=0.35,
        labelspacing=0.22,
        borderpad=0.2,
    )

    # =========================================================================
    # Panel (b): Reversed Quantifier Order (k_z / k_el -> 0) — Theorem C4d
    # =========================================================================
    ax = axes[1]
    ratio_grid = np.logspace(-3.0, 1.5, 34)
    ratio_markers = np.logspace(-2.7, 1.2, 11)

    dimer_b_specs = [
        (0.25, 1.0, 4.00, c_vermilion, r"$\alpha=0.25$ ($4/\sqrt{\alpha}=8$)"),
        (1.00, 1.0, 1.00, c_blue,      r"$\alpha=1.0$ ($4/\sqrt{\alpha}=4$)"),
        (4.00, 1.0, 0.25, c_teal,      r"$\alpha=4.0$ ($4/\sqrt{\alpha}=2$)"),
    ]

    for alpha, rho_on, rho_off, col, lab in dimer_b_specs:
        p_ss = static_dimer_peak(alpha)
        qe_peaks = [solve_qe_dimer_filtered_peak(alpha, float(rho)) for rho in ratio_grid]
        ax.plot(ratio_grid, qe_peaks, color=col, lw=1.65, label=lab, zorder=4)

        # Full finite-k_off1 3-state dimer ODE initialized with z_1(0) = 0 (exact C4d hypothesis!)
        kel_slow = 1.0e-3
        u0_b = 40.0 / math.sqrt(alpha)
        full_peaks = [
            fast_dimer_peak_tau(
                k_off1=1.0,
                rho_on=rho_on,
                rho_off=rho_off,
                k_el=kel_slow,
                k_rates=[float(rho * kel_slow)],
                u0=u0_b,
                z_init_zero=True,
            )
            for rho in ratio_markers
        ]
        ax.plot(
            ratio_markers,
            full_peaks,
            ls="none",
            marker="o",
            ms=3.3,
            mfc="white",
            mec=col,
            mew=0.85,
            zorder=5,
        )

        r_bound_max = min(1.0, 1.15 * math.sqrt(alpha) / 4.0)
        r_b = np.logspace(-3.0, math.log10(r_bound_max), 40)
        ax.plot(r_b, (4.0 / math.sqrt(alpha)) * r_b, color=col, lw=1.0, ls="--", alpha=0.85, zorder=3)
        # Dotted P_ss plateau only in the right-hand asymptotic regime (keeps upper-left text pure white)
        ax.plot([0.25, 32.0], [p_ss, p_ss], color=col, lw=0.75, ls=":", alpha=0.8)

    ax.plot([], [], ls="none", marker="o", ms=3.3, mfc="white", mec=c_charcoal, mew=0.85,
            label=r"Full 3-state ODE ($k_{\mathrm{el}}=10^{-3}$)")
    ax.plot([], [], color=c_charcoal, lw=1.0, ls="--",
            label=r"Bound $(4/\sqrt{\alpha})\,(k_z/k_{\mathrm{el}})$")

    # Clean non-overlapping annotations in open upper-left & upper-right whitespace
    ax.annotate(
        r"Dimer quenched" + "\n" + r"($\propto k_z/k_{\mathrm{el}} \to 0$)",
        xy=(1.2e-2, 4.2e-2),
        xytext=(1.6e-3, 0.34),
        fontsize=6.8,
        color=c_charcoal,
        arrowprops=dict(arrowstyle="-|>", color=c_charcoal, lw=0.7, shrinkA=1, shrinkB=2),
    )
    ax.text(2.4, 0.80, r"$P_{\mathrm{ss}}(\alpha)$ limit", fontsize=6.9, color=c_charcoal)

    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlim(1.0e-3, 32.0)
    ax.set_ylim(1.2e-3, 1.35)
    ax.set_xlabel(r"Filter-to-clearance ratio $k_z / k_{\mathrm{el}}$")
    ax.set_ylabel(r"Filtered dimer peak $\max_{t\geq 0} z_1(t)$")
    ax.set_title(r"(b) Joint scaling $k_z/k_{\mathrm{el}} \to 0$ quenches dimers", loc="left", fontsize=8.4, pad=5)
    # Placed in the 100% curve-free lower-right quadrant
    ax.legend(
        frameon=True,
        facecolor="white",
        framealpha=0.92,
        edgecolor="none",
        loc="lower right",
        bbox_to_anchor=(0.99, 0.02),
        ncol=1,
        fontsize=6.1,
        handlelength=1.35,
        handletextpad=0.35,
        labelspacing=0.22,
        borderpad=0.22,
    )

    for ext in ("pdf", "svg", "png"):
        out_path = out_dir / f"fig1_cascade_c4e_c4d.{ext}"
        fig.savefig(out_path, dpi=300)
        print(f"Saved {out_path}")
    plt.close(fig)


if __name__ == "__main__":
    module_root = Path(__file__).resolve().parents[1]
    generate_prl_figure(module_root / "manuscript" / "figures")
