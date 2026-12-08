"""
Cascade-Filtered Nonautonomous Separation Core (`C1–C4`)
========================================================
Stiff ODE integrators and exact analytical bound evaluators mirroring
`cascade_filtered_bounds/lean/CascadeFilteredBounds.lean` (`C1–C4`, `C4b`).

Replaces the memoryless sensor `Y(t) = Φ(A(t))` by an arbitrary `N`-stage linear
downstream cascade (`N ≥ 1`) with positive relaxation rates `k = (k_1, ..., k_N)`:
    z_0(t) = A(t),   dz_j/dt = k_j (z_{j-1}(t) - z_j(t)),   Y(t) = Φ(z_N(t)).
"""

from __future__ import annotations

import math
from typing import Callable, Dict, Iterable, List, Sequence, Tuple

import numpy as np
from scipy.integrate import solve_ivp


# ---------------------------------------------------------------------------
# Unknown Strictly Increasing Readout Transforms Φ for Stress-Testing
# ---------------------------------------------------------------------------
PHI_TRANSFORMS: Dict[str, Callable[[np.ndarray], np.ndarray]] = {
    "identity": lambda x: np.asarray(x, dtype=float),
    "michaelis_menten": lambda x: np.asarray(x, dtype=float) / (0.12 + np.asarray(x, dtype=float)),
    "hill5_ultrasensitive": lambda x: (np.maximum(x, 0.0) ** 5) / (0.30 ** 5 + np.maximum(x, 0.0) ** 5),
    "log1p_compress": lambda x: np.log1p(15.0 * np.maximum(x, 0.0)),
    "exp_amplify": lambda x: np.expm1(3.0 * np.maximum(x, 0.0)),
}


# ---------------------------------------------------------------------------
# Exact Closed-Form Analytical Formulas (Matching Lean C1–C4b)
# ---------------------------------------------------------------------------
def static_dimer_peak(alpha: float) -> float:
    """P_ss(α) = 1 / (1 + √α)."""
    if alpha <= 0.0:
        raise ValueError("alpha must be strictly positive")
    return float(1.0 / (1.0 + math.sqrt(alpha)))


def bateman_peak(r: float) -> float:
    """Instantaneous-washout 2-stage Bateman peak P_inst(r) = r^(1/(1-r))."""
    if r <= 0.0:
        raise ValueError("r must be strictly positive")
    if abs(r - 1.0) < 1e-8:
        eps = r - 1.0
        return float(math.exp(-1.0 + 0.5 * eps - (eps ** 2) / 3.0))
    return float(math.exp(math.log(r) / (1.0 - r)))


def bateman_peak_time(a: float, b: float) -> float:
    """Exact 2-stage Bateman peak time log(a/b) / (a - b) (and 1/a at a = b)."""
    if a <= 0.0 or b <= 0.0:
        raise ValueError("rates must be strictly positive")
    if abs(a - b) < 1e-10 * max(a, b):
        return float(2.0 / (a + b))
    return float(math.log(a / b) / (a - b))


def finite_r_taper_ceiling(r: float, gamma: float) -> float:
    """C(r, γ) = γ / (1 + γ / max(1, r)) < γ."""
    if r <= 0.0 or gamma <= 0.0:
        raise ValueError("r and gamma must be strictly positive")
    return float(gamma / (1.0 + gamma / max(1.0, r)))


def latch_triple_ceiling(k_off: float, k_deact: float, k_el: float, k_rates: Sequence[float]) -> float:
    """Theorem C1 triple ceiling min(min_j k_j/k_deact, P_inst(r), C(r, γ))."""
    r = k_off / k_deact
    gamma = k_el / k_deact
    stage_cap = min(kj / k_deact for kj in k_rates) if len(k_rates) > 0 else float("inf")
    return float(min(stage_cap, bateman_peak(r), finite_r_taper_ceiling(r, gamma)))


def filtered_washout_exact(k_off: float, k_deact: float, k_z: float, t: np.ndarray) -> np.ndarray:
    """Exact closed-form 1-stage filtered latch washout z(t) from (1, 0, 0) (Theorem C3)."""
    t_arr = np.asarray(t, dtype=float)
    rates = (k_off, k_deact, k_z)
    if len({round(x, 12) for x in rates}) == 3:
        k1, k2, k3 = rates
        H = (
            np.exp(-k1 * t_arr) / ((k2 - k1) * (k3 - k1))
            + np.exp(-k2 * t_arr) / ((k1 - k2) * (k3 - k2))
            + np.exp(-k3 * t_arr) / ((k1 - k3) * (k2 - k3))
        )
        return (k1 * k3) * H
    # Fallback via ODE for confluent rates
    res = solve_filtered_latch_ode(k_off, k_deact, k_el=float("inf"), k_rates=[k_z], u0=0.0, t_eval=t_arr)
    return res["z"][-1]


