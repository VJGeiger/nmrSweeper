# Add reference region annotations to a ggplot NMR spectrum

For each reference region draws a double-headed horizontal arrow
spanning the region's ppm range at a fixed y height, with the region
label centred above it. When two arrows would overlap vertically their y
positions are staggered by `bump`.

## Usage

``` r
add_reference_regions(
  g,
  nucleus,
  plot_lo = -Inf,
  plot_hi = Inf,
  fill_regions = TRUE,
  alpha = 0.1,
  arrow_y = 1.15,
  bump = 0.12,
  label_gap = 0.03
)
```

## Arguments

- g:

  A ggplot object.

- nucleus:

  Character string passed to
  [`nmr_reference_regions`](https://vjgeiger.github.io/nmrSweeper/reference/nmr_reference_regions.md).

- plot_lo:

  Numeric. Lower ppm bound of the visible plot range. Default `-Inf`.

- plot_hi:

  Numeric. Upper ppm bound of the visible plot range. Default `Inf`.

- fill_regions:

  Logical. If TRUE (default), draws semi-transparent background fill
  bands behind the spectrum.

- alpha:

  Fill transparency when `fill_regions = TRUE`. Default `0.10`.

- arrow_y:

  y position of the base arrow row in intensity units. Default `1.15`.

- bump:

  Vertical offset added to arrows that overlap a lower arrow. Default
  `0.12`.

- label_gap:

  Gap between arrow line and label text in intensity units. Default
  `0.03`.

## Value

The ggplot object with annotations added.

## Examples

``` r
if (FALSE) { # \dontrun{
data(example_31P)
g <- plot_all_density(example_31P, nucleus = "31P")
add_reference_regions(g, nucleus = "31P")
} # }
```
