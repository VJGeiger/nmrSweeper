# data-raw/raw_nmr_regions.R
# Run this script to regenerate data/nmr_regions.rda after editing
# uses: inst/extdata/nmr_regions.csv
#
# Usage:
#   source("data-raw/raw_nmr_regions.R")

nmr_regions <- read.csv(
  "inst/extdata/nmr_regions.csv", # contains reference values
  stringsAsFactors = FALSE,
  strip.white      = TRUE
)

# basic sanity check
stopifnot(
  all(c("nucleus", "xmin", "xmax", "label", "colour") %in% names(nmr_regions)),
  all(nmr_regions$xmin < nmr_regions$xmax),
  all(grepl("^#[0-9A-Fa-f]{6}$", nmr_regions$colour))
)

save(nmr_regions, file = "data/nmr_regions.rda")

message("nmr_regions saved to data/nmr_regions.rda")
message("Nuclei available: ", paste(unique(nmr_regions$nucleus), collapse = ", "))
message("Total regions:    ", nrow(nmr_regions))
