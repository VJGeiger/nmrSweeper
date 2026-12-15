#' List the experiments behind a peak cluster
#'
#' Returns the files (experiments) of the cluster whose centre is closest
#' to \code{ppm}, e.g. a point read off \code{\link{plot_summarise_density}}.
#'
#' \code{\link{summarise_density}} returns only \code{"rare"} and
#' \code{"unique"} clusters by default (\code{full = FALSE}). The common
#' clusters are then missing from the table, and a lookup near one of them
#' silently returns the nearest rare or unique cluster instead. Use
#' \code{full = TRUE} so that all clusters are present. The flags depend on
#' \code{thresh_common} (common: at least this fraction of the spectra) and
#' \code{thresh_rare} (unique: at most this fraction) of
#' \code{summarise_density()}; clusters in between are \code{"rare"}.
#'
#' @param summary_df A data frame from \code{\link{summarise_density}} with
#'                   \code{full = TRUE}.
#' @param ppm        Chemical shift to look up.
#' @return A character vector of file names.
#' @export
#' @examples
#' data(example_31P)
#' tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
#' peak_experiments(tbl, ppm = tbl$centre[1])
peak_experiments <- function(summary_df, ppm) {
  .validate_nmr_data(summary_df, c("centre", "files"))
  i <- which.min(abs(summary_df$centre - ppm))
  strsplit(summary_df$files[i], ", ", fixed = TRUE)[[1]]
}
