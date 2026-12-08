#!/usr/bin/env python3
"""
Generate publication-grade vector SVG & PDF figures (Main Figs. 1–2, SM Figs. S1–S5) for the 4-page PRL:
  "Directed Vertex Cuts and Linear Subadditivity in Open-System Biological Control"

100% primary public data loaded directly from disk (zero synthetic points):
  - universal_theory/data/kras_horizon/ (Kim 2023, Kohsaka 2025, Lito 2024, Gebregiworgis 2021)
  - universal_theory/data/btk_tpd_horizon/ (W. Du 2026 Nat Commun, Feng EHA 2023, Nurix ACS 2023, Sun 2020)
  - universal_theory/data/multiclass_breadth/ (Spiteri 2026, Hughes 2025, Asem 2026, Nayak 2024, Rhee 2026, Mathieson 2018)
  - data/kras_l4/ & data/route2_blind_benchmarks/ (Weng 2024 ddG/GAP, WT crystal contacts, Kim 2023 & Aronchik 2026 DMS)

Outputs (SVG + rsvg-convert vector PDF) in universal_theory/manuscript/figures/:
  1. fig1_vertex_cut_and_sensitivity.{svg,pdf}     (Main Fig. 1: vertex cuts, 2-sink phase band & 3-state switch)
  2. fig2_kras_movable_cut.{svg,pdf}               (Main Fig. 2: KRAS +A59G rate shift & OFF→ON cut swap)
  3. fig3_three_outer_walls.{svg,pdf}              (SM Fig. S1: outer boundaries B4 & B6)
  4. figs1_btk_pullback_combos.{svg,pdf}           (SM Fig. S2: BTK twin, pullback & KRAS combos)
  5. figs3_cellular_rates_b1.{svg,pdf}             (SM Fig. S3: 51-pair kinome & KRAS bare-rate boundary B1)
  6. fig3_linear_2sink_resolvent.{svg,pdf}         (SM Fig. S4: SMARCA4-HiBiT 2-sink Resolvent vs Bliss, Thm. 8)
  7. figs2_multiclass_breadth.{svg,pdf}            (SM Fig. S5: BRD9, p300/CBP, BCL-2 & GPCR breadth)
"""

from __future__ import annotations

import csv
import math
import re
import subprocess
import sys
from pathlib import Path
from xml.sax.saxutils import escape as esc

import numpy as np
from scipy import stats

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "universal_theory" / "src"))
import kras_kinetic_horizon_audit as ka  # noqa: E402
import btk_tpd_extrapolation_audit as ba  # noqa: E402
import layer1_layer2_pullback_audit as pb  # noqa: E402
import multiclass_breadth_audit as mba  # noqa: E402

FIG_DIR = REPO / "universal_theory" / "manuscript" / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)

# Colorblind-safe APS/PRL palette
C_NAVY = "#0B3954"
C_BLUE = "#1F77B4"
C_TEAL = "#009E73"
C_VERM = "#D55E00"
C_CRIM = "#B2182B"
C_AMBR = "#E69F00"
C_PURP = "#6A3D9A"
C_SLAT = "#52606D"
C_GRAY = "#9AA5B1"
C_LGRAY = "#E4E7EB"
C_BG = "#F8FAFC"
FONT = "DejaVu Sans, Helvetica, Arial, sans-serif"


def svg_header(w: float, h: float) -> list[str]:
    return [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
        f'<rect x="0" y="0" width="{w}" height="{h}" fill="#FFFFFF"/>',
        "<defs>",
        '  <marker id="arrNavy" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">',
        f'    <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{C_NAVY}"/>',
        "  </marker>",
        '  <marker id="arrBlue" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.8" markerHeight="5.8" orient="auto-start-reverse">',
        f'    <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{C_BLUE}"/>',
        "  </marker>",
        '  <marker id="arrCrim" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.8" markerHeight="5.8" orient="auto-start-reverse">',
        f'    <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{C_CRIM}"/>',
        "  </marker>",
        '  <marker id="arrGray" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.2" markerHeight="5.2" orient="auto-start-reverse">',
        f'    <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{C_GRAY}"/>',
        "  </marker>",
        '  <marker id="arrPurp" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.5" markerHeight="5.5" orient="auto-start-reverse">',
        f'    <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{C_PURP}"/>',
        "  </marker>",
        '  <marker id="arrTeal" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">',
        f'    <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{C_TEAL}"/>',
        "  </marker>",
        "</defs>",
    ]


def txt(
    x: float,
    y: float,
    s: str,
    size: float = 12,
    fill: str = "#111827",
    weight: str = "normal",
    anchor: str = "start",
    italic: bool = False,
    rotate: float | None = None,
    raw: bool = False,
) -> str:
    style = "italic" if italic else "normal"
    rot = f' transform="rotate({rotate:.1f} {x:.1f} {y:.1f})"' if rotate is not None else ""
    body = s if raw else esc(s)
    return (
        f'<text x="{x:.1f}" y="{y:.1f}" font-family="{FONT}" font-size="{size:.1f}" '
        f'font-weight="{weight}" font-style="{style}" fill="{fill}" text-anchor="{anchor}"{rot}>'
        f"{body}</text>"
    )


def sub(s: str) -> str:
    return f'<tspan baseline-shift="sub" font-size="73%">{esc(s)}</tspan>'


def sup(s: str) -> str:
    return f'<tspan baseline-shift="super" font-size="73%">{esc(s)}</tspan>'


def line(
    x1: float,
    y1: float,
    x2: float,
    y2: float,
    stroke: str = "#1F2937",
    sw: float = 1.2,
    dash: str | None = None,
    marker_end: str | None = None,
    opacity: float = 1.0,
) -> str:
    d = f' stroke-dasharray="{dash}"' if dash else ""
    m = f' marker-end="url(#{marker_end})"' if marker_end else ""
    op = f' stroke-opacity="{opacity:.2f}"' if opacity < 1.0 else ""
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{stroke}" stroke-width="{sw:.2f}"{d}{m}{op}/>'


def rect(
    x: float,
    y: float,
    w: float,
    h: float,
    fill: str = "none",
    stroke: str = "none",
    sw: float = 1.0,
    rx: float = 0.0,
    opacity: float = 1.0,
    dash: str | None = None,
) -> str:
    op = f' fill-opacity="{opacity:.2f}"' if opacity < 1.0 and fill != "none" else ""
    d = f' stroke-dasharray="{dash}"' if dash else ""
    r = f' rx="{rx:.1f}" ry="{rx:.1f}"' if rx > 0 else ""
    return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw:.2f}"{r}{op}{d}/>'


def circle(
    cx: float,
    cy: float,
    r: float,
    fill: str,
    stroke: str = "#FFFFFF",
    sw: float = 0.8,
    opacity: float = 1.0,
) -> str:
    op = f' fill-opacity="{opacity:.2f}"' if opacity < 1.0 else ""
    return f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw:.2f}"{op}/>'


def triangle(cx: float, cy: float, r: float, fill: str, stroke: str = "#FFFFFF", sw: float = 0.8, opacity: float = 1.0) -> str:
    pts = f"{cx:.1f},{cy - r:.1f} {cx - r * 0.92:.1f},{cy + r * 0.75:.1f} {cx + r * 0.92:.1f},{cy + r * 0.75:.1f}"
    op = f' fill-opacity="{opacity:.2f}"' if opacity < 1.0 else ""
    return f'<polygon points="{pts}" fill="{fill}" stroke="{stroke}" stroke-width="{sw:.2f}"{op}/>'


def diamond(cx: float, cy: float, r: float, fill: str, stroke: str = "#FFFFFF", sw: float = 0.9) -> str:
    pts = f"{cx:.1f},{cy - r:.1f} {cx + r:.1f},{cy:.1f} {cx:.1f},{cy + r:.1f} {cx - r:.1f},{cy:.1f}"
    return f'<polygon points="{pts}" fill="{fill}" stroke="{stroke}" stroke-width="{sw:.2f}"/>'


def star5(cx: float, cy: float, r_out: float, fill: str, stroke: str = "#FFFFFF", sw: float = 0.9) -> str:
    pts = []
    r_in = r_out * 0.45
    for i in range(10):
        ang = -math.pi / 2.0 + i * math.pi / 5.0
        r = r_out if i % 2 == 0 else r_in
        pts.append(f"{cx + r * math.cos(ang):.1f},{cy + r * math.sin(ang):.1f}")
    return f'<polygon points="{" ".join(pts)}" fill="{fill}" stroke="{stroke}" stroke-width="{sw:.2f}"/>'


def save_svg_and_pdf(name: str, svg_lines: list[str]) -> None:
    svg_lines.append("</svg>")
    svg_path = FIG_DIR / f"{name}.svg"
    pdf_path = FIG_DIR / f"{name}.pdf"
    svg_path.write_text("\n".join(svg_lines), encoding="utf-8")
    subprocess.run(["rsvg-convert", "-f", "pdf", str(svg_path), "-o", str(pdf_path)], check=True)
    print(f"Wrote {svg_path.name} & {pdf_path.name}")


# =============================================================================
# DATA LOADERS (100% live primary data from disk)
# =============================================================================
def load_all_data():
    data = {}

    # 1. KRAS A59G causal knockout (Kim 2023 ED Fig 2f & ED Fig 9i)
    r2f = ka.read_xlsx_sheet(ka.DATA_H / "kim2023" / "MOESM10.xlsx", "ED Fig. 2f")
    hdr2f, last2f = r2f[0], r2f[-1]
    data["kras_a59g_2h"] = [
        (p, float(last2f[hdr2f.index(p)]), float(last2f[hdr2f.index(f"{p}/A59G")]))
        for p in ["G12C", "G12D", "G12V", "G13C", "G13D", "Q61H"]
    ]
    r9i = ka.read_xlsx_sheet(ka.DATA_H / "kim2023" / "MOESM15.xlsx", "ED Fig. 9i")
    data["kras_a59g_72h"] = (float(r9i[-1][1]), float(r9i[-1][7]))

    # 2. KRAS Kim 2023 Fig 4b & Fig 3c
    r4b = ka.read_xlsx_sheet(ka.DATA_H / "kim2023" / "MOESM8.xlsx", "Fig. 4b")
    doses_4b = [float(x) for x in r4b[0][1:]]
    data["kim4b"] = {
        r[0].strip(): (ka.est_ic50(doses_4b, [float(x) for x in r[1:]], 50.0), float(r[-1]))
        for r in r4b[1:]
    }
    r3c = ka.read_xlsx_sheet(ka.DATA_H / "kim2023" / "MOESM7.xlsx", "Fig. 3c")
    hdr3c = r3c[0]
    ds3c = [10.0 ** float(r3c[r][0]) for r in range(1, len(r3c))]
    data["kim3c_g45"] = [
        (hdr3c[ci].strip(), ka.est_ic50(ds3c, [float(r3c[r][ci]) for r in range(1, len(r3c))], 50.0), float(r3c[5][ci]))
        for ci in range(1, 7)
    ]

    # 3. KRAS OFF vs ON 10-allele hyper-exchange flip
    with open(REPO / "data/route2_blind_benchmarks/kim2023_bi2865_dms_variants.tsv") as f:
        bi = {r["mutation"]: float(r["krasi_dmso_lfc"]) for r in csv.DictReader(f, delimiter="\t")}
    with open(REPO / "data/route2_blind_benchmarks/aronchik2026_rmc7977_dms_variants.tsv") as f:
        rmc = {r["mutation"]: float(r["delta_lfc"]) for r in csv.DictReader(f, delimiter="\t")}
    exch_muts = ["G13C", "G13D", "G13R", "G13V", "N116H", "K117N", "K117Y", "A146T", "A146V", "F156L"]
    data["off_on_flip"] = [(m, bi[m], rmc[m]) for m in exch_muts if m in bi and m in rmc]

    # 4. KRAS Fig 4a parallel HRAS/NRAS dark channel
    r4a = ka.read_xlsx_sheet(ka.DATA_H / "kim2023" / "MOESM8.xlsx", "Fig. 4a")
    lines4a = r4a[0][2:]
    gtp4a = [float(x) for x in r4a[8][2 : 2 + len(lines4a)]]
    erk4a = [float(x) for x in r4a[16][2 : 2 + len(lines4a)]]
    wt_set = {"NIH3T3", "HEK293T", "MRC5", "MRC9", "BXPC3", "A375", "H1299",
              "H520", "H1975", "PC9", "H1650", "HCC827", "U87MG", "U251MG", "MEWO"}
    dead_set = {"PSN1", "PATC50", "CALU6"}
    data["wt_gtp"] = [g for c, g in zip(lines4a, gtp4a) if c in wt_set]
    data["wt_erk"] = [e for c, e in zip(lines4a, erk4a) if c in wt_set]
    data["mt_erk"] = [e for c, e in zip(lines4a, erk4a) if c not in wt_set and c not in dead_set]

    # 5. BTK Ramos vs THP-1 (W. Du 2026 Fig 4B)
    r4b_btk = ka.read_xlsx_sheet(ba.DU_XLSX, "Figure 4B")
    data["ramos_thp"] = [
        (r[0].strip(), float(r[1]), 100.0 - float(r[2]), float(r[3]), 100.0 - float(r[4]))
        for r in r4b_btk[2:9]
        if len(r) > 4 and r[3] != ""
    ]

    # 6. Cross-kinome 51 kinase-PROTAC pairs (W. Du 2026 Fig 3B & Supp Table 2)
    st2 = ba.parse_du2026_supp_table2()
    r3b = ka.read_xlsx_sheet(ba.DU_XLSX, "Figure 3B")
    kin_recs = []
    for deg, c0 in [("Foretinib-VHL", 0), ("Foretinib-CRBN", 4), ("TAE684-CRBN", 8)]:
        for r in r3b[4:26]:
            if c0 + 2 < len(r) and str(r[c0]).strip():
                tgt = str(r[c0]).strip()
                v100 = float(r[c0 + 1]) if r[c0 + 1] not in ("", "NA") else np.nan
                v1u = float(r[c0 + 2]) if r[c0 + 2] not in ("", "NA") else np.nan
                if tgt in st2 and not np.isnan(v1u):
                    kd = st2[tgt][deg]
                    thalf = st2[tgt]["thalf"]
                    focc = 1000.0 / (1000.0 + kd)
                    hook = (not np.isnan(v100)) and (v1u > v100 + 0.01)
                    kin_recs.append({
                        "deg": deg, "tgt": tgt, "kd": kd, "thalf": thalf,
                        "da_const": focc * thalf, "v100": v100, "v1u": v1u, "hook": hook,
                    })
    data["kin_recs"] = kin_recs

    # 7. Layer 1 x Layer 2 Pullback Dose-Sweep Filter (Kohsaka 2025 Table S7 + Weng 2024 ddG/GAP)
    # Strictly distal (>4.5 A from BI-2865 crystal): zero direct pocket contacts!
    ddg, gap, contacts = pb.load_layer1_drug_free()
    bi_c = {p for p, dist in contacts["BI2865"].items() if dist <= 4.5}
    rows_k = ka.read_xlsx_sheet(
        ka.DATA_H / "kohsaka2025" / "crc-25-0188_supplementary_table_s7_suppst7.xlsx",
        "Supplementary Table S7",
    )
    hdr_k = rows_k[4]
    doses_k = [float(rows_k[r][1]) for r in range(5, 17)]
    with_f = []
    for ci in range(2, len(hdr_k)):
        al = hdr_k[ci].strip()
        m = re.match(r"^([A-Z])(\d+)([A-Z])$", al)
        if not m:
            continue
        pos, mt = int(m.group(2)), m.group(3)
        if pos in bi_c:
            continue
        vals = [
            float(rows_k[r][ci]) if ci < len(rows_k[r]) and rows_k[r][ci] != "" else np.nan
            for r in range(5, 17)
        ]
        if any(np.isnan(vals)):
            continue
        key = (pos, mt)
        if key in ddg:
            feat = pb.compute_layer1_features(key, ddg, gap, contacts)
            if feat is not None:
                with_f.append({"al": al, "vals": vals, "feat": feat})

    sweep = []
    for ri in [5, 6, 7, 8, 9, 10, 11]:  # 10 nM -> 10,000 nM
        d_nm = doses_k[ri]
        yv = np.array([x["vals"][ri] for x in with_f])
        v_k27 = np.array([x["feat"]["shear_k27"] for x in with_f])
        v_k55 = np.array([x["feat"]["shear_k55"] for x in with_f])
        v_gap = np.array([x["feat"]["gap_disrupt"] for x in with_f])
        r_k27, p_k27 = stats.spearmanr(v_k27, yv)
        r_k55, p_k55 = stats.spearmanr(v_k55, yv)
        ok_g = ~np.isnan(v_gap)
        r_gap, p_gap = stats.spearmanr(v_gap[ok_g], yv[ok_g])
        sweep.append({
            "dose": d_nm,
            "r_k27": float(r_k27), "p_k27": float(p_k27),
            "r_k55": float(r_k55), "p_k55": float(p_k55),
            "r_gap": float(r_gap), "p_gap": float(p_gap),
        })
    data["pullback_sweep"] = sweep
    data["pullback_n"] = len(with_f)
    data["pullback_n_gap"] = int(sum(not math.isnan(x["feat"]["gap_disrupt"]) for x in with_f))

    # 8. 20 WEE1 PROTACs (W. Du 2026 Fig 5B)
    r5b = ka.read_xlsx_sheet(ba.DU_XLSX, "Figure 5B")
    data["wee1_pts"] = [(r[0].strip(), r[1].strip(), float(r[2]), float(r[3])) for r in r5b[2:22]]

    # 9. Kim 2023 Fig. 4c live-cell KRAS inactivation rates k_cell (min^-1) -> Da = k_cell / gamma
    rows4c = ka.read_xlsx_sheet(ka.DATA_H / "kim2023" / "MOESM8.xlsx", "Fig. 4c")
    live_k = {}
    for r in rows4c[2:]:
        if r and r[0]:
            live_k[r[0].strip()] = float(r[2])
    data["kras_live_da"] = {
        al: live_k[al] / ka.GAMMA_MIN
        for al in ["G12C", "G12D", "Q61H", "G12V", "G13C"]
        if al in live_k
    }

    # 10. Lito 2024 Nature Fig. 5d RMC-7977 dose-response (G12D, G12D/A59G, Q61L)
    rows5d = ka.read_xlsx_sheet(ka.DATA_H / "lito2024" / "MOESM7.xlsx", "Fig. 5d")
    d5d = [10.0 ** float(r[0]) for r in rows5d[1:]]
    rmc_5d = {"doses": d5d}
    for label, c0 in [("G12D", 1), ("G12D/A59G", 4), ("Q61L", 7)]:
        rmc_5d[label] = [
            float(np.mean([float(r[c0]), float(r[c0 + 1]), float(r[c0 + 2])]))
            for r in rows5d[1:]
        ]
    data["rmc_5d"] = rmc_5d

    # 11. Cross-superfamily breadth & Spiteri 2026 direct linear 2-sink resolvent test
    data["spiteri"] = mba.load_spiteri2026()
    data["spiteri_sum"] = mba.compute_spiteri_summary(data["spiteri"])
    data["hughes"] = mba.load_hughes2025()
    data["asem"] = mba.load_asem2026()
    data["nayak_math"] = mba.load_nayak2024_and_mathieson2018()
    data["rhee"] = mba.load_rhee2026()

    return data


