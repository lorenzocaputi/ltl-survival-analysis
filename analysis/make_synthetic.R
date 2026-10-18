# Write small synthetic inputs to data/synthetic/ with the same columns as the real files.
# They let CI and `make check` run the whole pipeline; their values come from the simple
# models below, not from the study data, so figures made from them mean nothing.
#   Rscript analysis/make_synthetic.R      (or: make synthetic)

set.seed(1)
out <- "data/synthetic"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# Cross-sectional sample: log T/S falls with age and its spread shrinks.
n <- 300
age <- sample(65:106, n, replace = TRUE)
log_ts <- rnorm(n, mean = 0.1 - 0.015 * (age - 65), sd = 0.75 - 0.006 * (age - 65))
ts <- round(exp(log_ts), 4)
p_death <- plogis(-1.2 + 0.07 * (age - 65) - 0.8 * log_ts)
event <- rbinom(n, 1, p_death)
months <- ifelse(event == 1, sample(1:110, n, replace = TRUE), sample(100:128, n, replace = TRUE))
visit <- as.Date("2002-01-01") + sample(0:2900, n, replace = TRUE)
unknown <- sample(n, 6)
event[unknown] <- NA
months[unknown] <- NA
ltl <- data.frame(
  "ID_cod" = seq_len(n),
  "Age" = age,
  "Sex (1=male, 2=female)" = sample(1:2, n, replace = TRUE),
  "TL" = ts,
  "Date_of_visit" = format(visit),
  "event (0=alive, 1=dead)" = event,
  "months" = months,
  "age at death" = ifelse(event %in% 1, age + months %/% 12, NA),
  check.names = FALSE
)
write.csv(ltl, file.path(out, "crocco2021_ltl.csv"), row.names = FALSE, na = "")

# Follow-up subsample: two measurements about seven years apart.
m <- 36
age1 <- sample(72:86, m, replace = TRUE)
ltl1 <- round(exp(rnorm(m, -0.3, 0.4)), 3)
event_fu <- rbinom(m, 1, 0.4)
ltl2 <- round(ltl1 - ifelse(event_fu == 1, 0.2, 0.05) + rnorm(m, 0, 0.15), 3)
first <- as.Date("2003-01-01") + sample(0:700, m, replace = TRUE)
followup <- data.frame(
  "ID_cod" = seq_len(m),
  "Sex (1=male, 2=female)" = sample(1:2, m, replace = TRUE),
  "date_of_visit" = format(first),
  "date_of_visit_2" = format(first + 7 * 365),
  "Age_at_baseline" = age1,
  "Age" = age1 + 7,
  "LTL1" = ltl1,
  "LTL2" = pmax(ltl2, 0.05),
  "event (0=alive, 1=dead)" = event_fu,
  "months" = sample(1:115, m, replace = TRUE),
  check.names = FALSE
)
write.csv(followup, file.path(out, "crocco2021_followup.csv"), row.names = FALSE)

# Deaths at 105+: constant annual probability of death of one half.
k <- 2000
age_death <- 105 + rgeom(k, 0.5)
birth_year <- sample(1870:1915, k, replace = TRUE)
idl <- data.frame(
  IDL_ID = sprintf("SYN%06d", seq_len(k)),
  AGEYEARS = age_death,
  DAYSSINCEBD = sample(0:364, k, replace = TRUE),
  AGEDAYS = NA,
  SEX = sample(c("F", "M"), k, replace = TRUE, prob = c(0.85, 0.15)),
  BIRTH_DAY = sample(1:28, k, replace = TRUE),
  BIRTH_MONTH = sample(1:12, k, replace = TRUE),
  BIRTH_YEAR = birth_year,
  DEATH_DAY = sample(1:28, k, replace = TRUE),
  DEATH_MONTH = sample(1:12, k, replace = TRUE),
  DEATH_YEAR = birth_year + age_death,
  BIRTH_COUNTRY = "SYN", BIRTH_LOCALITY = "", DEATH_COUNTRY = "SYN", DEATH_LOCALITY = "",
  VALIDATION = sample(c("YES", "SAMPLE OUT"), k, replace = TRUE)
)
idl$AGEDAYS <- round(idl$AGEYEARS * 365.25 + idl$DAYSSINCEBD)
write.table(idl, file.path(out, "idl_deaths_105plus.csv"), sep = ";", row.names = FALSE, quote = FALSE)

cat("Wrote", nrow(ltl), "+", nrow(followup), "+", nrow(idl), "synthetic rows to", out, "\n")
