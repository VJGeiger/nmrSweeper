# Synthetic 31P NMR example dataset
# Mimics a lab where multiple researchers are making phosphine and phosphine
# oxide compounds. Peaks are clustered around known 31P shift regions.

set.seed(42)

make_peaks <- function(researcher, filename, shifts, widths, date) {
  data.frame(
    shift      = shifts,
    height     = abs(rnorm(length(shifts), mean = 1e7, sd = 2e6)),
    width      = widths,
    nucleus    = "31P",
    solvent    = sample(c("CDCl3", "CD2Cl2", "THF"), length(shifts),
                        replace = TRUE),
    date       = as.Date(date),
    filename   = filename,
    researcher = researcher,
    stringsAsFactors = FALSE
  )
}

# --- Researcher AB ---
# Making phosphine oxides (around 25-35 ppm) consistently
# Occasional phosphine starting material (~-5 ppm)
ab_data <- rbind(
  make_peaks("AB", "AB001.jdx", c(28.3, -4.8),        c(0.12, 0.09), "2021-03-12"),
  make_peaks("AB", "AB002.jdx", c(29.1, -4.9),        c(0.11, 0.10), "2021-04-05"),
  make_peaks("AB", "AB003.jdx", c(28.7, -5.1, 31.2),  c(0.13, 0.09, 0.15), "2021-06-18"),
  make_peaks("AB", "AB004.jdx", c(28.9, 31.0),        c(0.12, 0.14), "2021-09-22"),
  make_peaks("AB", "AB005.jdx", c(29.3),               c(0.11), "2022-01-10")
)

# --- Researcher CD ---
# Working on phosphonates (around 15-25 ppm)
# Has a mysterious peak at 42.1 ppm in early work (now knows it was OPPh3)
cd_data <- rbind(
  make_peaks("CD", "CD001.jdx", c(18.2, 42.1),        c(0.18, 0.20), "2021-02-08"),
  make_peaks("CD", "CD002.jdx", c(17.8, 42.3),        c(0.17, 0.21), "2021-03-15"),
  make_peaks("CD", "CD003.jdx", c(18.5),               c(0.19),        "2021-05-20"),
  make_peaks("CD", "CD004.jdx", c(18.1, 19.3),        c(0.18, 0.16), "2021-08-11"),
  make_peaks("CD", "CD005.jdx", c(17.9, 18.8),        c(0.20, 0.17), "2022-02-03")
)

# --- Researcher EF ---
# Working on tertiary phosphines (around -5 to 0 ppm)
# Shares the OPPh3 impurity with CD (42 ppm) -- the connection to find!
ef_data <- rbind(
  make_peaks("EF", "EF001.jdx", c(-3.2, 42.0),        c(0.08, 0.22), "2023-01-17"),
  make_peaks("EF", "EF002.jdx", c(-3.5),               c(0.09),        "2023-02-28"),
  make_peaks("EF", "EF003.jdx", c(-3.1, -1.8),        c(0.08, 0.10), "2023-04-05"),
  make_peaks("EF", "EF004.jdx", c(-3.3, 42.4),        c(0.09, 0.19), "2023-06-14"),
  make_peaks("EF", "EF005.jdx", c(-3.0),               c(0.08),        "2023-09-22")
)

example_31P <- rbind(ab_data, cd_data, ef_data)
rownames(example_31P) <- NULL

example_31P
