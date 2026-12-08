"""Unit and randomized stress tests verifying Lean Theorems C1a–C4e numerically."""

from __future__ import annotations

import math
import pathlib
import sys
import unittest

import numpy as np

SRC_DIR = pathlib.Path(__file__).resolve().parent.parent / "src"
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from cascade_filtered_core import (
    PHI_TRANSFORMS,
    bateman_peak,
    bateman_peak_time,
    dimer_cascade_dwell_lower_bound,
    dimer_metzler_margin,
    explicit_slow_taper_threshold,
    filtered_washout_exact,
    finite_r_taper_ceiling,
    latch_triple_ceiling,
    solve_filtered_dimer_ode,
    solve_filtered_latch_ode,
    static_dimer_peak,
)


class TestCascadeFilteredBounds(unittest.TestCase):
    """Exhaustive numerical stress tests mirroring CascadeFilteredBounds.lean."""

    def test_C1a_arbitrary_protocol_and_washout_pjak2_monotonicity(self) -> None:
        """Verify C1a holds for arbitrary u(t), including u≡0 washout and non-monotone dosing."""
        from scipy.integrate import solve_ivp

        # 1. Instantaneous washout u ≡ 0 (no u0 >= 1/gamma saturation assumption)
        for k_off, k_deact, k_rates in [
            (2.0, 0.5, [0.4]),
            (0.6, 1.5, [0.3, 1.2, 2.5]),
        ]:
            res_w = solve_filtered_latch_ode(k_off, k_deact, float("inf"), k_rates, u0=0.0, n_pts=900)
            self.assertLessEqual(float(np.max(np.diff(res_w["S"]))), 1e-9)
            self.assertLessEqual(float(np.max(np.diff(res_w["ledger"]))), 1e-9)
            self.assertGreaterEqual(float(np.min(res_w["z_last"])), -1e-9)
            self.assertLessEqual(res_w["peak_zN"], min(k_rates) / k_deact + 1e-7)

        # 2. Non-monotone pulsatile drug protocol u(t) = 0.5 + 3 * sin^2(1.7 * t)
        k_off, k_deact, k_rates = 3.0, 0.7, [0.4, 1.1]
        t_eval = np.linspace(0.0, 25.0, 1200)

        def rhs(t: float, y: np.ndarray) -> np.ndarray:
            u = 0.5 + 3.0 * (math.sin(1.7 * t) ** 2)
            lb, la, z1, z2 = y
            return np.array([
                -k_off * lb + k_off * u * la,
                k_off * lb - (k_deact + k_off * u) * la,
                k_rates[0] * (la - z1),
                k_rates[1] * (z1 - z2),
            ])

        sol = solve_ivp(rhs, (0.0, 25.0), np.array([1.0, 0.0, 0.0, 0.0]), t_eval=t_eval, method="Radau", rtol=1e-10, atol=1e-12)
        s_tot = sol.y[0] + sol.y[1]
        ledger = s_tot / k_deact + sol.y[2] / k_rates[0] + sol.y[3] / k_rates[1]
        self.assertLessEqual(float(np.max(np.diff(s_tot))), 1e-9)
        self.assertLessEqual(float(np.max(np.diff(ledger))), 1e-9)
        self.assertGreaterEqual(float(np.min(sol.y[3])), -1e-9)
        self.assertLessEqual(float(np.max(sol.y[3])), min(k_rates) / k_deact + 1e-7)

    def test_C1_telescoping_ledger_pjak2_monotonicity_and_triple_ceiling(self) -> None:
        rng = np.random.default_rng(20261129)
        for trial in range(40):
            k_off = float(10.0 ** rng.uniform(-0.8, 1.2))
            k_deact = float(10.0 ** rng.uniform(-0.5, 0.5))
            k_el = float(10.0 ** rng.uniform(-1.6, 0.2))
            n_stages = int(rng.integers(1, 4))
            k_rates = [float(10.0 ** rng.uniform(-1.0, 1.0)) for _ in range(n_stages)]
            gamma = k_el / k_deact
            u0 = max(25.0, 2.0 / gamma)
            res = solve_filtered_latch_ode(k_off, k_deact, k_el, k_rates, u0=u0, n_pts=900)

            # 1. Upstream total pJAK2 S = LB + LA strictly nonincreasing
            self.assertLessEqual(float(np.max(np.diff(res["S"]))), 1e-9, f"S non-monotone on trial {trial}")
            # 2. Telescoping ledger W_N nonincreasing
            self.assertLessEqual(float(np.max(np.diff(res["ledger"]))), 1e-9, f"Ledger failed on trial {trial}")
            # 3. Nonnegativity and triple ceiling
            self.assertGreaterEqual(float(np.min(res["z_last"])), -1e-9)
            cap = latch_triple_ceiling(k_off, k_deact, k_el, k_rates)
            self.assertLessEqual(res["peak_zN"], cap + 1e-6, f"Triple ceiling exceeded on trial {trial}")
            self.assertLess(res["peak_zN"], gamma + 1e-6)
            for phi in PHI_TRANSFORMS.values():
                self.assertLess(
                    float(phi(np.array([res["peak_zN"]]))[0]),
                    float(phi(np.array([gamma]))[0]) + 1e-9,
                )

    def test_C2_K1b_and_alpha_ge1_survival_vs_K2b_converse_death(self) -> None:
        # Part 1: Independent symmetric dimer (alpha = 1) stays <= 1/2 across N = 1, 2, 3
        for n_stages in [1, 2, 3]:
            k_rates = [0.2 * (j + 1) for j in range(n_stages)]
            res_wash = solve_filtered_dimer_ode(1.0, 1.0, 1.0, float("inf"), k_rates)
            res_taper = solve_filtered_dimer_ode(1.0, 1.0, 1.0, 0.1, k_rates, u0=100.0)
            self.assertLessEqual(res_wash["peak_zN"], 0.5 + 1e-7)
            self.assertLessEqual(res_taper["peak_zN"], 0.5 + 1e-7)

        # Part 2: alpha >= 1 stays <= P_ss(alpha) under washout across N = 1, 2, 3
        for alpha in [1.0, 2.0, 4.0]:
            p_ss = static_dimer_peak(alpha)
            res = solve_filtered_dimer_ode(1.0, 1.0, 1.0 / alpha, float("inf"), [0.3, 1.5, 4.0])
            self.assertLessEqual(res["peak_zN"], p_ss + 1e-7)

        # Part 3: K2b converse STRICTLY DIES for EVERY alpha in (0, 1) when k_z < k_off1 * P_ss(alpha)
        for alpha in [0.1, 0.25, 0.5, 0.8]:
            k_off1 = 1.5
            p_ss = static_dimer_peak(alpha)
            k_z = 0.6 * k_off1 * p_ss  # strictly below k_off1 * P_ss(alpha)
            res = solve_filtered_dimer_ode(k_off1, 1.0, 1.0 / alpha, float("inf"), [k_z])
            # Unfiltered washout DOES beat static for alpha < 1:
            self.assertGreater(res["peak_D1"], p_ss)
            # Filtered washout obeys exact ledger z <= k_z / k_off1 < P_ss(alpha):
            self.assertLessEqual(res["peak_zN"], k_z / k_off1 + 1e-7)
            self.assertLess(res["peak_zN"], p_ss)
            for phi in PHI_TRANSFORMS.values():
                self.assertLess(
                    float(phi(np.array([res["peak_zN"]]))[0]),
                    float(phi(np.array([p_ss]))[0]),
                )

    def test_C3_exact_washout_symmetry_and_pairwise_bateman_lower_bound(self) -> None:
        rng = np.random.default_rng(777)
        t_grid = np.linspace(0.0, 40.0, 4000)
        for _ in range(30):
            # Sample 3 well-separated positive rates
            k1, k2, k3 = sorted([float(10.0 ** rng.uniform(-0.8, 0.9)) for _ in range(3)])
            if min(k2 - k1, k3 - k2) < 1e-3:
                k2 += 0.05
                k3 += 0.12
            # 1. Exact closed form matches stiff ODE + c ≡ 0 total pJAK2 (LB + LA) monotone down
            z_closed = filtered_washout_exact(k1, k2, k3, t_grid)
            res_ode = solve_filtered_latch_ode(k1, k2, float("inf"), [k3], u0=0.0, t_eval=t_grid)
            self.assertLess(float(np.max(np.abs(z_closed - res_ode["z_last"]))), 1e-7)
            self.assertLessEqual(float(np.max(np.diff(res_ode["S"]))), 1e-9)

            # 2. Exact pointwise k_off <-> k_z symmetry (even for known Phi = id!)
            z_swapped = filtered_washout_exact(k3, k2, k1, t_grid)
            self.assertLess(float(np.max(np.abs(z_closed - z_swapped))), 1e-11)

            # 3. Strict delay past all 3 pairwise Bateman peak times
            t_max = float(t_grid[int(np.argmax(z_closed))])
            b_max = max(
                bateman_peak_time(k1, k2),
                bateman_peak_time(k1, k3),
                bateman_peak_time(k2, k3),
            )
            self.assertGreater(t_max, b_max)

        # 4. Explicit K3d upper-bound failure when k_z is slow
        k_off, k_deact, k_z = 2.0, 0.5, 0.08
        t_long = np.linspace(0.0, 60.0, 6000)
        z_slow = filtered_washout_exact(k_off, k_deact, k_z, t_long)
        t_peak_z = float(t_long[int(np.argmax(z_slow))])
        k3d_upper = 1.0 / math.sqrt(k_off * k_deact)
        self.assertGreater(t_peak_z, 4.0 * k3d_upper)

    def test_C4_cumulative_metzler_lag_and_cascade_invariant_taper_separation(self) -> None:
        rng = np.random.default_rng(4242)
        for trial in range(40):
            k_off1 = float(10.0 ** rng.uniform(-0.4, 0.6))
            rho_on = float(10.0 ** rng.uniform(-0.4, 0.4))
            rho_off = float(10.0 ** rng.uniform(-0.4, 0.6))
            alpha = rho_on / rho_off
            m = float(rng.uniform(1.5, 3.0))
            n_stages = int(rng.integers(1, 4))
            k_rates = [float(10.0 ** rng.uniform(-1.0, 0.5)) for _ in range(n_stages)]
            k_el = float(10.0 ** rng.uniform(-2.6, -1.0))
            u0 = max(50.0, 3.0 * m / math.sqrt(alpha))

            res = solve_filtered_dimer_ode(k_off1, rho_on, rho_off, k_el, k_rates, u0=u0, m=m, n_pts=900)
            bounds = dimer_cascade_dwell_lower_bound(k_off1, rho_on, rho_off, k_el, k_rates, m=m)

            # Check exact cumulative Metzler lag 0 <= F_i^ss - F_i <= k_el / (2 lam_dim) on [0, t2]
            mask = res["t"] <= res["t2"] + 1e-9
            e0 = res["F0_ss"][mask] - res["D0"][mask]
            e1 = res["F1_ss"][mask] - (1.0 - res["D2"][mask])
            self.assertGreaterEqual(float(np.min(e0)), -1e-7, f"e0 < 0 on trial {trial}")
            self.assertGreaterEqual(float(np.min(e1)), -1e-7, f"e1 < 0 on trial {trial}")
            self.assertLessEqual(float(np.max(e0)), bounds["lag_bound"] + 1e-6, f"e0 lag bound failed on {trial}")
            self.assertLessEqual(float(np.max(e1)), bounds["lag_bound"] + 1e-6, f"e1 lag bound failed on {trial}")

            # Check N-stage dwell lower bound at t2
            if bounds["L_floor"] >= 0.0:
                self.assertGreaterEqual(
                    res["zN_at_t2"], bounds["lower_zN"] - 1e-6, f"N-stage lower bound failed on {trial}"
                )

    def test_C4b_explicit_threshold_separates_latch_and_dimer_for_all_phi(self) -> None:
        k_off1, rho_on, rho_off = 1.0, 1.0, 4.0  # alpha = 0.25, P_ss = 2/3
        k_off_latch, k_deact = 8.0, 1.0
        k_rates = [0.15, 0.25]  # slow 2-stage downstream cascade
        k_el_star = explicit_slow_taper_threshold(k_off1, rho_on, rho_off, k_deact, k_rates)
        self.assertGreater(k_el_star, 0.0)
        k_el = 0.5 * k_el_star
        alpha = rho_on / rho_off
        p_ss = static_dimer_peak(alpha)
        u0 = max(4.0 / math.sqrt(alpha), 2.0 * k_deact / k_el)

        res_latch = solve_filtered_latch_ode(k_off_latch, k_deact, k_el, k_rates, u0=u0)
        res_dimer = solve_filtered_dimer_ode(k_off1, rho_on, rho_off, k_el, k_rates, u0=u0, m=2.0)
        bounds = dimer_cascade_dwell_lower_bound(k_off1, rho_on, rho_off, k_el, k_rates, m=2.0)

        self.assertLess(res_latch["peak_zN"], p_ss / 2.0)
        self.assertGreater(bounds["lower_zN"], p_ss / 2.0)
        self.assertGreater(res_dimer["zN_at_t2"], p_ss / 2.0)
        for phi in PHI_TRANSFORMS.values():
            y_latch = float(phi(np.array([res_latch["peak_zN"]]))[0])
            y_mid = float(phi(np.array([p_ss / 2.0]))[0])
            y_dimer = float(phi(np.array([res_dimer["peak_zN"]]))[0])
            self.assertLess(y_latch, y_mid)
            self.assertLess(y_mid, y_dimer)

    def test_C2b_independent_dimer_dynamic_unpinning_and_fast_filter_excess(self) -> None:
        # 1. Independent dimer (alpha = 1): dynamic pinning max_t z == 1/2 DIES under slow filtering
        #    and produces distinct transient peak heights across k_off (so two peak heights no longer falsify K1b).
        k_z = 0.25
        peaks_by_koff = []
        for k_off in [0.8, 2.0, 5.0]:
            res = solve_filtered_dimer_ode(k_off, 1.0, 1.0, float("inf"), [k_z])
            self.assertLessEqual(res["peak_zN"], k_z / k_off + 1e-7)
            self.assertLess(res["peak_zN"], 0.5)
            peaks_by_koff.append(res["peak_zN"])
        self.assertGreater(peaks_by_koff[0] - peaks_by_koff[2], 0.12)

        # 2. Fast N-stage cascade STILL transmits alpha < 1 washout overshoot above P_ss(alpha)
        #    (so dynamic overshoot still cannot prove a latch on its own).
        for alpha in [0.1, 0.25, 0.5]:
            p_ss = static_dimer_peak(alpha)
            res_fast = solve_filtered_dimer_ode(1.0, 1.0, 1.0 / alpha, float("inf"), [40.0, 50.0])
            self.assertGreater(res_fast["peak_zN"], p_ss)
            for phi in PHI_TRANSFORMS.values():
                self.assertGreater(
                    float(phi(np.array([res_fast["peak_zN"]]))[0]),
                    float(phi(np.array([p_ss]))[0]),
                )

    def test_C4c_C4e_two_sided_convergence_and_combined_latch_dimer_separation(self) -> None:
        # Fix N = 2 slow stages FIRST, then let k_el -> 0: dimer peak pinches onto P_ss(alpha)
        # from BOTH below and above (even for alpha = 0.25 where washout overshoots P_ss!)
        # while every finite-r latch is quenched globally below eps (Theorem C4e).
        k_rates = [0.2, 0.3]
        eps = 0.02
        for alpha, rho_on, rho_off in [(0.25, 1.0, 4.0), (1.0, 1.0, 1.0), (4.0, 1.0, 0.25)]:
            p_ss = static_dimer_peak(alpha)
            u0 = max(60.0, 6.0 / math.sqrt(alpha))
            res_slow = solve_filtered_dimer_ode(1.0, rho_on, rho_off, 1.5e-3, k_rates, u0=u0, m=1.25, n_pts=1200)
            self.assertLess(abs(res_slow["peak_zN"] - p_ss), eps, f"alpha={alpha} did not converge to P_ss")
            # Latch at the same k_el is quenched globally below k_el / k_deact = 1.5e-3 < eps
            res_latch = solve_filtered_latch_ode(5.0, 1.0, 1.5e-3, k_rates, u0=max(u0, 2.0 / 1.5e-3), n_pts=900)
            self.assertLess(res_latch["peak_zN"], 1.5e-3)
            self.assertLess(res_latch["peak_zN"], eps)
            for phi in PHI_TRANSFORMS.values():
                y_l = float(phi(np.array([res_latch["peak_zN"]]))[0])
                y_e = float(phi(np.array([eps]))[0])
                y_d = float(phi(np.array([res_slow["peak_zN"]]))[0])
                self.assertLess(y_l, y_e)
                self.assertLess(y_e, y_d)

    def test_C4d_joint_scaling_kz_proportional_to_kel_quenches_dimer(self) -> None:
        # Quantifier-order sharpness: if k_z scales down faster than k_el, even the QE cooperative dimer
        # obeys z_1(t) <= (4 / sqrt(alpha)) * (k_z / k_el) -> 0 globally!
        from scipy.integrate import solve_ivp

        rng = np.random.default_rng(20261130)
        for _ in range(25):
            alpha = float(10.0 ** rng.uniform(-0.8, 0.8))
            k_el = float(10.0 ** rng.uniform(-2.2, -0.4))
            ratio = float(10.0 ** rng.uniform(-2.5, -1.0))  # k_z / k_el << 1
            k_z = ratio * k_el
            u0 = 10.0 / math.sqrt(alpha)
            t_end = (math.log(u0 * math.sqrt(alpha)) + 10.0) / k_el

            def rhs(t: float, y: np.ndarray) -> np.ndarray:
                u = u0 * math.exp(-k_el * t)
                d1_ss = (2.0 * u) / (1.0 + 2.0 * u + alpha * (u ** 2))
                return np.array([k_z * (d1_ss - y[0])])

            sol = solve_ivp(rhs, (0.0, t_end), np.array([0.0]), method="Radau", rtol=1e-10, atol=1e-12)
            peak_z = float(np.max(sol.y[0]))
            cap = (4.0 / math.sqrt(alpha)) * ratio
            self.assertGreaterEqual(float(np.min(sol.y[0])), -1e-10)
            self.assertLessEqual(peak_z, cap + 1e-7)
            delta = 0.1 * static_dimer_peak(alpha)
            if ratio < (math.sqrt(alpha) / 4.0) * delta:
                self.assertLess(peak_z, delta)


if __name__ == "__main__":
    unittest.main()
