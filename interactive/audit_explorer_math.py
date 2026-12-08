#!/usr/bin/env python3
"""
Automated exactness audit for `interactive/prl1_prl2_parameter_explorer.html`.

Executes the actual inline JavaScript inside Node.js and cross-checks EVERY closed-form
function against `prl2_kinetic_bridge/src/kinetic_bridge_core.py` and the exact PRL #1
formulas from `lean/OpenSystemKineticHorizon.lean` to < 1e-12.
"""

from __future__ import annotations

import json
import math
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HTML_PATH = ROOT / "interactive" / "prl1_prl2_parameter_explorer.html"
sys.path.insert(0, str(ROOT / "prl2_kinetic_bridge" / "src"))

from kinetic_bridge_core import (  # noqa: E402
    finite_r_taper_ceiling,
    qe_pk_peak,
    static_dimer_peak,
    washout_peak,
    washout_peak_time,
)


def main() -> int:
    assert shutil.which("node"), "node is required to audit interactive HTML JS"
    html = HTML_PATH.read_text(encoding="utf-8")
    scripts = re.findall(r"<script>(.*?)</script>", html, re.S)
    assert len(scripts) == 1, f"Expected 1 inline script block, found {len(scripts)}"
    js_body = re.sub(r"\n\s*renderPRL1\(\);\s*$", "\n", scripts[0])

    harness = f"""
const els = {{}};
const mk = id => ({{
  id, value: "0", textContent: "", innerHTML: "", style: {{}}, children: [],
  classList: {{ toggle() {{}} }}, setAttribute() {{}}, appendChild(c) {{ this.children.push(c); }}
}});
global.document = {{
  getElementById: id => els[id] || (els[id] = mk(id)),
  createElementNS: (_ns, tag) => mk(tag)
}};
els["p1-u1"] = mk("p1-u1"); els["p1-u1"].value = "0.60";
els["p1-u2"] = mk("p1-u2"); els["p1-u2"].value = "0.60";
els["p1-hs"] = mk("p1-hs"); els["p1-hs"].value = "0.20";
els["p1-da"] = mk("p1-da"); els["p1-da"].value = "2.114";
els["p1-po"] = mk("p1-po"); els["p1-po"].value = "1.00";
els["p2-alpha"] = mk("p2-alpha"); els["p2-alpha"].value = "-0.602";
els["p2-phi"] = mk("p2-phi"); els["p2-phi"].value = "0";
els["p2-r"] = mk("p2-r"); els["p2-r"].value = "0.301";
els["p2-nu"] = mk("p2-nu"); els["p2-nu"].value = "-1.0";

{js_body}

// Smoke test both interactive tabs
setTab("prl1");
setTab("prl2");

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
  }}))
}};
console.log(JSON.stringify(out));
"""
    proc = subprocess.run(["node", "-e", harness], capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"Node.js audit failed:\n{proc.stderr}\n{proc.stdout}")
    data = json.loads(proc.stdout)

    # 1. Verify PRL #1 phase band inequalities and exact formulas
    for item in data["prl1_band"]:
        u1, u2, hs, r = item["u1"], item["u2"], item["hs"], item["res"]
        assert abs(r["uAdd"] - max(0.0, u1 + u2 - 1.0)) < 1e-14
        assert abs(r["uBliss"] - u1 * u2) < 1e-14
        assert abs(r["uRes"] - 1.0 / (1.0 / u1 + 1.0 / u2 - 1.0)) < 1e-14
        assert r["uAdd"] <= r["uBliss"] <= r["uRes"] <= r["uFloor"] <= r["uMin"] + 1e-14

    for item in data["prl1_da"]:
        assert abs(item["val"] - item["po"] / (1.0 + item["da"])) < 1e-14

    # 2. Verify PRL #2 cooperative dimer dichotomy (K1-K2)
    max_err = 0.0
    for item in data["prl2_dimer"]:
        a = item["alpha"]
        err_ss = abs(item["pss"] - static_dimer_peak(a))
        err_w = abs(item["pwash"] - washout_peak(2.0 / a))
        max_err = max(max_err, err_ss, err_w)
        assert err_ss < 1e-12 and err_w < 1e-12
        if a < 0.99:
            assert item["pwash"] > item["pss"]
        elif a > 1.01:
            assert item["pwash"] < item["pss"]
        else:
            assert abs(item["pss"] - 0.5) < 1e-8 and abs(item["pwash"] - 0.5) < 1e-8

    # 3. Verify PRL #2 latch K3b-K3e bounds & peak-time bracket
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
        assert item["qe"] < nu / math.e
        assert item["k3e"] < nu
        if abs(r - 1.0) > 1e-6:
            assert 2.0 / (r + 1.0) < item["tstar"] < 1.0 / math.sqrt(r)

    print(f"[PASS] PRL #1 & PRL #2 interactive HTML explorer verified via Node.js (max err = {max_err:.2e}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
