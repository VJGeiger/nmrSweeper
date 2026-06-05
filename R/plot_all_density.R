# plot_all_density.R

utils::globalVariables(c("ppm", "intensity", "linewidth_val"))

#' Plot an accumulated pseudo-spectrum across all spectra
#'
#' Peaks are binned using hierarchical clustering on a pairwise distance
#' matrix -- ensuring bin membership is order-independent. Each bin
#' contributes a Gaussian spike weighted by its peak count. The accumulated
#' curve is normalised to 1. The Gaussian accumulation is fully vectorised
#' via \code{outer()}.
#'
#' @param nmr_data       A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus        Character string selecting nucleus, e.g. \code{"11B"}.
#' @param bin_width      Binning window in ppm passed to \code{stats::cutree}
#'                       as \code{h}. Peaks closer than this are merged.
#'                       Default 0.5 ppm.
#' @param bw             Gaussian sigma in ppm. \code{NULL} uses median peak
#'                       width from data, falling back to Silverman's rule.
#' @param n_grid         Number of points on the ppm axis. Default 4000.
#' @param ppm_min        Left limit (higher ppm). Defaults to max(shift) + 5.
#' @param ppm_max        Right limit (lower ppm). Defaults to min(shift) - 5.
#' @param show_regions   Logical. If TRUE, adds reference shift bands.
#'                       Only supported for \code{"11B"}, \code{"31P"},
#'                       \code{"13C"}. Default FALSE.
#' @param fill_regions   Logical. Passed to \code{\link{add_reference_regions}}.
#'                       Default TRUE.
#' @param trim           Logical. If TRUE (default), x axis is limited to the
#'                       data range. If FALSE, expands to cover the full
#'                       reference region range and pads with zeros.
#' @param rug            Logical. If TRUE (default), adds a rug plot of raw
#'                       peak positions as tick marks below the x axis.
#' @param label_peaks    Integer. Number of tallest local maxima to label with
#'                       their ppm value above the peak tip. 0 disables.
#'                       Default 5.
#' @param vary_linewidth Logical. If TRUE, the line thickness at each grid
#'                       point scales with the number of spectra contributing
#'                       to that region -- thicker where more peaks agree,
#'                       thinner in sparse regions. Default FALSE.
#' @param lw_range       Numeric vector of length 2 giving the minimum and
#'                       maximum line width when \code{vary_linewidth = TRUE}.
#'                       Default \code{c(0.3, 2.0)}.
#' @param colour         Hex colour string used for the spectrum line, rug,
#'                       and peak labels. Default \code{"#4e79a7"}.
#' @param vline          Numeric vector of ppm positions at which to draw
#'                       vertical reference lines. \code{NULL} draws none.
#' @param baseline       Logical. If TRUE (default), draws a solid line at
#'                       y = 0 to anchor the spectrum visually.
#' @param exclude_ranges A list of two-element numeric vectors specifying ppm
#'                       ranges to exclude before accumulation, e.g.
#'                       \code{list(c(1.5, 2.5), c(7.2, 7.4))} to remove
#'                       solvent peaks. \code{NULL} excludes nothing.
#' @return A ggplot object.
#' @importFrom ggplot2 ggplot aes geom_line geom_rug geom_text
#' @importFrom ggplot2 geom_vline geom_hline scale_x_reverse scale_y_continuous
#' @importFrom ggplot2 scale_linewidth_identity labs theme_minimal theme element_blank
#' @importFrom stats dist hclust cutree median sd dnorm
#' @export
plot_all_density <- function(nmr_data,
                             nucleus,
                             bin_width      = 0.5,
                             bw             = NULL,
                             n_grid         = 4000,
                             ppm_min        = NULL,
                             ppm_max        = NULL,
                             show_regions   = FALSE,
                             fill_regions   = TRUE,
                             trim           = TRUE,
                             rug            = TRUE,
                             label_peaks    = 5L,
                             vary_linewidth = FALSE,
                             lw_range       = c(0.3, 2.0),
                             colour         = "#4e79a7",
                             vline          = NULL,
                             baseline       = TRUE,
                             exclude_ranges = NULL) {
  
  # -- input validation -------------------------------------------------------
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
  if (!is.numeric(label_peaks) || length(label_peaks) != 1 || label_peaks < 0)
    stop("`label_peaks` must be a single non-negative integer.")
  label_peaks <- as.integer(label_peaks)
  if (!is.numeric(lw_range) || length(lw_range) != 2 || any(lw_range <= 0))
    stop("`lw_range` must be a two-element positive numeric vector.")
  if (!is.character(colour) || length(colour) != 1 ||
      !grepl("^#[0-9A-Fa-f]{6}$", colour))
    stop("`colour` must be a single hex colour string, e.g. \"#4e79a7\".")
  if (!is.null(vline) && !is.numeric(vline))
    stop("`vline` must be a numeric vector or NULL.")
  if (!is.null(exclude_ranges)) {
    if (!is.list(exclude_ranges))
      stop("`exclude_ranges` must be a list of two-element numeric vectors.")
    bad <- !sapply(exclude_ranges, function(r) is.numeric(r) && length(r) == 2)
    if (any(bad))
      stop("`exclude_ranges` entries must each be a two-element numeric vector.")
  }
  
  # -- subset -----------------------------------------------------------------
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
  
  # -- exclude ranges ---------------------------------------------------------
  if (!is.null(exclude_ranges)) {
    keep <- rep(TRUE, nrow(sub))
    for (r in exclude_ranges) {
      lo   <- min(r)
      hi   <- max(r)
      keep <- keep & !(sub$shift >= lo & sub$shift <= hi)
    }
    n_excluded <- sum(!keep)
    if (n_excluded > 0)
      message("Excluded ", n_excluded, " peak(s) in specified ranges.")
    sub <- sub[keep, ]
    if (nrow(sub) == 0)
      stop("No peaks remain after applying exclude_ranges.")
  }
  
  # -- axis limits ------------------------------------------------------------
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
  
  # -- hierarchical clustering binning ----------------------------------------
  if (nrow(sub) > 1) {
    d      <- stats::dist(sub$shift)
    hc     <- stats::hclust(d, method = "complete")
    labels <- stats::cutree(hc, h = bin_width)
  } else {
    labels <- 1L
  }
  
  bin_centres <- as.vector(tapply(sub$shift, labels, mean))
  bin_counts  <- as.vector(tabulate(labels))
  
  message("Peaks before binning: ", nrow(sub))
  message("Bins after merging:   ", length(bin_centres))
  
  # -- bandwidth --------------------------------------------------------------
  has_width <- "width" %in% names(sub) && any(!is.na(sub$width))
  silverman <- max(0.9 * stats::sd(sub$shift) * nrow(sub)^(-1/5), 1e-4)
  
  sigma <- if (!is.null(bw)) bw
  else if (has_width) stats::median(sub$width, na.rm = TRUE)
  else silverman
  
  message("Sigma: ", round(sigma, 4), " ppm")
  
  # -- vectorised accumulation ------------------------------------------------
  in_data   <- grid >= data_lo & grid <= data_hi
  grid_data <- grid[in_data]
  
  gauss_matrix     <- outer(grid_data, bin_centres,
                            FUN = function(x, mu) dnorm(x, mean = mu, sd = sigma))
  accumulated_data <- as.vector(gauss_matrix %*% bin_counts)
  
  # -- pad outside data range -------------------------------------------------
  accumulated <- numeric(n_grid)
  accumulated[in_data] <- accumulated_data
  
  # -- normalise --------------------------------------------------------------
  acc_max     <- max(accumulated)
  accumulated <- accumulated / acc_max
  
  # -- vary_linewidth: scale line thickness by normalised accumulated value ---
  # Each grid point gets a linewidth proportional to its intensity.
  # This encodes "how many spectra agree here" directly in the line thickness.
  if (vary_linewidth) {
    lw_vals <- lw_range[1] + accumulated * (lw_range[2] - lw_range[1])
  } else {
    lw_vals <- rep(0.7, n_grid)
  }
  
  plot_df <- data.frame(
    ppm           = grid,
    intensity     = accumulated,
    linewidth_val = lw_vals
  )
  
  # -- subtitle ---------------------------------------------------------------
  sub_txt <- paste0("sigma = ", round(sigma, 3),
                    " ppm  |  bin_width = ", bin_width, " ppm")
  if (!is.null(exclude_ranges))
    sub_txt <- paste0(sub_txt, "  |  ", length(exclude_ranges),
                      " range(s) excluded")
  
  # -- build plot -------------------------------------------------------------
  g <- ggplot2::ggplot(plot_df, ggplot2::aes(x = ppm, y = intensity)) +
    ggplot2::scale_x_reverse(limits = c(plot_hi, plot_lo)) +
    ggplot2::scale_y_continuous(limits = c(0, 1.05)) +
    ggplot2::labs(
      x        = paste0(nucleus, " Chemical Shift [ppm]"),
      y        = "Normalised intensity",
      title    = paste0(nucleus, " NMR - accumulated spectrum  (n = ",
                        nrow(sub), " peaks, ",
                        length(unique(sub$filename)), " spectra, ",
                        length(bin_centres), " bins)"),
      subtitle = sub_txt
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.minor   = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank()
    )
  
  # reference regions
  if (show_regions) {
    g <- add_reference_regions(g, nucleus,
                               plot_lo      = plot_lo,
                               plot_hi      = plot_hi,
                               fill_regions = fill_regions)
  }
  
  # baseline
  if (baseline) {
    g <- g + ggplot2::geom_hline(yintercept = 0, linewidth = 0.4,
                                 colour = "grey40")
  }
  
  # vertical reference lines
  if (!is.null(vline)) {
    g <- g + ggplot2::geom_vline(xintercept = vline,
                                 linetype  = "dashed",
                                 linewidth = 0.4,
                                 colour    = "grey40")
  }
  
  # spectrum line — fixed or varying width
  if (vary_linewidth) {
    g <- g + ggplot2::geom_line(
      ggplot2::aes(linewidth = linewidth_val),
      colour = colour
    ) +
      ggplot2::scale_linewidth_identity()
  } else {
    g <- g + ggplot2::geom_line(colour = colour, linewidth = 0.7)
  }
  
  # rug
  if (rug) {
    rug_df <- data.frame(ppm = sub$shift)
    g <- g + ggplot2::geom_rug(
      data        = rug_df,
      mapping     = ggplot2::aes(x = ppm),
      sides       = "b",
      colour      = colour,
      alpha       = 0.5,
      linewidth   = 0.3,
      inherit.aes = FALSE
    )
  }
  
  # peak labels at local maxima
  if (label_peaks > 0L) {
    n_acc   <- length(accumulated)
    is_max  <- c(FALSE,
                 accumulated[2:(n_acc - 1)] > accumulated[1:(n_acc - 2)] &
                   accumulated[2:(n_acc - 1)] > accumulated[3:n_acc],
                 FALSE)
    max_idx <- which(is_max)
    if (length(max_idx) == 0) max_idx <- which.max(accumulated)
    
    max_idx  <- max_idx[order(accumulated[max_idx], decreasing = TRUE)]
    max_idx  <- max_idx[seq_len(min(label_peaks, length(max_idx)))]
    
    label_df <- data.frame(
      ppm       = grid[max_idx],
      intensity = accumulated[max_idx],
      label     = sprintf("%.2f", grid[max_idx])
    )
    g <- g + ggplot2::geom_text(
      data        = label_df,
      mapping     = ggplot2::aes(x = ppm, y = intensity, label = label),
      vjust       = -0.5,
      size        = 2.8,
      colour      = colour,
      inherit.aes = FALSE
    )
  }
  
  g
}