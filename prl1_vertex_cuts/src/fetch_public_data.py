#!/usr/bin/env python3
"""
One-Click Public Open-Access Data Fetcher for `universal_theory/`
==================================================================
Downloads every primary public dataset required to reproduce ALL five active scripts
from a fresh clone of the repository:
  1. universal_theory/src/kras_kinetic_horizon_audit.py
  2. universal_theory/src/btk_tpd_extrapolation_audit.py
  3. universal_theory/src/layer1_layer2_pullback_audit.py
  4. universal_theory/src/multiclass_breadth_audit.py
  5. universal_theory/src/generate_manuscript_figures.py

All 23 files are fetched directly from official Open-Access publisher/repository endpoints
(Springer Nature ESM CDN & Europe PMC REST API `supplementaryFiles`) with zero bundled
third-party redistribution in git history. PDF tables (`pnas.2120512119.sapp.pdf`,
`MOESM1.pdf`) are converted to plain text using `pdftotext -layout` (poppler-utils).

Usage:
  python3 universal_theory/src/fetch_public_data.py           # skip existing files
  python3 universal_theory/src/fetch_public_data.py --force   # re-download all files
"""

from __future__ import annotations

import argparse
import io
import shutil
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
DATA_KRAS = REPO / "universal_theory" / "data" / "kras_horizon"
DATA_BTK = REPO / "universal_theory" / "data" / "btk_tpd_horizon"
DATA_MULTI = REPO / "universal_theory" / "data" / "multiclass_breadth"

