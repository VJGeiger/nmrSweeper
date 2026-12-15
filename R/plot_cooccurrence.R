#' Arc diagram of peaks that appear together
#'
#' Peaks are clustered across spectra (as in \code{\link{summarise_density}})
#' and placed on the chemical shift axis. An arc joins two clusters that occur
#' in the same spectrum; arc thickness is the number of shared spectra.
#' Arcs are coloured by the rarer of their two ends: red for \code{"unique"},
#' yellow for \code{"rare"} and grey for \code{"common"} clusters. The colours
#' can be changed with \code{options(nmrSweeper.flag_colours = ...)}.
#'
#' A spectrum is identified by researcher + file name.
#'
#' In the interactive version plotly does not draw the legends for node size
#' and arc thickness. The hover text of the nodes and of the top of each arc
#' gives the numbers instead.
#'
#' @param nmr_data A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus Character, e.g. \code{"31P"}.
#' @param bin_width Clustering height in ppm.
#' @param thresh_common,thresh_rare Frequency thresholds for the flags, as in
#'   \code{\link{summarise_density}}: \code{"common"} if a cluster is in at
#'   least \code{thresh_common} of the spectra, \code{"unique"} if it is in at
#'   most \code{thresh_rare}, \code{"rare"} in between.
#' @param min_shared Minimum shared spectra to draw an arc.
#' @param spectrum Logical. Draw the accumulated pseudo-spectrum (as in
#'   \code{\link{plot_all_density}}) behind the arcs. Default TRUE.
#' @param bw Gaussian width of the pseudo-spectrum in ppm. \code{NULL}
#'   (default) uses the median of the reported peak widths and falls back to a
#'   Silverman-type estimate if there are none, as in
#'   \code{\link{plot_all_density}}.
#' @param log_size Logical. If FALSE (default), node area is proportional to
#'   the number of spectra, relative to the cluster with the most spectra
#'   (which gets the maximum size). If TRUE, node area follows log10 of the
#'   number of spectra, which compresses large differences (useful for large
#'   data sets).
#' @param exclude_ranges Optional list of ppm ranges to drop, each a
#'   two-element numeric vector, e.g. \code{list(c(17, 21))}.
#' @param interactive Logical. Return a plotly plot. Hovering over a node shows
#'   its shift, flag, number of spectra and researchers; hovering over the top
#'   of an arc shows the two shifts and the number of shared spectra. Default
#'   FALSE.
#' @param tooltip_researchers,tooltip_files Logical. Add the names of the
#'   researchers (\code{tooltip_researchers}) or the file names, i.e. the
#'   experiments (\code{tooltip_files}), to the hover text of the nodes. They
#'   only have an effect when \code{interactive = TRUE}. Both are FALSE by
#'   default because for frequent peaks the lists get very long; the hover text
#'   then shows only the counts.
#' @param total_spectra Number of spectra that the frequencies are divided by.
#'   \code{NULL} (default) uses the number of distinct researcher + file name
#'   pairs in the data after the nucleus is selected and \code{exclude_ranges}
#'   are applied. Set it when the data were filtered before the call (for
#'   instance to a ppm window) but the frequencies, and thereby the flags,
#'   should still refer to all spectra. It must not be smaller than the number
#'   of spectra in the data.
#' @param silent Logical. If TRUE, informational messages are suppressed.
#'   Warnings are not affected. Setting
#'   \code{options(nmrSweeper.silent = TRUE)} has the same effect for all
#'   functions. Default FALSE.
#' @return A ggplot or plotly object.
#' @export
#' @examples
#' data(example_31P)
#' plot_cooccurrence(example_31P, nucleus = "31P")
#'
#' # frequencies relative to all spectra, although only a ppm window is plotted
#' n_total <- nrow(unique(example_31P[example_31P$nucleus == "31P",
#'                                    c("researcher", "filename")]))
#' win <- example_31P[example_31P$shift > 40, ]
#' plot_cooccurrence(win, nucleus = "31P", total_spectra = n_total)
plot_cooccurrence <- function(nmr_data, nucleus, bin_width = 0.5,
                              thresh_common = 0.5, thresh_rare = 0.2,
                              min_shared = 2, spectrum = TRUE, bw = NULL,
                              log_size = FALSE, exclude_ranges = NULL, interactive = FALSE,
                              tooltip_researchers = FALSE, tooltip_files = FALSE,
                              total_spectra = NULL, silent = FALSE) {
  .validate_nmr_data(nmr_data, c("shift", "nucleus", "filename", "researcher"))
  sub <- .subset_nucleus(nmr_data, nucleus)
  sub <- .exclude_ranges(sub, exclude_ranges, silent = silent)
  sub$spectrum <- .spectrum_id(sub)
  sub$cluster  <- .bin_peaks(sub, bin_width)$labels
  
  specs <- unique(sub$spectrum)
  cl    <- sort(unique(sub$cluster))
  M  <- matrix(vapply(cl, function(k) as.numeric(specs %in% sub$spectrum[sub$cluster == k]),
                      numeric(length(specs))), nrow = length(specs))
  co <- crossprod(M); diag(co) <- 0
  
  df <- data.frame(centre = vapply(cl, function(k) mean(sub$shift[sub$cluster == k]), 0),
                   n_spectra = colSums(M))
  df$n_peaks <- tabulate(match(sub$cluster, cl), length(cl))
  df$freq <- df$n_spectra / .resolve_total(total_spectra, length(specs))
  df$flag <- .flag_freq(df$freq, thresh_common, thresh_rare)
  info <- function(k, col) sort(unique(sub[[col]][sub$cluster == k]))
  df$text <- vapply(seq_along(cl), function(i) {
    res <- info(cl[i], "researcher"); fil <- info(cl[i], "filename")
    paste0(round(df$centre[i], 2), " ppm (", df$flag[i], ")",
           "\nSpectra: ", df$n_spectra[i], " (", sprintf("%.0f%%", df$freq[i] * 100), ")",
           "\nResearchers: ", length(res),
           if (tooltip_researchers)
             paste0(" - ", paste(strwrap(paste(res, collapse = ", "), 50), collapse = "\n")),
           if (tooltip_files)
             paste0("\nExperiments:\n", paste(strwrap(paste(fil, collapse = ", "), 50), collapse = "\n")))
  }, "")
  
  # arcs: half ellipses on the ppm axis
  idx <- which(co >= min_shared & upper.tri(co), arr.ind = TRUE)
  t   <- seq(0, pi, length.out = 40)
  arcs <- do.call(rbind, lapply(seq_len(nrow(idx)), function(r) {
    a <- idx[r, 1]; b <- idx[r, 2]
    x1 <- df$centre[a]; x2 <- df$centre[b]
    rarer <- if (df$n_spectra[a] <= df$n_spectra[b]) a else b
    data.frame(id = r, x = (x1 + x2) / 2 + (x2 - x1) / 2 * cos(t),
               y = abs(x2 - x1) / 2 * sin(t), n = co[a, b],
               flag = df$flag[rarer],
               text = paste0(round(x1, 2), " ppm + ", round(x2, 2), " ppm\nShared spectra: ", co[a, b]))
  }))
  
  if (!is.null(arcs)) arcs$y <- arcs$y / max(arcs$y) * 0.95   # arc height on a 0..1 scale
  
  # pseudo-spectrum: Gaussians at the cluster centres, weighted by peak count
  if (spectrum) {
    sigma <- .select_sigma(sub, bw)
    grid  <- .density_grid(range(df$centre), pad = 5 * sigma + 2)
    acc   <- .density_curve(grid, df$centre, df$n_peaks, sigma)
    spec_df <- data.frame(ppm = grid, intensity = acc / max(acc))
  }
  
  df$size_val <- if (log_size) log10(df$n_spectra) else df$n_spectra
  cols <- .flag_colours()
  size_scale <- if (log_size) {
    ggplot2::scale_size(name = "Spectra (log scale)", range = c(2, 12),
                        breaks = log10(sort(unique(df$n_spectra))[unique(round(seq(1, length(unique(df$n_spectra)), length.out = 4)))]),
                        labels = function(x) round(10^x))
  } else {
    ggplot2::scale_size_area(name = "Spectra", max_size = 12,
                             breaks = setdiff(pretty(c(0, max(df$n_spectra)), 4), 0))
  }
  g <- ggplot2::ggplot(mapping = ggplot2::aes(text = text))
  if (spectrum)
    g <- g + ggplot2::geom_area(data = spec_df, ggplot2::aes(x = ppm, y = intensity),
                                fill = "#4e79a7", colour = "#4e79a7", alpha = 0.3,
                                linewidth = 0.4, inherit.aes = FALSE)
  if (!is.null(arcs)) {
    arcs$flag <- factor(arcs$flag, c("common", "rare", "unique"))
    arcs <- arcs[order(arcs$flag), ]                      # coloured arcs on top
    arcs$id  <- factor(arcs$id, unique(arcs$id))
    g <- g + ggplot2::geom_path(data = arcs,
                                ggplot2::aes(x = x, y = y, group = id, linewidth = n, colour = flag),
                                alpha = 0.6, lineend = "round")
  }
  g <- g +
    ggplot2::geom_point(data = df,
                        ggplot2::aes(x = centre, y = 0, colour = flag, size = size_val)) +
    ggplot2::scale_colour_manual(name = NULL, values = cols, drop = FALSE) +
    size_scale +
    ggplot2::scale_linewidth(name = "Shared spectra", range = c(0.3, 3)) +
    ggplot2::scale_x_reverse() +
    ggplot2::labs(x = paste0(nucleus, " Chemical Shift [ppm]"), y = NULL,
                  title = paste0(nucleus, " NMR - peaks appearing together"),
                  caption = "arc colour = rarer end of the pair") +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.text.y = ggplot2::element_blank(),
                   legend.position = "bottom", legend.box = "vertical")
  if (interactive) {
    p <- plotly::plotly_build(plotly::ggplotly(g, tooltip = "text"))
    # the filled pseudo-spectrum must not catch the hover of nodes sitting on it
    p$x$data <- lapply(p$x$data, function(tr) {
      if (!is.null(tr$fill) && tr$fill != "none") tr$hoverinfo <- "skip"
      tr
    })
    # arcs start at the node centres and would win the hover there, so the
    # arcs themselves are not hoverable; their tooltip sits on an invisible
    # marker at the top of each arc instead
    arcs_tr <- Filter(.is_arc_trace, p$x$data)
    apex    <- Filter(Negate(is.null), lapply(arcs_tr, .arc_apex))
    p$x$data <- lapply(p$x$data, function(tr) {
      if (.is_arc_trace(tr) && !is.null(.arc_apex(tr))) tr$hoverinfo <- "skip"
      tr
    })
    if (length(apex) > 0)
      p <- plotly::add_trace(p, x = vapply(apex, `[[`, 0, "x"), y = vapply(apex, `[[`, 0, "y"),
                             text = vapply(apex, `[[`, "", "text"), type = "scatter",
                             mode = "markers", hoverinfo = "text", showlegend = FALSE,
                             marker = list(size = 16, opacity = 0, color = "white"),
                             inherit = FALSE)
    return(p)
  }
  g
}
# -- helpers for the interactive arcs ---------------------------------------
# a plotly trace that is an arc (a line without fill)
.is_arc_trace <- function(tr) {
  (identical(tr$mode, "lines") && is.null(tr$fill)) || identical(tr$fill, "none")
}

# position and hover text of the top of an arc trace; NULL if it has no text
.arc_apex <- function(tr) {
  if (!.is_arc_trace(tr) || is.null(tr$text) || length(tr$text) == 0 ||
      !any(nzchar(tr$text))) return(NULL)
  i <- which.max(tr$y)
  list(x = tr$x[i], y = tr$y[i], text = tr$text[min(i, length(tr$text))])
}
