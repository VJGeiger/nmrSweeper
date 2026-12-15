# tests/testthat/test-helpers.R
# internal helpers: spectrum identity, file lists, shift limits, density, cache

data(example_31P, package = "nmrSweeper")

test_that("two researchers with the same file name are two spectra", {
  d <- data.frame(shift = c(10, 10, 50), nucleus = "31P",
                  filename = c("1.jdx", "1.jdx", "2.jdx"),
                  researcher = c("AB", "CD", "AB"))
  tbl <- suppressMessages(summarise_density(d, "31P", full = TRUE))
  expect_equal(tbl$n_spectra[tbl$centre < 20], 2)
  expect_equal(tbl$freq[tbl$centre < 20], round(2 / 3, 3))
  expect_equal(nmrSweeper:::.cooccurrence_data(d, "31P", 0.5, 0.5, 0.2, NULL)$df$freq[1],
               2 / 3)
})

test_that("file lists survive join and split", {
  x <- c("a.jdx", "b.jdx")
  expect_identical(nmrSweeper:::.split_files(nmrSweeper:::.join_files(x))[[1]], x)
})

test_that(".shorten_names drops the shared prefix and suffix (here AB0 and .1.fid.jdx)", {
  f <- list(c("AB001.1.fid.jdx", "AB002.1.fid.jdx"), "AB010.1.fid.jdx")
  s <- nmrSweeper:::.shorten_names(f)
  expect_identical(s[[1]], c("01", "02"))
  expect_identical(s[[2]], "10")
  expect_identical(nmrSweeper:::.shorten_names(list("only.jdx"))[[1]], "only.jdx")
})

test_that(".density_curve matches a hand-written Gaussian sum", {
  x <- seq(0, 10, length.out = 11)
  y <- nmrSweeper:::.density_curve(x, c(2, 7), c(1, 3), 0.5)
  expect_equal(y, dnorm(x, 2, 0.5) + 3 * dnorm(x, 7, 0.5))
  g <- nmrSweeper:::.density_grid(c(1, 5), pad = 2, n = 5)
  expect_equal(g, c(-1, 1, 3, 5, 7))
})

test_that("shift limits come from the reference regions plus a tolerance", {
  lim <- nmrSweeper:::.shift_limits("31P", 0.05)
  refs <- nmr_reference_regions("31P")
  rng <- max(refs$xmax) - min(refs$xmin)
  expect_equal(lim, c(min(refs$xmin) - 0.05 * rng, max(refs$xmax) + 0.05 * rng))
  expect_null(nmrSweeper:::.shift_limits("29Si", 0.05))
  expect_null(nmrSweeper:::.shift_limits("31P", NULL))
  expect_null(nmrSweeper:::.shift_limits(NA_character_, 0.05))
})

test_that("the example data pass the shift check without warnings", {
  ex <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
  skip_if_not(dir.exists(ex), "Example data not found")
  expect_no_warning(suppressMessages(read_nmr_folder(ex)))
})

test_that("cache re-reads changed files and rebuilds old caches", {
  ex <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
  skip_if_not(dir.exists(ex), "Example data not found")
  tmp <- tempfile("ex"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)   # tempdir() is used by other tests
  file.copy(ex, tmp, recursive = TRUE)
  d     <- file.path(tmp, "example_data")
  cache <- tempfile(fileext = ".rda")

  a <- suppressMessages(read_nmr_folder(d, cache = cache))
  expect_false(any(c(".filepath", ".mtime", ".size") %in% names(a)))
  expect_message(read_nmr_folder(d, cache = cache), "No new files")

  f <- list.files(d, pattern = "\\.jdx$", recursive = TRUE, full.names = TRUE,
                  ignore.case = TRUE)[1]
  cat("\n", file = f, append = TRUE)               # size and mtime change
  expect_message(b <- read_nmr_folder(d, cache = cache), "changed")
  expect_equal(nrow(b), nrow(a))

  env <- new.env(); load(cache, envir = env)       # cache from an older version
  nmr_cache <- env$nmr_cache
  nmr_cache$.mtime <- NULL; nmr_cache$.size <- NULL
  save(nmr_cache, file = cache)
  expect_message(cc <- read_nmr_folder(d, cache = cache), "older version")
  expect_equal(nrow(cc), nrow(a))
})

test_that(".flag_freq is inclusive at both thresholds", {
  expect_identical(nmrSweeper:::.flag_freq(c(0.6, 0.5, 0.3, 0.2, 0.1), 0.5, 0.2),
                   c("common", "common", "rare", "unique", "unique"))
})
