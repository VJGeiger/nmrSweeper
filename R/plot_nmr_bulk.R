# plot_nmr_bulk.R

#' Generate overview plots for all nuclei in a given high-level folder
#'
#' Given a parsed \code{nmr_data} data frame, automatically detects all
#' nuclei present and saves one \code{\link{plot_nmr_map}} and one
#' \code{\link{plot_all_density}} per nucleus to \code{output_dir}. Set
#' \code{density = FALSE} to save the maps only.
#'
#' @param nmr_data   A data frame from \code{\link{read_nmr_folder}}.
#' @param output_dir Path to the directory where plots will be saved.
#'                   Created if it does not exist. Default \code{"nmr_plots"}.
#' @param nuclei     Character vector of one or more nuclei to plot, e.g.
#'                   \code{c("11B", "31P")} (plural, unlike \code{nucleus} in
#'                   the other functions). \code{NULL} (default) plots all
#'                   nuclei found in the data.
#' @param format     File format for saved plots. One of \code{"png"},
#'                   \code{"pdf"}, or \code{"svg"}. Default \code{"png"}.
#' @param width      Plot width in cm. Default 20.
#' @param height     Plot height in cm. Default 12.
#' @param dpi        Resolution for raster formats. Default 150.
#' @param density    Logical. If TRUE (default), also saves a
#'                   \code{plot_all_density} plot per nucleus.
#' @param silent     Logical. If TRUE, the progress messages are not printed.
#'                   Warnings are not affected. Setting
#'                   \code{options(nmrSweeper.silent = TRUE)} has the same
#'                   effect for all functions. Default FALSE.
#' @param ...        Additional arguments passed to \code{\link{plot_all_density}}
#'                   (the density plots only, not the maps).
#' @return Invisibly returns a character vector of saved file paths.
#' @importFrom ggplot2 ggsave
#' @export
#'
#' @examples
#' \dontrun{
#' nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
#' plot_nmr_bulk(nmr_data, output_dir = "reports/")
#' }
plot_nmr_bulk <- function(nmr_data,
                          output_dir = "nmr_plots",
                          nuclei     = NULL,
                          format     = c("png", "pdf", "svg"),
                          width      = 20,
                          height     = 12,
                          dpi        = 150,
                          density    = TRUE,
                          silent     = FALSE,
                          ...) {

  say <- function(...) .say(..., silent = silent)

  # -- input validation -------------------------------------------------------
  .validate_nmr_data(nmr_data, c("shift", "nucleus", "filename", "researcher"))

  format <- match.arg(format)

  if (!is.numeric(width)  || width  <= 0) stop("`width` must be positive.")
  if (!is.numeric(height) || height <= 0) stop("`height` must be positive.")
  if (!is.numeric(dpi)    || dpi    <= 0) stop("`dpi` must be positive.")

  # -- resolve nuclei ---------------------------------------------------------
  # to find all kinds of peaks and create one map&density PER peak
  
  available <- unique(nmr_data$nucleus)
  available <- available[!is.na(available)]

  if (is.null(nuclei)) {
    nuclei <- available
  } else {
    unknown <- setdiff(nuclei, available)
    if (length(unknown) > 0)
      warning(paste("Nuclei not found in data and will be skipped:",
                    paste(unknown, collapse = ", ")))
    nuclei <- intersect(nuclei, available)
  }

  if (length(nuclei) == 0)
    stop("No valid nuclei to plot.")

  # -- create output directory ------------------------------------------------
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
    say("Created output directory: ", output_dir)
  }

  # -- generate plots ---------------------------------------------------------
  saved <- character(0)

  for (nuc in nuclei) {
    say("\nPlotting ", nuc, "...")

    # map plot
    map_file <- file.path(output_dir,
                          paste0(nuc, "_map.", format))
    tryCatch({
      p_map <- plot_nmr_map(nmr_data, nucleus = nuc, interactive = FALSE)
      # ggplotly objects need htmlwidgets to save
      if (inherits(p_map, "plotly")) {
        if (requireNamespace("htmlwidgets", quietly = TRUE)) {
          htmlwidgets::saveWidget(p_map,
                                 file     = sub(paste0("\\.", format, "$"),
                                                ".html", map_file),
                                 selfcontained = TRUE)
          map_file <- sub(paste0("\\.", format, "$"), ".html", map_file)
        } else {
          warning("htmlwidgets not installed - skipping interactive map for ",
                  nuc, ". Install htmlwidgets to save interactive plots.")
          map_file <- NULL
        }
      } else {
        ggplot2::ggsave(map_file, p_map,
                        width = width, height = height,
                        units = "cm", dpi = dpi)
      }
      if (!is.null(map_file)) {
        saved <- c(saved, map_file)
        say("  Saved: ", basename(map_file))
      }
    }, error = function(e) {
      warning("Could not plot map for ", nuc, ": ", conditionMessage(e))
    })

    # density plot
    if (density) {
      den_file <- file.path(output_dir,
                            paste0(nuc, "_density.", format))
      tryCatch({
        p_den <- suppressMessages(
          plot_all_density(nmr_data, nucleus = nuc, ...)
        )
        ggplot2::ggsave(den_file, p_den,
                        width = width, height = height,
                        units = "cm", dpi = dpi)
        saved <- c(saved, den_file)
        say("  Saved: ", basename(den_file))
      }, error = function(e) {
        warning("Could not plot density for ", nuc, ": ", conditionMessage(e))
      })
    }
  }

  say("\nDone. ", length(saved), " file(s) saved to ", output_dir)
  invisible(saved)
}
