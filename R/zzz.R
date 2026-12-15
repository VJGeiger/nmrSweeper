# zzz.R
# Internal shared helpers 

# -- flag colours -------------------------------------------------------------
# one place for the colours of the common / rare / unique flags, used by
# plot_summarise_density(), plot_cooccurrence() and plot_cooccurrence_heatmap().
# Override per session with e.g.
#   options(nmrSweeper.flag_colours = c(rare = "#e67e22", unique = "#8e44ad"))

.flag_colours <- function() {
  cols <- c(common = "#7f8c8d", rare = "#f1c40f", unique = "#c0392b")
  user <- getOption("nmrSweeper.flag_colours")
  if (!is.null(user)) {
    bad <- setdiff(names(user), names(cols))
    if (length(bad) > 0 || is.null(names(user)))
      warning("`nmrSweeper.flag_colours` must be a named vector with names ",
              "from: common, rare, unique.")
    ok <- intersect(names(user), names(cols))
    cols[ok] <- user[ok]
  }
  cols
}

# -- console messages ---------------------------------------------------------
# Informational messages go through .say(), so that `silent = TRUE` in a
# function, or options(nmrSweeper.silent = TRUE) for the whole session, turns
# them off. Warnings and errors are never silenced. The option can only
# silence, it never overrides an explicit silent = TRUE.

.is_silent <- function(silent = FALSE) {
  isTRUE(silent) || isTRUE(getOption("nmrSweeper.silent", FALSE))
}

.say <- function(..., silent = FALSE) {
  if (!.is_silent(silent)) message(...)
  invisible(NULL)
}

# -- denominator for frequencies ----------------------------------------------
# `observed` is the number of spectra found in the data after the nucleus
# subset and exclude_ranges. A user-supplied total_spectra replaces it, e.g.
# when the data were filtered (ppm window, researchers) before the call but the
# frequencies should still refer to all spectra.

.resolve_total <- function(total_spectra, observed) {
  if (is.null(total_spectra)) return(observed)
  if (!is.numeric(total_spectra) || length(total_spectra) != 1 ||
      !is.finite(total_spectra) || total_spectra < 1)
    stop("`total_spectra` must be a single positive number or NULL.")
  if (total_spectra < observed)
    stop("`total_spectra` (", total_spectra, ") is smaller than the number of ",
         "spectra in the data (", observed, ").")
  total_spectra
}

# -- peak subsetting ----------------------------------------------------------
# uses: plot_all_density.R, plot_nmr_map.R, summarise_density.R, find_similar_peaks.R

.subset_nucleus <- function(nmr_data, nucleus) {
  sub <- nmr_data[nmr_data$nucleus == nucleus, ]
  if (nrow(sub) == 0)
    stop(paste("No data found for nucleus:", nucleus,
               "\nAvailable nuclei:",
               paste(unique(nmr_data$nucleus), collapse = ", ")))
  if (any(is.na(sub$shift)))
    warning("NA values in shift column will be ignored.")
  sub <- sub[!is.na(sub$shift), ]
  if (!all(is.numeric(sub$shift)))
    stop("shift column must be numeric.")
  if (any(!is.finite(sub$shift)))
    stop("shift column contains Inf or NaN values.")
  sub
}

# -- range exclusion ----------------------------------------------------------
# uses: plot_all_density.R, summarise_density.R

.exclude_ranges <- function(sub, exclude_ranges, silent = FALSE) {
  if (is.null(exclude_ranges)) return(sub)
  keep <- rep(TRUE, nrow(sub))
  for (r in exclude_ranges) {
    lo   <- min(r); hi <- max(r)
    keep <- keep & !(sub$shift >= lo & sub$shift <= hi)
  }
  n_excluded <- sum(!keep)
  if (n_excluded > 0)
    .say("Excluded ", n_excluded, " peak(s) in specified ranges.", silent = silent)
  sub <- sub[keep, ]
  if (nrow(sub) == 0)
    stop("No peaks remain after applying exclude_ranges.")
  sub
}

# -- hierarchical clustering binning ------------------------------------------
# uses: plot_all_density.R, summarise_density.R

.bin_peaks <- function(sub, bin_width) {
  if (nrow(sub) > 1) {
    d      <- stats::dist(sub$shift)
    hc     <- stats::hclust(d, method = "complete")
    labels <- stats::cutree(hc, h = bin_width)
  } else {
    labels <- 1L
  }
  bin_centres <- as.vector(tapply(sub$shift, labels, mean))
  bin_counts  <- as.vector(tabulate(labels))
  list(labels = labels, centres = bin_centres, counts = bin_counts)
}

# -- bandwidth selection ------------------------------------------------------
# uses: plot_all_density.R

.select_sigma <- function(sub, bw) {
  if (!is.null(bw)) return(bw)
  has_width <- "width" %in% names(sub) && any(!is.na(sub$width))
  if (has_width) return(stats::median(sub$width, na.rm = TRUE))
  max(0.9 * stats::sd(sub$shift) * nrow(sub)^(-1/5), 1e-4)
}

# -- basic df validation ------------------------------------------------------
# uses: plot_all_density.R

.validate_nmr_data <- function(nmr_data, required_cols) {
  if (!is.data.frame(nmr_data))
    stop("`nmr_data` must be a data frame.")
  missing_cols <- setdiff(required_cols, names(nmr_data))
  if (length(missing_cols) > 0)
    stop(paste("Missing required columns:",
               paste(missing_cols, collapse = ", ")))
}