# Statistics behind the article's numbers and figures.

dash <- "–"

# Age quartiles with right-closed bins: [min, q1], (q1, q2], (q2, q3], (q3, max].
# These are the groups whose means and SDs the article reports (1.31/1.05 to 0.69/0.43).
age_quartile <- function(age) {
  breaks <- stats::quantile(age, probs = seq(0, 1, 0.25), na.rm = TRUE, names = FALSE)
  if (all(age == round(age), na.rm = TRUE)) {
    lower <- c(breaks[1], breaks[2:4] + 1)
    labels <- sprintf("%g%s%g", lower, dash, breaks[2:5])
  } else {
    labels <- NULL
  }
  cut(age, breaks = breaks, include.lowest = TRUE, labels = labels)
}

# T/S quartiles, as in the article's Figure 1.
ts_quartile <- function(ts) {
  breaks <- stats::quantile(ts, probs = seq(0, 1, 0.25), na.rm = TRUE, names = FALSE)
  labels <- sprintf("Q%d  %.2f%s%.2f", 1:4, breaks[1:4], dash, breaks[2:5])
  cut(ts, breaks = breaks, include.lowest = TRUE, labels = labels)
}

# Two-sample z-test on means (unequal variances), survivors versus deceased.
compare_by_status <- function(ts, event) {
  keep <- !is.na(ts) & !is.na(event)
  alive <- ts[keep & event == 0]
  dead <- ts[keep & event == 1]
  z <- (mean(alive) - mean(dead)) / sqrt(stats::var(alive) / length(alive) + stats::var(dead) / length(dead))
  data.frame(
    n_survivors = length(alive), mean_survivors = mean(alive),
    n_deceased = length(dead), mean_deceased = mean(dead),
    z = z, p_value = 2 * stats::pnorm(-abs(z)),
    n_unknown_status = sum(!is.na(ts) & is.na(event))
  )
}

group_summary <- function(value, group) {
  parts <- split(value, group)
  data.frame(
    group = names(parts),
    n = vapply(parts, length, integer(1)),
    mean = vapply(parts, mean, numeric(1)),
    sd = vapply(parts, stats::sd, numeric(1)),
    row.names = NULL
  )
}

# Kaplan-Meier curves per group, as a long data frame that starts at time 0.
km_by_group <- function(months, event, group) {
  keep <- !is.na(months) & !is.na(event) & !is.na(group)
  df <- data.frame(months = months[keep], event = event[keep], group = droplevels(group[keep]))
  fit <- survival::survfit(survival::Surv(months, event) ~ group, data = df)
  strata <- rep(levels(df$group), fit$strata)
  curves <- data.frame(group = strata, time = fit$time, surv = fit$surv,
                       lower = fit$lower, upper = fit$upper)
  start <- data.frame(group = levels(df$group), time = 0, surv = 1, lower = 1, upper = 1)
  curves <- rbind(start, curves)
  curves$group <- factor(curves$group, levels = levels(df$group))
  test <- survival::survdiff(survival::Surv(months, event) ~ group, data = df)
  df_test <- length(test$n) - 1
  list(
    curves = curves[order(curves$group, curves$time), ],
    logrank = data.frame(chisq = test$chisq, df = df_test,
                         p_value = stats::pchisq(test$chisq, df_test, lower.tail = FALSE)),
    n = as.vector(table(df$group))
  )
}

# LOESS of T/S on age with the article's span = 1, and a pointwise 95% band.
loess_curve <- function(age, ts, span = 1, n_grid = 200) {
  fit <- stats::loess(ts ~ age, span = span)
  grid <- data.frame(age = seq(min(age), max(age), length.out = n_grid))
  pred <- stats::predict(fit, grid, se = TRUE)
  q <- stats::qt(0.975, pred$df)
  data.frame(age = grid$age, fit = pred$fit,
             lower = pred$fit - q * pred$se.fit, upper = pred$fit + q * pred$se.fit)
}

# Five-year age groups, summarised by quantiles and the mean with its 95% interval.
# Ages 95 and over form one group, so that no group is smaller than 20 people.
age_group_summary <- function(age, ts, breaks = c(65, 70, 75, 80, 85, 90, 95, Inf)) {
  bin <- findInterval(age, breaks)
  rows <- lapply(seq_len(length(breaks) - 1), function(i) {
    v <- ts[bin == i]
    if (length(v) == 0) return(NULL)
    lo <- breaks[i]
    hi <- if (is.finite(breaks[i + 1])) breaks[i + 1] - 1 else max(age)
    q <- stats::quantile(v, c(0.05, 0.25, 0.5, 0.75, 0.95), names = FALSE)
    half <- if (length(v) > 1) stats::qt(0.975, length(v) - 1) * stats::sd(v) / sqrt(length(v)) else NA
    data.frame(group = sprintf("%g%s%g", lo, dash, hi), age_lo = lo, age_hi = hi, n = length(v),
               mean = mean(v), mean_lower = mean(v) - half, mean_upper = mean(v) + half,
               p05 = q[1], p25 = q[2], p50 = q[3], p75 = q[4], p95 = q[5])
  })
  out <- do.call(rbind, rows)
  out$group <- factor(out$group, levels = out$group)
  out
}

# Empirical bounds of the "tunnel": linear quantile regressions of log(T/S) on age.
tunnel_bounds <- function(age, ts, taus = c(0.05, 0.95), n_grid = 100) {
  grid <- data.frame(age = seq(min(age), max(age), length.out = n_grid))
  fits <- lapply(taus, function(tau) quantreg::rq(log(ts) ~ age, tau = tau))
  curves <- do.call(rbind, lapply(seq_along(taus), function(i) {
    data.frame(tau = taus[i], age = grid$age, ts = exp(stats::predict(fits[[i]], grid)))
  }))
  coefs <- do.call(rbind, lapply(seq_along(taus), function(i) {
    b <- stats::coef(fits[[i]])
    data.frame(tau = taus[i], intercept_log = b[[1]], slope_log_per_year = b[[2]],
               ts_at_min_age = exp(b[[1]] + b[[2]] * min(age)),
               ts_at_max_age = exp(b[[1]] + b[[2]] * max(age)),
               min_age = min(age), max_age = max(age))
  }))
  list(curves = curves, coefficients = coefs)
}

# Annual probability of death among people alive at each completed age, from deaths only.
# With complete cohorts, q(x) = deaths at age x / people who reached age x.
annual_hazard <- function(age_at_death, ages = 105:115, min_at_risk = 30) {
  at_risk <- vapply(ages, function(x) sum(age_at_death >= x), numeric(1))
  deaths <- vapply(ages, function(x) sum(age_at_death == x), numeric(1))
  out <- data.frame(age = ages, at_risk = at_risk, deaths = deaths, q = deaths / at_risk)
  out$lower <- stats::qbeta(0.025, out$deaths, out$at_risk - out$deaths + 1)
  out$upper <- stats::qbeta(0.975, out$deaths + 1, out$at_risk - out$deaths)
  out[out$at_risk >= min_at_risk, ]
}

# Follow-up subsample: age at the second visit and telomere change by vital status.
followup_summary <- function(fu) {
  change <- fu$ltl2 - fu$ltl1
  data.frame(
    n = nrow(fu), age_mean = mean(fu$age), age_sd = stats::sd(fu$age),
    n_deceased = sum(fu$event == 1), n_survivors = sum(fu$event == 0),
    change_deceased = mean(change[fu$event == 1]),
    change_survivors = mean(change[fu$event == 0])
  )
}
