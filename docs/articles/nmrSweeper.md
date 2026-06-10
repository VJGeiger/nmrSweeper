# Getting started with nmrSweeper

## The problem

In a busy synthetic chemistry lab, spectra are checked individually -
one researcher, one reaction or even one file at a time. This works for
routine verification, but it misses patterns that only become visible
when data is viewed collectively.

There are two points to address:

1.  Consider a peak at an unusual chemical shift. Seen once, it might be
    dismissed as an artifact, an impurity, or simply left unassigned.
    Seen across three independent reactions from two different
    researchers, it becomes a hypothesis. Seen across ten reactions, it
    becomes an assignment.

2.  If a researcher leaves the group a big chuck of that knowledge also
    leaves the group. If projects are picked up again or old knowledge
    is required the process can becomes tedious for new research to
    prosper.

nmrSweeper aggregates picked peaks lab-wide so these patterns emerge
automatically - even if the researcher who first saw the peak has long
since graduated.

------------------------------------------------------------------------

## Workflow

![nmrSweeper workflow](../reference/figures/workflow.svg)

------------------------------------------------------------------------

## Reading data

Best organise your JDX files with one subfolder per researcher:

    NMR/
    ├── Alice/
    │   ├── AL001.1.fid.jdx
    │   └── AL002.1.fid.jdx
    ├── Bob/
    │   └── BO001.1.fid.jdx

Then read the entire folder recursively. Nucleus, solvent, and
acquisition date are extracted automatically from the JDX header:

``` r

nmr_data <- read_nmr_folder("path/to/NMR/")
```

For large datasets, use the cache parameter to avoid re-parsing files on
every run:

``` r

nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
```

MestReNova supports batch export to JCAMP-DX under the
Scripts/Automation menu, making it straightforward to export an entire
archive at once.

For this vignette we use the built-in synthetic ³¹P dataset which mimics
three researchers working on phosphine and phosphine oxide chemistry:

``` r

data(example_31P)
str(example_31P)
#> 'data.frame':    27 obs. of  8 variables:
#>  $ shift     : num  28.3 -4.8 29.1 -4.9 28.7 -5.1 31.2 28.9 31 29.3 ...
#>  $ height    : num  12741917 8870604 7790801 11078048 13109791 ...
#>  $ width     : num  0.12 0.09 0.11 0.1 0.13 0.09 0.15 0.12 0.14 0.11 ...
#>  $ nucleus   : chr  "31P" "31P" "31P" "31P" ...
#>  $ solvent   : chr  "CD2Cl2" "CD2Cl2" "THF" "CDCl3" ...
#>  $ date      : Date, format: "2021-03-12" "2021-03-12" ...
#>  $ filename  : chr  "AB001.jdx" "AB001.jdx" "AB002.jdx" "AB002.jdx" ...
#>  $ researcher: chr  "AB" "AB" "AB" "AB" ...
```

------------------------------------------------------------------------

## Interactive peak map - `plot_nmr_map()`

[`plot_nmr_map()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_nmr_map.md)
produces an interactive stacked plot of all picked peaks for a given
nucleus. Each row is one spectrum, coloured by researcher. Hover over
any point to see the file name, researcher, chemical shift, solvent, and
acquisition date.

``` r

plot_nmr_map(example_31P, nucleus = "31P")
```

Three researchers are immediately visible:

- **AB** — peaks clustered around 28–31 ppm (phosphine oxides) with
  traces near −5 ppm (phosphine starting material)
- **CD** — peaks around 18 ppm (phosphonates) with an additional peak
  near 42 ppm
- **EF** — peaks near −3 ppm (tertiary phosphines) with a peak near 42
  ppm

The shared peak around 42 ppm in both CD and EF is already suspicious —
but hard to quantify from the stacked plot alone.

For saving to PDF or PNG (e.g. in reports), use `interactive = FALSE`:

``` r

plot_nmr_map(example_31P, nucleus = "31P", interactive = FALSE)
```

------------------------------------------------------------------------

## Accumulated pseudo-spectrum - `plot_all_density()`

[`plot_all_density()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_all_density.md)
accumulates all peaks into a single pseudo-spectrum. Each picked peak
contributes a Gaussian spike. Peaks within `bin_width` ppm of each other
are merged into one cluster using hierarchical clustering. The result is
normalised to 1.

``` r

plot_all_density(example_31P, nucleus = "31P", label_peaks = 5)
```

![](nmrSweeper_files/figure-html/density_basic-1.png)

The accumulated spectrum immediately reveals the peak distribution
across the lab. The top 5 local maxima are labelled with their ppm
value.

### Adding reference regions

For supported nuclei (¹¹B, ³¹P, ¹³C), chemical shift reference regions
can be overlaid. These are preliminary and should be verified against
your target compound class:

