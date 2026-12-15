# R/globals.R

#' @importFrom utils globalVariables
NULL

utils::globalVariables(c(
  # plot_all_density
  "ppm",
  "intensity",
  "linewidth_val",
  "text",
  "label",
  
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
  "freq_pct",
  "n_spectra",
  "researchers",
  "y_val",
  
  # plot_nmr_map (highlight)
  "alpha_pt",

  # plot_summarise_density (tooltips)
  "res_wrap",
  "files_wrap",

  # plot_cooccurrence, plot_cooccurrence_tiers (ggplot aesthetics)
  "x",
  "xend",
  "y",
  "yend",
  "id",
  "n",
  "size_val",

  # find_similar_peaks
  "delta",
  "date",
  
  # nmr_regions dataset
  "nmr_regions"
))

