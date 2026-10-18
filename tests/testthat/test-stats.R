test_that("age quartiles are right-closed, as in the article's numbers", {
  age <- c(65, 71, 79, 90, 106)
  g <- age_quartile(age)
  expect_equal(levels(g), c("65–71", "72–79", "80–90", "91–106"))
  expect_equal(as.integer(g), c(1L, 1L, 2L, 3L, 4L))
})

test_that("T/S quartiles have four labelled levels", {
  g <- ts_quartile(c(0.2, 0.4, 0.6, 0.8, 1.0, 1.5, 2, 5))
  expect_length(levels(g), 4)
  expect_match(levels(g)[1], "^Q1")
  expect_false(anyNA(g))
})

test_that("z-test on means matches a hand computation", {
  r <- compare_by_status(c(1, 2, 3, 0.5, 1, 1.5, 9), c(0, 0, 0, 1, 1, 1, NA))
  expect_equal(r$mean_survivors, 2)
  expect_equal(r$mean_deceased, 1)
  expect_equal(r$z, 1 / sqrt(1 / 3 + 0.25 / 3))
  expect_equal(r$n_unknown_status, 1)
})

test_that("annual hazard counts deaths over people who reached each age", {
  h <- annual_hazard(c(105, 105, 106, 107), ages = 105:107, min_at_risk = 1)
  expect_equal(h$at_risk, c(4, 2, 1))
  expect_equal(h$q, c(0.5, 0.5, 1))
  expect_true(all(h$lower <= h$q & h$q <= h$upper))
})

test_that("Kaplan-Meier curves start at 1 and never rise", {
  set.seed(3)
  months <- rexp(200, 1 / 40)
  event <- rbinom(200, 1, 0.7)
  group <- factor(sample(c("a", "b"), 200, replace = TRUE))
  km <- km_by_group(months, event, group)
  for (g in split(km$curves, km$curves$group)) {
    expect_equal(g$surv[1], 1)
    expect_true(all(diff(g$surv) <= 0))
  }
  expect_lt(km$logrank$p_value, 1.01)
})

test_that("tunnel bounds: upper above lower, and a shrinking spread gives a falling upper bound", {
  set.seed(4)
  age <- rep(65:105, each = 20)
  ts <- exp(rnorm(length(age), 0, 0.9 - 0.015 * (age - 65)))
  b <- tunnel_bounds(age, ts)
  hi <- b$curves$ts[b$curves$tau == 0.95]
  lo <- b$curves$ts[b$curves$tau == 0.05]
  expect_true(all(hi > lo))
  expect_lt(b$coefficients$slope_log_per_year[b$coefficients$tau == 0.95], 0)
  expect_gt(b$coefficients$slope_log_per_year[b$coefficients$tau == 0.05], 0)
})

test_that("readers return the short column names from the synthetic files", {
  dir <- file.path(repo_root, "data", "synthetic")
  expect_named(read_ltl(file.path(dir, "crocco2021_ltl.csv")), c("id", "age", "sex", "ts", "event", "months"))
  expect_named(read_followup(file.path(dir, "crocco2021_followup.csv")),
               c("id", "age_baseline", "age", "ltl1", "ltl2", "event"))
  expect_named(read_idl(file.path(dir, "idl_deaths_105plus.csv")), c("age", "death_year", "validation"))
})
