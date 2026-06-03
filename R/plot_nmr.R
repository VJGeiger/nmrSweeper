# plot_nmr.R
# Interactive stacked NMR plot from parsed peak data

#' Plot stacked interactive NMR peaks coloured by researcher
#'
#' @param nmr_data A data frame from \code{\link{read_nmr_folder}}
#' @param nucleus  Character string selecting nucleus e.g. "31P", "11B", "13C"
#' @param ppm_min  Left limit of x-axis (remember: NMR x-axis is reversed).
#'                 Defaults to max shift + 10 ppm.
#' @param ppm_max  Right limit of x-axis. Defaults to min shift - 10 ppm.
#' @return A plotly object
#' @importFrom ggplot2 ggplot aes geom_point scale_x_reverse labs theme_minimal theme element_blank
#' @importFrom plotly ggplotly
#' @export
plot_nmr <- function(nmr_data, nucleus, ppm_min = NULL, ppm_max = NULL) {

  nmr_sub <- nmr_data[nmr_data$nucleus == nucleus, ]

  if (nrow(nmr_sub) == 0) {
    stop(paste("No data found for nucleus:", nucleus,
               "\nAvailable nuclei:", paste(unique(nmr_data$nucleus), collapse = ", ")))
  }

  if (is.null(ppm_min)) ppm_min <- max(nmr_sub$shift) + 10
  if (is.null(ppm_max)) ppm_max <- min(nmr_sub$shift) - 10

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
      title  = paste0(nucleus, " NMR — all spectra")
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      axis.text.y        = ggplot2::element_blank(),
      axis.ticks.y       = ggplot2::element_blank(),
      panel.grid.minor   = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank()
    )

  plotly::ggplotly(g, tooltip = "text")
}
