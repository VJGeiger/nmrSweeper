# read_proc_file.R
# Parser for MestReNova-exported JCAMP-DX files
# Handles multiblock format (JCAMP-DX 6.0) as exported by MestReNova
# Only reads picked peaks from the PEAK TABLE block - does not parse raw spectral data

#' Read a single MestReNova JDX file and extract picked peaks
#'
#' Reads a single JCAMP-DX file as exported by MestReNova and extracts the
#' picked peak table. Nucleus, solvent, and acquisition date are parsed
#' automatically from the file header.
#'
#' @param filepath Character string. Path to a \code{.jdx}, \code{.jcamp},
#'   or \code{.dx} file exported by MestReNova.
#' @param shift_tol Numeric or \code{NULL}. Sanity check on the shifts: the
#'   expected range of a nucleus is the lowest to the highest value of its
#'   reference regions (\code{\link{nmr_regions}}), widened by this fraction
#'   of the range on both sides (default 0.05, i.e. 5\%). Peaks outside it
#'   give a warning (a typical cause is a spectrum exported in Hz instead of
#'   ppm). Nuclei without reference regions are not checked. \code{NULL}
#'   switches the check off.
#' @return A data frame with columns \code{shift}, \code{height},
#'   \code{width}, \code{nucleus}, \code{solvent}, \code{date},
#'   \code{filename}, \code{researcher}. Returns \code{NULL} if no peak
#'   table is found or the file cannot be parsed. The \code{date} column is
#'   of class \code{Date}, parsed from the \code{##LONGDATE=} field if
#'   present, otherwise \code{NA}.
#' @seealso \code{\link{read_nmr_folder}}
#' @export
#' @examples
#' \dontrun{
#' # read a single JDX file
#' df <- read_proc_file("path/to/AB001.1.fid.jdx")
#' head(df)
#' }
#'
#' # using the built-in example data
#' f <- system.file("example_data", "AB", "AB001.1.fid.jdx",
#'                  package = "nmrSweeper")
#' if (nzchar(f)) read_proc_file(f)
read_proc_file <- function(filepath, shift_tol = 0.05) {

  # -- input validation -------------------------------------------------------
  if (!is.character(filepath) || length(filepath) != 1)
    stop("`filepath` must be a single character string.")

  if (!file.exists(filepath)) {
    warning(paste("File not found:", filepath))
    return(NULL)
  }

  ext <- tolower(sub(".*\\.", "", basename(filepath)))
  if (!ext %in% c("jdx", "jcamp", "dx")) {
    warning(paste("Unexpected file extension '", ext,
                  "' for:", basename(filepath),
                  "- expected .jdx, .jcamp, or .dx"))
  }

  lines <- readLines(filepath, warn = FALSE)

  if (length(lines) == 0) {
    warning(paste("File is empty:", basename(filepath)))
    return(NULL)
  }

  # -- find the PEAK TABLE block -----------------------------------------------
  peak_block_start <- grep("^##DATA TYPE=\\s*NMR PEAK TABLE", lines)

  if (length(peak_block_start) == 0) {
    warning(paste("No peak table block found, skipping:", basename(filepath)))
    return(NULL)
  }

  peak_block_start <- peak_block_start[1]

  block_end <- grep("^##END=", lines)
  block_end <- block_end[block_end > peak_block_start][1]

  if (is.na(block_end)) {
    warning(paste("Could not find block end, skipping:", basename(filepath)))
    return(NULL)
  }

  block_lines <- lines[peak_block_start:block_end]

  # -- extract nucleus ---------------------------------------------------------
  nucleus_line <- grep("^##\\.OBSERVE NUCLEUS=", block_lines, value = TRUE)
  nucleus <- if (length(nucleus_line) > 0) {
    gsub("^##\\.OBSERVE NUCLEUS=\\s*\\^?", "", nucleus_line[1])
  } else {
    NA_character_
  }

  # -- extract solvent ---------------------------------------------------------
  solvent_line <- grep("^##\\.SOLVENT NAME=", lines, value = TRUE)
  solvent <- if (length(solvent_line) > 0) {
    trimws(gsub("^##\\.SOLVENT NAME=\\s*", "", solvent_line[1]))
  } else {
    NA_character_
  }

  # -- extract date from LONGDATE ----------------------------------------------
  # Format: 2024/06/12 10:52:49.000 -- take date part only
  longdate_line <- grep("^##LONGDATE=", lines, value = TRUE)
  date_val <- if (length(longdate_line) > 0) {
    raw      <- trimws(gsub("^##LONGDATE=\\s*", "", longdate_line[1]))
    date_str <- sub(" .*$", "", raw)
    tryCatch(
      as.Date(date_str, format = "%Y/%m/%d"),
      error = function(e) as.Date(NA)
    )
  } else {
    as.Date(NA)
  }

  # -- extract peak table data -------------------------------------------------
  peak_start <- grep("^##PEAK TABLE=", block_lines)
  peak_end   <- grep("^##\\$MNOVA/PEAK_DATA_TABLE=", block_lines)

  if (length(peak_start) == 0 || length(peak_end) == 0) {
    warning(paste("No peak data found in peak table block:", basename(filepath)))
    return(NULL)
  }

  peak_lines <- block_lines[(peak_start + 1):(peak_end - 1)]
  peak_lines <- peak_lines[nzchar(trimws(peak_lines))]

  if (length(peak_lines) == 0) {
    warning(paste("Peak table is empty:", basename(filepath)))
    return(NULL)
  }

  # -- parse peak lines (shift, height, width) ---------------------------------
  split_peaks <- strsplit(peak_lines, ",")
  col_counts  <- lengths(split_peaks)

  if (any(col_counts != 3)) {
    warning(paste("Unexpected peak format in:", basename(filepath),
                  "- expected 3 columns, got rows with",
                  paste(unique(col_counts[col_counts != 3]), collapse = ", "),
                  "columns. These rows are dropped."))
    split_peaks <- split_peaks[col_counts == 3]
  }

  if (length(split_peaks) == 0) return(NULL)

  df <- as.data.frame(do.call(rbind, split_peaks), stringsAsFactors = FALSE)
  colnames(df) <- c("shift", "height", "width")

  df$shift  <- suppressWarnings(as.numeric(df$shift))
  df$height <- suppressWarnings(as.numeric(df$height))
  df$width  <- suppressWarnings(as.numeric(df$width))

  # -- post-parse validation ---------------------------------------------------
  n_na_shift <- sum(is.na(df$shift))
  if (n_na_shift > 0)
    warning(paste(n_na_shift, "shift value(s) could not be parsed as numeric in:",
                  basename(filepath)))

  if (all(is.na(df$shift))) {
    warning(paste("All shifts are NA after parsing, skipping:", basename(filepath)))
    return(NULL)
  }

  lim <- .shift_limits(nucleus, shift_tol)
  if (!is.null(lim)) {
    extreme <- !is.na(df$shift) & (df$shift < lim[1] | df$shift > lim[2])
    if (any(extreme))
      warning(paste0(sum(extreme), " shift(s) outside the expected ", nucleus,
                     " range [", round(lim[1], 1), ", ", round(lim[2], 1),
                     "] ppm in: ", basename(filepath), " - check units."))
  }

  df$nucleus    <- nucleus
  df$solvent    <- solvent
  df$date       <- date_val
  df$filename   <- basename(filepath)
  df$researcher <- basename(dirname(filepath))

  df
}


