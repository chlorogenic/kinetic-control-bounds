"""
Public Python facade for `kinetic-control-bounds`.

Re-exports the exact analytical bounds and stiff ODE integrators from:
- `prl2_kinetic_bridge/src/kinetic_bridge_core.py` (instantaneous unknown-Phi bounds, K1-K4)
- `prl3_cascade_bounds/src/cascade_filtered_core.py` (N-stage linear cascade bounds, C1a-C4e)

Installable directly via:
    pip install "git+https://github.com/chlorogenic/kinetic-control-bounds.git"
"""

from __future__ import annotations

import importlib.util
from pathlib import Path
import sys
from typing import Any


def _load_submodule(module_name: str, rel_path: str) -> Any:
    root = Path(__file__).resolve().parent
    mod_path = root / rel_path
    if not mod_path.exists():
        raise ImportError(f"Expected core module not found: {mod_path}")
    spec = importlib.util.spec_from_file_location(module_name, str(mod_path))
    if spec is None or spec.loader is None:
        raise ImportError(f"Could not create module spec for {mod_path}")
    mod = importlib.util.module_from_spec(spec)
    sys.modules[module_name] = mod
    spec.loader.exec_module(mod)
    return mod


_bridge = _load_submodule("_kcb_kinetic_bridge_core", "prl2_kinetic_bridge/src/kinetic_bridge_core.py")
_cascade = _load_submodule("_kcb_cascade_filtered_core", "prl3_cascade_bounds/src/cascade_filtered_core.py")

# --- Core analytical bounds (Notes II & III) ---
PHI_TRANSFORMS = _cascade.PHI_TRANSFORMS
static_dimer_peak = _bridge.static_dimer_peak
washout_peak = _bridge.washout_peak
washout_peak_time = _bridge.washout_peak_time
infer_latch_r_from_peak_time = _bridge.infer_latch_r_from_peak_time
qe_pk_peak = _bridge.qe_pk_peak
finite_r_taper_ceiling = _bridge.finite_r_taper_ceiling
latch_barrier = _bridge.latch_barrier
bateman_peak = _cascade.bateman_peak
bateman_peak_time = _cascade.bateman_peak_time
latch_triple_ceiling = _cascade.latch_triple_ceiling
filtered_washout_exact = _cascade.filtered_washout_exact
dimer_metzler_margin = _cascade.dimer_metzler_margin
dimer_cascade_dwell_lower_bound = _cascade.dimer_cascade_dwell_lower_bound
explicit_slow_taper_threshold = _cascade.explicit_slow_taper_threshold

# --- Stiff ODE solvers under time-varying c(t) ---
UnifiedRAFParams = _bridge.UnifiedRAFParams
solve_cooperative_dimer_ode = _bridge.solve_cooperative_dimer_ode
solve_cooperative_dimer_pk_decay = _bridge.solve_cooperative_dimer_pk_decay
solve_rebinding_latch_ode = _bridge.solve_rebinding_latch_ode
solve_rebinding_latch_exp_pk = _bridge.solve_rebinding_latch_exp_pk
solve_unified_raf_equilibrium = _bridge.solve_unified_raf_equilibrium
solve_unified_raf_washout_ode = _bridge.solve_unified_raf_washout_ode
solve_filtered_dimer_ode = _cascade.solve_filtered_dimer_ode
solve_filtered_latch_ode = _cascade.solve_filtered_latch_ode

__all__ = [
    "PHI_TRANSFORMS",
    "UnifiedRAFParams",
    "bateman_peak",
    "bateman_peak_time",
    "dimer_cascade_dwell_lower_bound",
    "dimer_metzler_margin",
    "explicit_slow_taper_threshold",
    "filtered_washout_exact",
    "finite_r_taper_ceiling",
    "infer_latch_r_from_peak_time",
    "latch_barrier",
    "latch_triple_ceiling",
    "qe_pk_peak",
    "solve_cooperative_dimer_ode",
    "solve_cooperative_dimer_pk_decay",
    "solve_filtered_dimer_ode",
    "solve_filtered_latch_ode",
    "solve_rebinding_latch_exp_pk",
    "solve_rebinding_latch_ode",
    "solve_unified_raf_equilibrium",
    "solve_unified_raf_washout_ode",
    "static_dimer_peak",
    "washout_peak",
    "washout_peak_time",
]