def dimer_metzler_margin(k_off1: float, rho_off: float, alpha: float, m: float = 2.0) -> float:
    """λ_dim(m) = 2 k_off1 min(1 / (m √α), ρ_off) on u ≥ 1 / (m √α) (Theorem C4)."""
    return float(2.0 * k_off1 * min(1.0 / (m * math.sqrt(alpha)), rho_off))


def dimer_cascade_dwell_lower_bound(
    k_off1: float,
    rho_on: float,
    rho_off: float,
    k_el: float,
    k_rates: Sequence[float],
    m: float = 2.0,
) -> Dict[str, float]:
    """Explicit non-asymptotic N-stage dwell-window lower bound (Theorem C4)."""
    alpha = rho_on / rho_off
    p_ss = static_dimer_peak(alpha)
    lam = dimer_metzler_margin(k_off1, rho_off, alpha, m=m)
    lag_bound = k_el / (2.0 * lam)
    dwell_floor = (2.0 / (m + 1.0 / m)) * p_ss - lag_bound
    n_stages = len(k_rates)
    if n_stages == 0:
        prod_factor = 1.0
    else:
        dt_stage = (2.0 * math.log(m)) / (n_stages * k_el)
        prod_factor = float(np.prod([1.0 - math.exp(-kj * dt_stage) for kj in k_rates]))
    lower = max(0.0, dwell_floor) * prod_factor
    return {
        "alpha": alpha,
        "P_ss": p_ss,
        "lam_dim": lam,
        "lag_bound": lag_bound,
        "L_floor": dwell_floor,
        "prod_factor": prod_factor,
        "lower_zN": lower,
    }


def explicit_slow_taper_threshold(
    k_off1: float,
    rho_on: float,
    rho_off: float,
    k_deact: float,
    k_rates: Sequence[float],
) -> float:
    """Explicit k_el* > 0 from Theorem C4b guaranteeing strict separation across P_ss(α)/2."""
    n_stages = len(k_rates)
    if n_stages == 0:
        raise ValueError("k_rates must be non-empty")
    alpha = rho_on / rho_off
    p_ss = static_dimer_peak(alpha)
    lam = dimer_metzler_margin(k_off1, rho_off, alpha, m=2.0)
    k_min = min(k_rates)
    b1 = k_deact * p_ss / 2.0
    b2 = lam * p_ss / 5.0
    b3 = k_min * math.log(2.0) / (2.0 * (n_stages ** 2))
    return float(min(b1, b2, b3))


# ---------------------------------------------------------------------------
# Stiff ODE Solvers for N-Stage Filtered Latch & Cooperative Dimer
# ---------------------------------------------------------------------------
def solve_filtered_latch_ode(
    k_off: float,
    k_deact: float,
    k_el: float,
    k_rates: Sequence[float],
    u0: float = 200.0,
    t_end: float | None = None,
    t_eval: np.ndarray | None = None,
    n_pts: int = 1200,
) -> Dict[str, np.ndarray]:
    """Integrate (L_B, L_A, z_1, ..., z_N) from (1, 0, ..., 0) under u(t) = u0 e^{-k_el t}."""
    k_arr = np.asarray(k_rates, dtype=float)
    n_stages = len(k_arr)
    is_washout = math.isinf(k_el) or u0 <= 0.0
    if t_eval is not None:
        t_end_val = float(np.max(t_eval))
    elif t_end is not None:
        t_end_val = float(t_end)
    else:
        min_rate = min([k_off, k_deact] + list(k_arr)) if n_stages > 0 else min(k_off, k_deact)
        if is_washout:
            t_end_val = max(25.0, 14.0 / min_rate)
        else:
            t_cross = math.log(max(u0, 2.0) * max(k_el / k_deact, 1.0) + 1.0) / k_el
            t_end_val = t_cross + max(15.0 / min_rate, 12.0 / k_el)
    if t_eval is None:
        t_eval = np.linspace(0.0, t_end_val, n_pts)

    def rhs(t: float, y: np.ndarray) -> np.ndarray:
        lb, la = y[0], y[1]
        u = 0.0 if is_washout else u0 * math.exp(-k_el * t)
        kon_c = k_off * u
        out = np.empty_like(y)
        out[0] = -k_off * lb + kon_c * la
        out[1] = k_off * lb - (k_deact + kon_c) * la
        prev = la
        for j in range(n_stages):
            zj = y[2 + j]
            out[2 + j] = k_arr[j] * (prev - zj)
            prev = zj
        return out

    y0 = np.zeros(2 + n_stages, dtype=float)
    y0[0] = 1.0
    sol = solve_ivp(rhs, (0.0, t_end_val), y0, method="Radau", t_eval=t_eval, rtol=1e-10, atol=1e-12)
    lb = sol.y[0]
    la = sol.y[1]
    z = sol.y[2:] if n_stages > 0 else np.empty((0, len(sol.t)))
    # Telescoping conservation ledger W_N(t) = (L_B + L_A)/k_deact + sum_j z_j/k_j
    ledger = (lb + la) / k_deact
    for j in range(n_stages):
        ledger = ledger + z[j] / k_arr[j]
    z_last = z[-1] if n_stages > 0 else la
    return {
        "t": sol.t,
        "LB": lb,
        "LA": la,
        "S": lb + la,
        "z": z,
        "z_last": z_last,
        "ledger": ledger,
        "peak_LA": float(np.max(la)),
        "peak_zN": float(np.max(z_last)),
        "t_peak_LA": float(sol.t[int(np.argmax(la))]),
        "t_peak_zN": float(sol.t[int(np.argmax(z_last))]),
    }


