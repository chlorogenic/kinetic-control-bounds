# Bilingual website checks

Run these commands from the repository root with Node.js 20 or later, Chrome, Python 3.10 or later, NumPy and SciPy. Set `CHROME_BIN` to an alternate Chromium executable if needed.

```sh
npm ci --prefix interactive/site-checks
node interactive/site-checks/check_rate.cjs index.html prl1_vertex_cuts/letter-v5/data/scan_exact.csv
python3 interactive/site-checks/verify_page.py . index.html
python3 interactive/site-checks/check_timing.py
```

- The browser checks cover both languages, 13 viewport widths, internal links, local PDFs and the generation, occupancy and bypass plots. For the two example networks, the tests compare seven rational references from Note I v5 and check all 24 combinations of six finite settings and four absolute error bounds. The limit is a separate display state.
- The Python comparison checks the rendered washout traces against the repository ODE solvers and the exposure intervals against rational arithmetic. It checks the RAF estimates against the archived dataset, verifies their sampling brackets and recalculates both TAK interpolations from the [source intensities](https://github.com/GMendiratta/RAF-PA/blob/main/Numerical_RAF_PA_Mechanisms/Fit_Karoulia_UnifiedModel.ipynb).
- The timing check compares peaks under a shared cascade and under changed filter rates.

These checks cover calculations and rendering. The generation times, pass rates and error bounds are illustrative.
