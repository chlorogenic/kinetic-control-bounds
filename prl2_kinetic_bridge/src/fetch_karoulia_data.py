"""
Reproducible OA Fetcher for Karoulia 2016 / Mendiratta & Stites 2023 (eLife e82739) RAF Dataset
===============================================================================================
Downloads the public CC-BY / OpenBSD-licensed SK-MEL-2 (NRAS-Q61R) 9-RAF-inhibitor dual-readout
(pMEK/MEK and pERK/MEK) dose-response dataset and unified-model fit ensemble from:
  https://github.com/GMendiratta/RAF-PA (archived with eLife 2023;12:e82739 / PMC10627510)

Raw files are stored in gitignored `direction1_2_kinetic_bridge/data/`.
"""

from __future__ import annotations

import json
import pathlib
import urllib.request

BASE_URL = "https://raw.githubusercontent.com/GMendiratta/RAF-PA/main/Numerical_RAF_PA_Mechanisms"
DATA_DIR = pathlib.Path(__file__).resolve().parent.parent / "data" / "mendiratta_2023_raf_pa"

FILES = [
    "SKMEL2_Karoulia_2_9Dec21.gz",
    "Fit_Karoulia_UnifiedModel.ipynb",
    "OpenBSD_License.txt",
]


def fetch_all(force: bool = False) -> pathlib.Path:
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    for fname in FILES:
        dst = DATA_DIR / fname
        if dst.exists() and not force:
            print(f"[cached] {dst}")
            continue
        url = f"{BASE_URL}/{fname}"
        print(f"[download] {url} -> {dst}")
        urllib.request.urlretrieve(url, dst)
    # Extract the exact Karoulia 2016 raw blot intensities from Fit_Karoulia_UnifiedModel.ipynb
    nb_path = DATA_DIR / "Fit_Karoulia_UnifiedModel.ipynb"
    nb = json.loads(nb_path.read_text(encoding="utf-8"))
    extracted = None
    for cell in nb.get("cells", []):
        src = "".join(cell.get("source", []))
        if "drugnames=" in src and "rawinpdata=" in src:
            ns: dict = {}
            for line in src.splitlines():
                if line.startswith(("drugnames=", "drugvals=", "rawinpdata=")):
                    exec(line, {}, ns)
            if {"drugnames", "drugvals", "rawinpdata"} <= ns.keys():
                extracted = ns
                break
    if extracted is None:
        raise RuntimeError("Could not extract Karoulia 2016 rawinpdata from Fit_Karoulia_UnifiedModel.ipynb")
    out_json = DATA_DIR / "karoulia_2016_skmel2_extracted.json"
    out_json.write_text(json.dumps(extracted, indent=2), encoding="utf-8")
    print(f"[extracted] {out_json} ({len(extracted['drugnames'])} drugs x {len(extracted['drugvals'])} doses)")
    return DATA_DIR


if __name__ == "__main__":
    fetch_all()
