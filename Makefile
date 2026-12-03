## This is powertargets (manually forked from bbmisc/sesoi)
## https://github.com/bbolker/powertargets
all: powertargets.html

current: target
-include target.mk
Ignore = target.mk

vim_session:
	bash -ic "vmt"

######################################################################

Sources += Makefile .gitignore

######################################################################

## Clarity simulations

Sources += *.R *.qmd *_notes.md README.md
Ignore += *.html

autopipeR = defined

Ignore += Rmisc/*.html
Sources += $(wildcard Rmisc/*.*md Rmisc/*.R)

shiny_powertargets:
	Rscript --vanilla app.R

Ignore += powertargets.pdf powertargets_files/

powertargets.pdf: powertargets.qmd powertargets_funs.Rout powertargets_exact.R powertargets.bib
	quarto render $< -t pdf -o $@

## To make and stage the docs version, please use target below.
## This avoids automatic churn
## powertargets.html.docs: powertargets.qmd
powertargets.html: powertargets.qmd powertargets_funs.Rout powertargets_exact.R powertargets.bib
	$(qr)

## Probably in progress, probably JD
Ignore += moretargets.pdf moretargets_files/
moretargets.html: moretargets.qmd powertargets_funs.Rout powertargets.bib
	$(qr)

## LLM-generated notes on the exact (bivariate noncentral t) calculation
Ignore += exact_fig.tex exact_fig.pdf exact_fig.png exact_fig.aux exact_fig.log
exact_calcs.html: exact_calcs.qmd exact_fig.png powertargets_funs.R powertargets_exact.R powertargets.bib harvard-cite-them-right.csl
	$(qr)

## notes on alternative terms for the SESOI
sesoi_terms.html: sesoi_terms.qmd powertargets.bib harvard-cite-them-right.csl
	$(qr)

## figure via tikzDevice: R writes standalone TikZ, LaTeX makes the PDF
exact_fig.tex: exact_fig.R exact_fig_funs.R powertargets_funs.R powertargets_exact.R
	Rscript $<
exact_fig.pdf: exact_fig.tex
	pdflatex -interaction=batchmode $<
exact_fig.png: exact_fig.pdf
	pdftocairo -png -r 300 -singlefile $< exact_fig

## Manuscript
## Figures should be made by separate scripts that write both fig.pdf and fig.png;
## add them to MS_FIGS
Sources += harvard-cite-them-right.csl
Ignore += manuscript.pdf manuscript_files/
MS_FIGS =
manuscript.pdf manuscript.html: manuscript.qmd powertargets.bib harvard-cite-them-right.csl $(MS_FIGS)

manuscript.pdf: manuscript.qmd
	quarto render $< --to pdf
manuscript.html: manuscript.qmd
	quarto render $< --to html

## wrapR is how you put old code into a pipeR pipeline; use sparingly
powertargets_funs.Rout: powertargets_funs.R
	$(wrapR)

## Fixed rule 2026 Jan 30 (Fri) (modern dependency for modern recipe)
## Something else is broken
simfun2_test.Rout: simfun2_test.R powertargets_funs.rda

## claritySims.md
## claritySims.Rout: claritySims.R clarityFuns.R
claritySims.Rout: claritySims.R clarityFuns.rda categories.tsv
	$(pipeR)

powertargets.Rout: powertargets.R

######################################################################

qr = quarto render $<

######################################################################

### Makestuff

Ignore += makestuff
msrepo = https://github.com/dushoff

## ln -s ../makestuff . ## Do this first if you want a linked makestuff
Makefile: makestuff/00.stamp
makestuff/%.stamp: | makestuff
	- $(RM) makestuff/*.stamp
	cd makestuff && $(MAKE) pull
	touch $@
makestuff:
	git clone --depth 1 $(msrepo)/makestuff

-include makestuff/os.mk

-include makestuff/pipeR.mk

-include makestuff/git.mk
-include makestuff/visual.mk
