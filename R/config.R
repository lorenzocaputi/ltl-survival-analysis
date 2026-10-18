# One place for paths and switches. Run every script from the repository root.
#
#   LTL_DATA_DIR     folder with the input files (default: data/)
#   LTL_OUTPUT_DIR   folder that receives figures/ and results/ (default: repository root)
#   LTL_SHOW_POINTS  set to 1 to also draw individual subjects; those figures go to
#                    figures/local/, which is git-ignored (see data/README.md)

if (!file.exists("DESCRIPTION") || !dir.exists("R")) {
  stop("Run this script from the repository root (the folder that holds DESCRIPTION).")
}

env_or <- function(name, default) {
  value <- Sys.getenv(name, unset = "")
  if (nzchar(value)) value else default
}

config <- list(
  data_dir    = env_or("LTL_DATA_DIR", "data"),
  output_dir  = env_or("LTL_OUTPUT_DIR", "."),
  show_points = identical(Sys.getenv("LTL_SHOW_POINTS"), "1"),
  # Input files, without extension; .xlsx and .csv are both accepted.
  files = list(
    ltl      = "crocco2021_ltl",       # cross-sectional sample, one row per subject
    followup = "crocco2021_followup",  # subjects measured twice
    idl      = "idl_deaths_105plus"    # International Database on Longevity, deaths at 105+
  ),
  seed = 2024
)

config$figures_dir <- file.path(config$output_dir, "figures")
config$results_dir <- file.path(config$output_dir, "results")
config$local_dir   <- file.path(config$figures_dir, "local")

data_file <- function(key) {
  stem <- config$files[[key]]
  if (is.null(stem)) stop("Unknown data key: ", key)
  candidates <- file.path(config$data_dir, paste0(stem, c(".xlsx", ".csv")))
  found <- candidates[file.exists(candidates)]
  if (length(found) == 0) {
    stop(sprintf(
      "Missing %s.xlsx or %s.csv in %s. See data/README.md, or run on the synthetic data with LTL_DATA_DIR=data/synthetic.",
      stem, stem, normalizePath(config$data_dir, mustWork = FALSE)
    ))
  }
  found[[1]]
}

# The synthetic files in data/synthetic/ only exercise the code; figures made from them say so.
using_synthetic <- function() {
  basename(normalizePath(config$data_dir, mustWork = FALSE)) == "synthetic"
}

source_note <- function(kind = c("ltl", "idl")) {
  kind <- match.arg(kind)
  if (using_synthetic()) return("Synthetic data (data/synthetic/), not the study data.")
  switch(kind,
    ltl = "Data: Crocco et al. 2021, Aging 13(1), Calabria sample. Summaries only; no individual subjects shown.",
    idl = "Data: International Database on Longevity (Ined), extract of April 2024."
  )
}
