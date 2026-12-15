# internal: clusters and shared-spectra counts, same clustering as summarise_density()
.cooccurrence_data <- function(nmr_data, nucleus, bin_width, thresh_common,
                               thresh_rare, exclude_ranges,
                               total_spectra = NULL, silent = FALSE) {
  .validate_nmr_data(nmr_data, c("shift", "nucleus", "filename", "researcher"))
  sub <- .subset_nucleus(nmr_data, nucleus)
  sub <- .exclude_ranges(sub, exclude_ranges, silent = silent)
  sub$spectrum <- paste(sub$researcher, sub$filename, sep = "/")
  sub$cluster  <- .bin_peaks(sub, bin_width)$labels
  specs <- unique(sub$spectrum)
  cl    <- sort(unique(sub$cluster))
  M  <- matrix(vapply(cl, function(k) as.numeric(specs %in% sub$spectrum[sub$cluster == k]),
                      numeric(length(specs))), nrow = length(specs))
  co <- crossprod(M); diag(co) <- 0
  df <- data.frame(centre = vapply(cl, function(k) mean(sub$shift[sub$cluster == k]), 0),
                   n_spectra = colSums(M))
  df$freq <- df$n_spectra / .resolve_total(total_spectra, length(specs))
  df$flag <- ifelse(df$freq >= thresh_common, "common",
             ifelse(df$freq <= thresh_rare, "unique", "rare"))
  df$researchers <- I(lapply(cl, function(k) sort(unique(sub$researcher[sub$cluster == k]))))
  df$files       <- I(lapply(cl, function(k) sort(unique(sub$filename[sub$cluster == k]))))
  list(df = df, co = co)
}

