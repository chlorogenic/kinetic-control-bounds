"""
Unit Tests for Direction 1 x Direction 2 Kinetic-Monotone Bridge & BRAF Falsification
=====================================================================================
Verifies every analytical law, non-autonomous ODE invariant, Φ-invariance property, and
BRAF dimer-disruptor / paradox-breaker falsification criterion proved in `KineticMonotoneBridge.lean`.
"""

from __future__ import annotations

import pathlib
import sys
import unittest

import numpy as np

SRC_DIR = pathlib.Path(__file__).resolve().parent.parent / "src"
sys.path.insert(0, str(SRC_DIR))

from kinetic_bridge_core import (
    PHI_TRANSFORMS,
    UnifiedRAFParams,
    finite_r_taper_ceiling,
    infer_latch_r_from_peak_time,
    latch_barrier,
    qe_pk_peak,
    solve_cooperative_dimer_ode,
    solve_cooperative_dimer_pk_decay,
    solve_rebinding_latch_exp_pk,
    solve_rebinding_latch_ode,
    solve_unified_raf_equilibrium,
    solve_unified_raf_washout_ode,
    static_dimer_peak,
    washout_peak,
    washout_peak_time,
)
from audit_real_washout_timeseries import compute_quantitative_audits, load_published_cohorts


