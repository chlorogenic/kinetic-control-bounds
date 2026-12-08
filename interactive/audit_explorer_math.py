#!/usr/bin/env python3
"""
Automated exactness audit for:
  1. `interactive/prl_trilogy_parameter_explorer.html` (PRL #1, PRL #2, and PRL #3)
  2. `interactive/trilogy_theorem_map.html` (all 7 interactive theorem groups)

Executes the actual inline JavaScript inside Node.js and cross-checks EVERY closed-form
function against `prl2_kinetic_bridge/src/kinetic_bridge_core.py`,
`prl3_cascade_bounds/src/cascade_filtered_core.py`, and exact PRL #1 formulas to < 1e-12,
plus checks browser PRL #3 implicit ODE peaks against SciPy Radau integration.
"""

from __future__ import annotations

import json
import math
import re
import shutil
import subprocess
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
EXPLORER_PATH = ROOT / "interactive" / "prl_trilogy_parameter_explorer.html"
MAP_PATH = ROOT / "interactive" / "trilogy_theorem_map.html"
sys.path.insert(0, str(ROOT / "prl2_kinetic_bridge" / "src"))
sys.path.insert(0, str(ROOT / "prl3_cascade_bounds" / "src"))

from kinetic_bridge_core import (  # noqa: E402
    finite_r_taper_ceiling,
    qe_pk_peak,
    static_dimer_peak,
    washout_peak,
    washout_peak_time,
)
from cascade_filtered_core import (  # noqa: E402
    dimer_cascade_dwell_lower_bound,
    explicit_slow_taper_threshold,
    filtered_washout_exact,
    latch_triple_ceiling,
    solve_filtered_dimer_ode,
    solve_filtered_latch_ode,
)


