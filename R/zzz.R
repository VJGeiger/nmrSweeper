# zzz.R
# Internal shared helpers -- not exported

# -- peak subsetting ----------------------------------------------------------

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

.exclude_ranges <- function(sub, exclude_ranges) {
  if (is.null(exclude_ranges)) return(sub)
  keep <- rep(TRUE, nrow(sub))
  for (r in exclude_ranges) {
    lo   <- min(r); hi <- max(r)
    keep <- keep & !(sub$shift >= lo & sub$shift <= hi)
  }
  n_excluded <- sum(!keep)
  if (n_excluded > 0)
    message("Excluded ", n_excluded, " peak(s) in specified ranges.")
  sub <- sub[keep, ]
  if (nrow(sub) == 0)
    stop("No peaks remain after applying exclude_ranges.")
  sub
}

# -- exclude_ranges validation ------------------------------------------------

.validate_exclude_ranges <- function(exclude_ranges) {
  if (is.null(exclude_ranges)) return(invisible(NULL))
  if (!is.list(exclude_ranges))
    stop("`exclude_ranges` must be a list of two-element numeric vectors.")
  bad <- !sapply(exclude_ranges, function(r) is.numeric(r) && length(r) == 2)
  if (any(bad))
    stop("`exclude_ranges` entries must each be two-element numeric vectors.")
}

# -- hierarchical clustering binning ------------------------------------------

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

.select_sigma <- function(sub, bw) {
  if (!is.null(bw)) return(bw)
  has_width <- "width" %in% names(sub) && any(!is.na(sub$width))
  if (has_width) return(stats::median(sub$width, na.rm = TRUE))
  max(0.9 * stats::sd(sub$shift) * nrow(sub)^(-1/5), 1e-4)
}