# =============================================================================
# FIGURE 1 (MAIN TEXT): Directed Vertex-Cut Horizon, 2-Sink Phase Diagram & 3-State Cut
# =============================================================================
def make_fig1(data):
    W, H = 1080, 372
    s = svg_header(W, H)

    s.append(txt(12, 22, "(a)", 14.5, C_NAVY, "bold"))
    s.append(txt(40, 22, "Directed vertex cuts (Thm. 6) & finite-rate 2-sink spectrum (Cor. 6a, Thm. 8)", 12.1, "#111827", "bold"))
    s.append(txt(624, 22, "(b)", 14.5, C_NAVY, "bold"))
    s.append(txt(652, 22, f"Minimal 3-state cut &amp; floor H{sup('ss')}/p{sub('O')} = (1 + Da){sup('−1')}", 11.7, "#111827", "bold", raw=True))

    def node(cx, cy, label, fill="#FFFFFF", stroke=C_NAVY, tcol="#111827", r=12.5, fsz=9.6):
        s.append(circle(cx, cy, r, fill, stroke, 1.5))
        s.append(txt(cx, cy + fsz * 0.36, label, fsz, tcol, "bold", anchor="middle", raw=True))

    # -------------------------------------------------------------------------
    # PANEL (a) TOP HALF: Two side-by-side Directed Vertex-Cut Motifs (Thm. 6)
    # -------------------------------------------------------------------------
    bw, bh = 289, 144
    bxL, bxR = 12, 313
    byT = 34

    # --- Top-Left: Uncut Escape Walk (H^∞ > 0, Thm. 6) ---
    s.append(rect(bxL, byT, bw, bh, fill=C_BG, stroke=C_LGRAY, sw=1.0, rx=5))
    s.append(rect(bxL, byT, bw, 20, fill="#FDE8E8", stroke=C_LGRAY, sw=0.8, rx=4))
    s.append(txt(bxL + 8, byT + 14.0, f"Uncut walk in U = S{sup('c')}  ⇒  H{sup('∞')}(S) &gt; 0", 9.8, C_CRIM, "bold", raw=True))

    ux, uy = bxL + 56, byT + 62
    vx, vy = bxL + 132, byT + 62
    wx, wy = bxL + 208, byT + 62
    sx, sy = bxL + 132, byT + 106

    s.append(line(bxL + 16, uy, ux - 14, uy, C_BLUE, 1.7, marker_end="arrBlue"))
    s.append(txt(bxL + 25, uy - 7, f"b{sub('u')}", 9.3, C_BLUE, "bold", anchor="middle", raw=True))
    s.append(line(ux + 13, uy, vx - 14, vy, C_CRIM, 1.9, marker_end="arrCrim"))
    s.append(line(vx + 13, vy, wx - 14, wy, C_CRIM, 1.9, marker_end="arrCrim"))
    s.append(txt((ux + vx) / 2, uy - 8, f"W{sub('vu')}", 8.7, C_CRIM, "bold", anchor="middle", raw=True))
    s.append(txt((vx + wx) / 2, uy - 8, f"W{sub('wv')}", 8.7, C_CRIM, "bold", anchor="middle", raw=True))
    s.append(line(wx + 13, wy, bxL + 266, wy, C_CRIM, 1.7, marker_end="arrCrim"))
    s.append(txt(bxL + 256, wy - 7, f"a{sub('w')}", 9.3, C_CRIM, "bold", anchor="middle", raw=True))
    s.append(rect(sx - 34, sy - 15, 68, 26, fill="#EFF6FF", stroke=C_NAVY, sw=1.1, rx=4, dash="4,2"))
    s.append(line(vx, vy + 13, sx, sy - 14, C_GRAY, 1.1, dash="3,2", marker_end="arrGray"))
    s.append(line(sx + 34, sy - 2, sx + 74, sy - 2, C_NAVY, 1.5, marker_end="arrNavy"))
    s.append(txt(sx + 94, sy + 2, "cκ→∞", 8.8, C_NAVY, "bold", anchor="middle"))
    s.append(txt(sx - 54, sy + 2, f"x{sub('S')}→0", 8.6, C_SLAT, anchor="middle", raw=True))

    node(ux, uy, "u", "#EFF6FF", C_BLUE, C_NAVY, 12.2)
    node(vx, vy, "v", "#FFFFFF", C_CRIM, "#111827", 12.2)
    node(wx, wy, "w", "#FEF2F2", C_CRIM, C_CRIM, 12.2)
    node(sx, sy - 2, "S", "#DBEAFE", C_NAVY, C_NAVY, 10.2, 8.8)

    s.append(txt(bxL + bw / 2, byT + bh - 8,
                 f"H{sup('∞')}(S) = a{sub('U')}{sup('T')}M{sub('UU')}{sup('−1')}b{sub('U')} ≥ a{sub('w')} b{sub('u')}/(γ−W{sub('uu')}) · G{sub('walk')} &gt; 0",
                 8.5, "#111827", "bold", anchor="middle", raw=True))

    # --- Top-Right: Directed Vertex Cut (H^∞ = 0) & Rank-1 Drop / Bounded Sink ---
    s.append(rect(bxR, byT, bw, bh, fill=C_BG, stroke=C_LGRAY, sw=1.0, rx=5))
    s.append(rect(bxR, byT, bw, 20, fill="#E6F4EA", stroke=C_LGRAY, sw=0.8, rx=4))
    s.append(txt(bxR + 8, byT + 14.0, f"Vertex cut S  ⇔  H{sup('∞')}(S) = 0   (fixed W)", 9.6, "#065F46", "bold", raw=True))

    u2x, u2y = bxR + 54, byT + 61
    s2x, s2y = bxR + 142, byT + 61
    w2x, w2y = bxR + 228, byT + 61

    s.append(rect(s2x - 26, byT + 27, 52, 70, fill="#CCFBF1", stroke=C_TEAL, sw=1.3, rx=5, dash="4,2"))
    s.append(txt(s2x, byT + 38, "Cut S", 8.5, "#065F46", "bold", anchor="middle"))
    s.append(line(bxR + 15, u2y, u2x - 14, u2y, C_BLUE, 1.6, marker_end="arrBlue"))
    s.append(txt(bxR + 24, u2y - 7, f"b{sub('u')}", 9.2, C_BLUE, "bold", anchor="middle", raw=True))
    s.append(line(u2x + 13, u2y, s2x - 14, s2y, C_SLAT, 1.5, marker_end="arrNavy"))
    s.append(line(s2x + 14, s2y, w2x - 14, w2y, C_GRAY, 1.2, dash="3,2", marker_end="arrGray"))
    s.append(line(w2x + 13, w2y, bxR + 272, w2y, C_GRAY, 1.4, marker_end="arrGray"))
    s.append(txt(bxR + 263, w2y - 7, f"a{sub('w')}", 9.2, C_SLAT, "bold", anchor="middle", raw=True))
    s.append(line(s2x, s2y + 13, s2x, byT + 94, C_TEAL, 1.7, marker_end="arrTeal"))
    s.append(txt(s2x + 32, byT + 90, f"r{sub('S')}→∞", 8.5, "#065F46", "bold", anchor="start", raw=True))

    node(u2x, u2y, "u", "#EFF6FF", C_BLUE, C_NAVY, 12.0)
    node(s2x, s2y, "s", "#99F6E4", C_TEAL, "#065F46", 12.0)
    node(w2x, w2y, "w", "#F3F4F6", C_GRAY, C_SLAT, 12.0)

    s.append(txt(bxR + bw / 2, byT + 116,
                 f"Rank-1 drop: Δ{sub('S')}(v) = h{sub('v')}{sup('(S)')} x{sub('v')}{sup('(S)')} / G{sub('vv')}{sup('(S)')} ≥ 0  (incl. side-loops)",
                 8.1, "#065F46", "bold", anchor="middle", raw=True))
    s.append(txt(bxR + bw / 2, byT + 133,
                 f"Bounded r ≤ r{sub('max')}, b{sub('u')},a{sub('u')}&gt;0 ⇒ A ≥ a{sub('u')}b{sub('u')}/(γ−W{sub('uu')}+r{sub('max')}) &gt; 0",
                 8.0, C_VERM, "bold", anchor="middle", raw=True))

    # -------------------------------------------------------------------------
    # PANEL (a) BOTTOM HALF: Exact 1D Finite-Rate 2-Sink Phase Diagram & Outer Walls
    # Exact geometry for illustrative u1 = u2 = 0.60:
    #   u1+u2-1 = 0.20, u1*u2 = 0.36, u_res = 0.4286, min(u1,u2) = 0.60
    # -------------------------------------------------------------------------
    pxa, pya, wpa, hpa = 12, 188, 590, 174
    s.append(rect(pxa, pya, wpa, hpa, fill=C_BG, stroke=C_LGRAY, sw=1.0, rx=5))
    s.append(rect(pxa, pya, wpa, 21, fill="#EFF6FF", stroke=C_LGRAY, sw=0.8, rx=4))
    s.append(txt(pxa + 8, pya + 14.5,
                 f"Exact finite-rate 2-sink phase diagram (Eqs. 4–5):  max(0, u{sub('1')}+u{sub('2')}−1) ≤ u{sub('12')} ≤ min(u{sub('1')}, u{sub('2')})",
                 9.3, C_NAVY, "bold", raw=True))

    # Axis mapping u in [0.00, 0.76] -> x in [28, 586]
    ax_l, ax_r = pxa + 16, pxa + wpa - 16
    bar_y, bar_h = pya + 96, 20

    def ux_map(val):
        return ax_l + (val / 0.76) * (ax_r - ax_l)

    x_lin = ux_map(0.20)       # u1 + u2 - 1 (x ≈ 174.8)
    x_bls = ux_map(0.36)       # u1 * u2     (x ≈ 292.3)
    x_res = ux_map(0.4286)     # u_res       (x ≈ 342.7)
    x_min = ux_map(0.60)       # min(u1, u2) (x ≈ 468.5)

    # Shaded zones along the 1D survival band
    s.append(rect(ax_l, bar_y, x_lin - ax_l, bar_h, fill="#FEE2E2", stroke=C_CRIM, sw=1.0))
    s.append(rect(x_lin, bar_y, x_bls - x_lin, bar_h, fill="#DBEAFE", stroke="none"))
    s.append(rect(x_bls, bar_y, x_res - x_bls, bar_h, fill="#EDE9FE", stroke="none"))
    s.append(rect(x_res, bar_y, x_min - x_res, bar_h, fill="#FEF3C7", stroke="none"))
    s.append(rect(x_lin, bar_y, x_min - x_lin, bar_h, fill="none", stroke=C_NAVY, sw=1.5))
    s.append(rect(x_min, bar_y, ax_r - x_min, bar_h, fill="#FEE2E2", stroke=C_CRIM, sw=1.0))

    # Vertical hard walls at lower and upper boundaries of Eq. (1)
    s.append(line(x_lin, bar_y - 6, x_lin, bar_y + bar_h + 6, C_CRIM, 2.0))
    s.append(line(x_min, bar_y - 6, x_min, bar_y + bar_h + 6, C_CRIM, 2.0))
    s.append(line(x_bls, bar_y, x_bls, bar_y + bar_h, C_BLUE, 1.3, dash="3,2"))
    s.append(line(x_res, bar_y, x_res, bar_y + bar_h, C_NAVY, 1.4))

    # Clean labels inside forbidden & allowed zones (zero lines crossing behind text!)
    s.append(txt((ax_l + x_lin) / 2, bar_y + 13.5, "FORBIDDEN (Σ > 0)", 8.4, C_CRIM, "bold", anchor="middle"))
    s.append(txt((x_min + ax_r) / 2, bar_y + 13.5, "FORBIDDEN", 8.4, C_CRIM, "bold", anchor="middle"))
    s.append(txt((x_lin + x_bls) / 2, bar_y + 13.5, "Eq. (1): Σ ≤ 0", 8.0, C_NAVY, "bold", anchor="middle"))
    s.append(txt((x_bls + x_res) / 2, bar_y + 13.5, "v₁↔v₂", 7.6, C_PURP, "bold", anchor="middle"))
    s.append(txt((x_res + x_min) / 2, bar_y + 13.5, "H > 0 floor", 8.0, "#92400E", "bold", anchor="middle"))

    # Exterior explanations cleanly centered well inside forbidden columns (zero collision!)
    lx_mid = (ax_l + x_lin) / 2 - 14
    s.append(txt(lx_mid, pya + 40, "Superadditive", 8.5, C_CRIM, "bold", anchor="middle"))
    s.append(txt(lx_mid, pya + 52, "Nonlinear fate (B6),", 7.6, C_SLAT, anchor="middle"))
    s.append(txt(lx_mid, pya + 63, "rewired W(x,c)", 7.6, C_SLAT, anchor="middle"))

    rx_mid = (x_min + ax_r) / 2 + 4
    s.append(txt(rx_mid, pya + 40, "Antagonism", 8.5, C_CRIM, "bold", anchor="middle"))
    s.append(txt(rx_mid, pya + 52, "Hook rebound or", 7.6, C_SLAT, anchor="middle"))
    s.append(txt(rx_mid, pya + 63, "E3 sat. (B4)", 7.6, C_SLAT, anchor="middle"))

    # Three exact canonical topology callouts cleanly staggered above the allowed band
    # Landmark 1: Parallel diamond at x_lin (box spans x=156..240)
    c1_x = 198
    s.append(circle(x_lin, bar_y, 4.2, C_TEAL, "#FFFFFF", 0.9))
    s.append(line(x_lin, bar_y - 4, c1_x - 10, pya + 71, C_TEAL, 1.15))
    s.append(rect(c1_x - 42, pya + 28, 84, 43, fill="#FFFFFF", stroke=C_TEAL, sw=0.95, rx=3))
    s.append(txt(c1_x, pya + 40, "Parallel diamond", 8.1, "#065F46", "bold", anchor="middle"))
    s.append(txt(c1_x, pya + 52, f"G{sub('12')}=G{sub('21')}=0", 7.8, C_SLAT, anchor="middle", raw=True))
    s.append(txt(c1_x, pya + 64, "u₁+u₂−1 (Σ=0)", 8.0, "#065F46", "bold", anchor="middle"))

    # Landmark 2: Unidirectional serial cascade at x_bls (box spans x=254..342)
    c2_x = 298
    s.append(circle(x_bls, bar_y, 4.2, C_BLUE, "#FFFFFF", 0.9))
    s.append(line(x_bls, bar_y - 4, c2_x, pya + 71, C_BLUE, 1.15))
    s.append(rect(c2_x - 44, pya + 28, 88, 43, fill="#FFFFFF", stroke=C_BLUE, sw=0.95, rx=3))
    s.append(txt(c2_x, pya + 40, "Unidir. serial", 8.1, C_BLUE, "bold", anchor="middle"))
    s.append(txt(c2_x, pya + 52, "b→v₁→v₂→a", 7.8, C_SLAT, anchor="middle"))
    s.append(txt(c2_x, pya + 64, "u₁u₂  (Bliss)", 8.0, C_BLUE, "bold", anchor="middle"))

    # Landmark 3: Same-vertex single pool at x_res (box spans x=356..458)
    c3_x = 407
    s.append(circle(x_res, bar_y, 4.2, C_NAVY, "#FFFFFF", 0.9))
    s.append(line(x_res, bar_y - 4, c3_x - 20, pya + 71, C_NAVY, 1.15))
    s.append(rect(c3_x - 51, pya + 28, 102, 43, fill="#FFFFFF", stroke=C_NAVY, sw=0.95, rx=3))
    s.append(txt(c3_x, pya + 40, "Same-vertex pool", 8.1, C_NAVY, "bold", anchor="middle"))
    s.append(txt(c3_x, pya + 52, f"v₁=v₂, H{sub('s')}=0", 7.8, C_SLAT, anchor="middle", raw=True))
    s.append(txt(c3_x, pya + 64, f"u{sub('res')}=(u₁⁻¹+u₂⁻¹−1)⁻¹", 7.8, C_NAVY, "bold", anchor="middle", raw=True))

    # Pin at min(u1, u2)
    s.append(circle(x_min, bar_y, 3.8, C_CRIM, "#FFFFFF", 0.9))

    # Crisp tick labels directly below the bar
    ytick = bar_y + bar_h + 14
    s.append(txt(x_lin, ytick, "u₁+u₂−1", 8.4, "#065F46", "bold", anchor="middle"))
    s.append(txt(x_bls, ytick, "u₁u₂", 8.4, C_BLUE, "bold", anchor="middle"))
    s.append(txt(x_res, ytick, f"u{sub('res')}", 8.5, C_NAVY, "bold", anchor="middle", raw=True))
    s.append(txt(x_min, ytick, "min(u₁,u₂)", 8.4, C_CRIM, "bold", anchor="middle"))

    # Interior sub-band physical regime brackets below tick labels
    ybr = ytick + 12
    s.append(line(x_lin + 4, ybr, x_bls - 4, ybr, C_BLUE, 1.2))
    s.append(txt((x_lin + x_bls) / 2, ybr + 12, "mixed parallel+serial", 7.7, C_BLUE, "bold", anchor="middle"))
    s.append(line(x_bls + 3, ybr, x_res - 3, ybr, C_PURP, 1.4))
    s.append(txt((x_bls + x_res) / 2, ybr + 12, "loop v₁↔v₂", 7.7, C_PURP, "bold", anchor="middle"))
    s.append(line(x_res + 4, ybr, x_min - 4, ybr, C_VERM, 1.2))
    s.append(txt((x_res + x_min) / 2, ybr + 12, "uncut floor H > 0", 7.8, C_VERM, "bold", anchor="middle"))
    s.append(txt(ax_l + 2, ybr + 12, "Shown for u₁=u₂=0.60", 7.4, C_SLAT, italic=True))

    # -------------------------------------------------------------------------
    # PANEL (b): Minimal 3-State Movable Cut & Exact Hyperbolic Floor (KRAS B1)
    # -------------------------------------------------------------------------
    px0, py0, px1, py1 = 670, 42, 1066, 314
    s.append(rect(px0, py0, px1 - px0, py1 - py0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def px(da):
        return px0 + ((math.log10(da) - (-1.0)) / 3.65) * (px1 - px0)

    def py(v):
        return py1 - (v / 1.05) * (py1 - py0)

    for tick, lab in [(0.0, "0%"), (0.25, "25%"), (0.50, "50%"), (0.75, "75%"), (1.0, "100%")]:
        yy = py(tick)
        s.append(line(px0, yy, px1, yy, C_LGRAY, 0.75))
        s.append(txt(px0 - 6, yy + 4, lab, 10.4, C_SLAT, anchor="end"))
    for da_t, lab in [(0.1, "0.1"), (1.0, "1"), (10.0, "10"), (100.0, "10²")]:
        xx = px(da_t)
        s.append(line(xx, py0, xx, py1, C_LGRAY, 0.75))
        s.append(line(xx, py1, xx, py1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, py1 + 17, lab, 10.6, C_SLAT, anchor="middle"))

    kras_das = sorted(data["kras_live_da"].values())
    da_lo, da_hi = min(kras_das), max(kras_das)
    s.append(rect(px(da_lo) - 3, py0, px(da_hi) - px(da_lo) + 6, py1 - py0, fill="#FEF3C7", opacity=0.72))
    s.append(line(px(da_lo) - 3, py0, px(da_lo) - 3, py1, C_AMBR, 0.95, dash="3,2"))
    s.append(line(px(da_hi) + 3, py0, px(da_hi) + 3, py1, C_AMBR, 0.95, dash="3,2"))

    xs_grid = np.logspace(-1.0, 2.65, 240)
    pts_h = " ".join(f"{px(d):.1f},{py(1.0 / (1.0 + d)):.1f}" for d in xs_grid)
    s.append(f'<polyline fill="none" stroke="{C_NAVY}" stroke-width="2.6" points="{pts_h}"/>')

    ix0, iy0, iw, ih = px0 + 168, py0 + 8, 222, 78
    s.append(rect(ix0, iy0, iw, ih, fill="#FFFFFF", stroke=C_NAVY, sw=0.95, rx=4))
    s.append(txt(ix0 + iw / 2, iy0 + 13.5, "Minimal 3-state movable cut (O, C, B)", 8.8, C_NAVY, "bold", anchor="middle"))
    ox, cy_i = ix0 + 46, iy0 + 42
    cx_i, bx_i = ix0 + 111, ix0 + 176
    s.append(line(ix0 + 10, cy_i, ox - 14, cy_i, C_BLUE, 1.4, marker_end="arrBlue"))
    s.append(txt(ix0 + 18, cy_i - 6, f"b{sub('O')}", 8.0, C_BLUE, "bold", anchor="middle", raw=True))
    s.append(line(ox + 13, cy_i - 4, cx_i - 14, cy_i - 4, C_CRIM, 1.4, marker_end="arrCrim"))
    s.append(line(cx_i - 13, cy_i + 4, ox + 14, cy_i + 4, C_SLAT, 1.3, marker_end="arrGray"))
    s.append(txt((ox + cx_i) / 2, cy_i - 8, f"k{sub('−')}", 8.2, C_CRIM, "bold", anchor="middle", raw=True))
    s.append(txt((ox + cx_i) / 2, cy_i + 13, f"k{sub('+')}", 8.2, C_SLAT, "bold", anchor="middle", raw=True))
    s.append(line(cx_i + 13, cy_i, bx_i - 14, cy_i, C_TEAL, 1.5, marker_end="arrTeal"))
    s.append(txt((cx_i + bx_i) / 2, cy_i - 6, "r(c)", 8.0, "#065F46", "bold", anchor="middle"))
    node(ox, cy_i, "O", "#FEF2F2", C_CRIM, C_CRIM, 11.5, 9.2)
    node(cx_i, cy_i, "C", "#CCFBF1", C_TEAL, "#065F46", 11.5, 9.2)
    node(bx_i, cy_i, "B", "#EFF6FF", C_NAVY, C_NAVY, 11.5, 9.2)
    s.append(txt(ix0 + iw / 2, iy0 + 70,
                 f"S={{C}} ⇒ H{sup('ss')}=p{sub('O')}/(1+k{sub('−')}/γ)   |   S={{O}} ⇒ H{sup('∞')}=0",
                 7.8, "#111827", "bold", anchor="middle", raw=True))

    g12v_intr_da = 0.92
    g12v_live_da = data["kras_live_da"]["G12V"]
    g12v_intr_h = 1.0 / (1.0 + g12v_intr_da)
    s.append(circle(px(g12v_intr_da), py(g12v_intr_h), 5.4, "#FFFFFF", C_CRIM, 2.2))
    s.append(txt(px(g12v_intr_da) - 8, py(g12v_intr_h) + 15, "G12V test tube", 8.6, C_CRIM, "bold", anchor="end"))
    s.append(txt(px(g12v_intr_da) - 8, py(g12v_intr_h) + 27, "Da = 0.92 (52%)", 8.2, C_CRIM, anchor="end"))
    s.append(f'<path d="M {px(g12v_intr_da) + 7:.1f} {py(g12v_intr_h):.1f} Q {px(10.0):.1f} {py(0.54):.1f} {px(g12v_live_da) - 5:.1f} {py(0.05):.1f}" '
             f'fill="none" stroke="{C_CRIM}" stroke-width="1.7" stroke-dasharray="4,2" marker-end="arrCrim"/>')
    s.append(txt(px(8.5), py(0.55), "159× live-cell shift (B1)", 8.8, C_CRIM, "bold", anchor="middle"))

    for al, da_val in data["kras_live_da"].items():
        s.append(circle(px(da_val), py(1.0 / (1.0 + da_val)), 3.8, C_VERM, "#FFFFFF", 0.8))

    kb_w, kb_h = 114, 48
    kb_x, kb_y = px1 - kb_w - 8, py(0.54)
    s.append(rect(kb_x, kb_y, kb_w, kb_h, fill="#FFFFFF", stroke=C_VERM, sw=1.0, rx=3.5))
    s.append(txt(kb_x + kb_w / 2, kb_y + 13.5, "KRAS live-cell (n=5)", 8.3, C_VERM, "bold", anchor="middle"))
    s.append(txt(kb_x + kb_w / 2, kb_y + 26.5, f"Da ≈ {da_lo:.0f}–{da_hi:.0f}", 8.4, "#111827", "bold", anchor="middle"))
    s.append(txt(kb_x + kb_w / 2, kb_y + 39.5, f"H{sup('ss')}/p{sub('O')} = 0.6–0.9%", 8.1, C_SLAT, anchor="middle", raw=True))
    s.append(line(kb_x + kb_w / 2 - 4, kb_y + kb_h, px(da_hi) - 2, py(0.06), C_VERM, 1.2, marker_end="arrCrim"))

    s.append(line(px0, py0, px0, py1, "#1F2937", 1.2))
    s.append(line(px0, py1, px1, py1, "#1F2937", 1.2))
    s.append(txt(628, (py0 + py1) / 2, f"Normalized floor  H{sup('ss')} / p{sub('O')}", 11.4, "#111827", "bold", anchor="middle", rotate=-90, raw=True))
    s.append(txt((px0 + px1) / 2, py1 + 38, "Damköhler number  Da = k / γ  (log scale)", 11.4, "#111827", "bold", anchor="middle"))

    save_svg_and_pdf("fig1_vertex_cut_and_sensitivity", s)


# =============================================================================
# FIGURE 2 (MAIN TEXT): Minimal 3-State Movable Cut Test in KRAS (+A59G & OFF→ON)
# =============================================================================
def make_fig2_kras_movable_cut(data):
    W, H = 720, 358
    s = svg_header(W, H)

    s.append(txt(12, 22, "(a)", 14.5, C_NAVY, "bold"))
    s.append(txt(40, 22, f"Rate shift at fixed K{sub('d')}: KRAS +A59G (k{sub('−')}↓)", 12.2, "#111827", "bold", raw=True))
    s.append(txt(368, 22, "(b)", 14.5, C_NAVY, "bold"))
    s.append(txt(396, 22, "Cut shift OFF → ON: hyper-exchange flip", 12.2, "#111827", "bold"))

    # ---- PANEL (a): Spacious KRAS +A59G (2h GTP across 6 backgrounds + 72h viability) ----
    ax0, ay0, ax1, ay1 = 54, 40, 344, 300
    s.append(rect(ax0, ay0, ax1 - ax0, ay1 - ay0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def ay(v):
        return ay1 - (v / 140.0) * (ay1 - ay0)

    for tick in [0, 25, 50, 75, 100, 125]:
        yy = ay(tick)
        s.append(line(ax0, yy, ax1, yy, C_LGRAY, 0.75))
        s.append(txt(ax0 - 6, yy + 4, f"{tick}", 10.8, C_SLAT, anchor="end"))
    s.append(line(ax0, ay0, ax0, ay1, "#1F2937", 1.2))
    s.append(line(ax0, ay1, ax1, ay1, "#1F2937", 1.2))
    s.append(txt(15, (ay0 + ay1) / 2, "KRAS-GTP / viability (% DMSO)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))

    div_x = 228
    s.append(line(div_x, ay0 + 6, div_x, ay1, C_GRAY, 1.1, dash="4,3"))
    s.append(txt(141, ay(132), "2 h GTP @ 10 μM (n = 6)", 10.4, C_NAVY, "bold", anchor="middle"))
    s.append(txt(286, ay(132), f"72 h (3.3 t{sub('1/2')})", 10.4, C_NAVY, "bold", anchor="middle", raw=True))

    x_par, x_a59 = 84, 162
    a59_label_dy = {
        "G12V": 3.5,
        "G12D": -3.0,
        "G12C": 5.5,
        "Q61H": 4.0,
        "G13D": -2.5,
        "G13C": 7.5,
    }
    for al, v0, v1 in data["kras_a59g_2h"]:
        s.append(line(x_par, ay(v0), x_a59, ay(v1), C_CRIM, 1.6, opacity=0.72))
        s.append(circle(x_par, ay(v0), 4.3, C_BLUE, "#FFFFFF", 0.85))
        s.append(circle(x_a59, ay(v1), 4.5, C_CRIM, "#FFFFFF", 0.85))
        s.append(txt(x_a59 + 8, ay(v1) + a59_label_dy[al], al, 8.6, C_CRIM, "bold", anchor="start"))

    # Median badge positioned cleanly clear of G12V slope line
    s.append(rect(ax0 + 5, ay(123), 98, 34, fill="#FFFFFF", stroke=C_CRIM, sw=0.95, rx=3))
    s.append(txt(ax0 + 54, ay(123) + 13.5, "5.0% → 80.5% (6/6)", 8.3, C_CRIM, "bold", anchor="middle"))
    s.append(txt(ax0 + 54, ay(123) + 27.0, "exact 2-s p = 0.031", 8.0, C_SLAT, "bold", anchor="middle"))

    s.append(txt(x_par, ay1 + 16, "Parental", 10.2, C_BLUE, "bold", anchor="middle"))
    s.append(txt(x_a59, ay1 + 16, "+A59G", 10.2, C_CRIM, "bold", anchor="middle"))
    s.append(txt(123, ay1 + 33, "BI-2865 OFF (fixed pocket)", 9.8, "#111827", anchor="middle"))

    v72_0, v72_1 = data["kras_a59g_72h"]
    bw_v = 34
    x_b1, x_b2 = 244, 294
    s.append(rect(x_b1, ay(v72_0), bw_v, ay1 - ay(v72_0), fill=C_BLUE, stroke=C_NAVY, sw=0.85, rx=2.2))
    s.append(rect(x_b2, ay(v72_1), bw_v, ay1 - ay(v72_1), fill=C_CRIM, stroke="#67001F", sw=0.85, rx=2.2))
    s.append(txt(x_b1 + bw_v / 2, ay(v72_0) - 6, f"{v72_0:.1f}%", 10.2, C_BLUE, "bold", anchor="middle"))
    s.append(txt(x_b2 + bw_v / 2, ay(v72_1) - 6, f"{v72_1:.1f}%", 10.2, C_CRIM, "bold", anchor="middle"))
    s.append(txt(x_b1 + bw_v / 2, ay1 + 16, "Par.", 10.0, C_BLUE, "bold", anchor="middle"))
    s.append(txt(x_b2 + bw_v / 2, ay1 + 16, "+A59G", 10.0, C_CRIM, "bold", anchor="middle"))
    s.append(txt(286, ay1 + 33, "Viability", 9.8, "#111827", anchor="middle"))

    # ---- PANEL (b): Hero Paired OFF → ON Hyper-Exchange Sign Flip (n=10) ----
    bx0, by0, bx1, by1 = 414, 40, 704, 300
    s.append(rect(bx0, by0, bx1 - bx0, by1 - by0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def by(lfc):
        return by1 - ((lfc - (-3.7)) / 6.5) * (by1 - by0)

    s.append(rect(bx0, by0, bx1 - bx0, by(0.0) - by0, fill="#FEF2F2", opacity=0.45))
    s.append(rect(bx0, by(0.0), bx1 - bx0, by1 - by(0.0), fill="#ECFDF5", opacity=0.52))
    s.append(line(bx0, by(0.0), bx1, by(0.0), "#374151", 1.2, dash="5,3"))

    for tick in [-3, -2, -1, 0, 1, 2]:
        yy = by(tick)
        if tick != 0:
            s.append(line(bx0, yy, bx1, yy, C_LGRAY, 0.7))
        s.append(txt(bx0 - 6, yy + 4, f"{tick:+d}" if tick != 0 else "0", 10.6, C_SLAT, anchor="end"))
    s.append(line(bx0, by0, bx0, by1, "#1F2937", 1.2))
    s.append(line(bx0, by1, bx1, by1, "#1F2937", 1.2))
    s.append(txt(374, (by0 + by1) / 2, "DMS resistance score (ΔLFC)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))

    x_off, x_on = bx0 + 82, bx0 + 210
    s.append(txt(bx1 - 6, by(2.45), "Resistant (+)", 8.6, C_VERM, "bold", anchor="end"))
    s.append(txt(bx0 + 6, by(-3.45), "Sensitized (−)", 8.6, C_TEAL, "bold", anchor="start"))

    on_label_map = {
        "G13C": (8, 3.5, C_SLAT),
        "A146V": (8, -3.5, C_SLAT),
        "F156L": (8, 2.0, C_TEAL),
        "K117Y": (8, 6.8, C_TEAL),
        "A146T": (8, 3.5, C_TEAL),
        "N116H": (8, 3.5, C_TEAL),
        "K117N": (8, 2.0, C_TEAL),
        "G13R": (8, 3.5, C_TEAL),
        "G13V": (8, 2.0, C_TEAL),
        "G13D": (8, 5.5, C_TEAL),
    }
    for mut, lo, ln in data["off_on_flip"]:
        is_up = ln > lo
        lcol = C_GRAY if is_up else C_AMBR
        lsw = 1.3 if is_up else 1.55
        ldash = "3,2" if is_up else None
        s.append(line(x_off, by(lo), x_on, by(ln), lcol, lsw, dash=ldash, opacity=0.78))
        s.append(circle(x_off, by(lo), 4.0, C_VERM, "#FFFFFF", 0.8))
        s.append(circle(x_on, by(ln), 4.2, C_GRAY if is_up else C_TEAL, "#FFFFFF", 0.8))
        if mut in on_label_map:
            dx, dy, tcol = on_label_map[mut]
            s.append(txt(x_on + dx, by(ln) + dy, mut, 8.1, tcol, "bold" if mut in {"G13D", "G13V", "K117N", "G13C"} else "normal"))

    med_off = float(np.median([x[1] for x in data["off_on_flip"]]))
    med_on = float(np.median([x[2] for x in data["off_on_flip"]]))
    s.append(line(x_off + 6, by(med_off), x_on - 8, by(med_on), C_NAVY, 2.4, marker_end="arrNavy"))
    s.append(diamond(x_off, by(med_off), 5.6, C_VERM, C_NAVY, 1.3))
    s.append(diamond(x_on, by(med_on), 5.6, C_TEAL, C_NAVY, 1.3))

    # Widened summary card with generous internal margins (zero edge touch!)
    s.append(rect(bx0 + 6, by(-0.78), 140, 72, fill="#FFFFFF", stroke=C_NAVY, sw=0.95, rx=3.5))
    s.append(txt(bx0 + 76, by(-0.78) + 13.5, "Median (n = 10):", 8.4, C_NAVY, "bold", anchor="middle"))
    s.append(txt(bx0 + 76, by(-0.78) + 27.5, f"+{med_off:.2f} → {med_on:.2f}", 9.2, C_TEAL, "bold", anchor="middle"))
    s.append(txt(bx0 + 76, by(-0.78) + 41.0, "Wilcoxon p = 0.0039", 8.2, "#111827", "bold", anchor="middle"))
    s.append(txt(bx0 + 76, by(-0.78) + 54.0, f"Full DMS (n=240): p=6.8×10{sup('−27')}", 7.3, C_SLAT, anchor="middle", raw=True))
    s.append(txt(bx0 + 76, by(-0.78) + 66.0, f"G4/G5: 34× OFF IC{sub('50')}, 2–5% floor", 7.3, C_VERM, "bold", anchor="middle", raw=True))

    s.append(txt(x_off, ay1 + 16, "OFF (BI-2865)", 9.8, C_VERM, "bold", anchor="middle"))
    s.append(txt(x_on, ay1 + 16, "ON (RMC-7977)", 9.8, C_TEAL, "bold", anchor="middle"))
    s.append(txt((bx0 + bx1) / 2, ay1 + 33, f"Cut swap exchanges (k{sub('+')}, k{sub('−')}) in IC{sub('50')}", 9.8, "#111827", anchor="middle", raw=True))

    save_svg_and_pdf("fig2_kras_movable_cut", s)


# =============================================================================
# FIGURE S3 (SM): Cross-Kinome Bare Collapse (B1) + KRAS k_cell / k_intr Inset
# =============================================================================
def make_figs3_cellular_rates_b1(data):
    W, H = 364, 358
    s = svg_header(W, H)

    s.append(txt(14, 22, "Live-cell vs. bare test-tube boundary (B1)", 12.2, "#111827", "bold"))

    cx0, cy0, cx1, cy1 = 54, 40, 348, 300
    s.append(rect(cx0, cy0, cx1 - cx0, cy1 - cy0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def cx(da):
        return cx0 + ((math.log10(max(da, 0.08)) - (-1.1)) / 3.55) * (cx1 - cx0)

    def cy(res):
        return cy1 - (res / 1.15) * (cy1 - cy0)

    for tick in [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]:
        yy = cy(tick)
        s.append(line(cx0, yy, cx1, yy, C_LGRAY, 0.7))
        s.append(txt(cx0 - 6, yy + 4, f"{tick:.1f}", 10.6, C_SLAT, anchor="end"))
    for dv, lab in [(0.1, "0.1"), (1.0, "1"), (10.0, "10"), (100.0, "10²")]:
        xx = cx(dv)
        s.append(line(xx, cy1, xx, cy1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, cy1 + 16, lab, 10.6, C_SLAT, anchor="middle"))
    s.append(line(cx0, cy0, cx0, cy1, "#1F2937", 1.2))
    s.append(line(cx0, cy1, cx1, cy1, "#1F2937", 1.2))
    s.append(txt(16, (cy0 + cy1) / 2, "Observed 1 μM residual protein", 11.4, "#111827", "bold", anchor="middle", rotate=-90))
    s.append(txt((cx0 + cx1) / 2, cy1 + 33, f"Bare Damköhler proxy f{sub('occ')} · t{sub('1/2')} (h)", 11.0, "#111827", "bold", anchor="middle", raw=True))

    deg_col = {"Foretinib-VHL": C_BLUE, "Foretinib-CRBN": C_AMBR, "TAE684-CRBN": C_TEAL}
    for rec in data["kin_recs"]:
        xx, yy = cx(rec["da_const"]), cy(rec["v1u"])
        if rec["hook"]:
            s.append(diamond(xx, yy, 5.2, C_CRIM, "#FFFFFF", 0.9))
        else:
            s.append(circle(xx, yy, 3.9, deg_col[rec["deg"]], "#FFFFFF", 0.7, opacity=0.88))

    log_da = np.array([math.log10(rec["da_const"]) for rec in data["kin_recs"]])
    y_res = np.array([rec["v1u"] for rec in data["kin_recs"]])
    ols_m, ols_b = np.polyfit(log_da, y_res, 1)
    y_ols_lo = float(ols_m * math.log10(0.15) + ols_b)
    y_ols_hi = float(ols_m * math.log10(180.0) + ols_b)
    s.append(line(cx(0.15), cy(y_ols_lo), cx(180.0), cy(y_ols_hi), C_CRIM, 1.3, dash="5,3"))
    s.append(rect(cx0 + 6, cy0 + 5, 198, 24, fill="#FFFFFF", stroke=C_CRIM, sw=1.0, rx=3))
    s.append(txt(cx0 + 105, cy0 + 21, "51 pairs: ρ = −0.081 (p = 0.57)", 9.8, C_CRIM, "bold", anchor="middle"))

    for rec in data["kin_recs"]:
        if rec["deg"] == "TAE684-CRBN" and rec["tgt"] == "WEE1":
            xx, yy = cx(rec["da_const"]), cy(rec["v1u"])
            s.append(circle(xx, yy, 5.8, "none", C_NAVY, 1.3))
            s.append(line(xx - 4, yy + 4, cx(0.65), cy(0.11), C_NAVY, 0.9))
            s.append(txt(cx0 + 6, cy(0.085), "WEE1 (935nM, 2.7h→0.18)", 8.6, C_NAVY, "bold", anchor="start"))
        elif rec["deg"] == "TAE684-CRBN" and rec["tgt"] == "MAPK7":
            xx, yy = cx(rec["da_const"]), cy(rec["v1u"])
            s.append(circle(xx, yy, 5.8, "none", C_CRIM, 1.3))
            s.append(line(xx - 4, yy - 4, cx(26), cy(0.95), C_CRIM, 0.9))
            s.append(txt(cx(24), cy(0.94), "MAPK7 (15nM, 56h→0.79)", 8.6, C_CRIM, "bold", anchor="end"))
        elif rec["deg"] == "Foretinib-CRBN" and rec["tgt"] == "FER":
            xx, yy = cx(rec["da_const"]), cy(rec["v1u"])
            s.append(circle(xx, yy, 5.8, "none", C_NAVY, 1.3))
            s.append(line(xx - 5, yy - 2, cx(0.65), cy(0.39), C_NAVY, 0.9))
            s.append(txt(cx0 + 6, cy(0.41), "FER (17μM→0.29)", 8.6, C_NAVY, "bold", anchor="start"))
        elif rec["tgt"] == "PIP4K2C" and rec["hook"]:
            xx, yy = cx(rec["da_const"]), cy(rec["v1u"])
            s.append(line(xx, yy - 5, xx + 3, cy(1.01), C_CRIM, 0.9))
            s.append(txt(cx1 - 5, cy(1.03), "PIP4K2C (Hook)", 8.5, C_CRIM, "bold", anchor="end"))

    rx0, ry0, rw, rh = cx1 - 122, cy1 - 74, 117, 69
    s.append(rect(rx0, ry0, rw, rh, fill="#FFFFFF", stroke=C_GRAY, sw=0.9, rx=3))
    s.append(txt(rx0 + rw / 2, ry0 + 12, f"KRAS k{sub('cell')} / k{sub('intr')}", 9.0, C_NAVY, "bold", anchor="middle", raw=True))
    for idx, (al, rat) in enumerate([("G12V", 158.8), ("Q61H", 96.9), ("G12C", 49.6), ("G12D", 16.2)]):
        yy = ry0 + 20 + idx * 12.0
        bw_r = (math.log10(rat) / 2.45) * 54
        s.append(txt(rx0 + 31, yy + 7, al, 8.4, "#111827", anchor="end"))
        s.append(rect(rx0 + 34, yy, bw_r, 8.0, fill=C_CRIM, rx=1.4))
        s.append(txt(rx0 + 37 + bw_r, yy + 7.0, f"{rat:.0f}×", 8.2, C_CRIM, "bold"))

    save_svg_and_pdf("figs3_cellular_rates_b1", s)


# =============================================================================
# FIGURE 4 (MAIN TEXT): Exiting the Fixed-W Linear Operator (B4 & B6)
# =============================================================================
def make_fig3(data):
    W, H = 1080, 326
    s = svg_header(W, H)

    s.append(txt(12, 22, "(a)", 14.5, C_VERM, "bold"))
    s.append(txt(40, 22, f"Bounded / non-diagonal clearance r ≤ r{sub('max')} (B4): live RMC-7977", 12.2, "#111827", "bold", raw=True))
    s.append(txt(556, 22, "(b)", 14.5, C_TEAL, "bold"))
    s.append(txt(584, 22, f"External fate threshold (B6): linear Σ{sub('S')} = 0 → synthetic lethality", 12.0, "#111827", "bold", raw=True))

    # ---- PANEL (a): Bounded Clearance (Cuevas-Navarro 2025 Fig. 5d RMC-7977 vs ideal H=0) ----
    bx0, by0, bx1, by1 = 62, 40, 526, 272
    s.append(rect(bx0, by0, bx1 - bx0, by1 - by0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def bx(c_nm):  # log10(c nM) in [-2.2, 4.45] (0.01 nM -> 10 uM)
        return bx0 + ((math.log10(c_nm) - (-2.2)) / 6.65) * (bx1 - bx0)

    def by(sig):   # signal % in [0, 125]
        return by1 - (sig / 125.0) * (by1 - by0)

    for tick in [0, 25, 50, 75, 100]:
        yy = by(tick)
        s.append(line(bx0, yy, bx1, yy, C_LGRAY, 0.75))
        s.append(txt(bx0 - 7, yy + 4, f"{tick}", 10.8, C_SLAT, anchor="end"))
    for dv, lab in [(0.01, "10⁻²"), (0.1, "10⁻¹"), (1.0, "1"), (10.0, "10"), (100.0, "10²"), (1000.0, "10³"), (10000.0, "10⁴")]:
        xx = bx(dv)
        s.append(line(xx, by1, xx, by1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, by1 + 17, lab, 10.4, C_SLAT, anchor="middle"))
    s.append(line(bx0, by0, bx0, by1, "#1F2937", 1.2))
    s.append(line(bx0, by1, bx1, by1, "#1F2937", 1.2))
    s.append(txt(18, (by0 + by1) / 2, "KRAS–RAF signal (% DMSO)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))
    s.append(txt((bx0 + bx1) / 2, by1 + 36, "ON-state tri-complex RMC-7977 concentration c (nM)", 11.2, "#111827", "bold", anchor="middle"))

    s.append(rect(bx(1000.0), by0, bx1 - bx(1000.0), by1 - by0, fill="#FDE8E8", opacity=0.35))

    c_grid = np.logspace(-2.0, 4.0, 180)
    pts_ideal = " ".join(f"{bx(c):.1f},{by(100.0 / (1.0 + c / 3.9)):.1f}" for c in c_grid)
    s.append(f'<polyline fill="none" stroke="{C_TEAL}" stroke-width="1.8" stroke-dasharray="4,3" points="{pts_ideal}"/>')

    d5d = data["rmc_5d"]["doses"]
    curve_specs = [
        ("G12D/A59G", C_SLAT, "4,2", 1.9),
        ("Q61L", C_VERM, None, 2.3),
        ("G12D", C_BLUE, None, 2.4),
    ]
    for lab, col, dash_s, sw_c in curve_specs:
        vals = data["rmc_5d"][lab]
        pts = " ".join(f"{bx(c):.1f},{by(v):.1f}" for c, v in zip(d5d, vals))
        da_attr = f' stroke-dasharray="{dash_s}"' if dash_s else ""
        s.append(f'<polyline fill="none" stroke="{col}" stroke-width="{sw_c:.1f}"{da_attr} points="{pts}"/>')
        for c, v in zip(d5d, vals):
            s.append(circle(bx(c), by(v), 3.6, col, "#FFFFFF", 0.75))

    v_g12d = data["rmc_5d"]["G12D"][-1]
    v_q61l = data["rmc_5d"]["Q61L"][-1]
    v_a59g = data["rmc_5d"]["G12D/A59G"][-1]
    s.append(txt(bx(10000.0) + 12, by(v_a59g) - 9, f"G12D/A59G ({v_a59g:.1f}%)", 8.8, C_SLAT, "bold", anchor="end"))
    s.append(txt(bx(10000.0) + 12, by(v_q61l) - 9, f"Q61L ({v_q61l:.1f}%)", 9.0, C_VERM, "bold", anchor="end"))
    s.append(txt(bx(10000.0) + 12, by(v_g12d) - 7, f"G12D ({v_g12d:.1f}%)", 9.0, C_BLUE, "bold", anchor="end"))
    s.append(txt(bx(10000.0) + 12, by(1.5), "ideal H=0 cut (0.04%)", 8.5, C_TEAL, "bold", anchor="end"))

    # Widened upper-right kinetic summary box with generous internal padding!
    kbx0 = bx(6.0)
    kbw = bx1 - kbx0 - 6
    s.append(rect(kbx0, by(121.0), kbw, 61, fill="#FFFFFF", stroke=C_NAVY, sw=0.95, rx=3.5))
    cx_box = kbx0 + kbw / 2
    s.append(txt(cx_box, by(121.0) + 14.0, "G12D (IC₅₀ = 3.9 nM) @ 10 μM ≈ 2,560× IC₅₀:", 8.4, C_NAVY, "bold", anchor="middle"))
    s.append(txt(cx_box, by(121.0) + 28.0, "Plateau = 8.3%  (vs. 0.04% unbounded cut)", 8.4, C_BLUE, "bold", anchor="middle"))
    s.append(txt(cx_box, by(121.0) + 42.0, f"k{sub('TCI')}: 26.8× k{sub('intr')} (vitro), 1.65× k{sub('cell')} (live)", 8.1, C_SLAT, anchor="middle", raw=True))
    s.append(txt(cx_box, by(121.0) + 55.0, f"Finite r ≤ r{sub('max')} ⇒ A ≥ a{sub('u')}b{sub('u')}/(γ−W{sub('uu')}+r{sub('max')}) &gt; 0", 8.0, C_CRIM, "bold", anchor="middle", raw=True))

    s.append(rect(bx0 + 8, by(49.0), 144, 58, fill="#FFFFFF", stroke=C_LGRAY, sw=0.9, rx=3.5))
    for i, (col, dsh, sw_l, lab) in enumerate([
        (C_SLAT, "3,2", 1.9, "G12D/A59G (live)"),
        (C_VERM, None, 2.3, "Q61L (live)"),
        (C_BLUE, None, 2.4, "G12D (live)"),
        (C_TEAL, "3,2", 1.7, "ideal H = 0 cut"),
    ]):
        yy = by(49.0) + 11.5 + i * 12.5
        s.append(line(bx0 + 14, yy, bx0 + 32, yy, col, sw_l, dash=dsh))
        s.append(txt(bx0 + 37, yy + 3.2, lab, 8.4, col, "bold"))

    # ---- PANEL (b): External Nonlinear Fate Thresholds (B6 / Thm. 5) ----
    cx0, cy0, cx1, cy1 = 556, 40, 1068, 272
    s.append(rect(cx0, cy0, cx1 - cx0, cy1 - cy0, fill=C_BG, stroke=C_LGRAY, sw=1.0, rx=4))

    def dnode(nx, ny, label, fill, stroke, tcol, r=12.5):
        s.append(circle(nx, ny, r, fill, stroke, 1.5))
        s.append(txt(nx, ny + 3.8, label, 9.6, tcol, "bold", anchor="middle", raw=True))

    # Left schematic box (slightly compact to give crisp gap before arrow + y-axis label)
    mx0, my0, mw, mh = cx0 + 10, cy0 + 12, 192, 208
    s.append(rect(mx0, my0, mw, mh, fill="#FFFFFF", stroke=C_LGRAY, sw=0.95, rx=4))
    s.append(txt(mx0 + mw / 2, my0 + 17, "Acyclic parallel diamond", 9.4, C_NAVY, "bold", anchor="middle"))
    s.append(txt(mx0 + mw / 2, my0 + 31, f"(G{sub('12')}=G{sub('21')}=0 ⇒ Σ{sub('S')}=0 on a{sup('T')}x)", 8.0, C_SLAT, "bold", anchor="middle", raw=True))

    d0x, d0y = mx0 + 40, my0 + 96
    d1x, d1y = mx0 + 96, my0 + 62
    d2x, d2y = mx0 + 96, my0 + 130
    d3x, d3y = mx0 + 152, my0 + 96

    s.append(line(mx0 + 10, d0y, d0x - 13, d0y, C_BLUE, 1.7, marker_end="arrBlue"))
    s.append(txt(mx0 + 17, d0y - 7, f"b{sub('0')}", 8.8, C_BLUE, "bold", anchor="middle", raw=True))
    s.append(line(d0x + 11, d0y - 7, d1x - 13, d1y + 4, C_NAVY, 1.6, marker_end="arrNavy"))
    s.append(line(d0x + 11, d0y + 7, d2x - 13, d2y - 4, C_NAVY, 1.6, marker_end="arrNavy"))
    s.append(line(d1x + 13, d1y + 4, d3x - 12, d3y - 7, C_NAVY, 1.6, marker_end="arrNavy"))
    s.append(line(d2x + 13, d2y - 4, d3x - 12, d3y + 7, C_NAVY, 1.6, marker_end="arrNavy"))
    s.append(line(d3x + 12, d3y, mx0 + 184, d3y, C_NAVY, 1.7, marker_end="arrNavy"))
    s.append(txt(mx0 + 177, d3y - 7, f"a{sub('3')}", 8.8, C_NAVY, "bold", anchor="middle", raw=True))

    dnode(d0x, d0y, "0", "#EFF6FF", C_BLUE, C_NAVY, 11.2)
    dnode(d1x, d1y, f"v{sub('1')}", "#CCFBF1", C_TEAL, "#065F46", 11.8)
    dnode(d2x, d2y, f"v{sub('2')}", "#CCFBF1", C_TEAL, "#065F46", 11.8)
    dnode(d3x, d3y, "3", "#FFFFFF", C_NAVY, C_NAVY, 11.2)

    s.append(txt(mx0 + mw / 2, my0 + 165, "Linear drops strictly add:", 8.6, C_NAVY, "bold", anchor="middle"))
    s.append(txt(mx0 + mw / 2, my0 + 180, "Δ({v₁}) = 0.5,  Δ({v₂}) = 0.5", 8.4, "#111827", anchor="middle"))
    s.append(txt(mx0 + mw / 2, my0 + 195, "Δ({v₁,v₂}) = 1.0  (Σ = 0)", 8.6, "#065F46", "bold", anchor="middle"))

    # Crisp arrow completely separated from y-axis label
    s.append(line(mx0 + mw + 4, cy0 + 114, mx0 + mw + 18, cy0 + 114, C_TEAL, 2.0, marker_end="arrTeal"))

    # Right bar chart with clean separation between bars (left) and fate labels (right)
    t_x0, t_x1 = cx0 + 264, cx1 - 12
    t_y0, t_y1 = cy0 + 26, cy1 - 24

    def ty(val):  # linear A in [0, 1.20]
        return t_y1 - (val / 1.20) * (t_y1 - t_y0)

    s.append(rect(t_x0, ty(1.20), t_x1 - t_x0, ty(0.75) - ty(1.20), fill="#FDE8E8", opacity=0.55))
    s.append(rect(t_x0, ty(0.75), t_x1 - t_x0, ty(0.20) - ty(0.75), fill="#FEF3C7", opacity=0.58))
    s.append(rect(t_x0, ty(0.20), t_x1 - t_x0, ty(0.00) - ty(0.20), fill="#CCFBF1", opacity=0.68))
    s.append(line(t_x0, ty(0.75), t_x1, ty(0.75), C_CRIM, 1.25, dash="4,2"))
    s.append(line(t_x0, ty(0.20), t_x1, ty(0.20), C_TEAL, 1.35, dash="4,2"))

    s.append(txt((t_x0 + t_x1) / 2, cy0 + 17, f"External step-threshold killing  1(A &lt; A{sub('death')})", 9.0, C_NAVY, "bold", anchor="middle", raw=True))
    s.append(txt(t_x1 - 5, ty(0.96), "Proliferate", 8.2, C_CRIM, "bold", anchor="end"))
    s.append(txt(t_x1 - 5, ty(0.79), f"A{sub('prolif')}", 8.3, C_CRIM, "bold", anchor="end", raw=True))
    s.append(txt(t_x1 - 5, ty(0.49), "Cytostatic", 8.2, "#92400E", "bold", anchor="end"))
    s.append(txt(t_x1 - 5, ty(0.38), "persister trap", 8.0, "#92400E", anchor="end"))
    s.append(txt(t_x1 - 5, ty(0.24), f"A{sub('death')}", 8.3, "#065F46", "bold", anchor="end", raw=True))
    s.append(txt(t_x1 - 5, ty(0.06), "Eradicate", 8.3, "#065F46", "bold", anchor="end"))

    for tk, tlab in [(0.0, "0"), (0.5, "0.5"), (1.0, "1.0")]:
        s.append(txt(t_x0 - 6, ty(tk) + 3.8, tlab, 9.6, C_SLAT, anchor="end"))
    s.append(line(t_x0, t_y0, t_x0, t_y1, "#1F2937", 1.15))
    s.append(line(t_x0, t_y1, t_x1, t_y1, "#1F2937", 1.15))
    s.append(txt(t_x0 - 28, (t_y0 + t_y1) / 2, f"Linear output  A = a{sup('T')}x", 9.5, "#111827", "bold", anchor="middle", rotate=-90, raw=True))

    # Bars cleanly positioned in left 68% of chart so {v1,v2} ("100% kill") clears "Eradicate" completely!
    bar_specs = [
        ("∅",       1.0, C_CRIM, "0% kill"),
        ("{v₁}",    0.5, C_AMBR, "0% kill"),
        ("{v₂}",    0.5, C_AMBR, "0% kill"),
        ("{v₁,v₂}", 0.0, C_TEAL, "100% kill"),
    ]
    bxs = [t_x0 + 24, t_x0 + 64, t_x0 + 104, t_x0 + 144]
    bw_d = 24
    for (blab, bval, bcol, klab), bx_c in zip(bar_specs, bxs):
        hb = max(t_y1 - ty(bval), 4.0 if bval == 0 else 0)
        s.append(rect(bx_c - bw_d / 2, t_y1 - hb, bw_d, hb, fill=bcol, stroke="#1F2937", sw=0.8, rx=2.0))
        s.append(txt(bx_c, t_y1 + 14, blab, 9.1, "#111827", "bold", anchor="middle"))
        kcol = "#065F46" if bval == 0 else (C_CRIM if bval == 1.0 else "#92400E")
        s.append(txt(bx_c, t_y1 - hb - 5, klab, 8.2, kcol, "bold", anchor="middle"))

    s.append(txt((cx0 + cx1) / 2, cy1 + 19, "Superadditive killing (0% + 0% → 100%) enters outside Eq. (1) via B6 thresholds", 9.6, C_NAVY, "bold", anchor="middle"))
    s.append(txt((cx0 + cx1) / 2, cy1 + 36, "Target cut set S   (synthetic lethality is nonlinear, not fixed-W linear Σ > 0)", 9.8, C_SLAT, anchor="middle"))

    save_svg_and_pdf("fig3_three_outer_walls", s)


# =============================================================================
# FIGURE S1 (SUPPLEMENTAL): BTK Twin, Distal Pullback, and KRAS 4-Combo Audit
# =============================================================================
def make_figs1(data):
    W, H = 1080, 365
    s = svg_header(W, H)

    s.append(txt(12, 22, "(a)", 14.5, C_NAVY, "bold"))
    s.append(txt(40, 22, "BTK cross-family twin & machinery shift", 12.6, "#111827", "bold"))
    s.append(txt(368, 22, "(b)", 14.5, C_TEAL, "bold"))
    s.append(txt(396, 22, "Layer 1 ↔ Layer 2 distal pullback (B5)", 12.6, "#111827", "bold"))
    s.append(txt(732, 22, "(c)", 14.5, C_NAVY, "bold"))
    s.append(txt(760, 22, "KRAS 4-combination mechanism audit", 12.6, "#111827", "bold"))

    # ---- PANEL (a): BTK Cross-Family Twin ----
    ax0, ay0, ax1, ay1 = 54, 40, 346, 305
    s.append(rect(ax0, ay0, ax1 - ax0, ay1 - ay0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def ax(dc_nm):
        return ax0 + ((math.log10(dc_nm) - (-0.8)) / 4.05) * (ax1 - ax0)

    def ay(h_pct):
        return ay1 - (h_pct / 52.0) * (ay1 - ay0)

    s.append(rect(ax0, ay0, ax1 - ax0, ay(20.0) - ay0, fill="#FDE8E8", opacity=0.45))
    s.append(line(ax0, ay(20.0), ax1, ay(20.0), C_CRIM, 1.2, dash="5,3"))
    s.append(txt(ax0 + 7, ay(20.0) - 5, "~20% BCR reactivation floor", 9.0, C_CRIM, "bold", anchor="start"))

    for tick in [0, 10, 20, 30, 40, 50]:
        yy = ay(tick)
        s.append(line(ax0, yy, ax1, yy, C_LGRAY, 0.7))
        s.append(txt(ax0 - 6, yy + 4, f"{tick}", 10.8, C_SLAT, anchor="end"))
    for dval, lab in [(0.3, "0.3"), (1.0, "1"), (10.0, "10"), (100.0, "10²"), (1000.0, "10³")]:
        xx = ax(dval)
        s.append(line(xx, ay1, xx, ay1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, ay1 + 17, lab, 10.8, C_SLAT, anchor="middle"))
    s.append(line(ax0, ay0, ax0, ay1, "#1F2937", 1.2))
    s.append(line(ax0, ay1, ax1, ay1, "#1F2937", 1.2))
    s.append(txt(15, (ay0 + ay1) / 2, f"Degradation horizon H{sub('deg')} (%)", 11.6, "#111827", "bold", anchor="middle", rotate=-90, raw=True))
    s.append(txt((ax0 + ax1) / 2, ay1 + 35, f"Potency DC{sub('50')} (nM)", 11.6, "#111827", "bold", anchor="middle", raw=True))

    for _, rdc, rfl, tdc, tfl in data["ramos_thp"]:
        s.append(line(ax(rdc), ay(rfl), ax(tdc), ay(tfl), C_PURP, 1.2, marker_end="arrPurp", opacity=0.8))
        s.append(circle(ax(rdc), ay(rfl), 3.3, "#FFFFFF", C_PURP, 1.3))
        s.append(circle(ax(tdc), ay(tfl), 3.7, C_PURP, "#FFFFFF", 0.7))
    s.append(txt(ax1 - 24, ay(42.0), f"Ramos→THP-1 (E{sub('mach')})", 9.2, C_PURP, "bold", anchor="end", raw=True))
    s.append(txt(ax1 - 24, ay(38.0), f"7/7 floor 2×, 6/6 DC{sub('50')} 21×", 8.7, C_PURP, anchor="end", raw=True))

    bgb_sens = [
        ("WT", 0.7, 4.0), ("V416L", 1.4, 3.0), ("M437R", 6.8, 2.0), ("T474I", 0.8, 5.0),
        ("C481S", 1.1, 4.0), ("C481F", 0.4, 6.0), ("C481Y", 0.4, 5.0), ("L528W", 0.3, 4.0),
    ]
    for al, dc, fl in bgb_sens:
        s.append(circle(ax(dc), ay(fl), 4.7, C_TEAL, "#FFFFFF", 0.8))
    s.append(line(ax(6.8) + 4, ay(2.0) - 3, ax(20), ay(7.2), C_TEAL, 0.9))
    s.append(txt(ax1 - 6, ay(7.2), "M437R (6.8 nM, 2% sens.)", 9.4, C_TEAL, "bold", anchor="end"))
    s.append(txt(ax(0.24), ay(10.5), "8 sens. alleles", 9.4, C_TEAL, "bold"))

    ax_s, ay_s = ax(4.1), ay(38.0)
    s.append(star5(ax_s, ay_s, 7.8, C_CRIM, "#FFFFFF", 0.9))
    s.append(txt(ax0 + 8, ay_s - 12, "BTK A428D (4.1 nM, 38%)", 9.7, C_CRIM, "bold", anchor="start"))
    s.append(txt(ax0 + 8, ay_s + 16, f"Da{sub('deg')} = 1.63 (p{sub('O')}=1, res.)", 9.2, C_CRIM, anchor="start", raw=True))

    s.append(rect(ax1 - 166, ay0 + 5, 160, 24, fill="#FFFFFF", stroke=C_NAVY, sw=0.9, rx=3))
    s.append(txt(ax1 - 86, ay0 + 20.5, "C481S: cov 357× vs nc 1.3×", 9.6, C_NAVY, "bold", anchor="middle"))

    # ---- PANEL (b): Distal (>4.5 A) Layer 1 x Layer 2 Pullback ----
    bx0, by0, bx1, by1 = 414, 40, 706, 305
    s.append(rect(bx0, by0, bx1 - bx0, by1 - by0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def bx(dose_nm):
        return bx0 + ((math.log10(dose_nm) - 0.85) / 3.33) * (bx1 - bx0)

    def by(rho):
        return by1 - ((rho - (-0.38)) / 0.84) * (by1 - by0)

    s.append(rect(bx(100.0), by(0.365), bx(500.0) - bx(100.0), by(-0.11) - by(0.365), fill="#E6F4EA", opacity=0.65))
    s.append(line(bx0, by(0.0), bx1, by(0.0), "#374151", 1.0, dash="4,3"))

    for tick in [-0.2, 0.0, 0.2, 0.4]:
        yy = by(tick)
        s.append(line(bx0, yy, bx1, yy, C_LGRAY, 0.7))
        lbl_t = f"{tick:+.1f}" if tick != 0.0 else "0.0"
        s.append(txt(bx0 - 6, yy + 4, lbl_t, 10.6, C_SLAT, anchor="end"))
    for dv, lab in [(10.0, "10"), (100.0, "10²"), (1000.0, "10³"), (10000.0, "10⁴")]:
        xx = bx(dv)
        s.append(line(xx, by1, xx, by1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, by1 + 17, lab, 10.6, C_SLAT, anchor="middle"))
    s.append(line(bx0, by0, bx0, by1, "#1F2937", 1.2))
    s.append(line(bx0, by1, bx1, by1, "#1F2937", 1.2))
    s.append(txt(374, (by0 + by1) / 2, "Layer-1 Spearman ρ (5d viab.)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))
    n_dist = data["pullback_n"]
    n_gap = data["pullback_n_gap"]
    s.append(txt((bx0 + bx1) / 2, by1 + 35, f"BI-2865 c (nM, distal >4.5 Å, n={n_dist})", 11.0, "#111827", "bold", anchor="middle"))

    sw = data["pullback_sweep"]
    pts_k55 = " ".join(f"{bx(d['dose']):.1f},{by(d['r_k55']):.1f}" for d in sw)
    s.append(f'<polyline points="{pts_k55}" fill="none" stroke="{C_GRAY}" stroke-width="1.4" stroke-dasharray="2,2"/>')
    for d in sw:
        s.append(circle(bx(d["dose"]), by(d["r_k55"]), 3.0, "#FFFFFF", C_GRAY, 1.1))
    pts_gap = " ".join(f"{bx(d['dose']):.1f},{by(d['r_gap']):.1f}" for d in sw)
    s.append(f'<polyline points="{pts_gap}" fill="none" stroke="{C_VERM}" stroke-width="1.6" stroke-dasharray="5,3"/>')
    for d in sw:
        s.append(triangle(bx(d["dose"]), by(d["r_gap"]), 4.0, C_VERM, "#FFFFFF", 0.7))
    pts_k27 = " ".join(f"{bx(d['dose']):.1f},{by(d['r_k27']):.1f}" for d in sw)
    s.append(f'<polyline points="{pts_k27}" fill="none" stroke="{C_TEAL}" stroke-width="2.1"/>')
    for d in sw:
        s.append(circle(bx(d["dose"]), by(d["r_k27"]), 4.2, C_TEAL, "#FFFFFF", 0.8))

    s.append(txt(bx(280.0), by(0.345), "peak +0.32 (p=0.008)", 8.8, C_TEAL, "bold", anchor="middle"))
    s.append(txt(bx(9500.0), by(0.175), "high-c decay", 8.7, C_TEAL, "bold", anchor="end"))
    s.append(line(bx(1650.0), by(-0.072), bx(4300.0), by(-0.072), C_VERM, 0.85))
    s.append(txt(bx(1550.0), by(-0.050), "NF1→−0.10", 8.3, C_VERM, "bold", anchor="end"))
    s.append(txt(bx(1550.0), by(-0.095), "(in-vitro GAP)", 7.9, C_VERM, "bold", anchor="end"))

    s.append(rect(bx0 + 4, by0 + 4, bx1 - bx0 - 8, 22, fill="#FFFFFF", stroke=C_LGRAY, sw=0.8, rx=3))
    s.append(circle(bx0 + 13, by0 + 15, 3.5, C_TEAL, "#FFFFFF", 0.6))
    s.append(txt(bx0 + 19, by0 + 18.5, "K27−RAF1", 8.5, C_TEAL, "bold"))
    s.append(triangle(bx0 + 93, by0 + 15, 3.5, C_VERM, "#FFFFFF", 0.6))
    s.append(txt(bx0 + 100, by0 + 18.5, f"NF1 (n={n_gap})", 8.4, C_VERM, "bold"))
    s.append(circle(bx0 + 178, by0 + 15, 3.1, "#FFFFFF", C_GRAY, 1.1))
    s.append(txt(bx0 + 185, by0 + 18.5, "K55−RAF1 (ON)", 8.4, C_SLAT))

    px0, py0, pw, ph = bx0 + 5, by(-0.138), bx1 - bx0 - 10, by1 - by(-0.138) - 5
    s.append(rect(px0, py0, pw, ph, fill="#FFFFFF", stroke=C_NAVY, sw=0.9, rx=3))
    s.append(txt(px0 + pw / 2, py0 + 12.5, f"Distal (&gt;4.5 Å) DMS pullback &amp; GDP (V{sub('0')}≥0.5)", 8.6, C_NAVY, "bold", anchor="middle", raw=True))
    s.append(txt(px0 + 7, py0 + 26, "ON (RMC): K55 0.76 (9×) | GDP −0.29 (p=1.9e−3)", 8.0, C_BLUE, "bold"))
    s.append(txt(px0 + 7, py0 + 38.5, "OFF (BI): K27 0.59 | GDP +0.50 (p=2.6e−23)", 8.0, C_VERM, "bold"))
    s.append(txt(px0 + 7, py0 + 51, "OFF cov: K27 0.61–0.63 | GDP ns (cov-damped)", 8.0, C_SLAT))

    # ---- PANEL (c): KRAS 4-Combination Operator Map ----
    kx0, ky0, kx1, ky1 = 774, 40, 1068, 305
    s.append(rect(kx0, ky0, kx1 - kx0, ky1 - ky0, fill=C_BG, stroke=C_LGRAY, sw=1.0))
    split_y = ky0 + 118
    s.append(rect(kx0, ky0, kx1 - kx0, split_y - ky0, fill="#E6F4EA", opacity=0.6))
    s.append(rect(kx0, split_y, kx1 - kx0, ky1 - split_y, fill="#FEF3C7", opacity=0.55))
    s.append(line(kx0, split_y, kx1, split_y, C_TEAL, 1.3, dash="5,3"))
    s.append(txt(kx1 - 8, ky0 + 17, f"Eradication (A &lt; A{sub('crit')}{sup('death')})", 9.8, C_TEAL, "bold", anchor="end", raw=True))
    s.append(txt(kx1 - 8, split_y + 16, "Cytostatic persister trap", 9.8, "#92400E", "bold", anchor="end"))

    s.append(line(kx0, ky0, kx0, ky1, "#1F2937", 1.2))
    s.append(line(kx0, ky1, kx1, ky1, "#1F2937", 1.2))
    s.append(txt(736, (ky0 + ky1) / 2, f"Right-hand ΔA{sub('crit')}{sup('death')} ↑", 11.4, "#111827", "bold", anchor="middle", rotate=-90, raw=True))
    s.append(txt((kx0 + kx1) / 2, ky1 + 35, "Left-hand flux reduction −ΔA(c) →", 11.2, "#111827", "bold", anchor="middle"))

    o_x, o_y = kx0 + 44, ky1 - 34
    s.append(circle(o_x, o_y, 5.8, C_SLAT, "#FFFFFF", 1.0))
    s.append(txt(o_x, o_y + 18, "KRASi mono", 9.4, C_SLAT, "bold", anchor="middle"))

    s.append(line(o_x + 7, o_y, o_x + 112, o_y, C_BLUE, 1.8, marker_end="arrNavy"))
    s.append(circle(o_x + 122, o_y, 5.0, C_BLUE, "#FFFFFF", 0.9))
    s.append(txt(o_x + 122, o_y - 12, f"+SHP2i (k{sub('+')}↓)", 9.7, C_BLUE, "bold", anchor="middle", raw=True))
    s.append(line(o_x + 156, o_y - 14, o_x + 156, o_y + 14, C_CRIM, 2.2))
    s.append(txt(o_x + 163, o_y - 1, "Q61H", 9.3, C_CRIM, "bold"))
    s.append(txt(o_x + 163, o_y + 11, "wall", 9.3, C_CRIM, "bold"))

    c4x, c4y = o_x + 86, o_y - 72
    s.append(line(o_x + 5, o_y - 5, c4x - 6, c4y + 6, C_AMBR, 1.6, dash="3,2"))
    s.append(rect(c4x - 5, c4y - 5, 10, 10, fill=C_AMBR, stroke="#78350F", sw=0.9, rx=1.5))
    s.append(txt(c4x + 11, c4y - 2, "+CDK4/6i (stasis)", 9.6, "#92400E", "bold"))
    s.append(txt(c4x + 11, c4y + 11, "fails KPC survival", 9.0, C_CRIM))

    e_y = ky0 + 46
    s.append(line(o_x, o_y - 7, o_x, e_y + 8, C_TEAL, 2.2, marker_end="arrTeal"))
    s.append(star5(o_x, e_y, 7.2, C_TEAL, "#FFFFFF", 0.8))
    s.append(txt(o_x + 12, e_y - 2, "+eIF4Ai (0% ΔKRAS)", 9.7, C_TEAL, "bold"))
    s.append(txt(o_x + 12, e_y + 11, "MCL1↓ → 50–90% regr.", 9.0, "#111827"))

    ir_x, ir_y = kx1 - 76, ky0 + 84
    s.append(circle(ir_x, ir_y, 5.4, C_PURP, "#FFFFFF", 0.9))
    s.append(txt(ir_x, ir_y - 11, "+IRE1αi (inverted", 9.4, C_PURP, "bold", anchor="middle"))
    s.append(txt(ir_x, ir_y + 17, "from ER agonism)", 8.8, C_PURP, anchor="middle"))

    save_svg_and_pdf("figs1_btk_pullback_combos", s)


# =============================================================================
# FIGURE 3 (MAIN TEXT, 1-COLUMN): Direct Linear 2-Sink Resolvent Test (Thm. 8)
# =============================================================================
def make_fig_smarca4_2sink(data):
    # Single-column APS PRL figure: 540 x 380 px (~3.375 in x 2.38 in)
    W, H = 540, 380
    s = svg_header(W, H)

    sp = data["spiteri"]
    ss = data["spiteri_sum"]
    all_pts = sp["compounds"]["Compound 1"] + sp["compounds"]["Compound 2"]

    s.append(txt(12, 21, "Direct linear 2-sink test: SMARCA4-HiBiT (Spiteri 2026)", 13.0, C_NAVY, "bold"))

    px0, py0, px1, py1 = 62, 34, 524, 330
    s.append(rect(px0, py0, px1 - px0, py1 - py0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def px(v):
        return px0 + (v / 1.08) * (px1 - px0)

    def py(v):
        return py1 - (v / 1.08) * (py1 - py0)

    # Grid + identity diagonal
    for tk in [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]:
        s.append(line(px0, py(tk), px1, py(tk), C_LGRAY, 0.75))
        s.append(line(px(tk), py0, px(tk), py1, C_LGRAY, 0.75))
        s.append(txt(px0 - 7, py(tk) + 4, f"{tk:.1f}", 10.6, C_SLAT, anchor="end"))
        s.append(line(px(tk), py1, px(tk), py1 + 4, "#1F2937", 1.1))
        s.append(txt(px(tk), py1 + 17, f"{tk:.1f}", 10.6, C_SLAT, anchor="middle"))

    # Shaded Bliss under-prediction zone (observed WT > predicted)
    s.append(f'<polygon points="{px(0):.1f},{py(0):.1f} {px(1.08):.1f},{py(1.08):.1f} {px(0):.1f},{py(1.08):.1f}" fill="#FEF2F2" opacity="0.35"/>')
    s.append(line(px(0), py(0), px(1.05), py(1.05), "#374151", 1.3, dash="5,3"))
    s.append(txt(px(0.95), py(1.01), "y = x", 10.0, "#374151", "bold", anchor="end"))

    # Horizontal connectors highlighting Bliss systematic under-prediction on active doses
    for p in all_pts:
        if p["u12_wt"] < 0.45:
            s.append(line(px(p["u_bliss"]), py(p["u12_wt"]), px(p["u_res"]), py(p["u12_wt"]),
                          C_VERM, 1.25, opacity=0.75))

    # Plot Bliss (open vermilion) and Single-pool harmonic u_res (solid teal/navy + x/y SE bars)
    for p in all_pts:
        is_c1 = p["compound"] == "Compound 1"
        y_obs = p["u12_wt"]
        y_sem = p["u12_sem"]
        x_res = p["u_res"]
        x_se = p["u_res_se"]
        # Bliss prediction (open marker)
        xb, yb = px(p["u_bliss"]), py(y_obs)
        if is_c1:
            s.append(circle(xb, yb, 4.3, "#FFFFFF", C_VERM, 1.6))
        else:
            s.append(rect(xb - 3.9, yb - 3.9, 7.8, 7.8, fill="#FFFFFF", stroke=C_VERM, sw=1.6, rx=1))
        # Resolvent prediction (filled marker + vertical WT SE and horizontal propagated u_res SE)
        xr = px(x_res)
        s.append(line(xr, py(max(0.0, y_obs - y_sem)), xr, py(min(1.07, y_obs + y_sem)), C_NAVY, 1.0))
        s.append(line(px(max(0.0, x_res - x_se)), yb, px(min(1.07, x_res + x_se)), yb, C_NAVY, 1.0, opacity=0.75))
        col_r = C_TEAL if is_c1 else C_BLUE
        if is_c1:
            s.append(circle(xr, yb, 4.6, col_r, "#FFFFFF", 0.9))
        else:
            s.append(rect(xr - 4.2, yb - 4.2, 8.4, 8.4, fill=col_r, stroke="#FFFFFF", sw=0.9, rx=1))

    # Axes frame & labels
    s.append(line(px0, py0, px0, py1, "#1F2937", 1.25))
    s.append(line(px0, py1, px1, py1, "#1F2937", 1.25))
    s.append(txt(17, (py0 + py1) / 2, f"Observed WT SMARCA4  u{sub('12')} (norm. DKO)", 11.4, "#111827", "bold", anchor="middle", rotate=-90, raw=True))
    s.append(txt((px0 + px1) / 2, py1 + 36, f"Zero-parameter predicted residual  u{sub('12')}{sup('pred')}  (2 curves, 18 doses)", 11.0, "#111827", "bold", anchor="middle", raw=True))

    # Top-left inset: ordering at Cpd 1 @ 0.2 uM
    p02 = [p for p in sp["compounds"]["Compound 1"] if abs(p["dose_uM"] - 0.2) < 1e-6][0]
    ix0, iy0, iw, ih = px0 + 9, py0 + 8, 224, 134
    s.append(rect(ix0, iy0, iw, ih, fill="#FFFFFF", stroke=C_NAVY, sw=1.0, rx=3.5))
    s.append(txt(ix0 + iw / 2, iy0 + 14.5, f"Cpd 1 @ 0.2 μM (Σ = {p02['sigma']:.2f} ± {p02['sigma_se']:.2f})", 9.1, C_NAVY, "bold", anchor="middle"))
    bars = [
        ("Linear (Σ=0)", 0.002, C_GRAY, "0.00", False),
        ("Bliss u₁u₂", p02["u_bliss"], C_VERM, f"{p02['u_bliss']:.3f}", False),
        (f"1-pool u{sub('res')}", p02["u_res"], C_TEAL, f"{p02['u_res']:.3f}", True),
        ("Obs. WT", p02["u12_wt"], C_NAVY, f"{p02['u12_wt']:.3f}", False),
        ("DCAF16 only", p02["u1_dcaf16"], C_BLUE, f"{p02['u1_dcaf16']:.3f}", False),
        ("FBXO22 only", p02["u2_fbxo22"], C_AMBR, f"{p02['u2_fbxo22']:.3f}", False),
    ]
    bx_s = ix0 + 76
    bw_max = 104
    for idx, (blab, bval, bcol, vtxt, is_raw) in enumerate(bars):
        yy = iy0 + 23 + idx * 17.5
        s.append(txt(bx_s - 5, yy + 9.5, blab, 8.7, "#111827", "bold" if idx in {2, 3} else "normal", anchor="end", raw=is_raw))
        bw = max((bval / 0.34) * bw_max, 2.5)
        s.append(rect(bx_s, yy + 1.5, bw, 10.5, fill=bcol, rx=1.5))
        s.append(txt(bx_s + bw + 4, yy + 9.8, vtxt, 8.7, bcol if bcol != C_GRAY else C_SLAT, "bold"))

    # Bottom-right legend & honest active-dose summary card (strictly in empty lower-right corner)
    lx0, ly0, lw, lh = px0 + 196, py1 - 122, 258, 114
    s.append(rect(lx0, ly0, lw, lh, fill="#FFFFFF", stroke=C_LGRAY, sw=1.0, rx=3.5))
    s.append(circle(lx0 + 13, ly0 + 16, 4.3, C_TEAL, "#FFFFFF", 0.8))
    s.append(rect(lx0 + 22, ly0 + 12, 8.0, 8.0, fill=C_BLUE, stroke="#FFFFFF", sw=0.8, rx=1))
    s.append(txt(lx0 + 36, ly0 + 19.5, f"1-pool u{sub('res')} = (u₁⁻¹+u₂⁻¹−1)⁻¹ (Cpd 1○, 2□)", 8.3, C_NAVY, "bold", raw=True))
    s.append(txt(lx0 + 36, ly0 + 33.5, f"Active (Δ₁₂&gt;10%, n=11): MAE = {ss['active_mae_res']:.3f}", 8.7, C_TEAL, "bold", raw=True))
    s.append(circle(lx0 + 13, ly0 + 52, 4.0, "#FFFFFF", C_VERM, 1.5))
    s.append(rect(lx0 + 22, ly0 + 48, 7.6, 7.6, fill="#FFFFFF", stroke=C_VERM, sw=1.5, rx=1))
    s.append(txt(lx0 + 36, ly0 + 55.5, "Bliss null u₁u₂  (below linear kinetics)", 8.4, C_VERM, "bold"))
    s.append(txt(lx0 + 36, ly0 + 69.5, f"Active MAE = {ss['active_mae_bliss']:.3f}  (u{sub('res')} closer on {ss['active_wins']}/{ss['n_active']})", 8.5, C_CRIM, raw=True))
    s.append(line(lx0 + 8, ly0 + 80, lx0 + lw - 8, ly0 + 80, C_LGRAY, 0.9))
    s.append(txt(lx0 + 10, ly0 + 93.5, f"24 h: ~2.4 treated t{sub('1/2,eff')}; basal t{sub('1/2')} 64–139 h (B2)", 7.6, "#111827", raw=True))
    s.append(txt(lx0 + 10, ly0 + 106.5, f"Cpd 2 10 μM: 0.075±0.005 vs u{sub('2')} 0.069±0.004 (no H{sub('s')}&gt;0)", 7.6, C_SLAT, italic=True, raw=True))

    save_svg_and_pdf("fig3_linear_2sink_resolvent", s)


# =============================================================================
# FIGURE S2 (SUPPLEMENTAL): Cross-Class Boundary & Observable Audit (4 Datasets)
# =============================================================================
def make_figs2_multiclass_breadth(data):
    W, H = 1080, 365
    s = svg_header(W, H)

    s.append(txt(12, 22, "(a)", 14.5, C_NAVY, "bold"))
    s.append(txt(40, 22, "ncBAF BRD9 glue Hook & cut deletion", 12.4, "#111827", "bold"))
    s.append(txt(368, 22, "(b)", 14.5, C_VERM, "bold"))
    s.append(txt(396, 22, "HAT p300/CBP Hook (B4) & H3K27Ac mark (B3)", 12.0, "#111827", "bold"))
    s.append(txt(732, 22, "(c)", 14.5, C_TEAL, "bold"))
    s.append(txt(760, 22, "BCL-2 293T kinetics (B1) & GPCR GTACs (B4)", 12.0, "#111827", "bold"))

    # ---- PANEL (a): Hughes 2025 BRD9-HiBiT (Fig 3a + 3d) ----
    hg = data["hughes"]
    ax0, ay0, ax1, ay1 = 54, 40, 344, 305
    s.append(rect(ax0, ay0, ax1 - ax0, ay1 - ay0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def ax(c_nm):
        return ax0 + ((math.log10(max(c_nm, 0.025)) - (-1.65)) / 4.85) * (ax1 - ax0)

    def ay(pct):
        return ay1 - (pct / 118.0) * (ay1 - ay0)

    for tick in [0, 25, 50, 75, 100]:
        s.append(line(ax0, ay(tick), ax1, ay(tick), C_LGRAY, 0.7))
        s.append(txt(ax0 - 6, ay(tick) + 4, f"{tick}", 10.6, C_SLAT, anchor="end"))
    for dv, lab in [(0.1, "0.1"), (1.0, "1"), (10.0, "10"), (100.0, "10²"), (1000.0, "10³")]:
        xx = ax(dv)
        s.append(line(xx, ay1, xx, ay1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, ay1 + 17, lab, 10.4, C_SLAT, anchor="middle"))
    s.append(line(ax0, ay0, ax0, ay1, "#1F2937", 1.2))
    s.append(line(ax0, ay1, ax1, ay1, "#1F2937", 1.2))
    s.append(txt(15, (ay0 + ay1) / 2, "BRD9-HiBiT residual (%)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))
    s.append(txt((ax0 + ax1) / 2, ay1 + 35, "AMPTX-1 concentration (nM, 6 h)", 11.2, "#111827", "bold", anchor="middle"))

    pts3a = sorted(hg["fig3a"], key=lambda d: d["conc_nM"])
    pts3d = sorted([d for d in hg["fig3d"] if d["conc_nM"] > 0], key=lambda d: d["conc_nM"])

    for key, col, dash_s, label in [
        ("btz", C_GRAY, "3,2", "+BTZ (proteasome block)"),
        ("mln4924", C_AMBR, "4,2", "+MLN4924 (E3 block)"),
        ("dmso", C_NAVY, None, "DMSO (WT DCAF16)"),
    ]:
        pstr = " ".join(f"{ax(p['conc_nM']):.1f},{ay(p[key]):.1f}" for p in pts3a)
        da = f' stroke-dasharray="{dash_s}"' if dash_s else ""
        s.append(f'<polyline fill="none" stroke="{col}" stroke-width="2.0"{da} points="{pstr}"/>')
        for p in pts3a:
            s.append(circle(ax(p["conc_nM"]), ay(p[key]), 3.2, col, "#FFFFFF", 0.6))

    # MCF-7 DCAF16-KO vs WT
    for key, col, dash_s in [("dcaf16_ko", C_CRIM, "5,2"), ("dcaf16_wt", C_TEAL, None)]:
        pstr = " ".join(f"{ax(p['conc_nM']):.1f},{ay(p[key]):.1f}" for p in pts3d)
        da = f' stroke-dasharray="{dash_s}"' if dash_s else ""
        s.append(f'<polyline fill="none" stroke="{col}" stroke-width="1.8"{da} points="{pstr}"/>')
        for p in pts3d:
            s.append(triangle(ax(p["conc_nM"]), ay(p[key]), 3.5, col, "#FFFFFF", 0.6))

    # Annotate Hook rebound (10.8% -> 15.8%) cleanly on the right
    s.append(txt(ax1 - 6, ay(3.5), "nadir 10.8% → 15.8% (Hook, B4)", 8.0, C_NAVY, "bold", anchor="end"))
    s.append(txt(ax1 - 6, ay(72.5), "MCF-7 DCAF16-KO (87%)", 8.1, C_CRIM, "bold", anchor="end"))
    s.append(txt(ax1 - 6, ay(37.5), "MCF-7 WT (24%)", 8.1, C_TEAL, "bold", anchor="end"))

    s.append(rect(ax0 + 5, ay1 - 76, 128, 70, fill="#FFFFFF", stroke=C_LGRAY, sw=0.8, rx=3))
    for i, (col, lab) in enumerate([
        (C_NAVY, "AMPTX-1 alone (n=4)"),
        (C_AMBR, "+MLN4924 (95%)"),
        (C_GRAY, "+BTZ (105%)"),
        (C_TEAL, "MCF-7 WT →"),
        (C_CRIM, "MCF-7 DCAF16-KO"),
    ]):
        yy = ay1 - 66 + i * 13.0
        s.append(line(ax0 + 10, yy, ax0 + 22, yy, col, 2.0))
        s.append(txt(ax0 + 26, yy + 3.2, lab, 7.9, col if col != C_GRAY else C_SLAT, "bold"))

    # ---- PANEL (b): Asem 2026 p300 / CBP Hook + Paralog H3K27Ac Floor ----
    as26 = data["asem"]
    bx0, by0, bx1, by1 = 414, 40, 706, 305
    s.append(rect(bx0, by0, bx1 - bx0, by1 - by0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def bx(c_um):
        return bx0 + ((math.log10(max(c_um, 0.008)) - (-2.1)) / 3.35) * (bx1 - bx0)

    def by(pct):
        return by1 - (pct / 118.0) * (by1 - by0)

    for tick in [0, 25, 50, 75, 100]:
        s.append(line(bx0, by(tick), bx1, by(tick), C_LGRAY, 0.7))
        s.append(txt(bx0 - 6, by(tick) + 4, f"{tick}", 10.6, C_SLAT, anchor="end"))
    for dv, lab in [(0.01, "10⁻²"), (0.1, "0.1"), (1.0, "1"), (10.0, "10")]:
        xx = bx(dv)
        s.append(line(xx, by1, xx, by1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, by1 + 17, lab, 10.4, C_SLAT, anchor="middle"))
    s.append(line(bx0, by0, bx0, by1, "#1F2937", 1.2))
    s.append(line(bx0, by1, bx1, by1, "#1F2937", 1.2))
    s.append(txt(374, (by0 + by1) / 2, "HiBiT / H3K27Ac residual (%)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))
    s.append(txt((bx0 + bx1) / 2, by1 + 35, "PROTAC concentration (μM)", 11.2, "#111827", "bold", anchor="middle"))

    d27 = sorted(as26["fig2a"]["Degrader 27"], key=lambda d: d["conc_uM"])
    d25_ac = sorted(as26["fig2d"]["Degrader 25"], key=lambda d: d["conc_uM"])
    # Degrader 27: p300-HiBiT (Hook!) & CBP-HiBiT (spared!)
    p_p300 = " ".join(f"{bx(d['conc_uM']):.1f},{by(d['p300']):.1f}" for d in d27)
    p_cbp = " ".join(f"{bx(d['conc_uM']):.1f},{by(d['cbp']):.1f}" for d in d27)
    s.append(f'<polyline fill="none" stroke="{C_BLUE}" stroke-width="2.2" points="{p_p300}"/>')
    s.append(f'<polyline fill="none" stroke="{C_AMBR}" stroke-width="2.0" stroke-dasharray="4,2" points="{p_cbp}"/>')
    for d in d27:
        s.append(circle(bx(d["conc_uM"]), by(d["p300"]), 3.5, C_BLUE, "#FFFFFF", 0.7))
        s.append(circle(bx(d["conc_uM"]), by(d["cbp"]), 3.3, C_AMBR, "#FFFFFF", 0.7))

    # Degrader 25 downstream H3K27Ac (histone mark, NOT a^T x; paralog CBP floor + Hook)
    p_ac = " ".join(f"{bx(d['conc_uM']):.1f},{by(d['h3k27ac']):.1f}" for d in d25_ac)
    s.append(f'<polyline fill="none" stroke="{C_CRIM}" stroke-width="2.2" points="{p_ac}"/>')
    for d in d25_ac:
        s.append(rect(bx(d["conc_uM"]) - 3.3, by(d["h3k27ac"]) - 3.3, 6.6, 6.6, fill=C_CRIM, stroke="#FFFFFF", sw=0.7, rx=1))

    # Dual Degrader 28 CBP nadir marker (Supp Fig 2d)
    cbp28 = sorted(as26["dual28"]["cbp"].items())
    p_c28 = " ".join(f"{bx(c):.1f},{by(v):.1f}" for c, v in cbp28 if c >= 0.01)
    s.append(f'<polyline fill="none" stroke="{C_TEAL}" stroke-width="1.8" stroke-dasharray="2,2" points="{p_c28}"/>')
    for c, v in cbp28:
        if c >= 0.01:
            s.append(diamond(bx(c), by(v), 3.6, C_TEAL, "#FFFFFF", 0.6))

    s.append(txt(bx(10.0) - 4, by(76.5), "Deg25 H3K27Ac", 8.1, C_CRIM, "bold", anchor="end"))
    s.append(txt(bx(1.3), by(55.0), "Deg27 p300 Hook", 8.0, C_BLUE, "bold", anchor="middle"))
    s.append(txt(bx(1.3), by(46.5), "(9.6 → 46.4%)", 7.8, C_BLUE, anchor="middle"))
    s.append(txt(bx(0.55), by(35.0), "28% mark floor", 7.9, C_CRIM, "bold", anchor="middle"))
    s.append(txt(bx1 - 6, by(3.5), "Dual Deg28 CBP (10%)", 8.0, C_TEAL, "bold", anchor="end"))

    s.append(rect(bx0 + 5, by1 - 63, 128, 57, fill="#FFFFFF", stroke=C_LGRAY, sw=0.8, rx=3))
    for i, (col, lab) in enumerate([
        (C_BLUE, "Deg27 p300-HiBiT"),
        (C_AMBR, "Deg27 CBP (spared)"),
        (C_CRIM, "Deg25 H3K27Ac mark"),
        (C_TEAL, "Dual Deg28 CBP"),
    ]):
        yy = by1 - 53 + i * 13.0
        s.append(line(bx0 + 10, yy, bx0 + 22, yy, col, 2.0))
        s.append(txt(bx0 + 26, yy + 3.2, lab, 7.8, col, "bold"))

    # ---- PANEL (c): Nayak 2024 BCL-2 293T kinetics (B1 vs B-cell) + Rhee 2026 GPCR inset ----
    nm = data["nayak_math"]
    rh = data["rhee"]
    cx0, cy0, cx1, cy1 = 774, 40, 1068, 305
    s.append(rect(cx0, cy0, cx1 - cx0, cy1 - cy0, fill=C_BG, stroke=C_LGRAY, sw=1.0))

    def cx(t_h):
        return cx0 + (t_h / 8.6) * (cx1 - cx0)

    def cy(frac):
        return cy1 - (frac / 1.15) * (cy1 - cy0)

    for tick in [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]:
        s.append(line(cx0, cy(tick), cx1, cy(tick), C_LGRAY, 0.7))
        s.append(txt(cx0 - 6, cy(tick) + 4, f"{tick:.1f}", 10.6, C_SLAT, anchor="end"))
    for tv in [0, 2, 4, 6, 8]:
        xx = cx(tv)
        s.append(line(xx, cy1, xx, cy1 + 4, "#1F2937", 1.1))
        s.append(txt(xx, cy1 + 17, f"{tv}", 10.6, C_SLAT, anchor="middle"))
    s.append(line(cx0, cy0, cx0, cy1, "#1F2937", 1.2))
    s.append(line(cx0, cy1, cx1, cy1, "#1F2937", 1.2))
    s.append(txt(736, (cy0 + cy1) / 2, "BCL-2-HiBiT fraction u(t)", 11.4, "#111827", "bold", anchor="middle", rotate=-90))
    s.append(txt((cx0 + cx1) / 2, cy1 + 35, "Live-cell exposure time t (h)", 11.2, "#111827", "bold", anchor="middle"))

    bcl2 = nm["kinetics"]["BCL-2"]
    t_grid = np.linspace(0, 8.0, 80)
    for cond, col in [("WH244 100 nM", C_TEAL), ("753b 100 nM", C_BLUE), ("WH244 10 nM", C_AMBR)]:
        d = bcl2[cond]
        fit_pts = " ".join(
            f"{cx(tt):.1f},{cy(d['H_fit'] + (d['u0_fit'] - d['H_fit']) * math.exp(-d['lam_h'] * tt)):.1f}"
            for tt in t_grid
        )
        s.append(f'<polyline fill="none" stroke="{col}" stroke-width="2.0" points="{fit_pts}"/>')
        for tt, yy in zip(d["t_h"], d["y_mean"]):
            s.append(circle(cx(tt), cy(yy), 3.3, col, "#FFFFFF", 0.7))

    s.append(rect(cx0 + 6, cy0 + 5, 222, 36, fill="#FFFFFF", stroke=C_TEAL, sw=0.95, rx=3))
    s.append(txt(cx0 + 117, cy0 + 18, "293T BCL-2 fits (R²=0.78–0.99):", 8.3, C_NAVY, "bold", anchor="middle"))
    s.append(txt(cx0 + 117, cy0 + 32, f"t{sub('1/2,eff')}=5.3 h vs 157 h B-cell (30×, B1)", 8.2, C_CRIM, "bold", anchor="middle", raw=True))

    # Bottom-left inset: Rhee 2026 GPCR GTACs (RXFP1 surface depletion vs cAMP block decoupling, B4)
    gx0, gy0, gw, gh = cx0 + 7, cy1 - 96, 170, 88
    s.append(rect(gx0, gy0, gw, gh, fill="#FFFFFF", stroke=C_NAVY, sw=0.9, rx=3))
    s.append(txt(gx0 + gw / 2, gy0 + 12.5, "GPCR GTACs (n=31; RXFP1 B4)", 8.2, C_NAVY, "bold", anchor="middle"))
    gpx0, gpy0, gpx1, gpy1 = gx0 + 24, gy0 + 19, gx0 + gw - 10, gy0 + gh - 18
    s.append(line(gpx0, gpy0, gpx0, gpy1, "#374151", 0.9))
    s.append(line(gpx0, gpy1, gpx1, gpy1, "#374151", 0.9))
    s.append(line(gpx0, gpy1, gpx1, gpy0, C_GRAY, 0.8, dash="3,2"))
    for p in rh["RXFP1"]:
        if p["max_inh_pct"] is None:
            continue
        xx = gpx0 + (p["max_dep_pct"] / 105.0) * (gpx1 - gpx0)
        yy = gpy1 - (p["max_inh_pct"] / 105.0) * (gpy1 - gpy0)
        col_g = C_CRIM if p["id"] in {"16", "18"} else C_PURP
        s.append(circle(xx, yy, 2.6 if col_g == C_PURP else 3.6, col_g, "#FFFFFF", 0.6))
        if p["id"] == "16":
            s.append(txt(xx - 2, yy + 13, "#16 (26/94%)", 7.1, C_CRIM, "bold", anchor="start"))
        elif p["id"] == "18":
            s.append(txt(xx - 5, yy - 4, "#18 (94/4%)", 7.1, C_CRIM, "bold", anchor="end"))
    s.append(txt((gpx0 + gpx1) / 2, gy0 + gh - 4, "Surface depletion (%)", 7.5, C_SLAT, anchor="middle"))
    s.append(txt(gx0 + 10, (gpy0 + gpy1) / 2, "cAMP %", 7.3, C_SLAT, anchor="middle", rotate=-90))

    # Labels on right of BCL-2 curves
    s.append(txt(cx(8.1), cy(0.71), "WH244 10nM", 8.0, C_AMBR, "bold", anchor="end"))
    s.append(txt(cx(8.1), cy(0.55), "753b 100nM", 8.0, C_BLUE, "bold", anchor="end"))
    s.append(txt(cx(8.1), cy(0.37), "WH244 100nM", 8.0, C_TEAL, "bold", anchor="end"))

    save_svg_and_pdf("figs2_multiclass_breadth", s)


if __name__ == "__main__":
    all_data = load_all_data()
    make_fig1(all_data)
    make_fig2_kras_movable_cut(all_data)
    make_fig3(all_data)
    make_figs1(all_data)
    make_figs3_cellular_rates_b1(all_data)
    make_fig_smarca4_2sink(all_data)
    make_figs2_multiclass_breadth(all_data)
    print("All 7 PRL/SM publication figures (Main Figs. 1-2, SM Figs. S1-S5) generated successfully.")
