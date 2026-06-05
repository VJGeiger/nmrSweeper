# nmrSweeper <img src="man/figures/logo.png" align="right" height="139"/>
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/v/release/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper/releases)
[![Code size](https://img.shields.io/github/languages/code-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)
[![Repo size](https://img.shields.io/github/repo-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)


**NMR overview for synthetic chemistry groups**

nmrSweeper reads picked peaks from MestReNova-exported JCAMP-DX (probably more coming) files across an entire lab's folder structure if desired.
This enables interactive NMR maps for specified nuclei that allow identification of recurring contaminant peaks, but also outlier detection.

## Needle in a hay stack - A problem that is always ignored!

In a busy synthetic chemistry lab, contaminant peaks especially in heteroNMR spectra (<sup>13</sup>C, <sup>11</sup>B, <sup>31</sup>P) often go unnoticed because spectra are checked individually. 
nmrSweeper aggregates all picked peaks lab-wide so that a peak appearing across multiple researchers' samples stands out immediately.
With aggregated data, outliers can be detected and matched even if a research(er) has already left the group.

## Why JDX?

While future versions might support jdx processing, it is important not only for research data management that non-proprietary 
file types are used. For NMR, this is `.jcamp` or `.jdx`. This does not work with the proprietary files directly from NMR machines,
but usually batch conversion to jdx is possible!

## Preprocessing 
- Load the raw NMR spectrum in best MestreNova (probably works with other software as well)
- Pick you peaks as you would normally
- Save the jcamp/jdx file of the spectra in the folder you to `"/path/to/nmr"`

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
plot_nmr(nmr_data, nucleus = "31P")
```
![](man/figures/basic31P.png)
Hover over any point to see file name, researcher, chemical shift, and solvent.

## Try it with example data

```r
library(nmrSweeper)

# real lab data from JDX files
example_folder <- system.file("example_data", package = "nmrSweeper")
nmr_data <- read_nmr_folder(example_folder)

# overview of all picked peaks per spectrum
plot_nmr(nmr_data, nucleus = "11B")

# accumulated pseudo-spectrum with reference regions
plot_all_density(nmr_data, nucleus = "11B", show_regions = TRUE)

# built-in synthetic 31P dataset — three researchers, one shared mystery peak
data(example_31P)

plot_nmr(example_31P, nucleus = "31P")

```
![](man/figures/example_data_31P.png)
## Accumulated results
To gain a high-level overview you can use the  `plot_all_density()`
```r
library(nmrSweeper)

data(example_31P)

# the accumulated plot reveals a recurring peak around 42 ppm
# shared by researchers CD and EF -- likely OPPh3 contamination
plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE,
                 conf_band    = TRUE,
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
                 conf_band    = TRUE,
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
                 conf_band    = TRUE,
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
                 conf_band    = TRUE,
                 exclude_ranges = list(c(10, 25)))
```
![](man/figures/plot_all_desnity_31P_example_excl_ranges.png)
## Current limitations

- MestReNova JCAMP-DX export only
  - If you have files from other software that do not work, send them to me if possible. 
- Reads picked peaks only - does not parse raw spectral data
- Regions only available for: <sup>13</sup>C, <sup>11</sup>B, <sup>31</sup>P
- Reference regions for <sup>13</sup>C, <sup>11</sup>B, and <sup>31</sup>P are preliminary and not fact checked.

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
