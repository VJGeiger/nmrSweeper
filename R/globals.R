# R/globals.R
# Suppress R CMD check NOTEs for variables used inside aes() and other
# non-standard evaluation contexts.

utils::globalVariables(c(
  # plot_all_density
  "ppm",
  "intensity",
  "linewidth_val",
  # plot_nmr_map
  "shift",
  "filename",
  "researcher",
  "solvent",
  # plot_summarise_density
  "centre",
  "freq",
  "flag",
  "freq_label",
  "n_spectra",
  "researchers",
  "y_val",
  # nmr_regions dataset
  "nmr_regions"
))
