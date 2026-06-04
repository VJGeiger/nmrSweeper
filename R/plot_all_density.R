# plot_all_density.R

#' Plot an accumulated pseudo-spectrum across all spectra
#'
#' Peaks are binned using hierarchical clustering on a pairwise distance
#' matrix - ensuring bin membership is order-independent. Each bin
#' contributes a Gaussian spike weighted by its peak count. The accumulated
#' curve is normalised to 1. The Gaussian accumulation is fully vectorised
#' via \code{outer()}.
#'
#' @param nmr_data     A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus      Character string selecting nucleus, e.g. \code{"11B"}.
#' @param bin_width    Binning window in ppm passed to \code{stats::cutree}
#'                     as \code{h}. Peaks closer than this are merged.
#'                     Default 0.5 ppm.
#' @param bw           Gaussian sigma in ppm. \code{NULL} uses median peak
#'                     width from data, falling back to Silverman's rule.
#' @param n_grid       Number of points on the ppm axis. Default 4000.
#' @param ppm_min      Left limit (higher ppm). Defaults to max(shift) + 5.
#' @param ppm_max      Right limit (lower ppm). Defaults to min(shift) - 5.
#' @param show_regions Logical. If TRUE, adds reference shift bands.
#'                     Only supported for \code{"11B"}, \code{"31P"},
#'                     \code{"13C"}. Default FALSE.
#' @param fill_regions Logical. Passed to \code{\link{add_reference_regions}}.
#'                     Default TRUE.
#' @param trim         Logical. If TRUE (default), x axis is limited to the
#'                     data range. If FALSE, expands to cover the full
#'                     reference region range and pads with zeros.
#' @return A ggplot object.
#' @importFrom ggplot2 ggplot aes geom_line scale_x_reverse scale_y_continuous
#' @importFrom ggplot2 labs theme_minimal theme element_blank
#' @importFrom stats dist hclust cutree median sd dnorm
#' @export
plot_all_density <- function(nmr_data,
                             nucleus,
                             bin_width    = 0.5,
                             bw           = NULL,
                             n_grid       = 4000,
                             ppm_min      = NULL,
                             ppm_max      = NULL,
                             show_regions = FALSE,
                             fill_regions = TRUE,
                             trim         = TRUE) {

  # - input validation --------------------------─
  if (!is.data.frame(nmr_data))
    stop("`nmr_data` must be a data frame.")
  required_cols <- c("shift", "nucleus", "filename")
  missing_cols  <- setdiff(required_cols, names(nmr_data))
  if (length(missing_cols) > 0)
    stop(paste("Missing required columns:", paste(missing_cols, collapse = ", ")))
  if (!is.character(nucleus) || length(nucleus) != 1)
    stop("`nucleus` must be a single character string.")
  if (!is.numeric(bin_width) || bin_width <= 0)
    stop("`bin_width` must be a positive number.")
  if (!is.null(bw) && (!is.numeric(bw) || bw <= 0))
    stop("`bw` must be a positive number or NULL.")

  # - subset -------------------------------─
  sub <- nmr_data[nmr_data$nucleus == nucleus, ]

  if (nrow(sub) == 0)
    stop(paste("No data found for nucleus:", nucleus,
               "\nAvailable nuclei:",
               paste(unique(nmr_data$nucleus), collapse = ", ")))

  if (any(is.na(sub$shift)))
    warning("NA values in shift column - they will be ignored.")
  sub <- sub[!is.na(sub$shift), ]

  if (!all(is.numeric(sub$shift)))
    stop("shift column must be numeric.")
  if (any(!is.finite(sub$shift)))
    stop("shift column contains Inf or NaN values.")

  # - axis limits -----------------------------─
  if (is.null(ppm_min)) ppm_min <- max(sub$shift) + 5
  if (is.null(ppm_max)) ppm_max <- min(sub$shift) - 5

  data_lo <- min(ppm_min, ppm_max)
  data_hi <- max(ppm_min, ppm_max)

  if (!trim && show_regions) {
    refs    <- nmr_reference_regions(nucleus)
    plot_lo <- min(data_lo, min(refs$xmin))
    plot_hi <- max(data_hi, max(refs$xmax))
  } else {
    plot_lo <- data_lo
    plot_hi <- data_hi
  }

  grid <- seq(plot_lo, plot_hi, length.out = n_grid)

  # - hierarchical clustering binning (order-independent) ---------
  if (nrow(sub) > 1) {
    d      <- stats::dist(sub$shift)
    hc     <- stats::hclust(d, method = "complete")
    labels <- stats::cutree(hc, h = bin_width)
  } else {
    labels <- 1L
  }

  bin_centres <- tapply(sub$shift, labels, mean)
  bin_counts  <- tabulate(labels)

  message("Peaks before binning: ", nrow(sub))
  message("Bins after merging:   ", length(bin_centres))

  # - bandwidth ------------------------------─
  has_width <- "width" %in% names(sub) && any(!is.na(sub$width))
  silverman <- max(0.9 * stats::sd(sub$shift) * nrow(sub)^(-1/5), 1e-4)

  sigma <- if (!is.null(bw)) {
    bw
  } else if (has_width) {
    stats::median(sub$width, na.rm = TRUE)
  } else {
    silverman
  }

  message("Sigma: ", round(sigma, 4), " ppm")

  # - vectorised accumulation via outer() -----------------
  # outer() produces an n_grid x n_bins matrix of dnorm values in one call;
  # each column is weighted by bin count then summed across bins.
  in_data     <- grid >= data_lo & grid <= data_hi
  grid_data   <- grid[in_data]

  gauss_matrix  <- outer(grid_data, bin_centres,
                         FUN = function(x, mu) dnorm(x, mean = mu, sd = sigma))
  # weight each column by its bin count and sum rows
  accumulated_data <- as.vector(gauss_matrix %*% bin_counts)

  # pad with zeros outside data range (for trim = FALSE)
  accumulated <- numeric(n_grid)
  accumulated[in_data] <- accumulated_data

  # - normalise ------------------------------─
  accumulated <- accumulated / max(accumulated)

  plot_df <- data.frame(ppm = grid, intensity = accumulated)

  # - build plot ------------------------------
  g <- ggplot2::ggplot(plot_df, ggplot2::aes(x = ppm, y = intensity)) +
    ggplot2::scale_x_reverse(limits = c(plot_hi, plot_lo)) +
    ggplot2::scale_y_continuous(limits = c(0, 1.05)) +
    ggplot2::labs(
      x     = paste0(nucleus, " Chemical Shift [ppm]"),
      y     = "Normalised intensity",
      title = paste0(nucleus, " NMR \u2014 accumulated spectrum  (n = ",
                     nrow(sub), " peaks, ",
                     length(unique(sub$filename)), " spectra, ",
                     length(bin_centres), " bins)")
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.minor   = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank()
    )

  if (show_regions) {
    g <- add_reference_regions(g, nucleus,
                               plot_lo      = plot_lo,
                               plot_hi      = plot_hi,
                               fill_regions = fill_regions)
  }

  g + ggplot2::geom_line(colour = "#4e79a7", linewidth = 0.7)
}
