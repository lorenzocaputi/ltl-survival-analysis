# Figure builders. Each takes precomputed summaries (never raw rows, unless `points` is
# given for a local-only figure) and a mode ("light" or "dark"), and returns a ggplot.

library(ggplot2)

ts_breaks <- c(0.1, 0.2, 0.5, 1, 2, 5)

# Turn a Kaplan-Meier curve into step coordinates so the bands follow the steps.
step_coords <- function(curves) {
  do.call(rbind, lapply(split(curves, curves$group), function(g) {
    g <- g[order(g$time), ]
    n <- nrow(g)
    step <- function(y) c(rep(y[-n], each = 2), y[n])
    data.frame(group = g$group[1], time = c(g$time[1], rep(g$time[-1], each = 2)),
               surv = step(g$surv), lower = step(g$lower), upper = step(g$upper))
  }))
}

format_p <- function(p) if (p < 1e-4) "p < 0.0001" else sprintf("p = %.2g", p)

fig_km <- function(km, mode, source_note) {
  p <- palettes[[mode]]
  steps <- step_coords(km$curves)
  ggplot(steps, aes(time, surv, colour = group, fill = group)) +
    geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.10, colour = NA) +
    geom_line(linewidth = 0.75, lineend = "round") +
    scale_colour_manual(values = p$series) +
    scale_fill_manual(values = p$series) +
    scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25),
                       labels = function(x) sprintf("%.0f%%", 100 * x)) +
    scale_x_continuous(breaks = seq(0, 150, 25), expand = expansion(mult = c(0.01, 0.02))) +
    labs(title = "Shorter telomeres, shorter survival",
         subtitle = sprintf("Kaplan–Meier survival by quartile of telomere length (T/S ratio), with 95%% bands. Log-rank %s.",
                            format_p(km$logrank$p_value)),
         x = "Months after the telomere measurement", y = "Still alive", caption = source_note) +
    guides(colour = guide_legend(nrow = 1), fill = "none") +
    theme_ltl(mode)
}

fig_loess <- function(curve, groups, mode, source_note, points = NULL) {
  p <- palettes[[mode]]
  keys <- c(loess = "LOESS fit, span 1, with 95% band", means = "Mean of each age group (5 years, 95+ pooled), 95% interval")
  g <- ggplot() +
    geom_ribbon(data = curve, aes(age, ymin = lower, ymax = upper), fill = p$series[1], alpha = 0.12)
  if (!is.null(points)) {
    g <- g + geom_point(data = points, aes(age, ts), colour = p$muted, size = 0.9, alpha = 0.6)
  }
  g +
    geom_line(data = curve, aes(age, fit, colour = keys[["loess"]]), linewidth = 0.8) +
    geom_linerange(data = groups, aes(age_lo + (age_hi - age_lo) / 2, ymin = mean_lower, ymax = mean_upper,
                                      colour = keys[["means"]]), linewidth = 0.5) +
    geom_point(data = groups, aes(age_lo + (age_hi - age_lo) / 2, mean),
               shape = 21, fill = p$series[2], colour = p$surface, size = 3, stroke = 0.9) +
    scale_colour_manual(values = setNames(p$series[1:2], unname(keys)), breaks = unname(keys)) +
    scale_x_continuous(breaks = seq(65, 105, 5)) +
    coord_cartesian(ylim = if (is.null(points)) NULL else c(0, 3)) +
    labs(title = "Average telomere length bottoms out near age 90",
         subtitle = "T/S ratio against age at measurement. The article reads the upturn after 90 as survivorship bias:\nthe people still alive at those ages are the ones whose telomeres are longer.",
         x = "Age at measurement (years)", y = "Telomere length (T/S ratio)", caption = source_note) +
    guides(colour = guide_legend(nrow = 1, override.aes = list(linewidth = c(0.8, 0.8)))) +
    theme_ltl(mode)
}

