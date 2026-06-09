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
#' @return A plotly or ggplot object.
#' @importFrom ggplot2 ggplot aes geom_point scale_x_reverse labs theme_minimal theme element_blank
#' @importFrom plotly ggplotly
#' @export
plot_nmr_map <- function(nmr_data, nucleus, ppm_min = NULL, ppm_max = NULL,
                         interactive  = TRUE,
                         show_legend  = NULL) {

  # -- input validation -------------------------------------------------------
  if (!is.data.frame(nmr_data))
    stop("`nmr_data` must be a data frame.")

  required_cols <- c("shift", "nucleus", "filename", "researcher", "solvent")
  missing_cols  <- setdiff(required_cols, names(nmr_data))
  if (length(missing_cols) > 0)
    stop(paste("Missing required columns:",
               paste(missing_cols, collapse = ", ")))

  if (!is.character(nucleus) || length(nucleus) != 1)
    stop("`nucleus` must be a single character string.")

  if (!is.null(ppm_min) && (!is.numeric(ppm_min) || length(ppm_min) != 1))
    stop("`ppm_min` must be a single numeric value or NULL.")

  if (!is.null(ppm_max) && (!is.numeric(ppm_max) || length(ppm_max) != 1))
    stop("`ppm_max` must be a single numeric value or NULL.")

  # -- subset -----------------------------------------------------------------
  nmr_sub <- nmr_data[nmr_data$nucleus == nucleus, ]

  if (nrow(nmr_sub) == 0)
    stop(paste("No data found for nucleus:", nucleus,
               "\nAvailable nuclei:",
               paste(unique(nmr_data$nucleus), collapse = ", ")))

  if (any(is.na(nmr_sub$shift)))
    warning("NA values in shift column will be omitted from plot.")

  # -- axis limits ------------------------------------------------------------
  if (is.null(ppm_min)) ppm_min <- max(nmr_sub$shift, na.rm = TRUE) + 10
  if (is.null(ppm_max)) ppm_max <- min(nmr_sub$shift, na.rm = TRUE) - 10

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
    ggplot2::geom_point(size = 2.5, alpha = 0.85) +
    ggplot2::scale_x_reverse(limits = c(ppm_min, ppm_max)) +
    ggplot2::labs(
      x      = paste0(nucleus, " Chemical Shift [ppm]"),
      y      = NULL,
      colour = "Researcher",
      title  = paste0(nucleus, " NMR - all spectra")
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      axis.text.y        = ggplot2::element_blank(),
      axis.ticks.y       = ggplot2::element_blank(),
      panel.grid.minor   = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank(),
      legend.position    = if (isTRUE(show_legend) || (is.null(show_legend) && !interactive)) "right" else "none"
    )

  if (interactive) {
    return(plotly::ggplotly(g, tooltip = "text"))
  }

  g
}