# Direct files: (dest_path, official_public_OA_url, citation_note)
DIRECT_MANIFEST: list[tuple[Path, str, str]] = [
    # 1. Kim et al., Nature 619, 160 (2023), doi:10.1038/s41586-023-06123-3
    (
        DATA_KRAS / "kim2023" / "MOESM7.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-023-06123-3/MediaObjects/41586_2023_6123_MOESM7_ESM.xlsx",
        "Kim 2023 Fig. 3c (G4/G5 hyper-exchange double mutants)",
    ),
    (
        DATA_KRAS / "kim2023" / "MOESM8.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-023-06123-3/MediaObjects/41586_2023_6123_MOESM8_ESM.xlsx",
        "Kim 2023 Figs. 4a-c (39 cancer lines, 24 alleles, live-cell inactivation rates)",
    ),
    (
        DATA_KRAS / "kim2023" / "MOESM10.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-023-06123-3/MediaObjects/41586_2023_6123_MOESM10_ESM.xlsx",
        "Kim 2023 ED Fig. 2f (+A59G causal k_- knockout at 2h)",
    ),
    (
        DATA_KRAS / "kim2023" / "MOESM12.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-023-06123-3/MediaObjects/41586_2023_6123_MOESM12_ESM.xlsx",
        "Kim 2023 ED Figs. 4c, 4d (OFF vs ON DMS hyper-exchange sites)",
    ),
    (
        DATA_KRAS / "kim2023" / "MOESM15.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-023-06123-3/MediaObjects/41586_2023_6123_MOESM15_ESM.xlsx",
        "Kim 2023 ED Figs. 9e (0% FBS k_+ knockout), 9i (72h +A59G viability)",
    ),
    # 2. Cuevas-Navarro et al. (Lito Lab), Nature 637, 224 (2025), doi:10.1038/s41586-024-08283-2
    (
        DATA_KRAS / "lito2024" / "MOESM7.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-024-08283-2/MediaObjects/41586_2024_8283_MOESM7_ESM.xlsx",
        "Cuevas-Navarro 2025 Fig. 5d (RMC-7977 G12D vs G12D/A59G)",
    ),
    (
        DATA_KRAS / "lito2024" / "MOESM10.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-024-08283-2/MediaObjects/41586_2024_8283_MOESM10_ESM.xlsx",
        "Cuevas-Navarro 2025 ED Fig. 3b (12-allele intrinsic & TCI hydrolysis curves)",
    ),
    # 3. Gebregiworgis et al., Nat. Commun. 12, 6274 (2021), doi:10.1038/s41467-021-26526-y
    (
        DATA_KRAS / "gebregiworgis2021" / "MOESM4_SourceData.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-021-26526-y/MediaObjects/41467_2021_26526_MOESM4_ESM.xlsx",
        "Gebregiworgis 2021 Figs. 1b, 2d (NMR SOS1 exchange & SHP2i Q61H decoupling)",
    ),
    # 4. W. Du et al., Nat. Commun. 17, doi:10.1038/s41467-026-75591-8 (2026)
    (
        DATA_BTK / "du2026" / "MOESM4.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-026-75591-8/MediaObjects/41467_2026_75591_MOESM4_ESM.xlsx",
        "Du 2026 Source Data (Figs. 2A, 3B, 4B, 5B: BET, 51-kinome, BTK Ramos/THP-1, 20 WEE1)",
    ),
    (
        DATA_BTK / "du2026" / "MOESM1.pdf",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-026-75591-8/MediaObjects/41467_2026_75591_MOESM1_ESM.pdf",
        "Du 2026 Supplementary Information PDF (Supp. Table 2: kinase K_D, t_1/2, copy number)",
    ),
    # 5. V. A. Spiteri et al., Nat. Chem. Biol. 22, 1666 (2026), doi:10.1038/s41589-026-02224-y
    (
        DATA_MULTI / "spiteri2026" / "MOESM8_Fig1.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41589-026-02224-y/MediaObjects/41589_2026_2224_MOESM8_ESM.xlsx",
        "Spiteri 2026 Fig. 1f-g (Cpd 1 SMARCA4-HiBiT 4-genotype 2-sink dose-response & kinetics)",
    ),
    (
        DATA_MULTI / "spiteri2026" / "MOESM13_Fig4.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41589-026-02224-y/MediaObjects/41589_2026_2224_MOESM13_ESM.xlsx",
        "Spiteri 2026 Fig. 4f-g (Cpd 2 ligase-switch SMARCA4-HiBiT 4-genotype 2-sink & kinetics)",
    ),
    (
        DATA_MULTI / "spiteri2026" / "MOESM14_Fig5.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41589-026-02224-y/MediaObjects/41589_2026_2224_MOESM14_ESM.xlsx",
        "Spiteri 2026 Fig. 5b (DCAF16 L59W gain-of-function E3 mutant on SMARCA4-HiBiT)",
    ),
    (
        DATA_MULTI / "spiteri2026" / "MOESM18_EDFig2.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41589-026-02224-y/MediaObjects/41589_2026_2224_MOESM18_ESM.xlsx",
        "Spiteri 2026 ED Fig. 2d (SMARCA4 NanoBRET ubiquitination across 4 E3 genotypes)",
    ),
    # 6. S. J. Hughes et al., Nat. Commun. 16, 8516 (2025), doi:10.1038/s41467-025-63594-w
    (
        DATA_MULTI / "hughes2025" / "MOESM8_SourceData.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-025-63594-w/MediaObjects/41467_2025_63594_MOESM8_ESM.xlsx",
        "Hughes 2025 Figs. 2c, 3a, 3d (BRD9-HiBiT AMPTX-1 covalent DCAF16 glue kinetics, Hook, KO)",
    ),
    # 7. M. S. Asem et al., Nat. Commun. 17, 6111 (2026), doi:10.1038/s41467-026-72635-x
    (
        DATA_MULTI / "p300_cbp2026" / "MOESM6_SourceData.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-026-72635-x/MediaObjects/41467_2026_72635_MOESM6_ESM.xlsx",
        "Asem 2026 Figs. 2a, 2d, 2e, 3e & Supp. Fig. 2c-d (p300/CBP HiBiT Hook, H3K27Ac, K1637R)",
    ),
    # 8. D. Nayak et al., Nat. Commun. 15, 2743 (2024), doi:10.1038/s41467-024-46922-4
    (
        DATA_MULTI / "bclxl2024" / "MOESM4_SourceData.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-024-46922-4/MediaObjects/41467_2024_46922_MOESM4_ESM.xlsx",
        "Nayak 2024 Figs. 4a-d (HiBiT-BCL-xL & HiBiT-BCL-2 WH244/753b dose-response & 0-8h kinetics)",
    ),
    # 9. K. Rhee et al., Nature 659, 816 (2026), doi:10.1038/s41586-026-11088-0
    (
        DATA_MULTI / "gpcr_gtac2026" / "MOESM3_AT1R.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-026-11088-0/MediaObjects/41586_2026_11088_MOESM3_ESM.xlsx",
        "Rhee 2026 AT1R GTACs (surface depletion vs NFAT inhibition)",
    ),
    (
        DATA_MULTI / "gpcr_gtac2026" / "MOESM4_RXFP1.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-026-11088-0/MediaObjects/41586_2026_11088_MOESM4_ESM.xlsx",
        "Rhee 2026 RXFP1 GTACs (surface depletion vs cAMP inhibition decoupling)",
    ),
    (
        DATA_MULTI / "gpcr_gtac2026" / "MOESM5_CCR6.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-026-11088-0/MediaObjects/41586_2026_11088_MOESM5_ESM.xlsx",
        "Rhee 2026 CCR6 GTACs (surface depletion floors)",
    ),
    # 10. T. Mathieson et al., Nat. Commun. 9, 689 (2018), doi:10.1038/s41467-018-03106-1
    (
        DATA_MULTI / "mathieson2018" / "MOESM5_SuppData2.xlsx",
        "https://static-content.springer.com/esm/art%3A10.1038%2Fs41467-018-03106-1/MediaObjects/41467_2018_3106_MOESM5_ESM.xlsx",
        "Mathieson 2018 Supp. Data 2 (human primary-cell endogenous protein half-lives)",
    ),
]