fig_density <- function(ltl, quartile_stats, mode, source_note) {
  p <- palettes[[mode]]
  labels <- sprintf("%s: mean %.2f, SD %.2f", quartile_stats$group, quartile_stats$mean, quartile_stats$sd)
  names(labels) <- quartile_stats$group
  ggplot(ltl, aes(ts, colour = age_group, fill = age_group)) +
    geom_density(alpha = 0.08, linewidth = 0.75, adjust = 1) +
    scale_x_continuous(trans = "log", breaks = ts_breaks, labels = function(x) format(x, drop0trailing = TRUE)) +
    scale_colour_manual(values = p$series, labels = labels) +
    scale_fill_manual(values = p$series, labels = labels) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
    labs(title = "The range of telomere length narrows with age",
         subtitle = "Density of the T/S ratio (log scale) in each age quartile; mean and SD on the T/S scale.",
         x = "Telomere length (T/S ratio, log scale)", y = "Density", caption = source_note) +
    guides(colour = guide_legend(nrow = 2, byrow = TRUE)) +
    theme_ltl(mode)
}

fig_tunnel <- function(groups, bounds, mode, source_note, points = NULL) {
  p <- palettes[[mode]]
  keys <- c("0.95" = "Upper bound: 95th percentile", "0.05" = "Lower bound: 5th percentile")
  curves <- bounds$curves
  curves$bound <- factor(keys[as.character(curves$tau)], levels = keys)
  wide <- data.frame(age = curves$age[curves$tau == 0.05],
                     lo = curves$ts[curves$tau == 0.05], hi = curves$ts[curves$tau == 0.95])
  groups$x <- groups$age_lo + (groups$age_hi - groups$age_lo) / 2
  g <- ggplot() +
    geom_ribbon(data = wide, aes(age, ymin = lo, ymax = hi), fill = p$series[1], alpha = 0.08)
  if (!is.null(points)) {
    g <- g + geom_point(data = points, aes(age, ts), colour = p$muted, size = 0.9, alpha = 0.6)
  }
  g +
    geom_linerange(data = groups, aes(x, ymin = p05, ymax = p95), colour = p$ramp[2], linewidth = 0.6) +
    geom_linerange(data = groups, aes(x, ymin = p25, ymax = p75), colour = p$ramp[3], linewidth = 3.2) +
    geom_point(data = groups, aes(x, p50), colour = p$surface, size = 1.6) +
    geom_line(data = curves, aes(age, ts, colour = bound), linewidth = 0.85, lineend = "round") +
    scale_colour_manual(values = c(p$series[2], p$series[1]), breaks = unname(keys)) +
    scale_y_continuous(trans = "log", breaks = ts_breaks, labels = function(x) format(x, drop0trailing = TRUE)) +
    scale_x_continuous(breaks = seq(65, 105, 5)) +
    coord_cartesian(ylim = c(0.12, 6)) +
    labs(title = "The tunnel of life",
         subtitle = paste0(
           "Telomere length (T/S, log scale) by age. Bars: 5th–95th and 25th–75th percentiles of each 5-year group\n",
           "(95+ pooled), dot = median. Lines: quantile regressions of log T/S on age, fitted on this sample."),
         x = "Age at measurement (years)", y = "Telomere length (T/S ratio)", caption = source_note) +
    guides(colour = guide_legend(nrow = 1)) +
    theme_ltl(mode)
}

fig_idl_hazard <- function(hazard, n_total, mode, source_note) {
  p <- palettes[[mode]]
  ggplot(hazard, aes(age, q)) +
    geom_hline(yintercept = 0.5, colour = p$ink2, linewidth = 0.35) +
    annotate("text", x = min(hazard$age) - 0.4, y = 0.5, label = "0.5", hjust = 1, vjust = -0.5,
             colour = p$ink2, size = 3.6, family = font_family) +
    geom_linerange(aes(ymin = lower, ymax = upper), colour = p$series[1], linewidth = 0.55) +
    geom_point(shape = 21, fill = p$series[1], colour = p$surface, size = 3, stroke = 0.9) +
    scale_x_continuous(breaks = hazard$age) +
    scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
    labs(title = "Above 105, about half of those alive die each year",
         subtitle = sprintf(paste0("Share of people alive at each completed age who die before the next birthday,\n",
                                   "International Database on Longevity (%s deaths at 105+). Bars: 95%% intervals."),
                            format(n_total, big.mark = ",")),
         x = "Completed age (years)", y = "Probability of dying within the year", caption = source_note) +
    theme_ltl(mode)
}
