# nmrSweeper

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/VJGeiger/nmrSweeper/actions/workflows/r.yml/badge.svg)](https://github.com/VJGeiger/nmrSweeper/actions/workflows/r.yml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub
release](https://img.shields.io/github/v/release/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper/releases)
[![Code
size](https://img.shields.io/github/languages/code-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)
[![Repo
size](https://img.shields.io/github/repo-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)

**NMR overview for synthetic chemistry groups**

nmrSweeper reads picked peaks from MestReNova-exported JCAMP-DX
(probably more coming) files across an entire lab’s folder structure if
desired. This enables interactive NMR maps for specified nuclei that
allow identification of recurring contaminant peaks, but also outlier
detection.

## Needle in a hay stack - A problem that is always ignored!

In a busy synthetic chemistry lab, confidence in unknown peaks
especially in heteroNMR spectra (¹³C, ¹¹B, ³¹P) can often be low. This
can be boosted by aggregating the accumulated spectra by a lab/group. In
other words, while one peak might not seem logical from one reaction
alone an independent reaction might facilitate hypothesis building
without unnecessary labor.

nmrSweeper aggregates all picked peaks lab-wide so that a peak appearing
across multiple researchers’ samples stands out immediately. With
aggregated data, outliers can be detected and matched even if a
researcher has already left the group.

## Why JDX?

While future versions might support raw spectra processing, it is
important not only for research data management that non-proprietary
file types are used. For NMR, this is `.jcamp` or `.jdx`. This does not
work with the proprietary files directly from NMR machines, but usually
batch conversion to jdx is possible!

------------------------------------------------------------------------

## Workflow of nmrSweeper

![nmrSweeper workflow](reference/figures/workflow.svg)

nmrSweeper workflow

## Installation

``` r

# install.packages("remotes")
remotes::install_github("VJGeiger/nmrSweeper")
```

Dependencies: `utils`, `ggplot2`, `plotly`

## Quick start

Organise your JDX files best with one subfolder per researcher:

    NMR/
    ├── Alice/
    │   ├── AL001.1.fid.jdx
    │   └── AL002.1.fid.jdx
    ├── Bob/
    │   └── BO001.1.fid.jdx

Then:

``` r

library(nmrSweeper)

# Read all .jdx and .jcamp files recursively
# Nucleus, solvent and acquisition date are extracted automatically
nmr_data <- read_nmr_folder("path/to/NMR/")

# For large datasets use the cache parameter to avoid re-parsing on every run
nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")

# Interactive stacked plot for a single nucleus
plot_nmr_map(nmr_data, nucleus = "31P")
```

Hover over any point to see file name, researcher, chemical shift, and
solvent.

## Try it with example data

``` r

library(nmrSweeper)

# real lab data from JDX files
example_folder <- system.file("example_data", package = "nmrSweeper")
nmr_data <- read_nmr_folder(example_folder)

# overview of all picked peaks per spectrum
plot_nmr_map(nmr_data, nucleus = "11B")

# accumulated pseudo-spectrum with reference regions
plot_all_density(nmr_data, nucleus = "11B", show_regions = TRUE)

# built-in synthetic 31P dataset — three researchers, one shared mystery peak
data(example_31P)

plot_nmr_map(example_31P, nucleus = "31P")
```

![Interactive 31P NMR peak overview
plot](reference/figures/basic31P.png)

Interactive 31P NMR peak overview plot

## Accumulated results

To gain a high-level overview you can use
[`plot_all_density()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_all_density.md)

``` r

library(nmrSweeper)

data(example_31P)

# the accumulated plot reveals a recurring peak around 42 ppm
# shared by researchers CD and EF -- likely OPPh3 contamination
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 label_peaks  = 5)
```

![Accumulated 31P NMR
pseudo-spectrum](reference/figures/plot_all_desnity_31P_example.png)

Accumulated 31P NMR pseudo-spectrum

The accumulation uses two key parameters: `bin_width` controls how close
two peaks must be (in ppm) to be merged into one cluster, and `bw` sets
the width of the Gaussian spike drawn for each cluster — larger values
produce a smoother curve, smaller values preserve fine structure.

``` r

data(example_31P)

plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 label_peaks  = 5,
                 bw = 1.0)
```

![Accumulated 31P NMR pseudo-spectrum high
bandwidth](reference/figures/plot_all_desnity_31P_example_highbw.png)

Accumulated 31P NMR pseudo-spectrum high bandwidth

One can set a target window with `ppm_min` and `ppm_max`. A selection of
`label_peaks = x` allows to label the top `x` peaks with the
corresponding ppm value for reference.

``` r

data(example_31P)

# includes 10 labeled peaks
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 label_peaks = 10)
```

![Accumulated 31P NMR pseudo-spectrum with 10
labels](reference/figures/plot_all_desnity_31P_example_label.png)

Accumulated 31P NMR pseudo-spectrum with 10 labels

If certain peaks have been recognised as not important they can be
excluded from the density plot.

``` r

data(example_31P)

# excludes the range from 10 to 25 ppm
plot_all_density(example_31P, nucleus = "31P",
                 show_regions   = TRUE,
                 exclude_ranges = list(c(10, 25)))
```

![Accumulated 31P NMR pseudo-spectrum with excluded
range](reference/figures/plot_all_desnity_31P_example_excl_ranges.png)

Accumulated 31P NMR pseudo-spectrum with excluded range

## Statistical summary

[`summarise_density()`](https://vjgeiger.github.io/nmrSweeper/reference/summarise_density.md)
returns a table of peak clusters with frequency flags — how often each
peak appears across all spectra, which researchers observed it, and when
it was first and last seen.

``` r

data(example_31P)

tbl <- summarise_density(example_31P, nucleus = "31P", full = TRUE)
plot_summarise_density(tbl, nucleus = "31P")
```

![Peak cluster frequency
plot](reference/figures/plot_summarise_density_31P.png)

Peak cluster frequency plot

Rare peaks float to the top (rarity score = 1/frequency). Point shape
and colour both encode the flag so the plot is readable in black and
white.

## Finding similar peaks

Once a suspicious peak is identified,
[`find_similar_peaks()`](https://vjgeiger.github.io/nmrSweeper/reference/find_similar_peaks.md)
searches the entire dataset for matching peaks across all researchers
and files — including acquisition date:

``` r

data(example_31P)

find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1)
```

This reveals that researcher CD first observed the peak in February 2021
and researcher EF encountered the same peak in January 2023. For ³¹P, 42
ppm is characteristic of OPPh₃ — a common contaminant in phosphine
chemistry.

## Bulk reporting

[`plot_nmr_bulk()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_nmr_bulk.md)
generates one map and one density plot per nucleus and saves them to a
folder — useful as a weekly lab report:

``` r

nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
plot_nmr_bulk(nmr_data, output_dir = "reports/")
```

## Current limitations

- MestReNova JCAMP-DX export only
  - If you have files from other software that do not work, send them to
    me if possible.
- Reads picked peaks only - does not parse raw spectral data
- Regions only available for: ¹³C, ¹¹B, ³¹P
- Reference regions for ¹³C, ¹¹B, and ³¹P are preliminary — verify
  against your target compound class before interpreting region
  assignments.

------------------------------------------------------------------------

## Contributing

Issues and pull requests welcome. Please open an issue before starting
significant work so we can discuss the approach first.

## Citation

If you use nmrSweeper in a publication, please cite it as:

    Valentin Geiger (2026). nmrSweeper: NMR overview for synthetic chemistry groups.
    R package version 0.2.0. https://github.com/VJGeiger/nmrSweeper
