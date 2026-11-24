# plot_nmr_map.R
# Stacked NMR peak map, interactive or static

#' Plot stacked NMR peaks coloured by researcher
#'
#' @param nmr_data    A data frame from \code{\link{read_nmr_folder}}
#' @param nucleus     Character string selecting nucleus e.g. \code{"31P"},
#'                   \code{"11B"}, \code{"13C"}.
#' @param ppm_min    Left limit of x-axis (remember: NMR x-axis is reversed).
#'                   Defaults to max shift + 10 ppm.
#' @param ppm_max    Right limit of x-axis. Defaults to min shift - 10 ppm.
#' @param interactive  Logical. If TRUE (default), returns a plotly interactive
#'                    plot with hover tooltips. If FALSE, returns a static
#'                    ggplot object suitable for saving.
#' @param show_legend  Logical. If TRUE, shows the researcher colour legend.
#'                    Defaults to FALSE when interactive (tooltip suffices)
#'                    and TRUE when static.
#' @param highlight  Logical. If TRUE, points are made more transparent the
#'                    higher the density of peaks is at their chemical shift
#'                    (the accumulated pseudo-spectrum, as in
#'                    \code{\link{plot_all_density}}). Frequent signals fade
#'                    into the background, rare and unique ones stand out.
#'                    Default FALSE.
#' @param fade        Strength of the fading, between 0 (none) and 1 (points at
#'                    the densest shift become invisible). Default 0.85. The
#'                    density is square-root scaled before it is used, so that
#'                    moderately frequent signals fade as well and not only the
#'                    single strongest one.
#' @param bin_width   Clustering height in ppm for the density.
#' @param bw          Gaussian width in ppm for the density. NULL (default)
#'                    selects it automatically.
#' @param by_researcher Logical. If TRUE (default), points are coloured by
#'                    researcher. If FALSE, all points have one colour
#'                    (the researcher still appears in the hover text), so that
#'                    only the transparency from \code{highlight} carries
#'                    information.
#' @return A plotly or ggplot object.
#' @importFrom ggplot2 ggplot aes geom_point scale_x_reverse labs theme_minimal theme element_blank
#' @importFrom plotly ggplotly
#' @export
plot_nmr_map <- function(nmr_data, nucleus, ppm_min = NULL, ppm_max = NULL,
                         interactive  = TRUE,
                         show_legend  = NULL,
                         highlight = FALSE, fade = 0.85, by_researcher = TRUE,
                         bin_width = 0.5, bw = NULL) {
  
  # -- input validation -------------------------------------------------------
  .validate_nmr_data(nmr_data, c("shift", "nucleus", "filename", "researcher", "solvent"))
  
  if (!is.character(nucleus) || length(nucleus) != 1)
    stop("`nucleus` must be a single character string.")
  
  if (!is.null(ppm_min) && (!is.numeric(ppm_min) || length(ppm_min) != 1))
    stop("`ppm_min` must be a single numeric value or NULL.")
  
  if (!is.null(ppm_max) && (!is.numeric(ppm_max) || length(ppm_max) != 1))
    stop("`ppm_max` must be a single numeric value or NULL.")
  
  # -- subset -----------------------------------------------------------------
  # from all given nmrs select the ones from the target nucleus, e.g. 11B
  nmr_sub <- nmr_data[nmr_data$nucleus == nucleus, ]
  
  if (nrow(nmr_sub) == 0)
    stop(paste("No data found for nucleus:", nucleus,
               "\nAvailable nuclei:",
               paste(unique(nmr_data$nucleus), collapse = ", ")))
  
  if (any(is.na(nmr_sub$shift)))
    warning("NA values in shift column will be omitted from plot.")
  
  # -- axis limits ------------------------------------------------------------
  # selected wide for heteroNMRs, needs adaption at some point
  if (is.null(ppm_min)) ppm_min <- max(nmr_sub$shift, na.rm = TRUE) + 10
  if (is.null(ppm_max)) ppm_max <- min(nmr_sub$shift, na.rm = TRUE) - 10
  
  # -- transparency from the density along the ppm axis -----------------------
  nmr_sub$alpha_pt <- 0.85
  if (highlight) {
    ok    <- !is.na(nmr_sub$shift)
    sp    <- nmr_sub[ok, ]
    bins  <- .bin_peaks(sp, bin_width)
    sigma <- .select_sigma(sp, bw)
    grid  <- seq(min(sp$shift) - 4 * sigma, max(sp$shift) + 4 * sigma, length.out = 3000)
    acc   <- as.vector(outer(grid, bins$centres,
                             function(x, mu) stats::dnorm(x, mu, sigma)) %*% bins$counts)
    dens  <- sqrt(acc / max(acc))                          # 0..1, compressed
    nmr_sub$alpha_pt[ok] <- 1 - fade * stats::approx(grid, dens, sp$shift)$y
  }
  
  # -- plot -------------------------------------------------------------------
  g <- ggplot2::ggplot(nmr_sub, ggplot2::aes(
    x      = shift,
    y      = filename,
    colour = researcher,
    text   = paste0(
      "File: ",       filename,   "\n",
      "Researcher: ", researcher, "\n",
      "Shift: ",      round(shift, 3), " ppm\n",
      "Solvent: ",    solvent
    )
  )) +
    ggplot2::geom_point(ggplot2::aes(alpha = alpha_pt), size = 2.5) +
    ggplot2::scale_alpha_identity() +
    ggplot2::scale_x_reverse(limits = c(ppm_min, ppm_max)) + # as usual for nmrs
    ggplot2::labs(
      x      = paste0(nucleus, " Chemical Shift [ppm]"),
      y      = NULL,
      colour = "Researcher",
      title  = paste0(nucleus, " NMR map")
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      axis.text.y        = ggplot2::element_blank(),
      axis.ticks.y       = ggplot2::element_blank(),
      panel.grid.minor   = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank(),
      legend.position    = if (isTRUE(show_legend) || (is.null(show_legend) && !interactive)) "right" else "none"
    )
  
  if (!by_researcher) {
    g <- g + ggplot2::scale_colour_manual(
      values = rep("#2c3e50", length(unique(nmr_sub$researcher))), guide = "none")
  }
  
  # added interactivity
  if (interactive) {
    return(plotly::ggplotly(g, tooltip = "text"))
  }
  
  g
}