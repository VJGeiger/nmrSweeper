# tests/testthat/test-total_spectra_silent.R
# total_spectra (frequency denominator), silent (console messages) and the
# co-occurrence plots (no ggplot warnings, real line breaks in hover text)

data(example_31P, package = "nmrSweeper")
n_files <- nrow(unique(example_31P[example_31P$nucleus == "31P", c("researcher", "filename")]))
n_pairs <- nrow(unique(example_31P[example_31P$nucleus == "31P",
                                   c("researcher", "filename")]))

# --- total_spectra ---

test_that("summarise_density divides by total_spectra when given", {
  win <- example_31P[example_31P$shift > 40, ]
  a <- summarise_density(win, nucleus = "31P", full = TRUE, silent = TRUE)
  b <- summarise_density(win, nucleus = "31P", full = TRUE,
                         total_spectra = n_files, silent = TRUE)
  expect_equal(b$freq, round(b$n_spectra / n_files, 3))
  expect_true(all(b$freq[match(a$centre, b$centre)] <= a$freq))
})

test_that("total_spectra smaller than the spectra in the data is an error", {
  expect_error(
    summarise_density(example_31P, nucleus = "31P", total_spectra = 1, silent = TRUE),
    "total_spectra"
  )
  expect_error(
    summarise_density(example_31P, nucleus = "31P", total_spectra = "a", silent = TRUE),
    "total_spectra"
  )
})

test_that("co-occurrence frequencies follow total_spectra", {
  d1 <- nmrSweeper:::.cooccurrence_data(example_31P, "31P", 0.5, 0.5, 0.2, NULL)
  d2 <- nmrSweeper:::.cooccurrence_data(example_31P, "31P", 0.5, 0.5, 0.2, NULL,
                                        total_spectra = 2 * n_pairs)
  expect_equal(d2$df$freq, d1$df$freq / 2)
  expect_error(
    plot_cooccurrence(example_31P, "31P", total_spectra = 1, silent = TRUE),
    "total_spectra"
  )
})

# --- silent ---

test_that("silent = TRUE suppresses the informational messages", {
  expect_message(summarise_density(example_31P, nucleus = "31P"), "peak summary")
  expect_silent(summarise_density(example_31P, nucleus = "31P", silent = TRUE))
  expect_silent(
    plot_all_density(example_31P, nucleus = "31P", silent = TRUE)
  )
  expect_silent(
    summarise_density(example_31P, nucleus = "31P", exclude_ranges = list(c(40, 45)),
                      silent = TRUE)
  )
})

test_that("the option nmrSweeper.silent silences all functions", {
  old <- options(nmrSweeper.silent = TRUE)
  on.exit(options(old))
  expect_silent(summarise_density(example_31P, nucleus = "31P"))
  expect_silent(plot_all_density(example_31P, nucleus = "31P"))
})

test_that("silent does not hide warnings", {
  empty <- tempfile("emptydir")
  dir.create(empty)
  expect_warning(read_nmr_folder(empty, silent = TRUE), "No .jdx")
})

# --- co-occurrence plots ---

test_that("co-occurrence plots build without warnings", {
  expect_s3_class(
    expect_silent(plot_cooccurrence(example_31P, "31P", silent = TRUE)), "ggplot")
  expect_s3_class(
    expect_silent(plot_cooccurrence_tiers(example_31P, "31P", silent = TRUE)), "ggplot")
})

test_that("interactive co-occurrence plots are plotly objects", {
  expect_s3_class(plot_cooccurrence(example_31P, "31P", interactive = TRUE,
                                    silent = TRUE), "plotly")
  expect_s3_class(plot_cooccurrence_tiers(example_31P, "31P", interactive = TRUE,
                                          silent = TRUE), "plotly")
})

test_that("tier hover text uses real line breaks", {
  g <- plot_cooccurrence_tiers(example_31P, "31P", tooltip_researchers = TRUE,
                               silent = TRUE)
  txt <- g$layers[[length(g$layers)]]$data$text
  expect_false(any(grepl("\\n", txt, fixed = TRUE)))   # no literal backslash-n
  expect_true(all(grepl("\n", txt, fixed = TRUE)))
})
