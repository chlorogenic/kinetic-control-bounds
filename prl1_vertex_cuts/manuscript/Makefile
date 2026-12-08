# Build the 4-page APS Physical Review Letters manuscript and Supplemental Material PDF.

FIG_SCRIPT := ../src/generate_manuscript_figures.py
FIGS := figures/fig1_vertex_cut_and_sensitivity.pdf \
        figures/fig2_kras_movable_cut.pdf \
        figures/fig3_three_outer_walls.pdf \
        figures/figs1_btk_pullback_combos.pdf \
        figures/figs3_cellular_rates_b1.pdf \
        figures/fig3_linear_2sink_resolvent.pdf \
        figures/figs2_multiclass_breadth.pdf

.PHONY: all figures clean

all: figures main.pdf supplemental.pdf

figures: $(FIGS)

$(FIGS): $(FIG_SCRIPT)
	python3 $(FIG_SCRIPT)

main.pdf: main.tex $(FIGS)
	pdflatex -interaction=nonstopmode -halt-on-error main.tex
	pdflatex -interaction=nonstopmode -halt-on-error main.tex
	pdflatex -interaction=nonstopmode -halt-on-error main.tex

supplemental.pdf: supplemental.tex $(FIGS)
	pdflatex -interaction=nonstopmode -halt-on-error supplemental.tex
	pdflatex -interaction=nonstopmode -halt-on-error supplemental.tex

clean:
	rm -f *.aux *.log *.out *.toc *.bbl *.blg *.Notes.bib *Notes.bib *.synctex.gz