``` r

plot_all_density(example_31P,
                 nucleus      = "31P",
                 show_regions = TRUE,
                 label_peaks  = 5)
```

![](nmrSweeper_files/figure-html/density_regions-1.png)

The reference regions confirm:

- The ~28–31 ppm region falls in the phosphine oxide window
- The ~18 ppm region is consistent with phosphonates
- The ~−3 ppm region falls in the tertiary phosphine window
- The ~42 ppm peak also falls in the phosphine oxide/sulfide region

### Varying line width

Setting `vary_linewidth = TRUE` encodes the number of contributing
spectra directly in the line thickness — thicker where more peaks agree:

``` r

plot_all_density(example_31P,
                 nucleus        = "31P",
                 show_regions   = TRUE,
                 vary_linewidth = TRUE,
                 label_peaks    = 5)
```

![](nmrSweeper_files/figure-html/density_lw-1.png)

### Tuning bandwidth

`bw` controls the width of the Gaussian spike per cluster. Larger values
produce a smoother curve; smaller values preserve fine structure:

``` r

plot_all_density(example_31P,
                 nucleus      = "31P",
                 show_regions = TRUE,
                 label_peaks  = 5,
                 bw           = 1.0)
```

![](nmrSweeper_files/figure-html/density_bw-1.png)

### Excluding ranges

Known uninteresting regions can be excluded before accumulation:

``` r

plot_all_density(example_31P,
                 nucleus        = "31P",
                 show_regions   = TRUE,
                 label_peaks    = 5,
                 exclude_ranges = list(c(10, 25)))
```

![](nmrSweeper_files/figure-html/density_excl-1.png)

### Interactive mode

Use `interactive = TRUE` to hover over the curve and read off exact ppm
values directly:

``` r

plot_all_density(example_31P,
                 nucleus     = "31P",
                 label_peaks = 5,
                 interactive = TRUE)
```

------------------------------------------------------------------------

## Statistical summary - `summarise_density()`

[`summarise_density()`](https://vjgeiger.github.io/nmrSweeper/reference/summarise_density.md)
returns a data frame summarising each peak cluster: how often it
appears, across which researchers and files, and when it was first and
last observed.

``` r

tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
tbl
#>    centre n_peaks n_spectra n_researchers  freq date_first  date_last
#> 1  -3.220       5         5             1 0.333 2023-01-17 2023-09-22
#> 2  18.000       4         4             1 0.267 2021-02-08 2022-02-03
#> 3  42.200       4         4             2 0.267 2021-02-08 2023-06-14
#> 4  -4.933       3         3             1 0.200 2021-03-12 2021-06-18
#> 5  18.650       2         2             1 0.133 2021-05-20 2022-02-03
#> 6  28.800       2         2             1 0.133 2021-06-18 2021-09-22
#> 7  29.200       2         2             1 0.133 2021-04-05 2022-01-10
#> 8  31.100       2         2             1 0.133 2021-06-18 2021-09-22
#> 9  -1.800       1         1             1 0.067 2023-04-05 2023-04-05
#> 10 19.300       1         1             1 0.067 2021-08-11 2021-08-11
#> 11 28.300       1         1             1 0.067 2021-03-12 2021-03-12
#>    researchers                                                 files   flag
#> 1           EF EF001.jdx, EF002.jdx, EF003.jdx, EF004.jdx, EF005.jdx   rare
#> 2           CD            CD001.jdx, CD002.jdx, CD004.jdx, CD005.jdx   rare
#> 3       CD, EF            CD001.jdx, CD002.jdx, EF001.jdx, EF004.jdx   rare
#> 4           AB                       AB001.jdx, AB002.jdx, AB003.jdx unique
#> 5           CD                                  CD003.jdx, CD005.jdx unique
#> 6           AB                                  AB003.jdx, AB004.jdx unique
#> 7           AB                                  AB002.jdx, AB005.jdx unique
#> 8           AB                                  AB003.jdx, AB004.jdx unique
#> 9           EF                                             EF003.jdx unique
#> 10          CD                                             CD004.jdx unique
#> 11          AB                                             AB001.jdx unique
```

Clusters are flagged as `common` (\>50% of spectra), `rare` (20–50%), or
`unique` (\<20%). By default only rare and unique clusters are returned
— use `full = TRUE` to see all.

### Visualising the summary

[`plot_summarise_density()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_summarise_density.md)
plots the clusters as a scatter chart with ppm on the x axis and a
rarity score (1/frequency) on the y axis. Rare peaks float to the top:

``` r

plot_summarise_density(tbl, nucleus = "31P")
```

![](nmrSweeper_files/figure-html/plot_summarise-1.png)

Point shape and colour both encode the flag, so the plot is readable in
black and white.

------------------------------------------------------------------------

## Finding similar peaks - `find_similar_peaks()`

Once a suspicious peak has been identified,
[`find_similar_peaks()`](https://vjgeiger.github.io/nmrSweeper/reference/find_similar_peaks.md)
searches the entire dataset for spectra containing a peak near a given
shift:

``` r

find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1)
#>  researcher  filename       date shift delta solvent width   height
#>          CD CD001.jdx 2021-02-08  42.1   0.0     THF  0.20  8370858
#>          EF EF001.jdx 2023-01-17  42.0   0.1  CD2Cl2  0.22 11893826
#>          CD CD002.jdx 2021-03-15  42.3   0.2  CD2Cl2  0.21 13871144
#>          EF EF004.jdx 2023-06-14  42.4   0.3   CDCl3  0.19  9277885
```

The output shows that researcher CD first observed this peak in February
2021 and researcher EF encountered it again in January 2023 - two years
later. For ³¹P, 42 ppm is characteristic of triphenylphosphine oxide
(OPPh₃), a common contaminant in phosphine chemistry arising from
incomplete exclusion of oxygen during workup.

This connection would have been invisible when checking spectra
individually. nmrSweeper surfaces it automatically from the accumulated
lab data.

------------------------------------------------------------------------

## Bulk reporting - `plot_nmr_bulk()`

[`plot_nmr_bulk()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_nmr_bulk.md)
generates one map and one density plot per nucleus found in the data and
saves them to a folder - useful as a broad sweep:

