"""
Direction 1 x Direction 2 Kinetic-Monotone Identifiability Core
===============================================================
Analytical laws and stiff ODE solvers for the 5 kinetic/structural classes:
  - Class I:   Symmetric independent dimer (exact binomial invariance)
  - Class II:  Cooperative fixed-pool dimer (Type I.5 negative coop vs positive coop)
  - Class III: Unified monomer-dimer coupled inducer (Type I/II RAFi: CA + DP + NC)
  - Class IV:  BRAF dimer-disruptor / paradox breaker (PLX8394 / PLX7904: f >= (1 + KA)/2)
  - Class V:   Non-equilibrium PTM/conformational latch with re-binding (ruxolitinib/JAK2, ELV-3111)

All exact analytical formulas mirror `KineticMonotoneBridge.lean` (Theorems K1a-K4c).
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Callable, Dict, Tuple

import numpy as np
from scipy.integrate import solve_ivp


# ---------------------------------------------------------------------------
# Nonlinear strictly increasing readout transforms Φ(A) for stress-testing
# ---------------------------------------------------------------------------
PHI_TRANSFORMS: Dict[str, Callable[[np.ndarray], np.ndarray]] = {
    "identity": lambda a: np.asarray(a, dtype=float),
    "mm_saturation": lambda a: np.asarray(a, dtype=float) / (0.15 + np.asarray(a, dtype=float)),
    "hill6_ultrasensitive": lambda a: (np.maximum(a, 0.0) ** 6)
    / (0.35 ** 6 + np.maximum(a, 0.0) ** 6),
    "log1p_compress": lambda a: np.log1p(12.0 * np.maximum(a, 0.0)),
    "exp_amplify": lambda a: np.expm1(2.5 * np.maximum(a, 0.0)),
}


# ---------------------------------------------------------------------------
# Exact Closed-Form Peak & Barrier Formulas (Matching Lean Theorems K1-K4)
# ---------------------------------------------------------------------------
def washout_peak(r: float) -> float:
    """Exact instantaneous-washout peak P_wash(r) = r^(1/(1-r)) (and e^-1 at r=1)."""
    if r <= 0.0:
        raise ValueError("r must be strictly positive")
    if abs(r - 1.0) < 1e-8:
        # Taylor expansion around r=1: exp(-1 + (r-1)/2 - (r-1)^2/3)
        eps = r - 1.0
        return float(np.exp(-1.0 + 0.5 * eps - (eps ** 2) / 3.0))
    return float(np.exp(np.log(r) / (1.0 - r)))


def washout_peak_time(k_off: float, k_deact: float) -> float:
    """Exact instantaneous-washout peak time t*(k_off, k_deact) = log(k_off/k_deact)/(k_off - k_deact).

    Matches Lean Theorem K3d: reciprocal logarithmic mean of (k_off, k_deact), strictly bracketed by
    2 / (k_off + k_deact) < t* < 1 / sqrt(k_off * k_deact) whenever k_off != k_deact.
    """
    if k_off <= 0.0 or k_deact <= 0.0:
        raise ValueError("k_off and k_deact must be strictly positive")
    r = k_off / k_deact
    if abs(r - 1.0) < 1e-8:
        eps = r - 1.0
        return float((1.0 - 0.5 * eps + (eps ** 2) / 3.0) / k_deact)
    return float(np.log(r) / (k_off - k_deact))


def infer_latch_r_from_peak_time(t_star: float, k_deact: float) -> float:
    """Invert the strictly decreasing Φ-invariant map r |-> log(r)/(r - 1) = k_deact * t_star.

    Valid ONLY when the observed readout Y(t) = Φ(L_A(t)) is a memoryless strictly increasing
    function of the single latch species L_A(t) (i.e., Y and L_A peak simultaneously). Breaks down
    on multi-step delayed cascades where an upstream species decays monotonically while a downstream
    effector peaks later (e.g., pJAK2 vs pSTAT1/2/3/5).
    """
    if t_star <= 0.0 or k_deact <= 0.0:
        raise ValueError("t_star and k_deact must be strictly positive")
    target = k_deact * t_star
    if abs(target - 1.0) < 1e-10:
        return 1.0
    from scipy.optimize import brentq

    def g_minus_target(log_r: float) -> float:
        r = np.exp(log_r)
        if abs(r - 1.0) < 1e-10:
            return 1.0 - target
        return (log_r / (r - 1.0)) - target

    lo, hi = -30.0, 30.0
    return float(np.exp(brentq(g_minus_target, lo, hi, xtol=1e-12)))


def static_dimer_peak(alpha: float) -> float:
    """Exact static steady-state active dimer peak P_ss(alpha) = 1 / (1 + sqrt(alpha))."""
    if alpha <= 0.0:
        raise ValueError("alpha must be strictly positive")
    return float(1.0 / (1.0 + np.sqrt(alpha)))


def qe_pk_peak(gamma: float, u0: float = np.inf) -> float:
    """Exact rapid-equilibrium (k_off, k_on -> inf at fixed K_d) PK-bottleneck peak.

    Under u(t) = u0 * exp(-k_el * t) with gamma = k_el / k_deact:
      - Unconstrained peak occurs at theta* = 1 / (1 + gamma), u* = 1 / gamma.
      - For u0 >= 1/gamma (saturated dosing):
          P_QE(gamma, u0) = (1 + 1/u0)^(1/gamma) * gamma / (1 + gamma)^(1 + 1/gamma).
      - As u0 -> inf (u0 >> 1/gamma): P_QE(gamma) = gamma * (1 + gamma)^(-(1 + 1/gamma)) < gamma / e.
    """
    if gamma <= 0.0:
        raise ValueError("gamma must be strictly positive")
    if np.isinf(u0):
        return float(gamma * np.exp(-(1.0 + 1.0 / gamma) * np.log1p(gamma)))
    if u0 <= 0.0:
        raise ValueError("u0 must be strictly positive")
    theta0 = u0 / (1.0 + u0)
    theta_star = min(theta0, 1.0 / (1.0 + gamma))
    return float((1.0 - theta_star) * np.exp((1.0 / gamma) * np.log(theta_star / theta0)))


def finite_r_taper_ceiling(r: float, gamma: float) -> float:
    """Exact finite-r universal slow-taper quenching ceiling (Lean Theorem K3e).

    For EVERY finite r = k_off / k_deact > 0, gamma = k_el / k_deact > 0, and saturating start
    u0 >= 1 / gamma, every solution of the non-autonomous re-binding latch ODE obeys globally:
        L_A(t) <= gamma / (1 + gamma / max(1, r)) < gamma -> 0 as gamma -> 0.
    """
    if r <= 0.0 or gamma <= 0.0:
        raise ValueError("r and gamma must be strictly positive")
    return float(gamma / (1.0 + gamma / max(1.0, r)))


def latch_barrier(r: float, x: np.ndarray) -> np.ndarray:
    """Exact instantaneous-washout Lyapunov barrier curve g_r(L_B) in (L_B, L_A) plane."""
    x_arr = np.clip(np.asarray(x, dtype=float), 1e-15, 1.0)
    if abs(r - 1.0) < 1e-8:
        return -x_arr * np.log(x_arr)
    return (r / (r - 1.0)) * (np.power(x_arr, 1.0 / r) - x_arr)


# ---------------------------------------------------------------------------
# Class I & II: Fixed-Pool 3-State Dimer ODE (Symmetric & Cooperative)
# ---------------------------------------------------------------------------
def solve_cooperative_dimer_ode(
    k_on1: float,
    k_off1: float,
    rho_on: float = 1.0,
    rho_off: float = 1.0,
    c_fn: Callable[[float], float] = lambda t: 0.0,
    y0: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    t_end: float = 30.0,
    n_pts: int = 800,
) -> Dict[str, np.ndarray]:
    """Solve the 3-state non-autonomous fixed-pool dimer master equation:
        D0 <--(2*k_on1*c, k_off1)--> D1 <--(rho_on*k_on1*c, 2*rho_off*k_off1)--> D2.
    Thermodynamic cooperativity is alpha = K_{d,1}/K_{d,2} = rho_on / rho_off.
    """
    k_on2 = rho_on * k_on1
    k_off2 = rho_off * k_off1

    def rhs(t: float, y: np.ndarray) -> np.ndarray:
        c = max(0.0, float(c_fn(t)))
        d0, d1, d2 = y
        dd0 = -2.0 * k_on1 * c * d0 + k_off1 * d1
        dd1 = 2.0 * k_on1 * c * d0 - (k_off1 + k_on2 * c) * d1 + 2.0 * k_off2 * d2
        dd2 = k_on2 * c * d1 - 2.0 * k_off2 * d2
        return np.array([dd0, dd1, dd2], dtype=float)

    t_eval = np.linspace(0.0, t_end, n_pts)
    sol = solve_ivp(rhs, (0.0, t_end), list(y0), method="BDF", t_eval=t_eval, rtol=1e-9, atol=1e-11)
    return {
        "t": sol.t,
        "D0": sol.y[0],
        "D1": sol.y[1],
        "D2": sol.y[2],
        "peak_D1": float(np.max(sol.y[1])),
    }


def solve_cooperative_dimer_pk_decay(
    k_off1: float,
    rho_off: float,
    k_el: float,
    rho_on: float = 1.0,
    u0: float = 200.0,
    Kd1: float = 1.0,
) -> Dict[str, np.ndarray]:
    """Solve cooperative dimer washout along c(t) = (u0 * Kd1) * exp(-k_el * t)
    starting from equilibrium at c(0) = u0 * Kd1."""
    k_on1 = k_off1 / Kd1
    alpha = rho_on / rho_off
    denom = 1.0 + 2.0 * u0 + alpha * (u0 ** 2)
    y0 = (1.0 / denom, 2.0 * u0 / denom, alpha * (u0 ** 2) / denom)
    k_off2 = rho_off * k_off1
    t_cross = max(0.0, np.log(max(u0, 1.0) * max(alpha, 1.0)) / max(k_el, 1e-6))
    t_end = t_cross + max(15.0 / k_off1, 15.0 / (2.0 * k_off2), 10.0 / max(k_el, 1e-6))
    c0 = u0 * Kd1
    return solve_cooperative_dimer_ode(
        k_on1=k_on1,
        k_off1=k_off1,
        rho_on=rho_on,
        rho_off=rho_off,
        c_fn=lambda t: c0 * np.exp(-k_el * t),
        y0=y0,
        t_end=t_end,
        n_pts=1200,
    )


# ---------------------------------------------------------------------------
# Class V: Non-Equilibrium Latch with Re-Binding ODE
# ---------------------------------------------------------------------------
def solve_rebinding_latch_ode(
    k_off: float,
    k_on: float,
    k_deact: float,
    c_fn: Callable[[float], float],
    L0: float = 1.0,
    t_end: float = 40.0,
    n_pts: int = 1200,
) -> Dict[str, np.ndarray]:
    """Solve the non-autonomous non-equilibrium latch with re-binding:
        dL_B/dt = -k_off * L_B + k_on * c(t) * L_A
        dL_A/dt =  k_off * L_B - (k_deact + k_on * c(t)) * L_A
    from (L_B(0), L_A(0)) = (L0, 0).
    """

    def rhs(t: float, y: np.ndarray) -> np.ndarray:
        c = max(0.0, float(c_fn(t)))
        lb, la = y
        return np.array(
            [-k_off * lb + k_on * c * la, k_off * lb - (k_deact + k_on * c) * la],
            dtype=float,
        )

    def jac(t: float, _y: np.ndarray) -> np.ndarray:
        c = max(0.0, float(c_fn(t)))
        return np.array([[-k_off, k_on * c], [k_off, -(k_deact + k_on * c)]], dtype=float)

    t_eval = np.linspace(0.0, t_end, n_pts)
    sol = solve_ivp(
        rhs, (0.0, t_end), [L0, 0.0], method="BDF", jac=jac, t_eval=t_eval, rtol=1e-9, atol=1e-11
    )
    return {
        "t": sol.t,
        "LB": sol.y[0],
        "LA": sol.y[1],
        "T": sol.y[0] + sol.y[1],
        "peak_LA": float(np.max(sol.y[1])),
    }


def solve_rebinding_latch_exp_pk(
    k_off: float,
    k_on: float,
    k_deact: float,
    k_el: float,
    c0: float,
    L0: float = 1.0,
) -> Dict[str, np.ndarray]:
    """Convenience wrapper for exponential PK c(t) = c0 * exp(-k_el * t)."""
    u0 = (k_on * c0) / max(k_off, 1e-12)
    t_cross = max(0.0, np.log(max(u0, 1.0)) / max(k_el, 1e-9))
    t_end = t_cross + max(15.0 / k_deact, 15.0 / k_off, 10.0 / max(k_el, 1e-9))
    res = solve_rebinding_latch_ode(
        k_off=k_off,
        k_on=k_on,
        k_deact=k_deact,
        c_fn=lambda t: c0 * np.exp(-k_el * t),
        L0=L0,
        t_end=t_end,
        n_pts=1400,
    )
    res["u"] = u0 * np.exp(-k_el * res["t"])
    return res


# ---------------------------------------------------------------------------
# Class III & IV: Unified RAF Monomer-Dimer-Autoinhibition-Cooperativity Model
# (Matches Kholodenko 2015, Yao et al. 2019 PMC6404779, Mendiratta & Stites 2023 PMC10627510)
# ---------------------------------------------------------------------------
@dataclass(frozen=True)
class UnifiedRAFParams:
    KA: float = 2.912          # Autoinhibition equilibrium M_A / M (eLife 2023 median fit)
    Kdim: float = 0.1          # Intrinsic dimer dissociation constant (uM)
    Rtot: float = 0.04         # Total cellular RAF concentration (uM)
    Kd: float = 0.1            # Monomer drug Kd (uM)
    f: float = 1.0             # Dimer dissociation modifier (<1 inducer, >1 disruptor)
    g: float = 1.0             # Negative cooperativity K_{d,2}/K_{d,1} (>1 neg coop, =1 equipotent)


def solve_unified_raf_equilibrium(x: float, p: UnifiedRAFParams) -> Dict[str, float]:
    """Exact algebraic equilibrium solution for the unified CA + DP + NC model
    at dimensionless free drug x = c / K_d >= 0.
    Conservation: (1 + KA + x) M + (2 / Kdim)(1 + 2x/f + x^2/(f g)) M^2 = Rtot.
    Active protomers: A(x) = 2 D0 + D1 = (2 / Kdim)(1 + x/f) M^2.
    """
    if x < 0.0:
        raise ValueError("x must be non-negative")
    a_quad = (2.0 / p.Kdim) * (1.0 + 2.0 * x / p.f + (x ** 2) / (p.f * p.g))
    b_lin = 1.0 + p.KA + x
    disc = b_lin ** 2 + 4.0 * a_quad * p.Rtot
    M = (-b_lin + np.sqrt(disc)) / (2.0 * a_quad)
    MA = p.KA * M
    MB = x * M
    D0 = (M ** 2) / p.Kdim
    D1 = (2.0 * x / p.f) * D0
    D2 = ((x ** 2) / (p.f * p.g)) * D0
    active = 2.0 * D0 + D1
    return {
        "MA": float(MA),
        "M": float(M),
        "MB": float(MB),
        "D0": float(D0),
        "D1": float(D1),
        "D2": float(D2),
        "active": float(active),
        "total_dimer_protomers": float(2.0 * (D0 + D1 + D2)),
        "Rtot_check": float(MA + M + MB + 2.0 * (D0 + D1 + D2)),
    }


def solve_unified_raf_washout_ode(
    p: UnifiedRAFParams,
    x0: float = 100.0,
    k_off: float = 2.0,
    k_dissoc: float = 0.2,
    k_auto: float = 0.5,
    k_el: float = 50.0,
    t_end: float = 30.0,
    n_pts: int = 1200,
) -> Dict[str, np.ndarray]:
    """6-state thermodynamically consistent non-autonomous ODE for unified RAF washout
    starting from equilibrium at saturating drug x0 = c0 / Kd under x(t) = x0 * exp(-k_el * t).

    Thermodynamic detailed-balance parameterization:
      - Autoinhibition: M <-> M_A, k_close = k_auto * KA, k_open = k_auto
      - Drug binding (monomer): M + x <-> M_B, k_on_x = k_off, k_off_M = k_off
      - Dimerization of unbound M + M <-> D0: k_d_off0 = k_dissoc, k_d_on0 = k_dissoc / Kdim
      - Dimerization M + M_B <-> D1: k_d_off1 = k_dissoc, k_d_on1 = (2 / f) * (k_dissoc / Kdim)
        (factor 2 for symmetry; equilibrium D1 = (2/f) M*MB / Kdim = (2x/f) M^2 / Kdim)
      - Dimerization M_B + M_B <-> D2: k_d_off2 = k_dissoc, k_d_on2 = (1 / (f*g)) * (k_dissoc / Kdim)
        (equilibrium D2 = (1/(f*g)) MB^2 / Kdim = (x^2/(f*g)) M^2 / Kdim)
      - Drug binding on dimer D0 + x <-> D1:
          k_on_d1 = (2 / f) * k_off  (when f < 1 dimer potentiates binding, wait: preserve DB!)
          More cleanly (pure off-rate modulation of f and g on dimer):
          - D0 + x <-> D1: k_on = 2 * k_off, k_off_d1 = f * k_off  => D1/D0 = (2x/f)
          - D1 + x <-> D2: k_on = k_off,     k_off_d2 = 2 * g * k_off => D2/D1 = x / (2g)
        Wait: check detailed balance on BOTH loops!
          Loop 1 (M+M -> D0 -> D1 vs M+M -> M+MB -> D1):
            (D1 / (M*MB)) = (D0/M^2) * (D1/(D0*x)) = (1/Kdim) * (2/f)  [EXACT!]
          Loop 2 (M+MB -> D1 -> D2 vs M+MB -> MB+MB -> D2):
            (D2 / MB^2) = (D1/(M*MB)) * (D2/(D1*x)) = (2/(f*Kdim)) * (1/(2g)) = 1/(f*g*Kdim) [EXACT!]
        For dimer disassembly rates to reflect slow dimer dissociation even for f < 1:
          - D0 -> 2M: k_dissoc;  2M -> D0: k_dissoc / Kdim
          - D1 -> M + MB: k_dissoc * min(f, 1.0) if dimer-stabilized, or cleanly:
            set k_dim_on = k_dissoc / Kdim (diffusion-limited association!) and
            k_dim_off0 = k_dissoc, k_dim_off1 = f * k_dissoc, k_dim_off2 = f * g * k_dissoc?
            Wait: check D1 equilibrium! With 2M->D0 rate k_a, M+MB->D1 rate 2*k_a (combinatorial 2),
            MB+MB->D2 rate k_a, then:
              D0 = (k_a / k_dissoc) M^2 => k_a = k_dissoc / Kdim
              D1 = (2 k_a / (f * k_dissoc)) M MB = (2 / (f Kdim)) M MB  [EXACT!]
              D2 = (k_a / (f * g * k_dissoc)) MB^2 = (1 / (f g Kdim)) MB^2 [EXACT!]
            WAIT: for a dimer-inducer (f < 1), k_dim_off1 = f * k_dissoc is SLOWER (tighter dimer!),
            and for a dimer-disruptor (f > 1), k_dim_off1 = f * k_dissoc is FASTER (breaks dimer in minutes,
            matching Yao 2019 PMC6404779: PLX8394 disrupts BRAF dimers within 15 min!)!
    """
    eq0 = solve_unified_raf_equilibrium(x0, p)
    eq_base = solve_unified_raf_equilibrium(0.0, p)
    y0 = np.array([eq0["MA"], eq0["M"], eq0["MB"], eq0["D0"], eq0["D1"], eq0["D2"]], dtype=float)

    k_a = k_dissoc / p.Kdim
    k_d0_off = k_dissoc
    k_d1_off = p.f * k_dissoc
    k_d2_off = p.f * p.g * k_dissoc
    k_close = k_auto * p.KA
    k_open = k_auto

    # Drug on/off rates on monomer and dimer preserving exact detailed balance:
    # D0 <-> D1: on = 2*k_off*x, off = f*k_off   (note: if f > 1, bound dimer unbinds drug faster too,
    # or equivalently scale on by 1/sqrt(f) and off by sqrt(f) so f=100 doesn't explode stiffness;
    # keep pure diffusion-limited on when f <= 1, and cap off at 10*k_off by splitting into on/off!)
    # Even cleaner: let s_f = min(p.f, 1.0) on off and 1/max(p.f, 1.0) on on:
    #   on_01 / off_01 = (2 / max(f,1)) / min(f,1) = 2 / f  [EXACT DB for all f > 0!]
    on_01 = (2.0 / max(p.f, 1.0)) * k_off
    off_01 = min(p.f, 1.0) * k_off
    # D1 <-> D2: on_12 / off_12 = 1 / (2*g)  [EXACT DB for all g > 0!]
    on_12 = k_off
    off_12 = 2.0 * p.g * k_off

    def rhs(t: float, y: np.ndarray) -> np.ndarray:
        ma, m, mb, d0, d1, d2 = y
        x = x0 * np.exp(-k_el * t)

        # Reaction fluxes (positive = forward)
        j_auto = k_close * m - k_open * ma                      # M -> MA
        j_m_bind = k_off * x * m - k_off * mb                   # M -> MB
        j_dim0 = k_a * m * m - k_d0_off * d0                    # 2M -> D0
        j_dim1 = 2.0 * k_a * m * mb - k_d1_off * d1             # M + MB -> D1
        j_dim2 = k_a * mb * mb - k_d2_off * d2                  # 2MB -> D2
        j_d01 = on_01 * x * d0 - off_01 * d1                    # D0 -> D1
        j_d12 = on_12 * x * d1 - off_12 * d2                    # D1 -> D2

        dma = j_auto
        dm = -j_auto - j_m_bind - 2.0 * j_dim0 - j_dim1
        dmb = j_m_bind - j_dim1 - 2.0 * j_dim2
        dd0 = j_dim0 - j_d01
        dd1 = j_dim1 + j_d01 - j_d12
        dd2 = j_dim2 + j_d12
        return np.array([dma, dm, dmb, dd0, dd1, dd2], dtype=float)

    t_eval = np.linspace(0.0, t_end, n_pts)
    sol = solve_ivp(rhs, (0.0, t_end), y0, method="BDF", t_eval=t_eval, rtol=1e-9, atol=1e-12)
    active = 2.0 * sol.y[3] + sol.y[4]
    return {
        "t": sol.t,
        "MA": sol.y[0],
        "M": sol.y[1],
        "MB": sol.y[2],
        "D0": sol.y[3],
        "D1": sol.y[4],
        "D2": sol.y[5],
        "active": active,
        "active_norm": active / eq_base["active"],
        "baseline_active": eq_base["active"],
        "init_D2_frac": float(2.0 * eq0["D2"] / p.Rtot),
        "peak_norm": float(np.max(active) / eq_base["active"]),
    }
