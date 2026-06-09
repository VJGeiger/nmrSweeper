# tests/testthat/test-find_similar_peaks.R

# --- return type ---

test_that("find_similar_peaks returns a data frame", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1, silent = TRUE)
  )
  expect_s3_class(result, "data.frame")
})

test_that("find_similar_peaks returns correct columns", {
  data(example_31P, package = "nmrSweeper")
  result <- suppressMessages(
    find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1, silent = TRUE)
  )
  expect_true(all(c("shift", "delta", "researcher", "filename") %in% names(result)))
})

# --- content ---

test_that("find_similar_peaks finds OPPh3 peak at 42 ppm", {
  data(example_31P, package = "nmrSweeper")
  result <- find_similar_peaks(example_31P, nucleus = "31P",
                                shift = 42.1, tolerance = 0.5, silent = TRUE)
  expect_gte(nrow(result), 1)
})

test_that("find_similar_peaks returns both CD and EF for OPPh3", {
  data(example_31P, package = "nmrSweeper")
  result <- find_similar_peaks(example_31P, nucleus = "31P",
                                shift = 42.1, tolerance = 0.5, silent = TRUE)
  expect_true("CD" %in% result$researcher)
  expect_true("EF" %in% result$researcher)
})

test_that("find_similar_peaks returns empty data frame when no match", {
  data(example_31P, package = "nmrSweeper")
  result <- find_similar_peaks(example_31P, nucleus = "31P",
                                shift = 200, tolerance = 0.1, silent = TRUE)
  expect_equal(nrow(result), 0)
})

test_that("find_similar_peaks delta values are within tolerance", {
  data(example_31P, package = "nmrSweeper")
  tol    <- 0.5
  result <- find_similar_peaks(example_31P, nucleus = "31P",
                                shift = 42.1, tolerance = tol, silent = TRUE)
  expect_true(all(result$delta <= tol))
})

test_that("find_similar_peaks results sorted by delta ascending", {
  data(example_31P, package = "nmrSweeper")
  result <- find_similar_peaks(example_31P, nucleus = "31P",
                                shift = 42.1, tolerance = 1.0, silent = TRUE)
  expect_true(all(diff(result$delta) >= 0))
})

test_that("wider tolerance finds more peaks", {
  data(example_31P, package = "nmrSweeper")
  r_narrow <- find_similar_peaks(example_31P, nucleus = "31P",
                                  shift = 28, tolerance = 0.5, silent = TRUE)
  r_wide   <- find_similar_peaks(example_31P, nucleus = "31P",
                                  shift = 28, tolerance = 2.0, silent = TRUE)
  expect_gte(nrow(r_wide), nrow(r_narrow))
})

# --- input validation ---

test_that("find_similar_peaks errors on non-data-frame input", {
  expect_error(find_similar_peaks("not_a_df", nucleus = "31P", shift = 42))
})

test_that("find_similar_peaks errors on non-numeric shift", {
  data(example_31P, package = "nmrSweeper")
  expect_error(find_similar_peaks(example_31P, nucleus = "31P", shift = "42"))
})

test_that("find_similar_peaks errors on non-positive tolerance", {
  data(example_31P, package = "nmrSweeper")
  expect_error(find_similar_peaks(example_31P, nucleus = "31P",
                                   shift = 42, tolerance = -1))
})

test_that("find_similar_peaks errors on unknown nucleus", {
  data(example_31P, package = "nmrSweeper")
  expect_error(find_similar_peaks(example_31P, nucleus = "19F", shift = 42))
})