``` r

nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
plot_nmr_bulk(nmr_data, output_dir = "reports/")
```

------------------------------------------------------------------------

## Session info

``` r

sessionInfo()
#> R version 4.5.3 (2026-03-11)
#> Platform: x86_64-redhat-linux-gnu
#> Running under: Fedora Linux 43 (Workstation Edition)
#> 
#> Matrix products: default
#> BLAS/LAPACK: FlexiBLAS OPENBLAS-OPENMP;  LAPACK version 3.12.1
#> 
#> locale:
#>  [1] LC_CTYPE=de_DE.UTF-8       LC_NUMERIC=C              
#>  [3] LC_TIME=de_DE.UTF-8        LC_COLLATE=de_DE.UTF-8    
#>  [5] LC_MONETARY=de_DE.UTF-8    LC_MESSAGES=de_DE.UTF-8   
#>  [7] LC_PAPER=de_DE.UTF-8       LC_NAME=C                 
#>  [9] LC_ADDRESS=C               LC_TELEPHONE=C            
#> [11] LC_MEASUREMENT=de_DE.UTF-8 LC_IDENTIFICATION=C       
#> 
#> time zone: Europe/Amsterdam
#> tzcode source: system (glibc)
#> 
#> attached base packages:
#> [1] stats     graphics  grDevices utils     datasets  methods   base     
#> 
#> other attached packages:
#> [1] nmrSweeper_0.2.0
#> 
#> loaded via a namespace (and not attached):
#>  [1] gtable_0.3.6       jsonlite_2.0.0     dplyr_1.2.1        compiler_4.5.3    
#>  [5] tidyselect_1.2.1   tidyr_1.3.2        jquerylib_0.1.4    systemfonts_1.3.2 
#>  [9] scales_1.4.0       textshaping_1.0.5  yaml_2.3.12        fastmap_1.2.0     
#> [13] ggplot2_4.0.3      R6_2.6.1           labeling_0.4.3     generics_0.1.4    
#> [17] knitr_1.51         htmlwidgets_1.6.4  tibble_3.3.1       desc_1.4.3        
#> [21] bslib_0.11.0       pillar_1.11.1      RColorBrewer_1.1-3 rlang_1.2.0       
#> [25] cachem_1.1.0       xfun_0.58          fs_2.1.0           sass_0.4.9        
#> [29] S7_0.2.2           lazyeval_0.2.3     otel_0.2.0         viridisLite_0.4.3 
#> [33] plotly_4.12.0      cli_3.6.6          withr_3.0.2        pkgdown_2.2.0     
#> [37] magrittr_2.0.5     crosstalk_1.2.2    digest_0.6.39      grid_4.5.3        
#> [41] rstudioapi_0.18.0  lifecycle_1.0.5    vctrs_0.7.3        data.table_1.18.4 
#> [45] evaluate_1.0.5     glue_1.8.1         farver_2.1.2       ragg_1.5.2        
#> [49] purrr_1.2.2        httr_1.4.8         rmarkdown_2.31     tools_4.5.3       
#> [53] pkgconfig_2.0.3    htmltools_0.5.9
```
