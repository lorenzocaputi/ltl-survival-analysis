# Regenerate every figure and number of the article from the files in LTL_DATA_DIR.
#   Rscript analysis/run_all.R          (or: make figures)

for (f in c("R/config.R", "R/data.R", "R/stats.R", "R/theme.R", "R/figures.R")) source(f)
source("analysis/idl_hazard.R")
set.seed(config$seed)
dir.create(config$results_dir, recursive = TRUE, showWarnings = FALSE)

write_result <- function(df, name) {
  utils::write.csv(df, file.path(config$results_dir, name), row.names = FALSE)
}

# Cross-sectional sample -------------------------------------------------------------
ltl <- read_ltl()
ltl <- ltl[!is.na(ltl$ts) & !is.na(ltl$age), ]
note <- source_note("ltl")

status <- compare_by_status(ltl$ts, ltl$event)

ltl$age_group <- age_quartile(ltl$age)
quartiles <- group_summary(ltl$ts, ltl$age_group)

ltl$ts_group <- ts_quartile(ltl$ts)
km <- km_by_group(ltl$months, ltl$event, ltl$ts_group)

curve <- loess_curve(ltl$age, ltl$ts, span = 1)
groups <- age_group_summary(ltl$age, ltl$ts)
bounds <- tunnel_bounds(ltl$age, ltl$ts)

# Follow-up subsample and IDL --------------------------------------------------------
followup <- followup_summary(read_followup())
hazard <- run_idl_hazard(source_note("idl"))

# Numbers ----------------------------------------------------------------------------
summary <- data.frame(metric = c(
  "n_subjects", "n_survivors", "n_deceased", "n_unknown_status",
  "mean_ts_survivors", "mean_ts_deceased", "z", "p_value",
  "logrank_chisq", "logrank_p",
  "age_q1_mean", "age_q1_sd", "age_q4_mean", "age_q4_sd",
  "followup_n", "followup_age_mean", "followup_age_sd",
  "followup_change_deceased", "followup_change_survivors",
  "idl_deaths", "idl_mean_q_105_113"
), value = c(
  nrow(ltl), status$n_survivors, status$n_deceased, status$n_unknown_status,
  status$mean_survivors, status$mean_deceased, status$z, status$p_value,
  km$logrank$chisq, km$logrank$p_value,
  quartiles$mean[1], quartiles$sd[1], quartiles$mean[4], quartiles$sd[4],
  followup$n, followup$age_mean, followup$age_sd,
  followup$change_deceased, followup$change_survivors,
  attr(hazard, "n_total"), mean(hazard$q[hazard$age %in% 105:113])
))
write_result(summary, "summary.csv")
write_result(quartiles, "age_quartiles.csv")
write_result(groups, "age_groups.csv")
write_result(bounds$coefficients, "tunnel_bounds.csv")
write_result(curve, "loess_curve.csv")

# Figures ----------------------------------------------------------------------------
save_figure(function(mode) fig_tunnel(groups, bounds, mode, note), "tunnel-of-life", height = 4.9)
save_figure(function(mode) fig_km(km, mode, note), "km-survival-by-ts")
save_figure(function(mode) fig_loess(curve, groups, mode, note), "loess-ts-by-age")
save_figure(function(mode) fig_density(ltl, quartiles, mode, note), "density-ts-by-age")

if (config$show_points) {
  # Individual subjects: for local inspection only; figures/local/ is git-ignored.
  pts <- ltl[c("age", "ts")]
  local_note <- "Local figure with individual subjects (LTL_SHOW_POINTS=1): not for publication."
  save_figure(function(mode) fig_tunnel(groups, bounds, mode, local_note, points = pts),
              "tunnel-of-life-points", dir = config$local_dir, height = 4.9)
  save_figure(function(mode) fig_loess(curve, groups, mode, local_note, points = pts),
              "loess-ts-by-age-points", dir = config$local_dir)
}

print(data.frame(metric = summary$metric, value = formatC(summary$value, digits = 4, format = "g")), row.names = FALSE)
