# Generate overview plots for all nuclei in a dataset

Given a parsed `nmr_data` data frame, automatically detects all nuclei
present and saves one
[`plot_nmr_map`](https://vjgeiger.github.io/nmrSweeper/reference/plot_nmr_map.md)
and one
[`plot_all_density`](https://vjgeiger.github.io/nmrSweeper/reference/plot_all_density.md)
per nucleus to `output_dir`. Useful as a Monday morning function – run
it on the weekend's data and get a folder of up-to-date plots.

## Usage

``` r
plot_nmr_bulk(
  nmr_data,
  output_dir = "nmr_plots",
  nuclei = NULL,
  format = c("png", "pdf", "svg"),
  width = 20,
  height = 12,
  dpi = 150,
  density = TRUE,
  ...
)
```

## Arguments

- nmr_data:

  A data frame from
  [`read_nmr_folder`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md).

- output_dir:

  Path to the directory where plots will be saved. Created if it does
  not exist. Default `"nmr_plots"`.

- nuclei:

  Character vector of nuclei to plot. `NULL` (default) plots all nuclei
  found in the data.

- format:

  File format for saved plots. One of `"png"`, `"pdf"`, or `"svg"`.
  Default `"png"`.

- width:

  Plot width in cm. Default 20.

- height:

  Plot height in cm. Default 12.

- dpi:

  Resolution for raster formats. Default 150.

- density:

  Logical. If TRUE (default), also saves a `plot_all_density` plot per
  nucleus.

- ...:

  Additional arguments passed to
  [`plot_all_density`](https://vjgeiger.github.io/nmrSweeper/reference/plot_all_density.md).

## Value

Invisibly returns a character vector of saved file paths.

## Examples

``` r
if (FALSE) { # \dontrun{
nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
plot_nmr_bulk(nmr_data, output_dir = "reports/")
} # }
```
