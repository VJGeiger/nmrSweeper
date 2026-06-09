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

  Path to the root folder to search.

- cache:

  Optional path to an `.rda` file for caching parsed results, e.g.
  `"nmr_cache.rda"`. If the file exists, only new files are parsed and
  appended to the cache. If `NULL` (default), no caching is used.

## Value

A data frame combining all parsed peak tables. Files with no peaks or
parse errors are skipped with a warning.

## Details

Optionally caches the parsed result to an `.rda` file. On subsequent
calls with the same cache path, only new files (not present in the
cache) are parsed and appended – making repeated analysis much faster on
large folder structures.

Note: if two files in different subfolders share the same filename, the
cache tracks them by their full path so they are distinguished
correctly.
