# tests/testthat/test-summarise_density.R

# --- return type and structure ---

test_that("summarise_density returns a data frame", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  expect_s3_class(result, "data.frame")
})

test_that("summarise_density has correct columns", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  expect_true(all(c("centre", "n_peaks", "n_spectra", "n_researchers",
                     "freq", "flag", "researchers", "files") %in% names(result)))
})

test_that("summarise_density includes date columns when date present", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  expect_true(all(c("date_first", "date_last") %in% names(result)))
})

# --- content ---

test_that("freq values are between 0 and 1", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  expect_true(all(result$freq >= 0 & result$freq <= 1))
})

test_that("flag values are only common rare unique", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  expect_true(all(result$flag %in% c("common", "rare", "unique")))
})

test_that("full = FALSE returns only rare and unique", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = FALSE)
  )
  expect_true(all(result$flag %in% c("rare", "unique")))
})

test_that("n_peaks sums to total peaks", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  n_total <- nrow(example_31P[example_31P$nucleus == "31P", ])
  expect_equal(sum(result$n_peaks), n_total)
})

test_that("OPPh3 peak cluster detected around 42 ppm", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  near_42 <- result[abs(result$centre - 42) < 1, ]
  expect_gte(nrow(near_42), 1)
})

test_that("exclude_ranges removes peaks before clustering", {
  data(example_31P, package = "nmrSweeper")
  result_full <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE)
  )
  result_excl <- suppressMessages(
    summarise_density(example_31P, nucleus = "31P", full = TRUE,
                      exclude_ranges = list(c(25, 50)))
  )
  expect_lt(sum(result_excl$n_peaks), sum(result_full$n_peaks))
})

# --- input validation ---

test_that("summarise_density errors on non-data-frame input", {
  expect_error(summarise_density("not_a_df", nucleus = "31P"))
})

test_that("summarise_density errors on unknown nucleus", {
  data(example_31P, package = "nmrSweeper")
  expect_error(suppressMessages(
    summarise_density(example_31P, nucleus = "19F")
  ))
})

test_that("summarise_density errors on non-positive bin_width", {
  data(example_31P, package = "nmrSweeper")
  expect_error(suppressMessages(
    summarise_density(example_31P, nucleus = "31P", bin_width = -1)
  ))
})
