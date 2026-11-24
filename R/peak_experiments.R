#' List the experiments behind a peak cluster
#'
#' Returns the files (experiments) of the cluster whose centre is closest
#' to \code{ppm}, e.g. a point read off \code{\link{plot_summarise_density}}.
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
