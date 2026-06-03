example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
nmr_data    <- suppressMessages(read_nmr_folder(example_dir))

test_that("plot_nmr returns a plotly object", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr(nmr_data, nucleus = "31P")
  expect_s3_class(p, "plotly")
})

test_that("plot_nmr errors on unknown nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_nmr(nmr_data, nucleus = "19F"))
})

test_that("plot_nmr works for 11B nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr(nmr_data, nucleus = "11B")
  expect_s3_class(p, "plotly")
})

test_that("plot_nmr accepts manual ppm limits", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  p <- plot_nmr(nmr_data, nucleus = "31P", ppm_min = 60, ppm_max = -20)
  expect_s3_class(p, "plotly")
})