def solve_filtered_dimer_ode(
    k_off1: float,
    rho_on: float,
    rho_off: float,
    k_el: float,
    k_rates: Sequence[float],
    u0: float = 200.0,
    m: float = 2.0,
    t_end: float | None = None,
    n_pts: int = 1200,
) -> Dict[str, np.ndarray]:
    """Integrate cooperative dimer (D0, D1, D2) + N-stage cascade (z_1, ..., z_N)
    along exponential clearance u(t) = u0 e^{-k_el t} (or instantaneous washout if k_el = inf)."""
    k_arr = np.asarray(k_rates, dtype=float)
    n_stages = len(k_arr)
    alpha = rho_on / rho_off
    is_washout = math.isinf(k_el)

    if is_washout:
        d0_0, d1_0, d2_0 = 0.0, 0.0, 1.0
        z_init = 0.0
        t1_val, t2_val = 0.0, 0.0
        min_r = min([k_off1, 2.0 * rho_off * k_off1] + list(k_arr)) if n_stages > 0 else min(k_off1, 2.0 * rho_off * k_off1)
        t_end_val = t_end if t_end is not None else max(25.0, 15.0 / min_r)
    else:
        denom0 = 1.0 + 2.0 * u0 + alpha * (u0 ** 2)
        d0_0 = 1.0 / denom0
        d1_0 = (2.0 * u0) / denom0
        d2_0 = (alpha * (u0 ** 2)) / denom0
        z_init = d1_0
        t1_val = max(0.0, math.log(u0 * math.sqrt(alpha) / m) / k_el)
        t2_val = max(0.0, math.log(u0 * m * math.sqrt(alpha)) / k_el)
        min_z = min(k_arr) if n_stages > 0 else k_off1
        t_end_val = t_end if t_end is not None else (t2_val + max(10.0 / k_el, 10.0 / min_z))

    # Ensure t2_val is included exactly in t_eval for clean theorem verification
    t_grid = np.linspace(0.0, t_end_val, n_pts)
    if not is_washout and 0.0 <= t2_val <= t_end_val:
        t_grid = np.unique(np.sort(np.append(t_grid, [t1_val, t2_val])))

    k_off2 = rho_off * k_off1

    def rhs(t: float, y: np.ndarray) -> np.ndarray:
        d0, d1, d2 = y[0], y[1], y[2]
        u = 0.0 if is_washout else u0 * math.exp(-k_el * t)
        k1c = k_off1 * u
        k2c = rho_on * k1c
        out = np.empty_like(y)
        out[0] = -2.0 * k1c * d0 + k_off1 * d1
        out[1] = 2.0 * k1c * d0 - (k_off1 + k2c) * d1 + 2.0 * k_off2 * d2
        out[2] = k2c * d1 - 2.0 * k_off2 * d2
        prev = d1
        for j in range(n_stages):
            zj = y[3 + j]
            out[3 + j] = k_arr[j] * (prev - zj)
            prev = zj
        return out

    y0 = np.full(3 + n_stages, z_init, dtype=float)
    y0[0], y0[1], y0[2] = d0_0, d1_0, d2_0
    sol = solve_ivp(rhs, (0.0, t_end_val), y0, method="Radau", t_eval=t_grid, rtol=1e-10, atol=1e-12)
    d0, d1, d2 = sol.y[0], sol.y[1], sol.y[2]
    z = sol.y[3:] if n_stages > 0 else np.empty((0, len(sol.t)))
    z_last = z[-1] if n_stages > 0 else d1
    out_dict: Dict[str, np.ndarray] = {
        "t": sol.t,
        "D0": d0,
        "D1": d1,
        "D2": d2,
        "z": z,
        "z_last": z_last,
        "peak_D1": float(np.max(d1)),
        "peak_zN": float(np.max(z_last)),
        "t1": t1_val,
        "t2": t2_val,
    }
    if not is_washout:
        u_arr = u0 * np.exp(-k_el * sol.t)
        denom = 1.0 + 2.0 * u_arr + alpha * (u_arr ** 2)
        out_dict["F0_ss"] = 1.0 / denom
        out_dict["F1_ss"] = (1.0 + 2.0 * u_arr) / denom
        out_dict["D1_ss"] = (2.0 * u_arr) / denom
        idx_t2 = int(np.argmin(np.abs(sol.t - t2_val)))
        out_dict["zN_at_t2"] = float(z_last[idx_t2])
    return out_dict
