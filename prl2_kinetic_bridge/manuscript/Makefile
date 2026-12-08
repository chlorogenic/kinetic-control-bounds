.PHONY: all figures main supplemental clean verify

all: figures main supplemental verify

figures:
	python3 ../src/audit_real_washout_timeseries.py

main: main.pdf

main.pdf: main.tex references.bib figures/fig1_nonautonomous_phase.pdf figures/fig2_rebinding_taper_bounds.pdf figures/fig3_real_washout_falsification.pdf
	pdflatex -interaction=nonstopmode main.tex
	bibtex main
	pdflatex -interaction=nonstopmode main.tex
	pdflatex -interaction=nonstopmode main.tex

supplemental: supplemental.pdf

supplemental.pdf: supplemental.tex references.bib
	pdflatex -interaction=nonstopmode supplemental.tex
	bibtex supplemental
	pdflatex -interaction=nonstopmode supplemental.tex
	pdflatex -interaction=nonstopmode supplemental.tex

verify: main.pdf supplemental.pdf
	@echo "=== PAGE COUNT CHECK ==="
	@pdfinfo main.pdf | grep Pages
	@pdfinfo supplemental.pdf | grep Pages
	@echo "=== WARNING / OVERFULL CHECK (main.log) ==="
	@grep -E "Overfull|Underfull|Warning.*Reference|Warning.*Citation|Undefined" main.log || echo "0 warnings / 0 overfulls in main.log"

clean:
	rm -f *.aux *.bbl *.blg *.log *.out *.toc *Notes.bib
