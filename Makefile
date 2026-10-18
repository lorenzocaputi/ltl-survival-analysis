# make check      unit tests + full pipeline on data/synthetic/ (no real data needed)
# make figures    figures/ and results/ from the real data in $LTL_DATA_DIR (see data/README.md)
# make reproduce  make figures, then compare the numbers with article.pdf
# make synthetic  rewrite data/synthetic/

RSCRIPT ?= Rscript

.PHONY: check figures reproduce synthetic

check:
	$(RSCRIPT) tests/check.R

figures:
	$(RSCRIPT) analysis/run_all.R

reproduce: figures
	$(RSCRIPT) analysis/compare_article.R

synthetic:
	$(RSCRIPT) analysis/make_synthetic.R