#' Read all JDX/JCAMP files from a folder recursively
#'
#' Searches a folder and all subfolders for .jdx and .jcamp files,
#' parses each one, and returns a combined data frame. The immediate
#' parent folder of each file is used as the researcher identifier.
#'
#' Optionally caches the parsed result to an \code{.rda} file. On subsequent
#' calls with the same cache path, only new files (not present in the cache)
#' are parsed and appended -- making repeated analysis much faster on large
#' folder structures.
#'
#' Note: if two files in different subfolders share the same filename,
#' the cache tracks them by their full path so they are distinguished correctly.
#'
#' @param folder Character string. Path to the root folder to search.
#' @param cache  Character string or \code{NULL}. Optional path to an
#'   \code{.rda} file in which the parsed peaks are stored,
#'   e.g. \code{"nmr_cache.rda"}. If the file does not exist it is created
#'   after the first read. If it exists, files that are already in the cache
#'   (identified by their full path) are not read again; only new files are
#'   parsed and appended. Files that were changed after they were cached are
#'   not re-read: delete the cache file to force a complete re-read. If
#'   \code{NULL} (default), no cache is used.
#' @param silent Logical. If TRUE, the progress messages (cache loaded, files
#'   found and parsed, cache updated) are not printed. Warnings, for example
#'   about skipped files, are not affected. Setting
#'   \code{options(nmrSweeper.silent = TRUE)} has the same effect for all
#'   functions. Default FALSE.
#' @param shift_tol Tolerance of the shift sanity check, passed to
#'   \code{\link{read_proc_file}}. Default 0.05.
#' @return A data frame combining all parsed peak tables with columns
#'   \code{shift}, \code{height}, \code{width}, \code{nucleus},
#'   \code{solvent}, \code{date}, \code{filename}, \code{researcher}.
#'   Files with no peaks or parse errors are skipped with a warning.
#' @seealso \code{\link{read_proc_file}}
#' @export
#' @examples
#' \dontrun{
#' # basic usage
#' nmr_data <- read_nmr_folder("path/to/NMR/")
#'
#' # with caching -- only new files parsed on subsequent calls
#' nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
#' }
#'
#' # using the built-in example data
#' example_folder <- system.file("example_data", package = "nmrSweeper")
#' if (nzchar(example_folder)) {
#'   nmr_data <- read_nmr_folder(example_folder)
#'   str(nmr_data)
#' }
read_nmr_folder <- function(folder, cache = NULL, silent = FALSE, shift_tol = 0.05) {

  say <- function(...) .say(..., silent = silent)

  if (!is.character(folder) || length(folder) != 1)
    stop("`folder` must be a single character string.")

  if (!dir.exists(folder))
    stop(paste("Folder not found:", folder))

  if (!is.null(cache) && (!is.character(cache) || length(cache) != 1))
    stop("`cache` must be a single character string path or NULL.")

  # -- find all files ---------------------------------------------------------
  all_files <- list.files(
    folder,
    pattern     = "\\.(jdx|jcamp|dx)$",
    recursive   = TRUE,
    full.names  = TRUE,
    ignore.case = TRUE
  )

  # normalise paths for reliable comparison
  all_files <- normalizePath(all_files, mustWork = FALSE)

  if (length(all_files) == 0) {
    warning("No .jdx, .jcamp, or .dx files found in folder.")
    return(data.frame())
  }

  # -- load cache if it exists ------------------------------------------------
  cached_data  <- NULL
  cached_files <- character(0)

  if (!is.null(cache) && file.exists(cache)) {
    env <- new.env(parent = emptyenv())
    load(cache, envir = env)
    if (exists("nmr_cache", envir = env)) {
      cached_data  <- env$nmr_cache
      # normalise cached paths for reliable matching
      cached_files <- normalizePath(unique(cached_data$.filepath),
                                    mustWork = FALSE)
      say("Cache loaded: ", nrow(cached_data), " peaks from ",
              length(cached_files), " previously parsed file(s).")
    }
  }

  # -- find cached files that changed on disk ---------------------------------
  # the cache stores size and modification time of every parsed file
  all_info <- file.info(all_files)
  if (!is.null(cached_data)) {
    if (!all(c(".mtime", ".size") %in% names(cached_data))) {
      say("Cache was written by an older version (no file stamps) -- ",
          "re-reading all files.")
      stale <- cached_files
    } else {
      stamp <- cached_data[!duplicated(cached_data$.filepath),
                           c(".filepath", ".mtime", ".size")]
      stamp$.filepath <- normalizePath(stamp$.filepath, mustWork = FALSE)
      i       <- match(stamp$.filepath, all_files)
      changed <- !is.na(i) & (stamp$.mtime != as.numeric(all_info$mtime)[i] |
                              stamp$.size  != all_info$size[i])
      stale   <- stamp$.filepath[changed]
      if (length(stale) > 0)
        say(length(stale), " cached file(s) changed since they were cached ",
            "-- re-reading them.")
    }
    if (length(stale) > 0) {
      keep <- !normalizePath(cached_data$.filepath, mustWork = FALSE) %in% stale
      cached_data  <- cached_data[keep, , drop = FALSE]
      cached_files <- setdiff(cached_files, stale)
      if (nrow(cached_data) == 0) cached_data <- NULL
    }
  }

  # -- determine which files are new ------------------------------------------
  new_files <- all_files[!all_files %in% cached_files]

  if (length(new_files) == 0) {
    say("No new files found -- returning cached data.")
    result <- cached_data[, !names(cached_data) %in% .cache_cols, drop = FALSE]
    result$date <- as.Date(result$date, origin = "1970-01-01")
    return(result)
  }

  say("Found ", length(new_files), " new file(s) to parse",
          if (!is.null(cache) && length(cached_files) > 0)
            paste0(" (", length(cached_files), " already cached)")
          else "", "...")

  # -- parse new files --------------------------------------------------------
  # parse each file and attach its full normalised path immediately
  # this avoids any basename ambiguity in the cache tracking
  results <- lapply(new_files, function(fp) {
    df <- read_proc_file(fp, shift_tol = shift_tol)
    if (!is.null(df)) {
      df$.filepath <- fp
      df$.mtime    <- as.numeric(all_info[fp, "mtime"])
      df$.size     <- all_info[fp, "size"]
    }
    df
  })
  results <- Filter(Negate(is.null), results)

  if (length(results) == 0 && is.null(cached_data)) {
    warning("No peak data could be extracted from any file.")
    return(data.frame())
  }

  say("Successfully parsed ", length(results), " of ",
          length(new_files), " new file(s).")

  # -- combine ----------------------------------------------------------------
  if (length(results) > 0) {
    new_data <- do.call(rbind, results)

    combined <- if (!is.null(cached_data)) {
      rbind(cached_data, new_data)
    } else {
      new_data
    }

    # -- fix date column type after rbind ------------------------------------
    # rbind can silently coerce Date to numeric -- always re-cast
    combined$date <- as.Date(combined$date, origin = "1970-01-01")

    # -- save updated cache ---------------------------------------------------
    if (!is.null(cache)) {
      nmr_cache <- combined
      save(nmr_cache, file = cache)
      say("Cache updated: ", nrow(combined), " peaks from ",
              length(unique(combined$.filepath)), " file(s) saved to ",
              basename(cache))
    }

    # return without the internal .filepath column
    return(combined[, !names(combined) %in% .cache_cols, drop = FALSE])
  }

  # no new parseable results but cache exists -- return cache
  result <- cached_data[, !names(cached_data) %in% .cache_cols, drop = FALSE]
  result$date <- as.Date(result$date, origin = "1970-01-01")
  result
}
