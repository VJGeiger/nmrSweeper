# tests/testthat/test-read_mestreanova_jdx.R

example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
single_file <- file.path(example_dir, "AB", "AB001.1.fid.jdx")
single_31p  <- file.path(example_dir, "CD", "CD001.1.fid.jdx")

# --- return type and structure ---

test_that("read_mestreanova_jdx returns a data frame", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_s3_class(result, "data.frame")
})

test_that("read_mestreanova_jdx returns expected columns including date", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_named(result, c("shift", "height", "width", "nucleus",
                          "solvent", "date", "filename", "researcher"))
})

test_that("read_mestreanova_jdx parses correct number of peaks", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_equal(nrow(result), 2)
})

# --- column types ---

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

test_that("width column is numeric", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_type(result$width, "double")
})

test_that("date column is Date class", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_s3_class(result$date, "Date")
})

# --- metadata extraction ---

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

test_that("read_mestreanova_jdx handles 31P nucleus correctly", {
  skip_if_not(file.exists(single_31p), "Example data not found")
  result <- read_mestreanova_jdx(single_31p)
  expect_equal(unique(result$nucleus), "31P")
})

# --- value sanity ---

test_that("shift values are in a plausible ppm range", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_true(all(result$shift > -300 & result$shift < 300))
})

test_that("width values are positive", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_true(all(result$width > 0, na.rm = TRUE))
})

test_that("no NA shifts in parsed file", {
  skip_if_not(file.exists(single_file), "Example data not found")
  result <- read_mestreanova_jdx(single_file)
  expect_false(any(is.na(result$shift)))
})

test_that("date is NA when LONGDATE field absent", {
  tmp <- tempfile(fileext = ".jdx")
  # write minimal JDX without LONGDATE
  writeLines(c(
    "##TITLE= test",
    "##DATA TYPE= NMR PEAK TABLE",
    "##.OBSERVE NUCLEUS= ^11B",
    "##.SOLVENT NAME= CDCl3",
    "##PEAK TABLE= (XY..XY)",
    "3.0,1000000,0.1",
    "##$MNOVA/PEAK_DATA_TABLE=",
    "##END="
  ), tmp)
  result <- read_mestreanova_jdx(tmp)
  expect_true(is.na(result$date[1]))
  unlink(tmp)
})

# --- input validation ---

test_that("read_mestreanova_jdx returns NULL for missing file", {
  expect_null(suppressWarnings(read_mestreanova_jdx("nonexistent_file.jdx")))
})

test_that("read_mestreanova_jdx errors on non-character filepath", {
  expect_error(read_mestreanova_jdx(123))
})

test_that("read_mestreanova_jdx errors on vector filepath", {
  expect_error(read_mestreanova_jdx(c("file1.jdx", "file2.jdx")))
})

test_that("read_mestreanova_jdx warns on unexpected extension", {
  skip_if_not(file.exists(single_file), "Example data not found")
  tmp <- tempfile(fileext = ".txt")
  file.copy(single_file, tmp)
  expect_warning(read_mestreanova_jdx(tmp), regexp = "extension")
  unlink(tmp)
})

test_that("read_mestreanova_jdx returns NULL for empty file", {
  tmp <- tempfile(fileext = ".jdx")
  file.create(tmp)
  expect_warning(result <- read_mestreanova_jdx(tmp))
  expect_null(result)
  unlink(tmp)
})
