# nmrSweeper <img src="man/figures/logo.png" align="right" height="139"/>
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/VJGeiger/nmrSweeper/actions/workflows/r-cmd-check.yml/badge.svg)](https://github.com/VJGeiger/nmrSweeper/actions/workflows/r-cmd-check.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/v/release/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper/releases)
[![Code size](https://img.shields.io/github/languages/code-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)
[![Repo size](https://img.shields.io/github/repo-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)


**NMR overview for synthetic chemistry groups**

nmrSweeper reads picked peaks from MestReNova-exported JCAMP-DX (probably more coming) files across an entire lab's folder structure if desired.
This enables interactive NMR maps for specified nuclei that allow identification of recurring contaminant peaks, but also outlier detection.

## Needle in a hay stack - A problem that is always ignored!

In a busy synthetic chemistry lab, confidence in unknown peaks especially in heteroNMR spectra (<sup>13</sup>C, <sup>11</sup>B, <sup>31</sup>P) 
can often be low. This can be boosted by aggregating the accumulated spectra by a lab/group. 
In other words, while one peak might not seem logical from one reaction alone an 
independent reaction might facilitate hypothesis building without unnecessary labor.

nmrSweeper aggregates all picked peaks lab-wide so that a peak appearing across multiple researchers' samples stands out immediately.
With aggregated data, outliers can be detected and matched even if a research(er) has already left the group.

## Why JDX?

While future versions might support raw spectra processing, it is important not only for research data management that non-proprietary 
file types are used. For NMR, this is `.jcamp` or `.jdx`. This does not work with the proprietary files directly from NMR machines,
but usually batch conversion to jdx is possible!

---

## Workflow of nmrSweeper

![nmrSweeper workflow](man/figures/workflow.svg)

## Installation

```r
# install.packages("remotes")
remotes::install_github("VJGeiger/nmrSweeper")
```

Dependencies: `utils`, `ggplot2`, `plotly`

## Quick start

Organise your JDX files best with one subfolder per researcher:

```
NMR/
├── Alice/
│   ├── AL001.1.fid.jdx
│   └── AL002.1.fid.jdx
├── Bob/
│   └── BO001.1.fid.jdx
```

Then:

```r
library(nmrSweeper)

# Read all .jdx and .jcamp files recursively
nmr_data <- read_nmr_folder("path/to/NMR/")

# Interactive stacked plot for a single nucleus
plot_nmr_map(nmr_data, nucleus = "31P")
```
Hover over any point to see file name, researcher, chemical shift, and solvent.

## Try it with example data

```r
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
![Interactive 31P NMR peak overview plot](man/figures/basic31P.png)
## Accumulated results
To gain a high-level overview you can use the  `plot_all_density()`
```r
library(nmrSweeper)

data(example_31P)

# the accumulated plot reveals a recurring peak around 42 ppm
# shared by researchers CD and EF -- likely OPPh3 contamination
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 label_peaks  = 5)
```
![](man/figures/plot_all_desnity_31P_example.png)

The accumulation uses two key parameters: 
`bin_width` controls how close two peaks must be (in ppm) to be merged into one bin, 
and bw sets the width of the Gaussian spike drawn for each bin - 
larger values produce a smoother curve, smaller values preserve fine structure.

```r
data(example_31P)

# shared by researchers CD and EF -- likely OPPh3 contamination
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 label_peaks  = 5,
                 bw = 1.0)
```
![](man/figures/plot_all_desnity_31P_example_highbw.png)

One can set a target window with `ppm_min`and `ppm_max`. A selection of 
`label_peaks = x` allows to label the top `x`peaks to have the corresponding ppm label
for reference. 
```r
data(example_31P)

# includes 10 labeled peaks
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 label_peaks = 10)
```
![](man/figures/plot_all_desnity_31P_example_label.png)

If certain peaks have been recognised as not important they can be taken out 
of the density plot. 
```r
data(example_31P)

# excludes the range from 10 to 25 ppm
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 exclude_ranges = list(c(10, 25)))
```
![](man/figures/plot_all_desnity_31P_example_excl_ranges.png)
## Current limitations

- MestReNova JCAMP-DX export only
  - If you have files from other software that do not work, send them to me if possible. 
- Reads picked peaks only - does not parse raw spectral data
- Regions only available for: <sup>13</sup>C, <sup>11</sup>B, <sup>31</sup>P
- Reference regions for <sup>13</sup>C, <sup>11</sup>B, and <sup>31</sup>P are preliminary verify against your target compound class.

---

## Contributing

Issues and pull requests welcome. Please open an issue before starting
significant work so we can discuss the approach first.

## Citation

If you use nmrSweeper in a publication, please cite it as:

```
Valentin Geiger (2026). nmrSweeper: NMR overview for synthetic chemistry groups.
R package version 0.1.0. https://github.com/VJGeiger/nmrSweeper
```
