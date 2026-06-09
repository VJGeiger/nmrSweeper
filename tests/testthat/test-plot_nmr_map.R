# tests/testthat/test-plot_nmr_map.R

example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
nmr_data    <- suppressMessages(read_nmr_folder(example_dir))

# --- return type ---

test_that("plot_nmr_map returns plotly by default", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr_map(nmr_data, nucleus = "11B")
  expect_s3_class(p, "plotly")
})

test_that("plot_nmr_map returns ggplot when interactive = FALSE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr_map(nmr_data, nucleus = "11B", interactive = FALSE)
  expect_s3_class(p, "ggplot")
})

test_that("plot_nmr_map works for 31P nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr_map(nmr_data, nucleus = "31P")
  expect_s3_class(p, "plotly")
})

test_that("plot_nmr_map accepts manual ppm limits", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr_map(nmr_data, nucleus = "11B", ppm_min = 60, ppm_max = -20)
  expect_s3_class(p, "plotly")
})

test_that("plot_nmr_map works with show_legend = FALSE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr_map(nmr_data, nucleus = "11B",
                    interactive = FALSE, show_legend = FALSE)
  expect_s3_class(p, "ggplot")
})

test_that("plot_nmr_map works with show_legend = TRUE", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr_map(nmr_data, nucleus = "11B",
                    interactive = FALSE, show_legend = TRUE)
  expect_s3_class(p, "ggplot")
})

# --- input validation ---

test_that("plot_nmr_map errors on unknown nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_nmr_map(nmr_data, nucleus = "19F"))
})

test_that("plot_nmr_map errors on non-data-frame input", {
  expect_error(plot_nmr_map("not_a_df", nucleus = "11B"))
})

test_that("plot_nmr_map errors on missing required columns", {
  bad_df <- data.frame(x = 1:3)
  expect_error(plot_nmr_map(bad_df, nucleus = "11B"))
})
