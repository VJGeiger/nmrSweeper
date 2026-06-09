# NMR chemical shift reference regions

A data frame of labelled chemical shift windows for common NMR nuclei,
compiled from published reference tables. Used by
[`add_reference_regions`](https://vjgeiger.github.io/nmrSweeper/reference/add_reference_regions.md)
to annotate accumulated spectra.

## Usage

``` r
nmr_regions
```

## Format

A data frame with 5 columns:

- nucleus:

  Nucleus label, e.g. `"11B"`, `"31P"`, `"13C"`.

- xmin:

  Lower bound of the shift window (ppm).

- xmax:

  Upper bound of the shift window (ppm).

- label:

  Human-readable functional group description.

- colour:

  Hex colour code for the annotation band.

## Details

The source CSV lives at `inst/extdata/nmr_regions.csv` and can be edited
freely. After editing, re-run `data-raw/nmr_regions.R` to regenerate the
`.rda` file.

Sources:

- **11B**: SDSU BNMR database
  (<https://www.chemistry.sdsu.edu/research/BNMR/>); Weiss & Bryce, *J.
  Phys. Chem. A* 2010,
  [doi:10.1021/jp101416k](https://doi.org/10.1021/jp101416k) .

- **31P**: Steffen's Chemistry Pages
  (<https://wissen.science-and-fun.de/chemistry/spectroscopy/31p-chemical-shifts/>).

- **13C**: University of Wisconsin 13C shift table; LibreTexts Organic
  Chemistry.

## See also

[`nmr_reference_regions`](https://vjgeiger.github.io/nmrSweeper/reference/nmr_reference_regions.md),
[`add_reference_regions`](https://vjgeiger.github.io/nmrSweeper/reference/add_reference_regions.md)

## Examples

``` r
data(nmr_regions)
nmr_regions[nmr_regions$nucleus == "11B", ]
#>   nucleus xmin xmax                        label  colour
#> 1     11B   60   90           R3B trialkylborane #e07b54
#> 2     11B   30   60 RB(OR)2 boronic acids/esters #e0c354
#> 3     11B   15   33             boroxines (RBO)3 #7bc47b
#> 4     11B    0   15                R3B·L adducts #54a0e0
#> 5     11B  -15    0       BR4- tetraalkylborates #a054e0
#> 6     11B  -45  -15            BH4- borohydrides #e054a0
```
