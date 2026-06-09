# Plot stacked interactive NMR peaks coloured by researcher

Plot stacked interactive NMR peaks coloured by researcher

## Usage

``` r
plot_nmr(nmr_data, nucleus, ppm_min = NULL, ppm_max = NULL)
```

## Arguments

- nmr_data:

  A data frame from
  [`read_nmr_folder`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md)

- nucleus:

  Character string selecting nucleus e.g. `"31P"`, `"11B"`, `"13C"`.

- ppm_min:

  Left limit of x-axis (remember: NMR x-axis is reversed). Defaults to
  max shift + 10 ppm.

- ppm_max:

  Right limit of x-axis. Defaults to min shift - 10 ppm.

## Value

A plotly object
