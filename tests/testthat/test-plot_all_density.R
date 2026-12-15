# tests/testthat/test-plot_all_density.R

example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
nmr_data    <- suppressMessages(read_nmr_folder(example_dir))

# --- return type ---

test_that("plot_all_density returns a ggplot object", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(plot_all_density(nmr_data, nucleus = "11B"))
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density returns plotly when interactive = TRUE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(plot_all_density(nmr_data, nucleus = "11B",
                                          interactive = TRUE))
  expect_s3_class(p, "plotly")
})

test_that("plot_all_density works for 31P", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(plot_all_density(nmr_data, nucleus = "31P"))
  expect_s3_class(p, "ggplot")
})

# --- parameters ---

test_that("plot_all_density works with show_regions = TRUE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", show_regions = TRUE)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with trim = FALSE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B",
                     show_regions = TRUE, trim = FALSE)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with explicit bw", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", bw = 0.2)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with explicit bin_width", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", bin_width = 1.0)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with rug = FALSE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", rug = FALSE)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with label_peaks = 0", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", label_peaks = 0)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with label_peaks = 3", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", label_peaks = 3)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with vary_linewidth = TRUE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", vary_linewidth = TRUE)
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with vline", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", vline = c(5, 10))
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with exclude_ranges", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B",
                     exclude_ranges = list(c(0, 5)))
  )
  expect_s3_class(p, "ggplot")
})

test_that("plot_all_density works with custom colour", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- suppressMessages(
    plot_all_density(nmr_data, nucleus = "11B", colour = "#e07b54")
  )
  expect_s3_class(p, "ggplot")
})

# --- input validation ---

test_that("plot_all_density errors on unknown nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_all_density(nmr_data, nucleus = "19F"))
})

test_that("plot_all_density errors on non-data-frame input", {
  expect_error(plot_all_density("not_a_df", nucleus = "11B"))
})

test_that("plot_all_density errors on missing required columns", {
  bad_df <- data.frame(x = 1:3)
  expect_error(plot_all_density(bad_df, nucleus = "11B"))
})

test_that("plot_all_density errors on non-positive bin_width", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_all_density(nmr_data, nucleus = "11B", bin_width = -1))
})

test_that("plot_all_density errors on non-positive bw", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_all_density(nmr_data, nucleus = "11B", bw = 0))
})

test_that("plot_all_density errors on negative label_peaks", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_all_density(nmr_data, nucleus = "11B", label_peaks = -1))
})

test_that("plot_all_density errors on invalid colour", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_all_density(nmr_data, nucleus = "11B", colour = "blue"))
})

# --- reference regions ---

test_that("nmr_reference_regions returns a data frame", {
  refs <- nmr_reference_regions("11B")
  expect_s3_class(refs, "data.frame")
})

test_that("nmr_reference_regions has correct columns", {
  refs <- nmr_reference_regions("11B")
  expect_named(refs, c("nucleus", "xmin", "xmax", "label", "colour", "source"),
               ignore.order = TRUE)
})

test_that("nmr_reference_regions errors on unknown nucleus", {
  expect_error(nmr_reference_regions("99X"))
})

test_that("nmr_reference_regions xmin < xmax for all rows", {
  for (nuc in c("11B", "31P", "13C")) {
    refs <- nmr_reference_regions(nuc)
    expect_true(all(refs$xmin < refs$xmax),
                label = paste("xmin < xmax for", nuc))
  }
})

test_that("nmr_regions colour values are valid hex codes", {
  data(nmr_regions, package = "nmrSweeper")
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", nmr_regions$colour)))
})
