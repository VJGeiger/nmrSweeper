# Summarise recurring and unusual peaks across all spectra

Peaks that are close together in ppm (within `bin_width`) are grouped
into one peak cluster – they are assumed to represent the same chemical
shift appearing across multiple spectra. Each cluster is then
characterised by how often it appears across all spectra: a cluster
present in most spectra is likely a genuine product or known impurity;
one appearing in only one or two spectra is worth investigating.

## Usage

``` r
summarise_density(
  nmr_data,
  nucleus,
  bin_width = 0.5,
  exclude_ranges = NULL,
  full = FALSE,
  thresh_common = 0.5,
  thresh_rare = 0.2
)
```

## Arguments

- nmr_data:

  A data frame from
  [`read_nmr_folder`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md).

- nucleus:

  Character string selecting nucleus, e.g. `"11B"`.

- bin_width:

  How close two peaks must be (in ppm) to be considered the same peak
  across different spectra. Peaks within this distance are grouped
  together. Default 0.5 ppm.

- exclude_ranges:

  A list of two-element numeric vectors specifying ppm ranges to exclude
  before binning, e.g. `list(c(1.5, 2.5))`. `NULL` excludes nothing.

- full:

  Logical. If FALSE (default), returns only bins flagged as `"rare"` or
  `"unique"`. If TRUE, returns all clusters.

- thresh_common:

  A peak cluster appearing in more than this fraction of spectra is
  flagged `"common"`. Default 0.5 (more than half of all spectra).

- thresh_rare:

  A peak cluster appearing in fewer than this fraction of spectra is
  flagged `"unique"` rather than `"rare"`. Default 0.2 (fewer than 1 in
  5 spectra).

## Value

A data frame with columns:

- centre:

  Representative chemical shift of the peak cluster (ppm), averaged
  across all contributing peaks.

- n_peaks:

  Total number of individual peaks grouped into this cluster.

- n_spectra:

  Number of spectra in which this peak cluster appears.

- n_researchers:

  Number of researchers who observed this peak.

- freq:

  How often this peak appears: 1.0 means every spectrum contains it, 0.1
  means only 1 in 10 spectra.

- researchers:

  Which researchers observed this peak.

- files:

  Which spectra files contributed to this peak cluster.

- flag:

  `"common"` – seen in most spectra, likely a real product or known
  impurity; `"rare"` – seen in some spectra, worth checking; `"unique"`
  – seen in very few spectra, investigate.

## Details

By default only unusual clusters are returned (rare and unique). Set
`full = TRUE` to see all clusters including common ones.

## Examples

``` r
data(example_31P)
summarise_density(example_31P, nucleus = "31P")
#> 31P NMR peak summary
#>   27 peaks across 15 spectra, 11 clusters (bin_width = 0.5 ppm)
#> 
#> COMMON  (>50% of spectra):  0
#> RARE    (20-50%):  3
#> UNIQUE  (<20%):  8
summarise_density(example_31P, nucleus = "31P", full = TRUE)
#> 31P NMR peak summary
#>   27 peaks across 15 spectra, 11 clusters (bin_width = 0.5 ppm)
#> 
#> COMMON  (>50% of spectra):  0
#> RARE    (20-50%):  3
#> UNIQUE  (<20%):  8
```
