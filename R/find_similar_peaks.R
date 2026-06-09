# find_similar_peaks.R

#' Find peaks across all spectra near a given chemical shift
#'
#' Searches the dataset for all picked peaks within \code{tolerance} ppm of
#' a query shift. Returns a data frame of matching peaks sorted by distance
#' from the query, making it easy to see who observed a peak near a given
#' position and in which spectra.
#'
#' @param nmr_data  A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus   Character string selecting nucleus, e.g. \code{"31P"}.
#' @param shift     Numeric. The query chemical shift in ppm.
#' @param tolerance Numeric. Search window in ppm around \code{shift}.
#'                  Peaks within \code{shift +/- tolerance} are returned.
#'                  Default 0.5 ppm.
#' @param silent    Logical. If FALSE (default), prints a summary of matches
#'                  to the console. If TRUE, returns the data frame quietly.
#' @return A data frame of matching peaks with columns from the original
#'   \code{nmr_data} plus \code{delta} (distance from query shift in ppm),
#'   sorted by \code{delta} ascending. Returns an empty data frame if no
#'   matches are found.
#' @export
#'
#' @examples
#' data(example_31P)
#' find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1)
#' find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1, tolerance = 1.0)
find_similar_peaks <- function(nmr_data,
                               nucleus,
                               shift,
                               tolerance = 0.5,
                               silent    = FALSE) {

  # -- input validation -------------------------------------------------------
  if (!is.data.frame(nmr_data))
    stop("`nmr_data` must be a data frame.")
  required_cols <- c("shift", "nucleus", "filename", "researcher")
  missing_cols  <- setdiff(required_cols, names(nmr_data))
  if (length(missing_cols) > 0)
    stop(paste("Missing required columns:", paste(missing_cols, collapse = ", ")))
  if (!is.character(nucleus) || length(nucleus) != 1)
    stop("`nucleus` must be a single character string.")
  if (!is.numeric(shift) || length(shift) != 1 || !is.finite(shift))
    stop("`shift` must be a single finite numeric value.")
  if (!is.numeric(tolerance) || length(tolerance) != 1 || tolerance <= 0)
    stop("`tolerance` must be a single positive number.")

  # -- subset nucleus ---------------------------------------------------------
  sub <- .subset_nucleus(nmr_data, nucleus)

  # -- find matches -----------------------------------------------------------
  sub$delta <- abs(sub$shift - shift)
  matches   <- sub[sub$delta <= tolerance, ]
  matches   <- matches[order(matches$delta), ]
  rownames(matches) <- NULL

  # -- print summary ----------------------------------------------------------
  if (!silent) {
    message("Searching for ", nucleus, " peaks within +/- ", tolerance,
            " ppm of ", shift, " ppm")
    message("")

    if (nrow(matches) == 0) {
      message("No peaks found.")
      message("Try increasing tolerance (current: ", tolerance, " ppm).")
    } else {
      n_spec <- length(unique(matches$filename))
      n_res  <- length(unique(matches$researcher))
      message("Found ", nrow(matches), " peak(s) across ",
              n_res, " researcher(s) in ", n_spec, " spectrum/spectra:")
      message("")

      # print a clean table
      cols <- intersect(c("researcher", "filename", "date", "shift", "delta",
                          "solvent", "width", "height"), names(matches))
      tbl  <- matches[, cols, drop = FALSE]
      tbl$shift <- round(tbl$shift, 3)
      tbl$delta <- round(tbl$delta, 3)
      print(tbl, row.names = FALSE)
    }
  }

  invisible(matches)
}
