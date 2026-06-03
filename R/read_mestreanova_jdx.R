# read_mestreanova_jdx.R
# Parser for MestReNova-exported JCAMP-DX files
# Handles multiblock format (JCAMP-DX 6.0) as exported by MestReNova
# Only reads picked peaks from the PEAK TABLE block - does not parse raw spectral data

#' Read a single MestReNova JDX file and extract picked peaks
#'
#' @param filepath Path to a .jdx or .jcamp file exported by MestReNova
#' @return A data frame with columns: shift, height, width, nucleus, solvent,
#'         filename, researcher. Returns NULL if no peak table is found or
#'         the file cannot be parsed.
#' @importFrom utils read.table
#' @export
read_mestreanova_jdx <- function(filepath) {

  if (!file.exists(filepath)) {
    warning(paste("File not found:", filepath))
    return(NULL)
  }

  lines <- readLines(filepath, warn = FALSE)

  # --- Find the PEAK TABLE block ---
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

  # --- Extract nucleus from peak table block ---
  nucleus_line <- grep("^##\\.OBSERVE NUCLEUS=", block_lines, value = TRUE)
  nucleus <- if (length(nucleus_line) > 0) {
    gsub("^##\\.OBSERVE NUCLEUS=\\s*\\^?", "", nucleus_line[1])
  } else {
    NA_character_
  }

  # --- Extract solvent (scan whole file, lives in block 2) ---
  solvent_line <- grep("^##\\.SOLVENT NAME=", lines, value = TRUE)
  solvent <- if (length(solvent_line) > 0) {
    trimws(gsub("^##\\.SOLVENT NAME=\\s*", "", solvent_line[1]))
  } else {
    NA_character_
  }

  # --- Extract peak table data ---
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

  # --- Parse peak lines (shift,height,width) ---
  split_peaks <- strsplit(peak_lines, ",")
  col_counts  <- sapply(split_peaks, length)

  if (any(col_counts != 3)) {
    warning(paste("Unexpected peak format in:", basename(filepath)))
    split_peaks <- split_peaks[col_counts == 3]
  }

  if (length(split_peaks) == 0) return(NULL)

  df <- as.data.frame(do.call(rbind, split_peaks), stringsAsFactors = FALSE)
  colnames(df) <- c("shift", "height", "width")

  df$shift      <- as.numeric(df$shift)
  df$height     <- as.numeric(df$height)
  df$width      <- as.numeric(df$width)
  df$nucleus    <- nucleus
  df$solvent    <- solvent
  df$filename   <- basename(filepath)
  df$researcher <- basename(dirname(filepath))

  return(df)
}


#' Read all JDX/JCAMP files from a folder recursively
#'
#' Searches a folder and all subfolders for .jdx and .jcamp files,
#' parses each one, and returns a combined data frame. The immediate
#' parent folder of each file is used as the researcher identifier.
#'
#' @param folder Path to the root folder to search
#' @return A data frame combining all parsed peak tables. Files with no
#'         peaks or parse errors are skipped with a warning.
#' @export
read_nmr_folder <- function(folder) {

  if (!dir.exists(folder)) {
    stop(paste("Folder not found:", folder))
  }

  all_files <- list.files(
    folder,
    pattern     = "\\.(jdx|jcamp)$",
    recursive   = TRUE,
    full.names  = TRUE,
    ignore.case = TRUE
  )

  if (length(all_files) == 0) {
    warning("No .jdx or .jcamp files found in folder.")
    return(data.frame())
  }

  message(paste("Found", length(all_files), "files. Parsing..."))

  results <- lapply(all_files, read_mestreanova_jdx)
  results <- Filter(Negate(is.null), results)

  if (length(results) == 0) {
    warning("No peak data could be extracted from any file.")
    return(data.frame())
  }

  message(paste("Successfully parsed", length(results), "of", length(all_files), "files."))

  do.call(rbind, results)
}
