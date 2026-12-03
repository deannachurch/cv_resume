RES_NAME = dmc_resume
CV_NAME  = dmc_cv
XELATEX  = xelatex -interaction=nonstopmode -halt-on-error

.PHONY: all resume cv clean

# `make` builds the resume and the CV
all: resume cv

resume: $(RES_NAME).pdf

$(RES_NAME).pdf: $(RES_NAME).tex dmc-cv.cls $(wildcard sections/*.tex)
	$(XELATEX) $(RES_NAME)
	$(XELATEX) $(RES_NAME)

# `make cv` builds the CV (needs biber for the bibliography)
cv: $(CV_NAME).pdf

$(CV_NAME).pdf: $(CV_NAME).tex dmc-cv.cls dmc_bibliography.bib $(wildcard sections/*.tex)
	$(XELATEX) $(CV_NAME)
	biber $(CV_NAME)
	$(XELATEX) $(CV_NAME)
	$(XELATEX) $(CV_NAME)

# `make clean` removes LaTeX intermediate files (keeps PDFs)
clean:
	rm -f $(addprefix $(RES_NAME).,aux bcf log out run.xml) \
	      $(addprefix $(CV_NAME).,aux bbl bcf blg log out run.xml fls fdb_latexmk)
