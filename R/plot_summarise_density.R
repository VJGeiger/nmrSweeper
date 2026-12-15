# plot_summarise_density.R

#' Plot a scatter plot of peak clusters by chemical shift and frequency
#'
#' Takes the output of \code{\link{summarise_density}} and draws a scatter
#' plot with chemical shift on the ordinate and either frequency or rarity score 
#' on the y axis. Points are colored by flag (common, rare, unique).
#'
#' By default uses a reciprocal y axis (1 / frequency) so rare peaks float
#' to the top where the eye goes first. A log scale is applied to prevent
#' very rare peaks from dominating. One-time artefacts are filtered out by
#' \code{min_freq}.
#'
#' @param summary_df  A data frame returned by \code{\link{summarise_density}}
#'                    with \code{full = TRUE}.
#' @param nucleus     Character string used in the plot title,
#'                    e.g. \code{"31P"}.
#' @param min_freq    Minimum frequency threshold. Peaks appearing in fewer
#'                    than this fraction of spectra are excluded before
#'                    plotting. Default 0.1 (at least 10 percent of spectra).
#' @param reciprocal  Logical. If TRUE (default), plots 1 / frequency on the
#'                    y axis so rare peaks appear at the top. If FALSE, plots
#'                    frequency directly.
#' @param log_scale   Logical. If TRUE (default), applies a log10 scale to
#'                    the y axis to spread out peaks evenly. Only relevant
#'                    when \code{reciprocal = TRUE}.
#' @param interactive Logical. If TRUE returns a plotly interactive plot.
#'                    If FALSE (default) returns a ggplot object.
#' @param silent      Logical. If TRUE, the message about clusters removed by
#'                    \code{min_freq} is not printed. Warnings are not
#'                    affected. Setting \code{options(nmrSweeper.silent =
#'                    TRUE)} has the same effect for all functions.
#'                    Default FALSE.
#' @return A ggplot or plotly object.
#' @importFrom ggplot2 ggplot aes geom_point scale_x_reverse scale_y_log10
#' @importFrom ggplot2 scale_y_continuous scale_colour_manual scale_shape_manual
#' @importFrom ggplot2 labs theme_minimal theme element_blank element_text
#' @importFrom plotly ggplotly
#' @export
#'
#' @examples
#' data(example_31P)
#' tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
#' plot_summarise_density(tbl, nucleus = "31P")
#' plot_summarise_density(tbl, nucleus = "31P", reciprocal = FALSE)
plot_summarise_density <- function(summary_df,
                                   nucleus     = "",
                                   min_freq    = 0.1,
                                   reciprocal  = TRUE,
                                   log_scale   = TRUE,
                                   interactive = FALSE,
                                   silent      = FALSE) {

  # -- input validation -------------------------------------------------------
  .validate_nmr_data(summary_df, c("centre", "freq", "flag", "n_spectra", "researchers"))
  if (!is.numeric(min_freq) || min_freq < 0 || min_freq > 1)
    stop("`min_freq` must be a number between 0 and 1.")

  # -- filter -----------------------------------------------------------------
  n_before   <- nrow(summary_df)
  df         <- summary_df[summary_df$freq >= min_freq, ]
  n_filtered <- n_before - nrow(df)

  if (nrow(df) == 0)
    stop(paste0("No peaks remain after filtering at min_freq = ", min_freq,
                ". Try lowering min_freq."))

  if (n_filtered > 0)
    .say(n_filtered, " peak cluster(s) removed by min_freq = ", min_freq,
         " (appearing in <", round(min_freq * 100), "% of spectra). ",
         "Use min_freq = 0 to see all.", silent = silent)

  # -- compute y axis value ---------------------------------------------------
  if (reciprocal) {
    df$y_val   <- 1 / df$freq
    y_lab      <- "Rarity score (1 / frequency)"
  } else {
    df$y_val   <- df$freq
    y_lab      <- "Frequency across spectra"
  }

  df$freq_pct <- sprintf("%.0f%%", df$freq * 100)
  wrap <- function(x) vapply(x, function(s) paste(strwrap(s, 50), collapse = "\n"), "")
  df$res_wrap <- wrap(df$researchers)
  if ("files" %in% names(df)) {
    # drop the prefix/suffix shared by all file names, keep what differs
    f      <- strsplit(df$files, ", ", fixed = TRUE)
    all_f  <- unique(unlist(f))
    common <- function(x) { x <- strsplit(x, ""); n <- 0L
    while (n < min(lengths(x)) && length(unique(vapply(x, `[`, "", n + 1L))) == 1L) n <- n + 1L
    n }
    pre <- if (length(all_f) > 1) common(all_f) else 0L
    suf <- if (length(all_f) > 1) common(vapply(strsplit(all_f, ""), function(z) paste(rev(z), collapse = ""), "")) else 0L
    short <- function(z) substr(z, pre + 1L, pmax(nchar(z) - suf, pre + 1L))
    df$files_wrap <- wrap(vapply(f, function(z) paste(short(z), collapse = ", "), ""))
  } else df$files_wrap <- ""
  # -- colours ----------------------------------------------------------------
  colours <- .flag_colours()
  # -- plot -------------------------------------------------------------------
  g <- ggplot2::ggplot(df,
    ggplot2::aes(
      x     = centre,
      y     = y_val,
      colour = flag,
      shape  = flag,
      text  = paste0(round(centre, 2), " ppm",
                     "\nFrequency: ", freq_pct,
                     "\nSpectra: ", n_spectra,
                     "\nResearchers:\n", res_wrap,
                     "\nExperiments:\n", files_wrap)
    )
  ) +
    ggplot2::geom_point(size = 3, alpha = 0.85) +
    ggplot2::scale_x_reverse() +
    ggplot2::scale_colour_manual(
      values = colours,
      name   = NULL
    ) +
    ggplot2::scale_shape_manual(
      values = c("common" = 16,   # filled circle
                 "rare"   = 17,   # filled triangle
                 "unique" = 15),  # filled square
      name   = NULL
    ) +
    ggplot2::labs(
      x     = if (nzchar(nucleus))
                paste0(nucleus, " Chemical Shift [ppm]")
              else
                "Chemical Shift [ppm]",
      y     = y_lab,
      title = if (nzchar(nucleus))
                paste0(nucleus, " NMR - peak cluster overview")
              else
                "Peak cluster overview",
      caption = paste0("min_freq = ", min_freq,
                       if (reciprocal) "  |  y = 1/frequency" else "")
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.minor   = ggplot2::element_blank(),
      legend.position    = "bottom"
    )

  # -- y scale ----------------------------------------------------------------
  if (reciprocal && log_scale) {
    g <- g + ggplot2::scale_y_log10()
  } else if (!reciprocal) {
    g <- g + ggplot2::scale_y_continuous(
      labels = function(x) paste0(round(x * 100), "%"),
      limits = c(0, 1.05)
    )
  }

  if (interactive) {
    return(plotly::ggplotly(g, tooltip = "text"))
  }

  g
}
