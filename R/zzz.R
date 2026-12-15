# zzz.R
# Internal shared helpers 

# -- flag colours -------------------------------------------------------------
# one place for the colours of the common / rare / unique flags, used by
# plot_summarise_density(), plot_cooccurrence() and plot_cooccurrence_tiers().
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
# -- spectrum identity --------------------------------------------------------
# A spectrum is identified by researcher + file name, so that two researchers
# who both have a file called "1.jdx" are two spectra. Every function that
# counts spectra (frequencies, co-occurrence) uses this one definition.

.spectrum_id <- function(df) paste(df$researcher, df$filename, sep = "/")

# -- flags --------------------------------------------------------------------
# common: freq >= thresh_common; unique: freq <= thresh_rare; rare: in between.
# The one place where the rule is written down.

.flag_freq <- function(freq, thresh_common, thresh_rare) {
  ifelse(freq >= thresh_common, "common",
         ifelse(freq <= thresh_rare, "unique", "rare"))
}

# -- cache --------------------------------------------------------------------
# internal columns the cache file adds to the parsed table (removed before return)
.cache_cols <- c(".filepath", ".mtime", ".size")

# -- file lists in the summary table ------------------------------------------
# summarise_density() stores the files of a cluster as one string; the join and
# the split live here so that they cannot drift apart. A file name that itself
# contains .file_sep would be split wrongly.

.file_sep    <- ", "
.join_files  <- function(x) paste(x, collapse = .file_sep)
.split_files <- function(x) strsplit(x, .file_sep, fixed = TRUE)

# -- shortening file names for tooltips ---------------------------------------
# Removes the prefix and suffix that all names share, keeps what differs.
# `f` is a list of character vectors.

.common_prefix_len <- function(x) {
  if (length(x) < 2) return(0L)
  ch <- strsplit(x, "")
  n  <- 0L
  m  <- min(lengths(ch))
  while (n < m && length(unique(vapply(ch, `[`, "", n + 1L))) == 1L) n <- n + 1L
  n
}

.shorten_names <- function(f) {
  all_f <- unique(unlist(f))
  pre   <- .common_prefix_len(all_f)
  rev_f <- vapply(strsplit(all_f, ""), function(z) paste(rev(z), collapse = ""), "")
  suf   <- .common_prefix_len(rev_f)
  lapply(f, function(z) substr(z, pre + 1L, pmax(nchar(z) - suf, pre + 1L)))
}

# -- Gaussian pseudo-spectrum -------------------------------------------------
# Sum of Gaussians (width sigma) at `centres`, weighted by `weights`, evaluated
# on `x`. Used by plot_all_density(), plot_cooccurrence() and plot_nmr_map().

.density_curve <- function(x, centres, weights, sigma) {
  as.vector(outer(x, centres, function(x, mu) stats::dnorm(x, mu, sigma)) %*% weights)
}

# evenly spaced grid over `rng` (c(min, max)) extended by `pad` ppm on both sides
.density_grid <- function(rng, pad, n = 4000) {
  seq(rng[1] - pad, rng[2] + pad, length.out = n)
}

# -- plausible shift range ----------------------------------------------------
# Expected range of a nucleus = lowest xmin to highest xmax of its reference
# regions (nmr_regions), widened by `tol` (fraction of that range) on both
# sides. NULL if there is no check: tol is NULL or the nucleus has no regions.

.shift_limits <- function(nucleus, tol = 0.05) {
  if (is.null(tol) || length(nucleus) != 1 || is.na(nucleus)) return(NULL)
  refs <- tryCatch(nmr_reference_regions(nucleus), error = function(e) NULL)
  if (is.null(refs)) return(NULL)
  lo  <- min(refs$xmin)
  hi  <- max(refs$xmax)
  pad <- tol * (hi - lo)
  c(lo - pad, hi + pad)
}
