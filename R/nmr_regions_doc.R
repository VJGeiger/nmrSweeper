# R/nmr_regions_doc.R
# Dataset documentation and reference region helpers  

#' NMR chemical shift reference regions
#'
#' A data frame of labelled chemical shift windows for common NMR nuclei,
#' compiled from published reference tables. Used by
#' \code{\link{add_reference_regions}} to annotate accumulated spectra.
#'
#' @format A data frame with 5 columns:
#' \describe{
#'   \item{nucleus}{Nucleus label, e.g. \code{"11B"}, \code{"31P"}, \code{"13C"}.}
#'   \item{xmin}{Lower bound of the shift window (ppm).}
#'   \item{xmax}{Upper bound of the shift window (ppm).}
#'   \item{label}{Human-readable functional group description.}
#'   \item{colour}{Hex colour code for the annotation band.}
#' }
#'
#' @details
#' The source CSV lives at \code{inst/extdata/nmr_regions.csv} and can be
#' edited freely. After editing, re-run \code{data-raw/nmr_regions.R} to
#' regenerate the \code{.rda} file.
#'
#' Sources:
#' \itemize{
#'   \item \strong{11B}: SDSU BNMR database
#'     (\url{https://www.chemistry.sdsu.edu/research/BNMR/});
#'     Weiss & Bryce, \emph{J. Phys. Chem. A} 2010,
#'     \doi{10.1021/jp101416k}.
#'   \item \strong{31P}: Steffen's Chemistry Pages
#'     (\url{https://wissen.science-and-fun.de/chemistry/spectroscopy/31p-chemical-shifts/}).
#'   \item \strong{13C}: University of Wisconsin 13C shift table;
#'     LibreTexts Organic Chemistry.
#' }
#'
#' @seealso \code{\link{nmr_reference_regions}}, \code{\link{add_reference_regions}}
#'
#' @examples
#' data(nmr_regions)
#' nmr_regions[nmr_regions$nucleus == "11B", ]
"nmr_regions"


#' Get reference shift regions for a nucleus
#'
#' Filters \code{\link{nmr_regions}} for the requested nucleus.
#'
#' @param nucleus Character string, e.g. \code{"11B"}, \code{"31P"},
#'   \code{"13C"}.
#' @return A data frame with columns \code{xmin}, \code{xmax}, \code{label},
#'   \code{colour}, or an informative error if the nucleus is not found.
#' @export
#' @examples
#' nmr_reference_regions("11B")
#' nmr_reference_regions("31P")
nmr_reference_regions <- function(nucleus) {

  refs <- nmr_regions[nmr_regions$nucleus == nucleus, ]

  if (nrow(refs) == 0) {
    available <- paste(unique(nmr_regions$nucleus), collapse = ", ")
    stop(paste0(
      "No reference regions defined for nucleus: ", nucleus,
      "\nAvailable nuclei: ", available,
      "\nAdd new regions to inst/extdata/nmr_regions.csv and re-run ",
      "data-raw/nmr_regions.R"
    ))
  }

  refs
}


#' Add reference region annotations to a ggplot NMR spectrum
#'
#' For each reference region draws a double-headed horizontal arrow spanning
#' the region's ppm range at a fixed y height, with the region label centred
#' above it. When two arrows would overlap vertically their y positions are
#' staggered by \code{bump}.
#'
#' @param g            A ggplot object.
#' @param nucleus      Character string passed to \code{\link{nmr_reference_regions}}.
#' @param plot_lo      Numeric. Lower ppm bound of the visible plot range.
#' @param plot_hi      Numeric. Upper ppm bound of the visible plot range.
#' @param fill_regions Logical. If TRUE (default), draw semi-transparent
#'                     background fill bands behind the spectrum.
#' @param alpha        Fill transparency when \code{fill_regions = TRUE}.
#'                     Default \code{0.10}.
#' @param arrow_y      y position of the base arrow row in intensity units.
#'                     Default \code{1.15}.
#' @param bump         Vertical offset added to arrows that overlap a
#'                     lower arrow. Default \code{0.12}.
#' @param label_gap    Gap between arrow line and label text. Default \code{0.03}.
#' @return The ggplot object with annotations added.
#' @importFrom ggplot2 annotate scale_y_continuous
#' @importFrom grid arrow unit
#' @importFrom utils globalVariables
#' @export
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

  # ── background fill ───────────────────────────────────────────────────────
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

  # ── assign y levels: bump arrows that overlap a previous one ─────────────
  # Sort by rx_min so we process left to right (high ppm to low in NMR)
  refs   <- refs[order(refs$rx_min, decreasing = TRUE), ]
  n      <- nrow(refs)
  y_vals <- rep(arrow_y, n)

  for (i in seq_len(n)) {
    if (i == 1) next
    for (j in seq_len(i - 1)) {
      # two arrows overlap if their ppm ranges intersect
      overlaps <- refs$rx_min[i] < refs$rx_max[j] &&
                  refs$rx_max[i] > refs$rx_min[j]
      if (overlaps && abs(y_vals[i] - y_vals[j]) < bump * 0.9) {
        y_vals[i] <- y_vals[j] + bump
      }
    }
  }

  refs$arrow_y  <- y_vals
  refs$label_y  <- y_vals + label_gap

  # expand y axis to fit all labels + a small margin
  new_ymax <- max(refs$label_y) + 0.08
  g <- g + ggplot2::scale_y_continuous(limits = c(0, new_ymax))

  # ── draw arrows and labels ────────────────────────────────────────────────
  for (i in seq_len(nrow(refs))) {

    ay <- refs$arrow_y[i]

    # double-headed arrow spanning the region
    g <- g +
      ggplot2::annotate(
        "segment",
        x         = refs$rx_min[i],
        xend      = refs$rx_max[i],
        y         = ay,
        yend      = ay,
        colour    = refs$colour[i],
        linewidth = 0.5,
        arrow     = grid::arrow(
          ends   = "both",
          length = grid::unit(0.15, "cm"),
          type   = "closed"
        )
      ) +
      # label centred above the arrow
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

#' Synthetic 31P NMR example dataset
#'
#' A synthetic dataset mimicking a lab where three researchers work on
#' phosphine and phosphine oxide compounds. Contains a shared mystery
#' peak at ~42 ppm (OPPh3) across two researchers.
#'
#' @format A data frame with 7 columns: shift, height, width, nucleus,
#'   solvent, filename, researcher.
#' @examples
#' data(example_31P)
#' plot_nmr_map(example_31P, nucleus = "31P")
"example_31P"