#' Peaks in three tiers, connected by co-occurrence
#'
#' Three horizontal ppm lines: common peaks on top, rare peaks in the middle,
#' unique peaks at the bottom. A dot is a peak cluster (area proportional to
#' the number of spectra, relative to the largest cluster). A line connects
#' two peaks of different tiers that occur in the same spectra; line
#' thickness is the number of shared spectra and the colour is that of the
#' rarer peak. Peaks within one tier are not connected.
#'
#' A spectrum is identified by researcher + file name. The flags and
#' thresholds are those of \code{\link{summarise_density}}.
#'
#' In the interactive version plotly does not draw the legends for dot size and
#' line thickness; the hover text gives the numbers.
#'
#' @param nmr_data A data frame from \code{\link{read_nmr_folder}}.
#' @param nucleus Character, e.g. \code{"31P"}.
#' @param bin_width Clustering height in ppm.
#' @param thresh_common,thresh_rare Frequency thresholds for the flags:
#'   \code{"common"} if a cluster is in at least \code{thresh_common} of the
#'   spectra, \code{"unique"} if it is in at most \code{thresh_rare},
#'   \code{"rare"} in between.
#' @param min_shared Minimum shared spectra to draw a line.
#' @param ppm_step Distance between the ticks of the ppm axis. Default 5; use a
#'   smaller value for narrow shift ranges. This argument only exists here, the
#'   arc diagram \code{\link{plot_cooccurrence}} has its own axis.
#' @param log_size Logical. Dot area follows log10 of the number of spectra
#'   instead of the number itself, which compresses large differences. Default
#'   FALSE.
#' @param exclude_ranges Optional list of ppm ranges to drop, each a
#'   two-element numeric vector, e.g. \code{list(c(17, 21))}.
#' @param interactive Logical. Return a plotly plot with hover text for the
#'   dots and for the middle of each line. Default FALSE.
#' @param tooltip_researchers,tooltip_files Logical. Add the names of the
#'   researchers (\code{tooltip_researchers}) or the file names, i.e. the
#'   experiments (\code{tooltip_files}), to the hover text of the dots. They only
#'   have an effect when \code{interactive = TRUE}. Both are FALSE by default
#'   because the lists get long for frequent peaks; the hover text then shows
#'   only the counts.
#' @param total_spectra Number of spectra that the frequencies are divided by.
#'   \code{NULL} (default) uses the number of distinct researcher + file name
#'   pairs in the data after the nucleus is selected and \code{exclude_ranges}
#'   are applied. Set it when the data were filtered before the call but the
#'   frequencies, and thereby the tiers, should still refer to all spectra. It
#'   must not be smaller than the number of spectra in the data.
#' @param silent Logical. If TRUE, informational messages are suppressed.
#'   Warnings are not affected. Setting
#'   \code{options(nmrSweeper.silent = TRUE)} has the same effect for all
#'   functions. Default FALSE.
#' @return A ggplot or plotly object.
#' @export
#' @examples
#' data(example_31P)
#' plot_cooccurrence_tiers(example_31P, nucleus = "31P", ppm_step = 10)
plot_cooccurrence_tiers <- function(nmr_data, nucleus, bin_width = 0.5,
                                    thresh_common = 0.5, thresh_rare = 0.2,
                                    min_shared = 2, ppm_step = 5, log_size = FALSE,
                                    exclude_ranges = NULL, interactive = FALSE,
                                    tooltip_researchers = FALSE, tooltip_files = FALSE,
                                    total_spectra = NULL, silent = FALSE) {
  d  <- .cooccurrence_data(nmr_data, nucleus, bin_width, thresh_common, thresh_rare,
                           exclude_ranges, total_spectra = total_spectra,
                           silent = silent)
  df <- d$df; co <- d$co
  tier <- c(common = 2, rare = 1, unique = 0)
  df$y <- unname(tier[df$flag])
  df$size_val <- if (log_size) log10(df$n_spectra) else df$n_spectra
  df$text <- vapply(seq_len(nrow(df)), function(i) {
    res <- df$researchers[[i]]; fil <- df$files[[i]]
    paste0(round(df$centre[i], 2), " ppm (", df$flag[i], ")",
           "\nSpectra: ", df$n_spectra[i], " (", sprintf("%.0f%%", df$freq[i] * 100), ")",
           "\nResearchers: ", length(res),
           if (tooltip_researchers)
             paste0(" - ", paste(strwrap(paste(res, collapse = ", "), 50), collapse = "\n")),
           if (tooltip_files)
             paste0("\nExperiments:\n", paste(strwrap(paste(fil, collapse = ", "), 50), collapse = "\n")))
  }, "")

  idx <- which(co >= min_shared & upper.tri(co), arr.ind = TRUE)
  idx <- idx[df$y[idx[, 1]] != df$y[idx[, 2]], , drop = FALSE]     # only across tiers
  edges <- NULL
  if (nrow(idx) > 0) {
    rarer <- ifelse(df$n_spectra[idx[, 1]] <= df$n_spectra[idx[, 2]], idx[, 1], idx[, 2])
    edges <- data.frame(x = df$centre[idx[, 1]], y = df$y[idx[, 1]],
                        xend = df$centre[idx[, 2]], yend = df$y[idx[, 2]],
                        n = co[idx], flag = factor(df$flag[rarer], c("common", "rare", "unique")))
    edges <- edges[order(edges$flag), ]                  # rarer colours on top
  }

  cols <- .flag_colours()
  lim  <- range(df$centre) + c(-1, 1) * 2
  br   <- seq(ceiling(lim[1] / ppm_step) * ppm_step, floor(lim[2] / ppm_step) * ppm_step, by = ppm_step)
  tiers <- data.frame(y = tier, x = lim[1], xend = lim[2])
  size_scale <- if (log_size) {
    ggplot2::scale_size(name = "Spectra (log scale)", range = c(2, 10),
      breaks = log10(sort(unique(df$n_spectra))[unique(round(seq(1, length(unique(df$n_spectra)), length.out = 4)))]),
      labels = function(x) round(10^x))
  } else {
    ggplot2::scale_size_area(name = "Spectra", max_size = 10,
      breaks = setdiff(pretty(c(0, max(df$n_spectra)), 4), 0))
  }

  g <- ggplot2::ggplot(mapping = ggplot2::aes(text = text)) +
    ggplot2::geom_segment(data = tiers, ggplot2::aes(x = x, xend = xend, y = y, yend = y),
                          colour = "grey75", linewidth = 0.4, inherit.aes = FALSE)
  if (!is.null(edges))
    g <- g + ggplot2::geom_segment(data = edges,
      ggplot2::aes(x = x, y = y, xend = xend, yend = yend, linewidth = n, colour = flag),
      alpha = 0.5, lineend = "round", inherit.aes = FALSE)
  g <- g +
    ggplot2::geom_point(data = df, ggplot2::aes(x = centre, y = y, size = size_val,
                                                colour = flag)) +
    ggplot2::scale_colour_manual(name = NULL, values = cols, drop = FALSE) +
    size_scale +
    ggplot2::scale_linewidth(name = "Shared spectra", range = c(0.3, 3)) +
    ggplot2::scale_x_reverse(limits = rev(lim), breaks = br, expand = c(0, 0)) +
    ggplot2::scale_y_continuous(breaks = unname(tier), labels = names(tier),
                                limits = c(-0.3, 2.3)) +
    ggplot2::labs(x = paste0(nucleus, " Chemical Shift [ppm]"), y = NULL,
                  title = paste0(nucleus, " NMR - peaks by rarity, connected when they appear together"),
                  caption = "line colour = rarer peak of the pair") +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                   panel.grid.major.y = ggplot2::element_blank(),
                   panel.grid.major.x = ggplot2::element_line(colour = "grey93", linewidth = 0.3),
                   axis.text.x = ggplot2::element_text(angle = 90, vjust = 0.5, hjust = 1, size = 8),
                   legend.position = "bottom", legend.box = "vertical")

  if (interactive) {
    p <- plotly::ggplotly(g, tooltip = "text")
    if (!is.null(edges)) {                                # hover for the lines: marker at the middle
      mid <- data.frame(x = -(edges$x + edges$xend) / 2, y = (edges$y + edges$yend) / 2,
                        text = paste0(round(edges$x, 2), " ppm + ", round(edges$xend, 2),
                                      " ppm\nShared spectra: ", edges$n))
      p <- plotly::add_trace(p, data = mid, x = ~x, y = ~y, text = ~text, type = "scatter",
                             mode = "markers", hoverinfo = "text", showlegend = FALSE,
                             marker = list(size = 12, opacity = 0), inherit = FALSE)
    }
    return(p)
  }
  g
}
