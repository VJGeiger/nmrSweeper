# Find peaks across all spectra near a given chemical shift and tolerance

Searches the dataset for all picked peaks within `tolerance` ppm of a
query shift. Returns a data frame of matching peaks sorted by distance
from the query.

## Usage

``` r
find_similar_peaks(nmr_data, nucleus, shift, tolerance = 0.5, silent = FALSE)
```

## Arguments

- nmr_data:

  A data frame from
  [`read_nmr_folder`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md).

- nucleus:

  Character string selecting nucleus, e.g. `"31P"`.

- shift:

  Numeric. The query chemical shift in ppm.

- tolerance:

  Numeric. Search window in ppm around `shift`. Peaks within
  `shift +/- tolerance` are returned. Default 0.5 ppm.

- silent:

  Logical. If FALSE (default), prints a summary of matches to the
  console. If TRUE, returns the data frame quietly.

## Value

A data frame of matching peaks with columns from the original `nmr_data`
plus `delta` (distance from query shift in ppm), sorted by `delta`
ascending. Returns an empty data frame if no matches are found.

## Examples

``` r
data(example_31P)
find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1)
#> Searching for 31P peaks within +/- 0.5 ppm of 42.1 ppm
#> 
#> Found 4 peak(s) across 2 researcher(s) in 4 spectrum/spectra:
#> 
#>  researcher  filename       date shift delta solvent width   height
#>          CD CD001.jdx 2021-02-08  42.1   0.0     THF  0.20  8370858
#>          EF EF001.jdx 2023-01-17  42.0   0.1  CD2Cl2  0.22 11893826
#>          CD CD002.jdx 2021-03-15  42.3   0.2  CD2Cl2  0.21 13871144
#>          EF EF004.jdx 2023-06-14  42.4   0.3   CDCl3  0.19  9277885
find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1, tolerance = 1.0)
#> Searching for 31P peaks within +/- 1 ppm of 42.1 ppm
#> 
#> Found 4 peak(s) across 2 researcher(s) in 4 spectrum/spectra:
#> 
#>  researcher  filename       date shift delta solvent width   height
#>          CD CD001.jdx 2021-02-08  42.1   0.0     THF  0.20  8370858
#>          EF EF001.jdx 2023-01-17  42.0   0.1  CD2Cl2  0.22 11893826
#>          CD CD002.jdx 2021-03-15  42.3   0.2  CD2Cl2  0.21 13871144
#>          EF EF004.jdx 2023-06-14  42.4   0.3   CDCl3  0.19  9277885
```
