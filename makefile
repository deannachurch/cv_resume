# Executive job materials. `make` builds all four PDFs into build/.
# `make check` runs the verification tests (needs the cvbuild conda env).

# build the documents in parallel (each has its own jobname/output files)
MAKEFLAGS += -j4

OUT     := build
PREFIX  := Church_Deanna_
LATEXMK := latexmk -lualatex -interaction=nonstopmode -halt-on-error -outdir=$(OUT)
export TEXINPUTS := ./style//:

# source .tex -> output name
DOCS := resume:Resume cv:CV bio:ExecutiveBio board:BoardValueProposition
# (only documents whose .tex exists, so the set can grow phase by phase)
PDFS := $(foreach d,$(DOCS),$(if $(wildcard $(word 1,$(subst :, ,$(d))).tex),$(OUT)/$(PREFIX)$(word 2,$(subst :, ,$(d))).pdf))

SHARED := facts.tex $(wildcard style/*) $(wildcard content/*.tex)

.PHONY: all resume cv bio board check clean distclean mockups

all: $(PDFS)

resume: $(OUT)/$(PREFIX)Resume.pdf
cv:     $(OUT)/$(PREFIX)CV.pdf
bio:    $(OUT)/$(PREFIX)ExecutiveBio.pdf
board:  $(OUT)/$(PREFIX)BoardValueProposition.pdf

$(OUT)/$(PREFIX)Resume.pdf: resume.tex $(SHARED) dmc_bibliography.bib
	$(LATEXMK) -jobname=$(PREFIX)Resume $<

# biber runs must not overlap (shared temp cache): CV waits for the resume
$(OUT)/$(PREFIX)CV.pdf: cv.tex $(SHARED) dmc_bibliography.bib | $(OUT)/$(PREFIX)Resume.pdf
	$(LATEXMK) -jobname=$(PREFIX)CV $<

$(OUT)/$(PREFIX)ExecutiveBio.pdf: bio.tex $(SHARED)
	$(LATEXMK) -jobname=$(PREFIX)ExecutiveBio $<

$(OUT)/$(PREFIX)BoardValueProposition.pdf: board.tex $(SHARED)
	$(LATEXMK) -jobname=$(PREFIX)BoardValueProposition $<

# Style mockups (phase 1 only)
MOCKUPS := $(patsubst mockups/%.tex,$(OUT)/mockups/%.pdf,$(wildcard mockups/*.tex))
mockups: $(MOCKUPS)
$(OUT)/mockups/%.pdf: mockups/%.tex $(SHARED)
	latexmk -lualatex -interaction=nonstopmode -halt-on-error -g -outdir=$(OUT)/mockups $< > /dev/null

check: all
	conda run -n cvbuild bash tools/spellcheck.sh
	conda run -n cvbuild bash tools/check.sh $(OUT)

clean:
	find $(OUT) -maxdepth 1 -type f ! -name '*.pdf' -delete

distclean:
	rm -rf $(OUT)
