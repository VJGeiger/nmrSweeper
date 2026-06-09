# summarise_density.R

#' Summarise recurring and unusual peaks across all spectra
#'
#' Peaks that are close together in ppm (within \code{bin_width}) are
#' grouped into one peak cluster -- they are assumed to represent the same
#' chemical shift appearing across multiple spectra. Each cluster is then
#' characterised by how often it appears across all spectra: a cluster
#' present in most spectra is likely a genuine product or known impurity;
#' one appearing in only one or two spectra is worth investigating.
#'
#' By default only unusual clusters are returned (rare and unique). Set
#' \code{full = TRUE} to see all clusters including common ones.
#'
#' @param nmr_data     A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus      Character string selecting nucleus, e.g. \code{"11B"}.
#' @param bin_width    How close two peaks must be (in ppm) to be considered
#'                     the same peak across different spectra. Peaks within
#'                     this distance are grouped together. Default 0.5 ppm.
#' @param exclude_ranges A list of two-element numeric vectors specifying ppm
#'                     ranges to exclude before binning, e.g.
#'                     \code{list(c(1.5, 2.5))}. \code{NULL} excludes nothing.
#' @param full         Logical. If FALSE (default), returns only bins flagged
#'                     as \code{"rare"} or \code{"unique"}. If TRUE, returns
#'                     all clusters.
#' @param thresh_common  A peak cluster appearing in more than this fraction
#'                     of spectra is flagged \code{"common"}. Default 0.5
#'                     (more than half of all spectra).
#' @param thresh_rare    A peak cluster appearing in fewer than this fraction
#'                     of spectra is flagged \code{"unique"} rather than
#'                     \code{"rare"}. Default 0.2 (fewer than 1 in 5 spectra).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{centre}{Representative chemical shift of the peak cluster (ppm),
#'     averaged across all contributing peaks.}
#'   \item{n_peaks}{Total number of individual peaks grouped into this
#'     cluster.}
#'   \item{n_spectra}{Number of spectra in which this peak cluster appears.}
#'   \item{n_researchers}{Number of researchers who observed this peak.}
#'   \item{freq}{How often this peak appears: 1.0 means every spectrum
#'     contains it, 0.1 means only 1 in 10 spectra.}
#'   \item{researchers}{Which researchers observed this peak.}
#'   \item{files}{Which spectra files contributed to this peak cluster.}
#'   \item{flag}{\code{"common"} -- seen in most spectra, likely a real
#'     product or known impurity; \code{"rare"} -- seen in some spectra,
#'     worth checking; \code{"unique"} -- seen in very few spectra,
#'     investigate.}
#' }
#' @export
#'
#' @examples
#' data(example_31P)
#' summarise_density(example_31P, nucleus = "31P")
#' summarise_density(example_31P, nucleus = "31P", full = TRUE)
summarise_density <- function(nmr_data,
                              nucleus,
                              bin_width      = 0.5,
                              exclude_ranges = NULL,
                              full           = FALSE,
                              thresh_common  = 0.5,
                              thresh_rare    = 0.2) {

  # -- input validation -------------------------------------------------------
  if (!is.data.frame(nmr_data))
    stop("`nmr_data` must be a data frame.")
  required_cols <- c("shift", "nucleus", "filename", "researcher")
  missing_cols  <- setdiff(required_cols, names(nmr_data))
  if (length(missing_cols) > 0)
    stop(paste("Missing required columns:", paste(missing_cols, collapse = ", ")))
  if (!is.character(nucleus) || length(nucleus) != 1)
    stop("`nucleus` must be a single character string.")
  if (!is.numeric(bin_width) || bin_width <= 0)
    stop("`bin_width` must be a positive number.")
  if (!is.null(exclude_ranges)) {
    if (!is.list(exclude_ranges))
      stop("`exclude_ranges` must be a list of two-element numeric vectors.")
    bad <- !sapply(exclude_ranges, function(r) is.numeric(r) && length(r) == 2)
    if (any(bad))
      stop("`exclude_ranges` entries must each be two-element numeric vectors.")
  }

  # -- subset and exclude -----------------------------------------------------
  sub <- .subset_nucleus(nmr_data, nucleus)
  sub <- .exclude_ranges(sub, exclude_ranges)

  # -- total spectra count (denominator for frequency) -----------------------
  total_spectra <- length(unique(sub$filename))

  # -- binning ----------------------------------------------------------------
  bin_result  <- .bin_peaks(sub, bin_width)
  sub$cluster <- bin_result$labels

  # -- summarise per cluster --------------------------------------------------
  clusters <- unique(sub$cluster)

  result <- as.data.frame(do.call(rbind, lapply(clusters, function(b) {
    rows        <- sub[sub$cluster == b, ]
    researchers <- unique(rows$researcher)
    files       <- unique(rows$filename)

    has_date   <- "date" %in% names(rows) && any(!is.na(rows$date))
    date_first <- if (has_date) as.character(min(rows$date, na.rm = TRUE)) else NA_character_
    date_last  <- if (has_date) as.character(max(rows$date, na.rm = TRUE)) else NA_character_

    data.frame(
      centre        = round(mean(rows$shift), 3),
      n_peaks       = nrow(rows),
      n_spectra     = length(files),
      n_researchers = length(researchers),
      freq          = round(length(files) / total_spectra, 3),
      date_first    = date_first,
      date_last     = date_last,
      researchers   = paste(sort(researchers), collapse = ", "),
      files         = paste(sort(files),       collapse = ", "),
      stringsAsFactors = FALSE
    )
  })), stringsAsFactors = FALSE)

  # -- ensure numeric types after rbind ------------------------------------
  result$freq          <- as.numeric(result$freq)
  result$centre        <- as.numeric(result$centre)
  result$n_peaks       <- as.integer(result$n_peaks)
  result$n_spectra     <- as.integer(result$n_spectra)
  result$n_researchers <- as.integer(result$n_researchers)

  # -- sort by frequency descending then centre -------------------------------
  result <- result[order(-result$freq, result$centre), ]
  rownames(result) <- NULL

  # -- flag ------------------------------------------------------------------
  result$flag <- ifelse(result$freq >= thresh_common, "common",
                 ifelse(result$freq <= thresh_rare,   "unique", "rare"))

  # -- print summary ---------------------------------------------------------
  n_common <- sum(result$flag == "common")
  n_rare   <- sum(result$flag == "rare")
  n_unique <- sum(result$flag == "unique")

  message(nucleus, " NMR peak summary")
  message("  ", nrow(sub), " peaks across ",
          total_spectra, " spectra, ",
          nrow(result), " clusters (bin_width = ", bin_width, " ppm)")
  message("")
  message("COMMON  (>", round(thresh_common * 100), "% of spectra):  ", n_common)
  message("RARE    (", round(thresh_rare * 100), "-",
          round(thresh_common * 100), "%):  ", n_rare)
  message("UNIQUE  (<", round(thresh_rare * 100), "%):  ", n_unique)

  if (!full) {
    result <- result[result$flag %in% c("rare", "unique"), ]
    if (nrow(result) == 0)
      message("\nNo unusual peaks found. Use full = TRUE to see all peak clusters.")
  }

  invisible(result)
}
