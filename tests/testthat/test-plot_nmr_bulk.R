# tests/testthat/test-plot_nmr_bulk.R

example_dir <- file.path(testthat::test_path("..", ".."), "inst", "example_data")
nmr_data    <- suppressMessages(read_nmr_folder(example_dir))

# helper: run bulk in a temp dir and clean up
run_bulk <- function(...) {
  out <- tempfile()
  on.exit(unlink(out, recursive = TRUE))
  suppressMessages(plot_nmr_bulk(nmr_data, output_dir = out, ...))
  list.files(out)
}

# --- return value ---

test_that("plot_nmr_bulk returns character vector invisibly", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  out <- tempfile()
  on.exit(unlink(out, recursive = TRUE))
  result <- suppressMessages(
    plot_nmr_bulk(nmr_data, output_dir = out)
  )
  expect_type(result, "character")
})

# --- output files ---

test_that("plot_nmr_bulk creates output directory if missing", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  out <- tempfile()
  on.exit(unlink(out, recursive = TRUE))
  expect_false(dir.exists(out))
  suppressMessages(plot_nmr_bulk(nmr_data, output_dir = out))
  expect_true(dir.exists(out))
})

test_that("plot_nmr_bulk saves one map and one density file per nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  files  <- run_bulk()
  nuclei <- unique(nmr_data$nucleus)
  # expect 2 files per nucleus: _map.png and _density.png
  expect_equal(length(files), length(nuclei) * 2)
})

test_that("plot_nmr_bulk file names contain nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  files  <- run_bulk()
  nuclei <- unique(nmr_data$nucleus)
  for (nuc in nuclei) {
    expect_true(any(grepl(nuc, files)),
                label = paste("file for nucleus", nuc, "exists"))
  }
})

test_that("plot_nmr_bulk saves png files by default", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  files <- run_bulk()
  expect_true(all(grepl("\\.png$", files)))
})

test_that("plot_nmr_bulk saves pdf when format = pdf", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  files <- run_bulk(format = "pdf")
  expect_true(all(grepl("\\.pdf$", files)))
})

test_that("plot_nmr_bulk density = FALSE saves only map files", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  files <- run_bulk(density = FALSE)
  expect_true(all(grepl("_map", files)))
  expect_false(any(grepl("_density", files)))
})

test_that("plot_nmr_bulk nuclei parameter filters correctly", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  files <- run_bulk(nuclei = "11B")
  expect_true(all(grepl("11B", files)))
  expect_false(any(grepl("31P", files)))
})

test_that("plot_nmr_bulk warns on unknown nucleus", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  out <- tempfile()
  on.exit(unlink(out, recursive = TRUE))
  expect_warning(
    suppressMessages(
      plot_nmr_bulk(nmr_data, output_dir = out, nuclei = c("11B", "19F"))
    ),
    regexp = "19F"
  )
})

# --- input validation ---

test_that("plot_nmr_bulk errors on non-data-frame input", {
  expect_error(plot_nmr_bulk("not_a_df"))
})

test_that("plot_nmr_bulk errors on missing required columns", {
  bad_df <- data.frame(x = 1:3)
  expect_error(plot_nmr_bulk(bad_df))
})

test_that("plot_nmr_bulk errors when all nuclei unknown", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  out <- tempfile()
  on.exit(unlink(out, recursive = TRUE))
  expect_error(
    suppressWarnings(suppressMessages(
      plot_nmr_bulk(nmr_data, output_dir = out, nuclei = "19F")
    ))
  )
})

test_that("plot_nmr_bulk errors on non-positive width", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_nmr_bulk(nmr_data, width = -1))
})

test_that("plot_nmr_bulk errors on non-positive dpi", {
  skip_if_not(dir.exists(example_dir), "Example data not found")
  expect_error(plot_nmr_bulk(nmr_data, dpi = 0))
})
