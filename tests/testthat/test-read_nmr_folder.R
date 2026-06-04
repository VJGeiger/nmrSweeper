# tests/testthat/test-read_nmr_folder.R

example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")

# --- return type and structure ---

test_that("read_nmr_folder returns a data frame", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_s3_class(result, "data.frame")
})

test_that("read_nmr_folder result has all expected columns", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  result <- suppressMessages(read_nmr_folder(example_dir))
  expect_named(result, c("shift", "height", "width", "nucleus",
                          "solvent", "filename", "researcher"))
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
  result    <- suppressWarnings(read_nmr_folder(empty_dir))
  expect_equal(nrow(result), 0)
})
