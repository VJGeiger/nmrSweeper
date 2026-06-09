# Plot a scatter chart of peak clusters by chemical shift and frequency

Takes the output of
[`summarise_density`](https://vjgeiger.github.io/nmrSweeper/reference/summarise_density.md)
and draws a scatter plot with chemical shift on the x axis (NMR
convention: high ppm left) and either frequency or rarity score on the y
axis. Points are coloured by flag (common, rare, unique).

## Usage

``` r
plot_summarise_density(
  summary_df,
  nucleus = "",
  min_freq = 0.1,
  reciprocal = TRUE,
  log_scale = TRUE,
  interactive = FALSE
)
```

## Arguments

- summary_df:

  A data frame returned by
  [`summarise_density`](https://vjgeiger.github.io/nmrSweeper/reference/summarise_density.md)
  with `full = TRUE`.

- nucleus:

  Character string used in the plot title, e.g. `"31P"`.

- min_freq:

  Minimum frequency threshold. Peaks appearing in fewer than this
  fraction of spectra are excluded before plotting. Default 0.1 (at
  least 10 percent of spectra).

- reciprocal:

  Logical. If TRUE (default), plots 1 / frequency on the y axis so rare
  peaks appear at the top. If FALSE, plots frequency directly.

- log_scale:

  Logical. If TRUE (default), applies a log10 scale to the y axis to
  spread out peaks evenly. Only relevant when `reciprocal = TRUE`.

- interactive:

  Logical. If TRUE returns a plotly interactive plot. If FALSE (default)
  returns a ggplot object.

## Value

A ggplot or plotly object.

## Details

By default uses a reciprocal y axis (1 / frequency) so rare peaks float
to the top where the eye goes first. A log scale is applied to prevent
very rare peaks from dominating. One-time artefacts are filtered out by
`min_freq`.

## Examples

``` r
data(example_31P)
tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
#> 31P NMR peak summary
#>   27 peaks across 15 spectra, 11 clusters (bin_width = 0.5 ppm)
#> 
#> COMMON  (>50% of spectra):  0
#> RARE    (20-50%):  3
#> UNIQUE  (<20%):  8
plot_summarise_density(tbl, nucleus = "31P")
#> 3 peak cluster(s) removed by min_freq = 0.1 (appearing in <10% of spectra). Use min_freq = 0 to see all.

plot_summarise_density(tbl, nucleus = "31P", reciprocal = FALSE)
#> 3 peak cluster(s) removed by min_freq = 0.1 (appearing in <10% of spectra). Use min_freq = 0 to see all.
```
