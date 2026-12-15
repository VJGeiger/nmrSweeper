# tests/testthat/test-plot_summarise_density.R

# --- setup ---

tbl <- suppressMessages(
  summarise_density(
    { data(example_31P, package = "nmrSweeper"); example_31P },
    nucleus = "31P",
    full    = TRUE
  )
)

# --- return type ---

test_that("plot_summarise_density returns ggplot by default", {
  p <- plot_summarise_density(tbl, nucleus = "31P")
  expect_s3_class(p, "ggplot")
})

test_that("plot_summarise_density returns plotly when interactive = TRUE", {
  p <- plot_summarise_density(tbl, nucleus = "31P", interactive = TRUE)
  expect_s3_class(p, "plotly")
})

# --- parameters ---

test_that("plot_summarise_density works with reciprocal = FALSE", {
  p <- plot_summarise_density(tbl, nucleus = "31P", reciprocal = FALSE)
  expect_s3_class(p, "ggplot")
})

test_that("plot_summarise_density works with log_scale = FALSE", {
  p <- plot_summarise_density(tbl, nucleus = "31P", log_scale = FALSE)
  expect_s3_class(p, "ggplot")
})

test_that("plot_summarise_density works with min_freq = 0", {
  p <- plot_summarise_density(tbl, nucleus = "31P", min_freq = 0)
  expect_s3_class(p, "ggplot")
})

test_that("plot_summarise_density messages about filtered peaks", {
  expect_message(
    plot_summarise_density(tbl, nucleus = "31P", min_freq = 0.3),
    regexp = "removed"
  )
})

# --- input validation ---

test_that("plot_summarise_density errors on non-data-frame input", {
  expect_error(plot_summarise_density("not_a_df", nucleus = "31P"))
})

test_that("plot_summarise_density errors on missing columns", {
  bad_df <- data.frame(x = 1:3)
  expect_error(plot_summarise_density(bad_df, nucleus = "31P"))
})

test_that("plot_summarise_density errors on invalid min_freq", {
  expect_error(plot_summarise_density(tbl, nucleus = "31P", min_freq = 2))
})

test_that("plot_summarise_density errors when all peaks filtered", {
  expect_error(plot_summarise_density(tbl, nucleus = "31P", min_freq = 0.99))
})
