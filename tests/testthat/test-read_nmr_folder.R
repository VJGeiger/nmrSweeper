# tests/testthat/test-read_nmr_folder.R

example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")

# --- return type and structure ---

test_that("read_nmr_folder returns a data frame", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_s3_class(result, "data.frame")
})

test_that("read_nmr_folder result has all expected columns including date", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_named(result, c("shift", "height", "width", "nucleus",
                          "solvent", "date", "filename", "researcher"))
})

test_that("date column is Date class after read_nmr_folder", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_s3_class(result$date, "Date")
})

# --- content ---

test_that("read_nmr_folder returns all expected researchers", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_setequal(unique(result$researcher), c("AB", "CD"))
})

test_that("read_nmr_folder returns all expected nuclei", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_setequal(unique(result$nucleus), c("11B", "31P"))
})

test_that("read_nmr_folder finds all 6 example files", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_equal(length(unique(result$filename)), 6)
})

test_that("no NA shifts in combined result", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_false(any(is.na(result$shift)))
})

test_that("all shift values in plausible ppm range", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_true(all(result$shift > -300 & result$shift < 300))
})

# --- cache ---

test_that("read_nmr_folder cache creates rda file", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  cache_file <- tempfile(fileext = ".rda")
  on.exit(unlink(cache_file))
  suppressMessages(read_nmr_folder(example_dir, cache = cache_file))
  expect_true(file.exists(cache_file))
})

test_that("read_nmr_folder cache returns same data on second call", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  cache_file <- tempfile(fileext = ".rda")
  on.exit(unlink(cache_file))
  r1 <- suppressMessages(read_nmr_folder(example_dir, cache = cache_file))
  r2 <- suppressMessages(read_nmr_folder(example_dir, cache = cache_file))
  expect_equal(nrow(r1), nrow(r2))
  expect_equal(sort(unique(r1$filename)), sort(unique(r2$filename)))
})

test_that("date column is Date class after loading from cache", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  cache_file <- tempfile(fileext = ".rda")
  on.exit(unlink(cache_file))
  suppressMessages(read_nmr_folder(example_dir, cache = cache_file))
  result <- suppressMessages(read_nmr_folder(example_dir, cache = cache_file))
  expect_s3_class(result$date, "Date")
})

# --- known data checks ---

test_that("contaminant peak visible in CD spectra around -5.3 ppm in 31P", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result   <- suppressMessages(read_nmr_folder(example_dir))
  cd_31p   <- result[result$researcher == "CD" & result$nucleus == "31P", ]
  near_con <- cd_31p[abs(cd_31p$shift - (-5.3)) < 0.2, ]
  expect_gte(nrow(near_con), 2)
})

# --- input validation ---

test_that("read_nmr_folder errors on nonexistent folder", {
  expect_error(read_nmr_folder("nonexistent_folder"))
})

test_that("read_nmr_folder errors on non-character input", {
  expect_error(read_nmr_folder(123))
})

test_that("read_nmr_folder errors on vector input", {
  expect_error(read_nmr_folder(c("dir1", "dir2")))
})

test_that("read_nmr_folder returns empty data frame for folder with no jdx files", {
  empty_dir <- tempdir()
  result    <- suppressWarnings(suppressMessages(read_nmr_folder(empty_dir)))
  expect_equal(nrow(result), 0)
})