# Europe PMC Open-Access supplementary ZIP archives: (dest_path, epmc_zip_url, member_suffix, citation_note)
EPMC_ZIP_MANIFEST: list[tuple[Path, str, str, str]] = [
    # 11. Kohsaka et al., Cancer Res. Commun. 5 (2025), PMC12488390
    (
        DATA_KRAS / "kohsaka2025" / "crc-25-0188_supplementary_table_s7_suppst7.xlsx",
        "https://www.ebi.ac.uk/europepmc/webservices/rest/PMC12488390/supplementaryFiles",
        "crc-25-0188_supplementary_table_s7_suppst7.xlsx",
        "Kohsaka 2025 Table S7 (119 KRAS variants, 12-dose 5-day BI-2865 MANO viability)",
    ),
    # 12. Feng et al., PNAS 119, e2120512119 (2022), PMC9170150
    (
        DATA_KRAS / "feng2022" / "pnas.2120512119.sapp.pdf",
        "https://www.ebi.ac.uk/europepmc/webservices/rest/PMC9170150/supplementaryFiles",
        "pnas.2120512119.sapp.pdf",
        "Feng 2022 SI Appendix PDF (Sotorasib & Adagrasib saturation mutagenesis Table S1)",
    ),
]

PDF_TO_TEXT: list[tuple[Path, Path, list[str]]] = [
    (
        DATA_KRAS / "feng2022" / "pnas.2120512119.sapp.pdf",
        DATA_KRAS / "feng2022" / "sapp.txt",
        ["-layout"],
    ),
    (
        DATA_BTK / "du2026" / "MOESM1.pdf",
        DATA_BTK / "du2026" / "MOESM1.txt",
        ["-layout"],
    ),
]


def _disp(p: Path) -> str:
    return str(p.relative_to(REPO)) if p.is_relative_to(REPO) else str(p)


