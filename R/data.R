# Readers for the three inputs. Each returns a data frame with short column names.

read_table_any <- function(path, sheet = 1) {
  if (grepl("\\.xlsx$", path, ignore.case = TRUE)) {
    return(as.data.frame(readxl::read_excel(path, sheet = sheet)))
  }
  first <- readLines(path, n = 1, warn = FALSE)
  sep <- if (grepl(";", first, fixed = TRUE)) ";" else ","
  utils::read.csv(path, sep = sep, check.names = FALSE, fileEncoding = "UTF-8-BOM",
                  stringsAsFactors = FALSE)
}

rename_columns <- function(df, map, what) {
  missing <- setdiff(names(map), names(df))
  if (length(missing) > 0) {
    stop(what, ": missing column(s) ", paste(sQuote(missing), collapse = ", "))
  }
  out <- df[names(map)]
  names(out) <- unname(map)
  out
}

# Cross-sectional LTL sample (Crocco et al. 2021): age at visit, T/S ratio, vital status.
read_ltl <- function(path = data_file("ltl")) {
  map <- c(
    "ID_cod"                  = "id",
    "Age"                     = "age",
    "Sex (1=male, 2=female)"  = "sex",
    "TL"                      = "ts",
    "event (0=alive, 1=dead)" = "event",
    "months"                  = "months"
  )
  rename_columns(read_table_any(path), map, "LTL sample")
}

# Subjects measured twice; LTL1 at baseline, LTL2 at the second visit.
read_followup <- function(path = data_file("followup")) {
  map <- c(
    "ID_cod"                  = "id",
    "Age_at_baseline"         = "age_baseline",
    "Age"                     = "age",
    "LTL1"                    = "ltl1",
    "LTL2"                    = "ltl2",
    "event (0=alive, 1=dead)" = "event"
  )
  rename_columns(read_table_any(path), map, "follow-up sample")
}

# IDL deaths at age 105 or older: completed age at death and validation status.
read_idl <- function(path = data_file("idl")) {
  map <- c("AGEYEARS" = "age", "DEATH_YEAR" = "death_year", "VALIDATION" = "validation")
  rename_columns(read_table_any(path), map, "IDL extract")
}
