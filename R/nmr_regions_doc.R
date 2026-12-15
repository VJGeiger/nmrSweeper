# R/nmr_regions_doc.R
# Dataset documentation and getter for nmr_regions

#' NMR chemical shift reference regions
#'
#' A data frame of labelled chemical shift windows for common NMR nuclei,
#' compiled from published reference tables. Used by
#' \code{\link{add_reference_regions}} to annotate accumulated spectra.
#'
#' @format A data frame with 6 columns:
#' \describe{
#'   \item{nucleus}{Nucleus label, e.g. \code{"11B"}, \code{"31P"},
#'     \code{"13C"}.}
#'   \item{xmin}{Lower bound of the shift window (ppm).}
#'   \item{xmax}{Upper bound of the shift window (ppm).}
#'   \item{label}{Human-readable functional group description.}
#'   \item{colour}{Hex colour code for the annotation band.}
#'   \item{source}{Where the values come from (URL or reference); empty
#'     where not recorded.}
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
#' @seealso \code{\link{nmr_reference_regions}},
#'   \code{\link{add_reference_regions}}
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
#' @return A data frame with columns \code{nucleus}, \code{xmin}, \code{xmax},
#'   \code{label}, \code{colour}, or an informative error if the nucleus is
#'   not found.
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
