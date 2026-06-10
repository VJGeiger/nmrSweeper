# R/add_reference_regions.R
# Annotation function for adding reference shift regions to NMR plots

#' Add reference region annotations to a ggplot NMR spectrum
#'
#' For each reference region draws a double-headed horizontal arrow spanning
#' the region's ppm range at a fixed y height, with the region label centred
#' above it. When two arrows would overlap vertically their y positions are
#' staggered by \code{bump}.
#'
#' @param g            A ggplot object.
#' @param nucleus      Character string passed to
#'   \code{\link{nmr_reference_regions}}.
#' @param plot_lo      Numeric. Lower ppm bound of the visible plot range.
#'   Default \code{-Inf}.
#' @param plot_hi      Numeric. Upper ppm bound of the visible plot range.
#'   Default \code{Inf}.
#' @param fill_regions Logical. If TRUE (default), draws semi-transparent
#'   background fill bands behind the spectrum.
#' @param alpha        Fill transparency when \code{fill_regions = TRUE}.
#'   Default \code{0.10}.
#' @param arrow_y      y position of the base arrow row in intensity units.
#'   Default \code{1.15}.
#' @param bump         Vertical offset added to arrows that overlap a lower
#'   arrow. Default \code{0.12}.
#' @param label_gap    Gap between arrow line and label text in intensity
#'   units. Default \code{0.03}.
#' @return The ggplot object with annotations added.
#' @importFrom ggplot2 annotate scale_y_continuous
#' @importFrom grid arrow unit
#' @export
#' @examples
#' \dontrun{
#' data(example_31P)
#' g <- plot_all_density(example_31P, nucleus = "31P")
#' add_reference_regions(g, nucleus = "31P")
#' }
add_reference_regions <- function(g,
                                   nucleus,
                                   plot_lo      = -Inf,
                                   plot_hi      =  Inf,
                                   fill_regions = TRUE,
                                   alpha        = 0.10,
                                   arrow_y      = 1.15,
                                   bump         = 0.12,
                                   label_gap    = 0.03) {

  refs <- nmr_reference_regions(nucleus)

  # keep only regions that overlap the visible range
  visible <- refs$xmax >= plot_lo & refs$xmin <= plot_hi
  refs    <- refs[visible, ]
  if (nrow(refs) == 0) return(g)

  # clamp bounds to plot range
  refs$rx_min <- pmax(refs$xmin, plot_lo)
  refs$rx_max <- pmin(refs$xmax, plot_hi)
  refs$centre <- (refs$rx_min + refs$rx_max) / 2

  # -- background fill --------------------------------------------------------
  if (fill_regions) {
    for (i in seq_len(nrow(refs))) {
      g <- g + ggplot2::annotate(
        "rect",
        xmin  = refs$rx_min[i], xmax = refs$rx_max[i],
        ymin  = -Inf,            ymax = Inf,
        fill  = refs$colour[i],
        alpha = alpha
      )
    }
  }

  # -- assign y levels --------------------------------------------------------
  # Sort by rx_min (high ppm to low, NMR convention) and bump overlapping
  # arrows upward so labels do not collide.
  refs   <- refs[order(refs$rx_min, decreasing = TRUE), ]
  n      <- nrow(refs)
  y_vals <- rep(arrow_y, n)

  for (i in seq_len(n)) {
    if (i == 1) next
    for (j in seq_len(i - 1)) {
      overlaps <- refs$rx_min[i] < refs$rx_max[j] &&
                  refs$rx_max[i] > refs$rx_min[j]
      if (overlaps && abs(y_vals[i] - y_vals[j]) < bump * 0.9) {
        y_vals[i] <- y_vals[j] + bump
      }
    }
  }

  refs$arrow_y <- y_vals
  refs$label_y <- y_vals + label_gap

  # expand y axis to accommodate all labels
  new_ymax <- max(refs$label_y) + 0.08
  g <- g + ggplot2::scale_y_continuous(limits = c(0, new_ymax))

  # -- draw arrows and labels -------------------------------------------------
  for (i in seq_len(nrow(refs))) {
    g <- g +
      ggplot2::annotate(
        "segment",
        x         = refs$rx_min[i],
        xend      = refs$rx_max[i],
        y         = refs$arrow_y[i],
        yend      = refs$arrow_y[i],
        colour    = refs$colour[i],
        linewidth = 0.5,
        arrow     = grid::arrow(
          ends   = "both",
          length = grid::unit(0.15, "cm"),
          type   = "closed"
        )
      ) +
      ggplot2::annotate(
        "text",
        x      = refs$centre[i],
        y      = refs$label_y[i],
        label  = refs$label[i],
        size   = 2.6,
        hjust  = 0.5,
        vjust  = 0,
        colour = refs$colour[i]
      )
  }

  g
}