def audit_explorer() -> float:
    html = EXPLORER_PATH.read_text(encoding="utf-8")
    scripts = re.findall(r"<script>(.*?)</script>", html, re.S)
    assert len(scripts) == 1, f"Expected 1 inline script block in explorer, found {len(scripts)}"
    js_body = re.sub(
        r"\n\s*// Support direct tab hash[\s\S]*$",
        "\n",
        scripts[0],
    )

    harness = f"""
const els = {{}};
const mk = id => ({{
  id, value: "0", textContent: "", innerHTML: "", style: {{}}, children: [],
  classList: {{ toggle() {{}} }}, setAttribute() {{}}, appendChild(c) {{ this.children.push(c); }},
  addEventListener() {{}}
}});
global.document = {{
  getElementById: id => els[id] || (els[id] = mk(id)),
  createElementNS: (_ns, tag) => mk(tag),
  createElement: tag => mk(tag)
}};
const defaults = {{
  "p1-u1": "0.60", "p1-u2": "0.60", "p1-hs": "0.20", "p1-da": "2.114", "p1-po": "1.00",
  "p2-alpha": "-0.602", "p2-phi": "0", "p2-r": "0.301", "p2-nu": "-1.0",
  "p3-n": "2", "p3-kz": "-0.398", "p3-gamma": "-1.523", "p3-alpha": "-0.602", "p3-r": "0.301",
  "p3-phi": "identity", "p3-w-koff": "1.80", "p3-w-kd": "1.20", "p3-w-kz": "0.85"
}};
for (const [k, v] of Object.entries(defaults)) {{ els[k] = mk(k); els[k].value = v; }}

{js_body}

// Smoke test all three interactive tabs
setTab("prl1");
setTab("prl2");
setTab("prl3");

const out = {{
  prl1_band: [[0.6, 0.6, 0.2], [0.5, 0.5, 0.25], [0.3, 0.4, 0.0]].map(([u1, u2, hs]) => ({{
    u1, u2, hs, res: prl1TwoSink(u1, u2, hs)
  }})),
  prl1_da: [[0.92, 1.0], [130.0, 1.0], [5.0, 0.6]].map(([da, po]) => ({{
    da, po, val: prl1OffFloor(da, po)
  }})),
  prl2_dimer: [0.1, 0.25, 0.999999999, 1.0, 2.0, 4.0].map(a => ({{
    alpha: a, pss: prl2StaticDimerPeak(a), pwash: prl2WashoutPeak(2.0 / a)
  }})),
  prl2_latch: [[0.5, 0.05], [1.0, 0.1], [2.0, 0.2], [10.0, 1.5]].map(([r, nu]) => ({{
    r, nu,
    k3e: prl2FiniteRTaperCeiling(r, nu),
    qe: prl2QePkPeak(nu),
    inst: prl2WashoutPeak(r),
    tstar: prl2WashoutPeakTime(r, 1.0)
  }})),
  prl3_closed: [
    {{ kOff: 2.0, kDeact: 1.0, kEl: 0.03, kRates: [0.4, 0.4], kOff1: 2.0, rhoOn: 1.0, rhoOff: 4.0 }},
    {{ kOff: 0.5, kDeact: 1.0, kEl: 0.01, kRates: [0.3, 0.5, 0.8], kOff1: 1.5, rhoOn: 1.0, rhoOff: 1.0 }},
    {{ kOff: 5.0, kDeact: 1.0, kEl: 0.10, kRates: [0.25], kOff1: 2.0, rhoOn: 1.0, rhoOff: 0.5 }}
  ].map(cfg => ({{
    cfg,
    triple: prl3LatchTripleCeiling(cfg.kOff, cfg.kDeact, cfg.kEl, cfg.kRates),
    dwell: prl3DimerDwellLowerBound(cfg.kOff1, cfg.rhoOn, cfg.rhoOff, cfg.kEl, cfg.kRates),
    kelStar: prl3ExplicitThreshold(cfg.kOff1, cfg.rhoOn, cfg.rhoOff, cfg.kDeact, cfg.kRates)
  }})),
  prl3_washout: [0.2, 0.7, 1.1, 2.0, 3.5].map(t => ({{
    t,
    z1: prl3FilteredWashoutExact(1.80, 1.20, 0.85, t),
    z1_swap: prl3FilteredWashoutExact(0.85, 1.20, 1.80, t)
  }})),
  prl3_ode: {{
    dimer_c4e: prl3SimulateDimerPeak(0.25, 0.02, [0.4, 0.4], 2.0, 200.0),
    latch_c4e: prl3SimulateLatchPeak(2.0, 0.02, [0.4, 0.4], 1.0, 200.0),
    dimer_c4d: prl3SimulateDimerPeak(0.25, 1.0, [0.05], 2.0, 200.0)
  }}
}};
console.log(JSON.stringify(out));
"""
    proc = subprocess.run(["node", "-e", harness], capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"Node.js explorer audit failed:\n{proc.stderr}\n{proc.stdout}")
    data = json.loads(proc.stdout)

    # 1. PRL #1 phase band & Damkohler floor
    for item in data["prl1_band"]:
        u1, u2, hs, r = item["u1"], item["u2"], item["hs"], item["res"]
        assert abs(r["uAdd"] - max(0.0, u1 + u2 - 1.0)) < 1e-14
        assert abs(r["uBliss"] - u1 * u2) < 1e-14
        assert abs(r["uRes"] - 1.0 / (1.0 / u1 + 1.0 / u2 - 1.0)) < 1e-14
        assert r["uAdd"] <= r["uBliss"] <= r["uRes"] <= r["uFloor"] <= r["uMin"] + 1e-14
    for item in data["prl1_da"]:
        assert abs(item["val"] - item["po"] / (1.0 + item["da"])) < 1e-14

    # 2. PRL #2 cooperative dimer dichotomy & K3b–K3e
    max_err = 0.0
    for item in data["prl2_dimer"]:
        a = item["alpha"]
        err_ss = abs(item["pss"] - static_dimer_peak(a))
        err_w = abs(item["pwash"] - washout_peak(2.0 / a))
        max_err = max(max_err, err_ss, err_w)
        assert err_ss < 1e-12 and err_w < 1e-12
    for item in data["prl2_latch"]:
        r, nu = item["r"], item["nu"]
        errs = [
            abs(item["k3e"] - finite_r_taper_ceiling(r, nu)),
            abs(item["qe"] - qe_pk_peak(nu)),
            abs(item["inst"] - washout_peak(r)),
            abs(item["tstar"] - washout_peak_time(r, 1.0)),
        ]
        max_err = max(max_err, *errs)
        assert max(errs) < 1e-12

    # 3. PRL #3 exact closed-form bounds (C1, C3, C4, C4b)
    for item in data["prl3_closed"]:
        c = item["cfg"]
        ref_triple = latch_triple_ceiling(c["kOff"], c["kDeact"], c["kEl"], c["kRates"])
        ref_dwell = dimer_cascade_dwell_lower_bound(
            c["kOff1"], c["rhoOn"], c["rhoOff"], c["kEl"], c["kRates"]
        )
        ref_kel = explicit_slow_taper_threshold(
            c["kOff1"], c["rhoOn"], c["rhoOff"], c["kDeact"], c["kRates"]
        )
        errs = [
            abs(item["triple"] - ref_triple),
            abs(item["dwell"]["lowerZN"] - ref_dwell["lower_zN"]),
            abs(item["dwell"]["lagBound"] - ref_dwell["lag_bound"]),
            abs(item["kelStar"] - ref_kel),
        ]
        max_err = max(max_err, *errs)
        assert max(errs) < 1e-12, f"PRL #3 closed-form mismatch: {errs}"

    # 4. PRL #3 exact 3-pole washout & k_off <-> k_z symmetry (C3)
    ts = np.array([item["t"] for item in data["prl3_washout"]], dtype=float)
    ref_z1 = filtered_washout_exact(1.80, 1.20, 0.85, ts)
    for idx, item in enumerate(data["prl3_washout"]):
        err_z = abs(item["z1"] - float(ref_z1[idx]))
        err_swap = abs(item["z1"] - item["z1_swap"])
        max_err = max(max_err, err_z, err_swap)
        assert err_z < 1e-12 and err_swap < 1e-14

    # 5. PRL #3 browser implicit ODE vs SciPy Radau reference
    ref_dim = solve_filtered_dimer_ode(2.0, 1.0, 4.0, 0.02, [0.4, 0.4], u0=200.0)
    ref_lat = solve_filtered_latch_ode(2.0, 1.0, 0.02, [0.4, 0.4], u0=200.0)
    ref_c4d = solve_filtered_dimer_ode(2.0, 1.0, 4.0, 1.0, [0.05], u0=200.0)
    ode = data["prl3_ode"]
    assert abs(ode["dimer_c4e"] - float(np.max(ref_dim["z"][-1]))) < 5e-3
    assert abs(ode["latch_c4e"] - float(np.max(ref_lat["z"][-1]))) < 5e-3
    assert abs(ode["dimer_c4d"] - float(np.max(ref_c4d["z"][-1]))) < 5e-3
    assert ode["dimer_c4e"] > ode["latch_c4e"] * 10.0  # Strong C4e separation
    assert ode["dimer_c4d"] <= (4.0 / math.sqrt(0.25)) * (0.05 / 1.0) + 1e-3  # C4d bound
    return max_err


