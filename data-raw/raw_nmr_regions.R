# data-raw/raw_nmr_regions.R
# Run this script to regenerate data/nmr_regions.rda after editing
# uses: inst/extdata/nmr_regions.csv
#
# Usage (from package root):
#   source("data-raw/raw_nmr_regions.R")

nmr_regions <- read.csv(
  "inst/extdata/nmr_regions.csv",
  stringsAsFactors = FALSE,
  strip.white      = TRUE
)

# basic sanity check
stopifnot(
  all(c("nucleus", "xmin", "xmax", "label", "colour") %in% names(nmr_regions)),
  all(nmr_regions$xmin < nmr_regions$xmax),
  all(grepl("^#[0-9A-Fa-f]{6}$", nmr_regions$colour))
)

usethis::use_data(nmr_regions, overwrite = TRUE)

message("nmr_regions saved to data/nmr_regions.rda")
message("Nuclei available: ", paste(unique(nmr_regions$nucleus), collapse = ", "))
message("Total regions:    ", nrow(nmr_regions))
