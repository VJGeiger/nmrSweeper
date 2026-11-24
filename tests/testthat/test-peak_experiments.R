test_that("peak_experiments returns the files of the nearest cluster", {
  data(example_31P)
  tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
  f <- peak_experiments(tbl, tbl$centre[1])
  expect_type(f, "character")
  expect_length(f, tbl$n_spectra[1])
})
