# plot_summarise_density.R

utils::globalVariables(c("centre", "freq", "flag", "freq_label"))

#' Plot a frequency bar chart of peak clusters
#'
#' Takes the output of \code{\link{summarise_density}} and draws a horizontal
#' bar chart sorted by frequency. Bars are coloured by flag (common, rare,
#' unique) so recurring and unusual peaks are immediately visible.
#'
#' @param summary_df  A data frame returned by \code{\link{summarise_density}}
#'                    with \code{full = TRUE}.
#' @param nucleus     Character string used in the plot title,
#'                    e.g. \code{"31P"}.
#' @param interactive Logical. If TRUE returns a plotly interactive plot.
#'                    If FALSE (default) returns a ggplot object.
#' @return A ggplot or plotly object.
#' @importFrom ggplot2 ggplot aes geom_col geom_text scale_x_continuous
#' @importFrom ggplot2 scale_fill_manual labs theme_minimal theme
#' @importFrom ggplot2 element_blank element_text coord_cartesian
#' @export
#'
#' @examples
#' data(example_31P)
#' tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
#' plot_summarise_density(tbl, nucleus = "31P")
plot_summarise_density <- function(summary_df,
                                   nucleus     = "",
                                   interactive = FALSE) {

  # -- input validation -------------------------------------------------------
  if (!is.data.frame(summary_df))
    stop("`summary_df` must be a data frame from summarise_density().")
  required_cols <- c("centre", "freq", "flag")
  missing_cols  <- setdiff(required_cols, names(summary_df))
  if (length(missing_cols) > 0)
    stop(paste("Missing columns:", paste(missing_cols, collapse = ", "),
               "\n-- run summarise_density() with full = TRUE first."))

  # -- prepare ----------------------------------------------------------------
  df <- summary_df
  df$centre     <- round(df$centre, 2)
  df$freq_label <- sprintf("%.0f%%", df$freq * 100)

  # sort by frequency ascending so highest bar is at top
  df$label <- paste0(df$centre, " ppm")
  df$label <- factor(df$label, levels = df$label[order(df$freq)])

  colours <- c(
    "common" = "#2d6a4f",
    "rare"   = "#e0c354",
    "unique" = "#c0392b"
  )

  # -- plot -------------------------------------------------------------------
  g <- ggplot2::ggplot(df,
    ggplot2::aes(
      x    = freq,
      y    = label,
      fill = flag,
      text = paste0(centre, " ppm",
                    "\nFrequency: ", freq_label,
                    "\nSpectra: ", n_spectra,
                    "\nResearchers: ", researchers)
    )
  ) +
    ggplot2::geom_col(width = 0.65, alpha = 0.85) +
    ggplot2::geom_text(
      ggplot2::aes(label = freq_label),
      hjust  = -0.15,
      size   = 3,
      colour = "grey30"
    ) +
    ggplot2::scale_x_continuous(
      labels = function(x) paste0(round(x * 100), "%"),
      limits = c(0, 1.12),
      expand = c(0, 0)
    ) +
    ggplot2::scale_fill_manual(
      values = colours,
      labels = c("common" = "common",
                 "rare"   = "rare",
                 "unique" = "unique"),
      name   = "frequency"
    ) +
    ggplot2::labs(
      x     = "Frequency across spectra",
      y     = NULL,
      title = if (nzchar(nucleus))
                paste0(nucleus, " NMR - peak cluster frequency")
              else
                "Peak cluster frequency"
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.major.y = ggplot2::element_blank(),
      panel.grid.minor   = ggplot2::element_blank(),
      legend.position    = "bottom",
      axis.text.y        = ggplot2::element_text(size = 10)
    )

  if (interactive) {
    return(plotly::ggplotly(g, tooltip = "text"))
  }

  g
}
