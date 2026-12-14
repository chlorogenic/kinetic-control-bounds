# Bilingual website checks

Run these commands from the repository root with Node.js 20 or later, Chrome, Python 3.10 or later, NumPy and SciPy. Set `CHROME_BIN` to an alternate Chromium executable if needed.

```sh
npm ci --prefix interactive/site-checks
node interactive/site-checks/check_rate.cjs index.html prl1_vertex_cuts/letter-v5/data/scan_exact.csv
python3 interactive/site-checks/verify_page.py . index.html
python3 interactive/site-checks/check_timing.py
```

- The browser checks exercise the Chinese and English interfaces, 13 viewport widths, internal links, local PDFs and the coordinates of the generation, occupancy and bypass plots. The scan comparison uses seven rational reference values from Note I v5.
- The Python comparison checks the rendered washout traces against the repository ODE solvers, the exposure intervals against rational arithmetic and the RAF table against the archived dataset.
- The timing check compares peaks under a shared cascade and under changed filter rates.

These checks cover calculations and rendering. The generation times and pass rates are illustrative. No project throughput or model performance is inferred from them.
