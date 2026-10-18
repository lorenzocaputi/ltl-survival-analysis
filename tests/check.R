# Unit tests, then the whole pipeline on data/synthetic/ written to a temporary folder.
#   Rscript tests/check.R      (or: make check)

for (f in c("R/config.R", "R/data.R", "R/stats.R", "R/theme.R", "R/figures.R")) source(f)
repo_root <- getwd()
# quantreg can warn about Matrix class caches on load; that is unrelated to these checks.
suppressWarnings(invisible(requireNamespace("quantreg", quietly = TRUE)))
testthat::test_dir("tests/testthat", stop_on_failure = TRUE)

out <- file.path(tempdir(), "ltl-check")
unlink(out, recursive = TRUE)
Sys.setenv(LTL_DATA_DIR = file.path(repo_root, "data", "synthetic"), LTL_OUTPUT_DIR = out)
status <- system2(file.path(R.home("bin"), "Rscript"), "analysis/run_all.R")
if (status != 0) stop("analysis/run_all.R failed on the synthetic data")

figures <- c("tunnel-of-life", "km-survival-by-ts", "loess-ts-by-age", "density-ts-by-age", "idl-hazard")
pngs <- file.path(out, "figures", c(paste0(figures, ".png"), paste0(figures, "-dark.png")))
results <- file.path(out, "results", c("summary.csv", "age_quartiles.csv", "age_groups.csv",
                                       "tunnel_bounds.csv", "loess_curve.csv", "idl_hazard.csv"))
missing <- c(pngs, results)[!file.exists(c(pngs, results))]
if (length(missing)) stop("Not written: ", paste(basename(missing), collapse = ", "))
if (any(file.size(pngs) < 20000)) stop("A figure is suspiciously small")

s <- utils::read.csv(file.path(out, "results", "summary.csv"))
if (!all(is.finite(s$value))) stop("Non-finite value in summary.csv")
q <- utils::read.csv(file.path(out, "results", "idl_hazard.csv"))
# The synthetic deaths have an annual probability of one half by construction.
if (abs(q$q[q$age == 105] - 0.5) > 0.05) stop("IDL hazard at 105 is off on synthetic data")

cat("check passed:", length(pngs), "figures and", length(results), "result files\n")
