# Check results/summary.csv (written by run_all.R) against the numbers printed in article.pdf.
#   Rscript analysis/compare_article.R      (or: make reproduce)

source("R/config.R")
s <- utils::read.csv(file.path(config$results_dir, "summary.csv"))
value <- setNames(s$value, s$metric)

checks <- list(
  list("over 500 subjects",                     value[["n_subjects"]] > 500),
  list("mean T/S of deceased 0.79",             round(value[["mean_ts_deceased"]], 2) == 0.79),
  list("mean T/S of survivors 1.15",            round(value[["mean_ts_survivors"]], 2) == 1.15),
  list("z-test p < 0.0001",                     value[["p_value"]] < 1e-4),
  list("log-rank p < 0.0001 (Figure 1)",        value[["logrank_p"]] < 1e-4),
  list("first age quartile SD 1.05",            round(value[["age_q1_sd"]], 2) == 1.05),
  list("fourth age quartile SD 0.43",           round(value[["age_q4_sd"]], 2) == 0.43),
  list("first age quartile mean 1.31",          round(value[["age_q1_mean"]], 2) == 1.31),
  list("fourth age quartile mean 0.69",         round(value[["age_q4_mean"]], 2) == 0.69),
  list("follow-up sample of 36",                value[["followup_n"]] == 36),
  list("follow-up mean age 85.3",               round(value[["followup_age_mean"]], 1) == 85.3),
  list("follow-up age SD 3.9",                  round(value[["followup_age_sd"]], 1) == 3.9),
  list("shortening 0.23 in those who died",     round(-value[["followup_change_deceased"]], 2) == 0.23),
  list("shortening 0.06 in survivors",          round(-value[["followup_change_survivors"]], 2) == 0.06),
  list("IDL annual death probability near 0.5", abs(value[["idl_mean_q_105_113"]] - 0.5) < 0.1)
)

ok <- vapply(checks, function(x) isTRUE(x[[2]]), logical(1))
for (i in seq_along(checks)) cat(if (ok[i]) "ok   " else "FAIL ", checks[[i]][[1]], "\n")
if (!all(ok)) quit(status = 1)
cat(sprintf("All %d numbers match the article.\n", length(ok)))
