# Read all JDX/JCAMP files from a folder recursively

Searches a folder and all subfolders for .jdx and .jcamp files, parses
each one, and returns a combined data frame. The immediate parent folder
of each file is used as the researcher identifier.

## Usage

``` r
read_nmr_folder(folder, cache = NULL)
```

## Arguments

- folder:

  Character string. Path to the root folder to search.

- cache:

  Character string or `NULL`. Optional path to an `.rda` file for
  caching parsed results, e.g. `"nmr_cache.rda"`. If the file exists,
  only new files are parsed and appended to the cache. If `NULL`
  (default), no caching is used.

## Value

A data frame combining all parsed peak tables with columns `shift`,
`height`, `width`, `nucleus`, `solvent`, `date`, `filename`,
`researcher`. Files with no peaks or parse errors are skipped with a
warning.

## Details

Optionally caches the parsed result to an `.rda` file. On subsequent
calls with the same cache path, only new files (not present in the
cache) are parsed and appended – making repeated analysis much faster on
large folder structures.

Note: if two files in different subfolders share the same filename, the
cache tracks them by their full path so they are distinguished
correctly.

## See also

[`read_mestreanova_jdx`](https://vjgeiger.github.io/nmrSweeper/reference/read_mestreanova_jdx.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# basic usage
nmr_data <- read_nmr_folder("path/to/NMR/")

# with caching -- only new files parsed on subsequent calls
nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
} # }

# using the built-in example data
example_folder <- system.file("example_data", package = "nmrSweeper")
if (nzchar(example_folder)) {
  nmr_data <- read_nmr_folder(example_folder)
  str(nmr_data)
}
#> Found 6 new file(s) to parse...
#> Successfully parsed 6 of 6 new file(s).
#> 'data.frame':    12 obs. of  8 variables:
#>  $ shift     : num  28.5 6.22 3.1 45.23 12.89 ...
#>  $ height    : num  512000 98000 330001 290001 145000 ...
#>  $ width     : num  0.234 0.11 0.154 0.301 0.182 ...
#>  $ nucleus   : chr  "11B" "11B" "11B" "11B" ...
#>  $ solvent   : chr  "CDCl3" "CDCl3" "DMSO" "CD2Cl2" ...
#>  $ date      : Date, format: "2025-03-10" "2025-03-10" ...
#>  $ filename  : chr  "AB001.1.fid.jdx" "AB001.1.fid.jdx" "AB002.1.fid.jdx" "AB003.1.fid.jdx" ...
#>  $ researcher: chr  "AB" "AB" "AB" "AB" ...
```