def audit_theorem_map() -> int:
    html = MAP_PATH.read_text(encoding="utf-8")
    scripts = re.findall(r"<script>(.*?)</script>", html, re.S)
    assert len(scripts) == 1, f"Expected 1 inline script block in theorem map, found {len(scripts)}"
    harness = f"""
const els = {{}};
const mk = id => ({{
  id, textContent: "", innerHTML: "", href: "", className: "", style: {{}}, children: [],
  setAttribute() {{}}, appendChild(c) {{ this.children.push(c); }}, addEventListener() {{}}
}});
global.document = {{
  getElementById: id => els[id] || (els[id] = mk(id)),
  createElementNS: (_ns, tag) => mk(tag),
  createElement: tag => mk(tag)
}};
{scripts[0]}
NODES.forEach(n => selectNode(n.id));
console.log(JSON.stringify({{ count: NODES.length, edges: EDGES.length }}));
"""
    proc = subprocess.run(["node", "-e", harness], capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"Node.js theorem map audit failed:\n{proc.stderr}\n{proc.stdout}")
    info = json.loads(proc.stdout)
    assert info["count"] == 7 and info["edges"] >= 6
    return info["count"]


def main() -> int:
    assert shutil.which("node"), "node is required to audit interactive HTML JS"
    max_err = audit_explorer()
    n_nodes = audit_theorem_map()
    print(
        f"[PASS] PRL #1/#2/#3 3-Tab Explorer (max closed-form err = {max_err:.2e}, ODE verified vs SciPy Radau) "
        f"& Trilogy Theorem Map ({n_nodes} nodes) verified via Node.js."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