class TestKineticMonotoneBridge(unittest.TestCase):
    def test_K1_symmetric_dimer_binomial_invariance_and_universal_peak(self) -> None:
        """Theorem K1a-K1b: arbitrary PK curves c(t) preserve binomial manifold and peak === 0.5."""
        pk_schedules = [
            lambda t: 0.0,
            lambda t: 50.0 * np.exp(-0.5 * t),
            lambda t: 50.0 * np.exp(-5.0 * t),
            lambda t: 30.0 * np.exp(-0.3 * t) * (1.0 + 0.5 * np.sin(2.0 * t) ** 2),
        ]
        for c_fn in pk_schedules:
            res = solve_cooperative_dimer_ode(
                k_on1=2.0,
                k_off1=1.5,
                rho_on=1.0,
                rho_off=1.0,
                c_fn=c_fn,
                y0=(0.0, 0.0, 1.0),
                t_end=35.0,
                n_pts=2000,
            )
            self.assertTrue(np.allclose(res["D0"] + res["D1"] + res["D2"], 1.0, atol=1e-7))
            p_est = np.sqrt(np.clip(res["D2"], 0.0, 1.0))
            self.assertTrue(np.allclose(res["D1"], 2.0 * p_est * (1.0 - p_est), atol=1e-5))
            self.assertLess(abs(res["peak_D1"] - 0.5), 1e-3)
            for phi in PHI_TRANSFORMS.values():
                self.assertLess(abs(float(np.max(phi(res["D1"]))) - float(phi(0.5))), 1e-2)

    def test_K2_cooperative_dimer_dichotomy_and_scale_invariance(self) -> None:
        """Theorem K2a-K2c: exact P_wash(2/alpha) vs P_ss(alpha) sign dichotomy & lambda-invariance."""
        for alpha in [0.02, 0.1, 0.25, 0.5, 0.9]:
            self.assertGreater(washout_peak(2.0 / alpha), static_dimer_peak(alpha))
            for phi in PHI_TRANSFORMS.values():
                self.assertGreater(float(phi(washout_peak(2.0 / alpha))), float(phi(static_dimer_peak(alpha))))
        self.assertAlmostEqual(washout_peak(2.0), 0.5, places=12)
        self.assertAlmostEqual(static_dimer_peak(1.0), 0.5, places=12)
        for alpha in [1.1, 2.0, 4.0, 10.0, 50.0]:
            self.assertLess(washout_peak(2.0 / alpha), static_dimer_peak(alpha))
            for phi in PHI_TRANSFORMS.values():
                self.assertLess(float(phi(washout_peak(2.0 / alpha))), float(phi(static_dimer_peak(alpha))))

        # Absolute k_off time-rescaling invariance (Theorem K2c)
        p1 = solve_cooperative_dimer_ode(1.0, 0.5, rho_off=4.0, c_fn=lambda t: 0.0, t_end=20.0, n_pts=1500)["peak_D1"]
        p2 = solve_cooperative_dimer_ode(1.0, 5.0, rho_off=4.0, c_fn=lambda t: 0.0, t_end=2.0, n_pts=1500)["peak_D1"]
        self.assertLess(abs(p1 - p2), 1e-4)
        self.assertLess(abs(p1 - washout_peak(8.0)), 1e-4)

        # Slow-PK limit stays bounded at P_ss(alpha) > 0 (never quenches to 0!)
        slow_res = solve_cooperative_dimer_pk_decay(k_off1=2.0, rho_off=4.0, k_el=0.02, u0=100.0)
        self.assertLess(abs(slow_res["peak_D1"] - static_dimer_peak(0.25)), 2e-2)

    def test_K3_latch_koff_monotonicity_rebinding_barrier_and_pk_taper_quenching(self) -> None:
        """Theorem K3a-K3c: strict k_off monotonicity, Lyapunov re-binding ceiling, and QE slow-PK quenching."""
        rs = [0.05, 0.2, 0.8, 1.0, 1.5, 5.0, 20.0]
        pks = [washout_peak(r) for r in rs]
        self.assertTrue(all(pks[i] < pks[i + 1] for i in range(len(pks) - 1)))
        for phi in PHI_TRANSFORMS.values():
            ypks = [float(phi(x)) for x in pks]
            self.assertTrue(all(ypks[i] < ypks[i + 1] for i in range(len(ypks) - 1)))

        # K3b: Universal non-autonomous Lyapunov barrier LA(t) <= g_r(LB(t)) <= P_wash(r) for arbitrary c(t) >= 0
        for r in [0.3, 1.0, 4.0]:
            for c_fn in [
                lambda t: 50.0 * np.exp(-0.5 * t),
                lambda t: 20.0 * (1.0 + np.cos(3.0 * t)) * np.exp(-0.2 * t),
            ]:
                sol = solve_rebinding_latch_ode(k_off=r, k_on=r, k_deact=1.0, c_fn=c_fn, t_end=35.0, n_pts=1500)
                bar = latch_barrier(r, sol["LB"])
                self.assertLess(float(np.max(sol["LA"] - bar)), 1e-5)
                self.assertLessEqual(sol["peak_LA"], washout_peak(r) + 1e-6)

        # K3c: Slow-PK quenching bound P_QE(gamma) < gamma / e, strict gamma-monotonicity, and LA <= T/(1+u)
        gammas = [0.02, 0.1, 0.5, 1.0, 3.0, 15.0]
        qe_vals = [qe_pk_peak(g) for g in gammas]
        self.assertTrue(all(qe_vals[i] < qe_vals[i + 1] for i in range(len(qe_vals) - 1)))
        for g, qv in zip(gammas, qe_vals):
            self.assertLess(qv, g / np.e)

        for gamma in [0.05, 0.5, 2.0]:
            sol = solve_rebinding_latch_exp_pk(k_off=3.0, k_on=3.0, k_deact=1.0, k_el=gamma, c0=100.0)
            self.assertLess(float(np.max(sol["LA"] - sol["T"] / (1.0 + sol["u"]))), 1e-6)
            self.assertLessEqual(sol["peak_LA"], min(washout_peak(3.0), qe_pk_peak(gamma, u0=100.0)) + 1e-5)

    def test_K4_braf_dimer_disruptor_no_paradox_and_reservoir_collapse(self) -> None:
        """Theorem K4a-K4b: PLX8394-like f >= (1+KA)/2 globally abolishes PA & washout spike for any g."""
        p_disrupt = UnifiedRAFParams(KA=2.912, f=2.0, g=1000.0)  # (1 + 2.912)/2 = 1.956 <= 2.0
        a0 = solve_unified_raf_equilibrium(0.0, p_disrupt)["active"]
        for x in [1e-4, 1e-2, 0.1, 1.0, 10.0, 100.0]:
            eq = solve_unified_raf_equilibrium(x, p_disrupt)
            self.assertLess(eq["active"], a0)
            self.assertLess(eq["D2"], (p_disrupt.Rtot ** 2) / (p_disrupt.f * p_disrupt.g * p_disrupt.Kdim))
            self.assertLess(2.0 * eq["D2"], p_disrupt.Rtot)

        p_plx = UnifiedRAFParams(f=50.0, g=50.0)
        res_type2 = solve_unified_raf_washout_ode(UnifiedRAFParams(f=0.05, g=1.0), x0=100.0, k_off=2.0)
        res_disrupt = solve_unified_raf_washout_ode(p_plx, x0=100.0, k_off=2.0)
        res_craf_escape = solve_unified_raf_washout_ode(UnifiedRAFParams(f=0.6, g=50.0), x0=100.0, k_off=2.0)

        # Exact K4b upper bound on 2*D2/Rtot = 2*Rtot/(f*g*Kdim) = 3.2e-4
        k4b_bound = (2.0 * p_plx.Rtot) / (p_plx.f * p_plx.g * p_plx.Kdim)
        self.assertGreater(res_type2["init_D2_frac"], 0.70)
        self.assertGreater(res_type2["peak_norm"], 5.0)
        self.assertLess(res_disrupt["init_D2_frac"], k4b_bound)
        self.assertLessEqual(res_disrupt["peak_norm"], 1.01)
        # CRAF homodimer fails dimer breaking (f=0.6 < 1.956) => rebound returns!
        self.assertGreater(res_craf_escape["peak_norm"], 2.0)

    def test_K4c_phi_invariance_of_peak_and_crossover_vs_fold_change_compression(self) -> None:
        """Theorem K4c: c* and c_cross are 100% Φ-invariant while fold-change is distorted."""
        p_ind = UnifiedRAFParams(KA=2.912, f=0.05, g=10.0)
        xs = np.geomspace(1e-3, 1e3, 400)
        a0 = solve_unified_raf_equilibrium(0.0, p_ind)["active"]
        A = np.array([solve_unified_raf_equilibrium(float(x), p_ind)["active"] for x in xs])

        idx_star_base = int(np.argmax(A))
        cross_base = int(np.where(A[idx_star_base:] < a0)[0][0] + idx_star_base)
        fc_base = float(A[idx_star_base] / a0)

        for name, phi in PHI_TRANSFORMS.items():
            Y = phi(A)
            y0 = float(phi(a0))
            idx_star = int(np.argmax(Y))
            cross_idx = int(np.where(Y[idx_star:] < y0)[0][0] + idx_star)
            self.assertEqual(idx_star, idx_star_base, msg=f"Peak shifted under {name}")
            self.assertEqual(cross_idx, cross_base, msg=f"Crossover shifted under {name}")
            if name == "mm_saturation":
                self.assertLess(float(Y[idx_star] / y0), fc_base)

    def test_K3d_washout_peak_time_bracket_anticorrelation_and_phi_free_inversion(self) -> None:
        """Theorem K3d: exact 2/(k_off+k_deact) < t* < 1/sqrt(k_off*k_deact), height-timing
        anticorrelation in k_off, cooperative dimer horizontal scaling, and Φ-free r inversion."""
        k_deact = 0.5
        k_offs = [0.05, 0.2, 0.49, 0.51, 1.5, 5.0, 20.0]
        t_stars = [washout_peak_time(ko, k_deact) for ko in k_offs]
        peaks = [washout_peak(ko / k_deact) for ko in k_offs]

        # Strict height-timing anticorrelation across all Φ
        self.assertTrue(all(t_stars[i] > t_stars[i + 1] for i in range(len(t_stars) - 1)))
        self.assertTrue(all(peaks[i] < peaks[i + 1] for i in range(len(peaks) - 1)))
        for phi in PHI_TRANSFORMS.values():
            yp = [float(phi(p)) for p in peaks]
            self.assertTrue(all(yp[i] < yp[i + 1] for i in range(len(yp) - 1)))

        # Exact harmonic-geometric reciprocal logarithmic-mean bracket & round-trip inversion
        for ko, ts in zip(k_offs, t_stars):
            self.assertGreater(ts, 2.0 / (ko + k_deact))
            self.assertLess(ts, 1.0 / np.sqrt(ko * k_deact))
            r_inv = infer_latch_r_from_peak_time(ts, k_deact)
            self.assertAlmostEqual(r_inv, ko / k_deact, places=7)

        # Contrast with cooperative dimer lambda scaling: t* -> t*/lambda at flat peak height
        lam = 4.0
        self.assertAlmostEqual(
            washout_peak_time(lam * 4.0, lam * 1.0),
            washout_peak_time(4.0, 1.0) / lam,
            places=12,
        )
        self.assertAlmostEqual(washout_peak((lam * 4.0) / (lam * 1.0)), washout_peak(4.0), places=12)

    def test_K3e_finite_r_universal_slow_taper_quenching_and_fixed_Kd_coscaling(self) -> None:
        """Theorem K3e: exact finite-r bound LA(t) <= gamma/(1+gamma/max(1,r)) < gamma for u0 >= 1/gamma,
        and fixed-Kd (k_off, k_on) co-scaling under decaying PK (dimer drops to P_ss, latch saturates at P_QE)."""
        # Exact finite-r quenching without any quasi-equilibrium approximation
        for r in [0.1, 0.5, 1.0, 4.0, 20.0]:
            for gamma in [0.05, 0.2, 1.0, 3.0]:
                u0 = max(20.0, 2.0 / gamma)
                sol = solve_rebinding_latch_exp_pk(k_off=r, k_on=r, k_deact=1.0, k_el=gamma, c0=u0)
                ceil = finite_r_taper_ceiling(r, gamma)
                self.assertLess(ceil, gamma)
                self.assertLessEqual(sol["peak_LA"], ceil + 1e-5)
                self.assertLessEqual(sol["peak_LA"], washout_peak(r) + 1e-5)

        # Fixed-Kd co-scaling contrast: scaling (k_off, k_on) up together at fixed Kd does NOT
        # automatically amplify declining-PK peaks:
        # (i) negatively cooperative dimer (alpha=0.25) DROPS from P_wash(8) toward P_ss(0.25)
        alpha = 0.25
        p_slow = solve_cooperative_dimer_pk_decay(k_off1=0.02, rho_off=1.0 / alpha, k_el=1.0, u0=100.0)["peak_D1"]
        p_fast = solve_cooperative_dimer_pk_decay(k_off1=50.0, rho_off=1.0 / alpha, k_el=1.0, u0=100.0)["peak_D1"]
        self.assertGreater(p_slow, p_fast + 0.05)
        self.assertLess(abs(p_slow - washout_peak(2.0 / alpha)), 1e-2)
        self.assertLess(abs(p_fast - static_dimer_peak(alpha)), 1e-2)

        # (ii) nonequilibrium latch saturates at finite-u0 rapid-equilibrium ceiling (1+1/u0)^(1/gamma)*P_QE(gamma)
        gamma = 0.5
        u0 = 100.0
        sol_fast_latch = solve_rebinding_latch_exp_pk(k_off=100.0, k_on=100.0, k_deact=1.0, k_el=gamma, c0=u0)
        self.assertLess(abs(sol_fast_latch["peak_LA"] - qe_pk_peak(gamma, u0=u0)), 1e-2)

    def test_real_4cohort_washout_audit_invariants(self) -> None:
        """Verify strictly honest theorem-by-theorem empirical audit schema, provenance, and verdicts."""
        rows = load_published_cohorts()
        self.assertEqual(len(rows), 4)
        datasets = {r["dataset_id"] for r in rows}
        self.assertEqual(
            datasets,
            {
                "Dataset1_SKMEL2_9RAFi",
                "Dataset2_PLX8394_Interface",
                "Dataset3_ELV3111_vs_Napo",
                "Dataset4_JAK2_Withdrawal",
            },
        )
        verdicts = {r["dataset_id"]: r["audit_verdict"] for r in rows}
        self.assertEqual(verdicts["Dataset1_SKMEL2_9RAFi"], "FALSIFIES_K1_AND_SHOWS_K4c")
        self.assertEqual(verdicts["Dataset2_PLX8394_Interface"], "QUALITATIVE_SUPPORT_THRESHOLD_UNDECIDED")
        self.assertEqual(verdicts["Dataset3_ELV3111_vs_Napo"], "UNDECIDED_CLASS_COMPARISON_OPEN_TAPER_PREDICTION")
        self.assertEqual(verdicts["Dataset4_JAK2_Withdrawal"], "FALSIFIES_K1_BREAKS_K3d_PREMISE_K3c_UNDECIDED")

        for r in rows:
            self.assertTrue(r["source_ref"])
            self.assertTrue(r["experimental_design_caveat"])
            self.assertIn(
                r["provenance_type"],
                {
                    "author_reported_exact",
                    "author_reported_exact_and_ordinal",
                    "ordinal_phi_invariant",
                    "raw_oa_table_and_exact",
                },
            )

        audit = compute_quantitative_audits()
        # Dataset 1 (SK-MEL-2 9-RAFi same-assay raw OA table): distinct peaks falsify K1, GDC compresses >4x, 3/9 inversions
        self.assertLess(audit["min_fc_pMEK"], 1.3)
        self.assertGreater(audit["max_fc_pMEK"], 11.0)
        self.assertGreater(audit["gdc_compression"], 4.0)
        self.assertEqual(audit["n_static_inversions"], 3)
        # Fixed-Kd cooperative dimer downward shift verified
        self.assertGreater(audit["dimer_pk_slow_lam"], audit["dimer_pk_fast_lam"] + 0.05)


if __name__ == "__main__":
    unittest.main()
