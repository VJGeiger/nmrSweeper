# R/globals.R
# Suppress R CMD check NOTEs for variables used inside aes() and other
# non-standard evaluation contexts.

utils::globalVariables(c(
  # plot_all_density
  "ppm",
  "intensity",
  # plot_nmr
  "shift",
  "filename",
  "researcher",
  "solvent",
  # nmr_regions dataset
  "nmr_regions"
))
