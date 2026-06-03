# Resolve example data relative to package root
# test_path("../..") goes from tests/testthat/ up to package root
example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
single_file  <- file.path(example_dir, "AB", "AB001.1.fid.jdx")
single_31p   <- file.path(example_dir, "CD", "CD001.1.fid.jdx")

test_that("read_mestreanova_jdx returns a data frame", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_s3_class(result, "data.frame")
})

test_that("read_mestreanova_jdx returns expected columns", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_named(result, c("shift", "height", "width", "nucleus", "solvent", "filename", "researcher"))
})

test_that("read_mestreanova_jdx parses correct number of peaks", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_equal(nrow(result), 2)
})

test_that("read_mestreanova_jdx extracts correct nucleus", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_equal(unique(result$nucleus), "11B")
})

test_that("read_mestreanova_jdx extracts correct solvent", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_equal(unique(result$solvent), "CDCl3")
})

test_that("read_mestreanova_jdx extracts correct filename", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_equal(unique(result$filename), "AB001.1.fid.jdx")
})

test_that("read_mestreanova_jdx extracts researcher from parent folder", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_equal(unique(result$researcher), "AB")
})

test_that("shift column is numeric", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_type(result$shift, "double")
})

test_that("height column is numeric", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_type(result$height, "double")
})

test_that("read_mestreanova_jdx returns NULL for missing file", {
  expect_null(suppressWarnings(read_mestreanova_jdx("nonexistent_file.jdx")))
})

test_that("read_mestreanova_jdx handles 31P nucleus correctly", {
  skip_if_not(file.exists(single_31p), "Example data not found")
  result <- read_mestreanova_jdx(single_31p)
  expect_equal(unique(result$nucleus), "31P")
})

test_that("shift values are in a plausible ppm range", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_true(all(result$shift > -300 & result$shift < 300))
})
