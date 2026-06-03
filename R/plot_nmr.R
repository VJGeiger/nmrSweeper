# plot_nmr.R
# Interactive stacked NMR plot from parsed peak data
# Depends on: ggplot2, plotly

library(ggplot2)
library(plotly)

#' Plot stacked interactive NMR peaks coloured by researcher
#'
#' @param nmr_data        Data frame from read_nmr_folder()
#' @param nucleus   Character string selecting nucleus e.g. "31P", "11B", "13C"
#' @param ppm_min   Left limit of x-axis (remember: NMR x-axis is reversed)
#' @param ppm_max   Right limit of x-axis
#' @return A plotly object
#'
plot_nmr <- function(nmr_data, nucleus, ppm_min = NULL, ppm_max = NULL) {
  
  # Filter to selected nucleus
  nmr_sub <- nmr_data[df$nucleus == nucleus, ]
  
  if (nrow(nmr_sub) == 0) {
    stop(paste("No data found for nucleus:", nucleus,
               "\nAvailable nuclei:", paste(unique(nmr_data$nucleus), collapse = ", ")))
  }
  
  # Set axis limits automatically if not provided
  if (is.null(ppm_min)) ppm_min <- max(nmr_sub$shift) + 10
  if (is.null(ppm_max)) ppm_max <- min(nmr_sub$shift) - 10
  
  # Build plot
  g <- ggplot(nmr_sub, aes(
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
    geom_point(size = 2.5, alpha = 0.85) +
    scale_x_reverse(limits = c(ppm_min, ppm_max)) +
    labs(
      x      = paste0(nucleus, " Chemical Shift [ppm]"),
      y      = NULL,
      colour = "Researcher",
      title  = paste0(nucleus, " NMR — all spectra")
    ) +
    theme_minimal(base_size = 12) +
    theme(
      axis.text.y      = element_blank(),
      axis.ticks.y     = element_blank(),
      panel.grid.minor = element_blank(),
      panel.grid.major.y = element_blank()
    )
  
  ggplotly(g, tooltip = "text")
}
