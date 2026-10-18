# Annual probability of death above age 105, from the IDL extract (article, first section).
# Run alone with `Rscript analysis/idl_hazard.R`, or through analysis/run_all.R.

if (!exists("config")) {
  for (f in c("R/config.R", "R/data.R", "R/stats.R", "R/theme.R", "R/figures.R")) source(f)
}

run_idl_hazard <- function(note = source_note("idl")) {
  idl <- read_idl()
  # Everyone in the extract died at 105 or later, so the people alive at age x are
  # those who died at x or later, and q(x) = deaths at x / people who reached x.
  hazard <- annual_hazard(idl$age, ages = 105:115, min_at_risk = 30)
  dir.create(config$results_dir, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(hazard, file.path(config$results_dir, "idl_hazard.csv"), row.names = FALSE)
  save_figure(function(mode) fig_idl_hazard(hazard, nrow(idl), mode, note), "idl-hazard")
  attr(hazard, "n_total") <- nrow(idl)
  hazard
}

if (sys.nframe() == 0) print(run_idl_hazard())
