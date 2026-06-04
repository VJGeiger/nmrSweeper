# plot_all_density.R

#' Plot an accumulated pseudo-spectrum across all spectra
#'
#' Peaks within \code{bin_width} ppm of each other are merged into a single
#' weighted-average position before accumulation. Each merged peak then
#' contributes a Gaussian spike of height proportional to the number of
#' peaks that fell into that bin. The result is normalised to 1 and returned
#' as a plain ggplot object.
#'
#' @param nmr_data     A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus      Character string selecting nucleus, e.g. \code{"11B"}.
#' @param bin_width    Binning window in ppm. Peaks within this distance are
#'                     merged to their weighted-average shift. Default 0.5 ppm.
#' @param bw           Gaussian sigma in ppm for each spike. NULL uses per-peak
#'                     width from data, falling back to Silverman's rule.
#' @param n_grid       Number of points on the ppm axis. Default 4000.
#' @param ppm_min      Left limit (higher ppm). Defaults to max(shift) + 5.
#' @param ppm_max      Right limit (lower ppm). Defaults to min(shift) - 5.
#' @param fill_regions Logical. Passed to \code{\link{add_reference_regions}}.
#'                     If TRUE (default), draws semi-transparent background fills.
#'                     Only relevant when \code{show_regions = TRUE}.
#' @param show_regions Logical. If TRUE, adds reference shift bands from
#'                     \code{\link{nmr_reference_regions}}. Only supported for
#'                     \code{"11B"}, \code{"31P"}, \code{"13C"}.
#'                     Default FALSE.
#' @param trim         Logical. If TRUE (default), the x axis is limited to the
#'                     range covered by the data. If FALSE, the axis expands to
#'                     the full range of the reference regions for this nucleus
#'                     and the spectrum is padded with zeros outside the data
#'                     range.
#' @return A ggplot object.
#' @importFrom ggplot2 ggplot aes geom_line scale_x_reverse scale_y_continuous
#' @importFrom ggplot2 labs theme_minimal theme element_blank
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

  # ── subset ──────────────────────────────────────────────────────────────
  sub <- nmr_data[nmr_data$nucleus == nucleus, ]

  if (nrow(sub) == 0) {
    stop(paste(
      "No data found for nucleus:", nucleus,
      "\nAvailable nuclei:", paste(unique(nmr_data$nucleus), collapse = ", ")
    ))
  }

  # ── data range (always derived from actual shifts) ───────────────────────
  if (is.null(ppm_min)) ppm_min <- max(sub$shift, na.rm = TRUE) + 5
  if (is.null(ppm_max)) ppm_max <- min(sub$shift, na.rm = TRUE) - 5

  data_lo <- min(ppm_min, ppm_max)
  data_hi <- max(ppm_min, ppm_max)

  # ── plot range: expand to reference regions when trim = FALSE ────────────
  if (!trim && show_regions) {
    refs     <- nmr_reference_regions(nucleus)
    plot_lo  <- min(data_lo, min(refs$xmin))
    plot_hi  <- max(data_hi, max(refs$xmax))
  } else {
    plot_lo  <- data_lo
    plot_hi  <- data_hi
  }

  grid <- seq(plot_lo, plot_hi, length.out = n_grid)

  # ── binning ──────────────────────────────────────────────────────────────
  shifts_sorted <- sort(sub$shift)
  bins <- list()
  used <- logical(length(shifts_sorted))

  for (i in seq_along(shifts_sorted)) {
    if (used[i]) next
    in_bin     <- !used & abs(shifts_sorted - shifts_sorted[i]) <= bin_width
    bin_shifts <- shifts_sorted[in_bin]
    bins       <- c(bins, list(list(centre = mean(bin_shifts),
                                    count  = sum(in_bin))))
    used[in_bin] <- TRUE
  }

  bin_centres <- sapply(bins, `[[`, "centre")
  bin_counts  <- sapply(bins, `[[`, "count")

  message("Peaks before binning: ", nrow(sub))
  message("Bins after merging:   ", length(bin_centres))

  # ── bandwidth ────────────────────────────────────────────────────────────
  has_width <- "width" %in% names(sub) && any(!is.na(sub$width))
  silverman <- max(0.9 * sd(sub$shift, na.rm = TRUE) * nrow(sub)^(-1/5), 1e-4)

  sigma <- if (!is.null(bw)) {
    bw
  } else if (has_width) {
    median(sub$width, na.rm = TRUE)
  } else {
    silverman
  }

  message("Sigma: ", round(sigma, 4), " ppm")

  # ── accumulate ───────────────────────────────────────────────────────────
  # Only evaluate Gaussians at grid points within the data range;
  # points outside are left at zero (the padding for trim = FALSE).
  accumulated <- numeric(n_grid)
  in_data     <- grid >= data_lo & grid <= data_hi

  for (i in seq_along(bin_centres)) {
    accumulated[in_data] <- accumulated[in_data] +
      bin_counts[i] * dnorm(grid[in_data], mean = bin_centres[i], sd = sigma)
  }

  accumulated <- accumulated / max(accumulated)

  plot_df <- data.frame(ppm = grid, intensity = accumulated)

  # ── build plot ───────────────────────────────────────────────────────────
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
    g <- add_reference_regions(g, nucleus, plot_lo = plot_lo, plot_hi = plot_hi,
                               fill_regions = fill_regions)
  }

  g + ggplot2::geom_line(colour = "#4e79a7", linewidth = 0.7)
}