def _validate_binary(dest: Path, data: bytes, url: str) -> None:
    if len(data) < 1000:
        raise RuntimeError(f"Suspiciously small download ({len(data)} bytes) from {url}")
    if dest.suffix.lower() == ".xlsx" and not data.startswith(b"PK\x03\x04"):
        raise RuntimeError(f"Expected XLSX ZIP header for {dest.name}, got {data[:32]!r} from {url}")
    if dest.suffix.lower() == ".pdf" and not data.startswith(b"%PDF-"):
        raise RuntimeError(f"Expected PDF header for {dest.name}, got {data[:32]!r} from {url}")


def _fetch_bytes(url: str, timeout: int = 120) -> bytes:
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "Mozilla/5.0 (compatible; druggable-target-formalization/1.0)"},
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def download_file(dest: Path, url: str, force: bool = False) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 1000 and not force:
        print(f"  [SKIP] {_disp(dest)} ({dest.stat().st_size:,} bytes)")
        return
    print(f"  [GET ] {_disp(dest)}")
    data = _fetch_bytes(url, timeout=180)
    _validate_binary(dest, data, url)
    dest.write_bytes(data)
    print(f"         -> {len(data):,} bytes")


def download_from_epmc_zip(dest: Path, zip_url: str, member_suffix: str, force: bool = False) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 1000 and not force:
        print(f"  [SKIP] {_disp(dest)} ({dest.stat().st_size:,} bytes)")
        return
    print(f"  [ZIP ] {_disp(dest)} (via Europe PMC OA API)")
    blob = _fetch_bytes(zip_url, timeout=180)
    with zipfile.ZipFile(io.BytesIO(blob)) as zf:
        hits = [n for n in zf.namelist() if n.endswith(member_suffix)]
        if not hits:
            raise RuntimeError(f"Member ending with '{member_suffix}' not found in {zip_url}")
        data = zf.read(hits[0])
    _validate_binary(dest, data, zip_url)
    dest.write_bytes(data)
    print(f"         -> {len(data):,} bytes (extracted {hits[0]})")


def convert_pdfs(force: bool = False) -> None:
    pdftotext = shutil.which("pdftotext")
    if not pdftotext:
        print("  [WARN] `pdftotext` (poppler-utils) not found on PATH; cannot extract PDF tables.", file=sys.stderr)
        sys.exit(1)
    for pdf_path, txt_path, extra_flags in PDF_TO_TEXT:
        if txt_path.exists() and txt_path.stat().st_size > 1000 and not force:
            print(f"  [SKIP] {_disp(txt_path)} ({txt_path.stat().st_size:,} bytes)")
            continue
        print(f"  [TXT ] {pdf_path.name} -> {_disp(txt_path)}")
        subprocess.run([pdftotext, *extra_flags, str(pdf_path), str(txt_path)], check=True)


def main() -> None:
    ap = argparse.ArgumentParser(description="Fetch all public OA datasets for universal_theory/")
    ap.add_argument("--force", action="store_true", help="Re-download and re-extract all files")
    args = ap.parse_args()

    total = len(DIRECT_MANIFEST) + len(EPMC_ZIP_MANIFEST)
    print(f"Fetching {total} public Open-Access files into universal_theory/data/ ...")
    for dest, url, _note in DIRECT_MANIFEST:
        download_file(dest, url, force=args.force)
    for dest, zip_url, member_suffix, _note in EPMC_ZIP_MANIFEST:
        download_from_epmc_zip(dest, zip_url, member_suffix, force=args.force)
    convert_pdfs(force=args.force)
    print("\nAll required public datasets are present and ready.")
    print("Run verification suite:")
    print("  python3 universal_theory/src/kras_kinetic_horizon_audit.py")
    print("  python3 universal_theory/src/btk_tpd_extrapolation_audit.py")
    print("  python3 universal_theory/src/layer1_layer2_pullback_audit.py")
    print("  python3 universal_theory/src/multiclass_breadth_audit.py")
    print("  python3 universal_theory/src/generate_manuscript_figures.py")


if __name__ == "__main__":
    main()
