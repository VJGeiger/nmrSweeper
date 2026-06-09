# Plot an accumulated pseudo-spectrum across all spectra

Peaks are binned using hierarchical clustering on a pairwise distance
matrix – ensuring bin membership is order-independent. Each bin
contributes a Gaussian spike weighted by its peak count. The accumulated
curve is normalised to 1. The Gaussian accumulation is fully vectorised
via [`outer()`](https://rdrr.io/r/base/outer.html).

## Usage

``` r
plot_all_density(
  nmr_data,
  nucleus,
  bin_width = 0.5,
  bw = NULL,
  n_grid = 4000,
  ppm_min = NULL,
  ppm_max = NULL,
  show_regions = FALSE,
  fill_regions = TRUE,
  trim = TRUE,
  rug = TRUE,
  label_peaks = 5L,
  vary_linewidth = FALSE,
  lw_range = c(0.3, 2),
  colour = "#4e79a7",
  vline = NULL,
  baseline = TRUE,
  exclude_ranges = NULL,
  interactive = FALSE
)
```

## Arguments

- nmr_data:

  A data frame from
  [`read_nmr_folder`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md).

- nucleus:

  Character string selecting nucleus, e.g. `"11B"`.

- bin_width:

  Binning window in ppm passed to
  [`stats::cutree`](https://rdrr.io/r/stats/cutree.html) as `h`. Peaks
  closer than this are merged. Default 0.5 ppm.

- bw:

  Gaussian sigma in ppm. `NULL` uses median peak width from data,
  falling back to Silverman's rule.

- n_grid:

  Number of points on the ppm axis. Default 4000.

- ppm_min:

  Left limit (higher ppm). Defaults to max(shift) + 5.

- ppm_max:

  Right limit (lower ppm). Defaults to min(shift) - 5.

- show_regions:

  Logical. If TRUE, adds reference shift bands. Only supported for
  `"11B"`, `"31P"`, `"13C"`. Default FALSE.

- fill_regions:

  Logical. Passed to
  [`add_reference_regions`](https://vjgeiger.github.io/nmrSweeper/reference/add_reference_regions.md).
  Default TRUE.

- trim:

  Logical. If TRUE (default), x axis is limited to the data range. If
  FALSE, expands to cover the full reference region range and pads with
  zeros.

- rug:

  Logical. If TRUE (default), adds a rug plot of raw peak positions as
  tick marks below the x axis.

- label_peaks:

  Integer. Number of tallest local maxima to label with their ppm value
  above the peak tip. 0 disables. Default 5.

- vary_linewidth:

  Logical. If TRUE, the line thickness at each grid point scales with
  the number of spectra contributing to that region – thicker where more
  peaks agree, thinner in sparse regions. Default FALSE.

- lw_range:

  Numeric vector of length 2 giving the minimum and maximum line width
  when `vary_linewidth = TRUE`. Default `c(0.3, 2.0)`.

- colour:

  Hex colour string used for the spectrum line, rug, and peak labels.
  Default `"#4e79a7"`.

- vline:

  Numeric vector of ppm positions at which to draw vertical reference
  lines. `NULL` draws none.

- baseline:

  Logical. If TRUE (default), draws a solid line at y = 0 to anchor the
  spectrum visually.

- exclude_ranges:

  A list of two-element numeric vectors specifying ppm ranges to exclude
  before accumulation, e.g. `list(c(1.5, 2.5), c(7.2, 7.4))` to remove
  solvent peaks. `NULL` excludes nothing.

- interactive:

  Logical. If TRUE returns a plotly interactive plot with hover tooltips
  showing ppm and intensity. Default FALSE.

## Value

A ggplot or plotly object.
