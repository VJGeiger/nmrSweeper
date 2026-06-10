# Get reference shift regions for a nucleus

Filters
[`nmr_regions`](https://vjgeiger.github.io/nmrSweeper/reference/nmr_regions.md)
for the requested nucleus.

## Usage

``` r
nmr_reference_regions(nucleus)
```

## Arguments

- nucleus:

  Character string, e.g. `"11B"`, `"31P"`, `"13C"`.

## Value

A data frame with columns `nucleus`, `xmin`, `xmax`, `label`, `colour`,
or an informative error if the nucleus is not found.

## Examples

``` r
nmr_reference_regions("11B")
#>   nucleus xmin xmax                        label  colour
#> 1     11B   60   90           R3B trialkylborane #e07b54
#> 2     11B   30   60 RB(OR)2 boronic acids/esters #e0c354
#> 3     11B   15   33             boroxines (RBO)3 #7bc47b
#> 4     11B    0   15                R3B·L adducts #54a0e0
#> 5     11B  -15    0       BR4- tetraalkylborates #a054e0
#> 6     11B  -45  -15            BH4- borohydrides #e054a0
nmr_reference_regions("31P")
#>    nucleus xmin xmax                     label  colour
#> 7      31P   40   70    R3P=O phosphine oxides #e07b54
#> 8      31P   25   40  R3P=S phosphine sulfides #e0c354
#> 9      31P   -5   25    phosphates / H3PO4 ref #7bc47b
#> 10     31P  -20    0   R3P tertiary phosphines #54a0e0
#> 11     31P  -60  -20 R2PH secondary phosphines #a054e0
#> 12     31P -100  -60   RPH2 primary phosphines #e054a0
```
