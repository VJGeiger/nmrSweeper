# nmrSweeper <img src="man/figures/logo.png" align="right" height="139"/>
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/v/release/VJGeiger/ggPSE)](https://github.com/VJGeiger/ggPSE/releases)
[![Code size](https://img.shields.io/github/languages/code-size/VJGeiger/ggPSE)](https://github.com/VJGeiger/ggPSE)
[![Repo size](https://img.shields.io/github/repo-size/VJGeiger/ggPSE)](https://github.com/VJGeiger/ggPSE)


**Lab-wide NMR quality control for synthetic chemistry groups.**

nmrSweeper reads picked peaks from MestReNova-exported JCAMP-DX files across an entire lab's folder structure and produces interactive stacked plots - making recurring contaminant peaks immediately visible across researchers.

## The problem it solves

In a busy synthetic chemistry lab, contaminant peaks especially in heteroNMR spectra (31P, 11B, 13C) often go unnoticed because spectra are checked individually. nmrSweeper aggregates all picked peaks lab-wide so that a peak appearing across multiple researchers' samples stands out immediately.

## Installation

```r
# install.packages("remotes")
remotes::install_github("VJGeiger/nmrSweeper")
```

Dependencies: `dplyr`, `ggplot2`, `plotly`

## Quick start

Organise your JDX files with one subfolder per researcher:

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

Hover over any point to see file name, researcher, chemical shift, and solvent.

## Try it with example data

```r
example_folder <- system.file("example_data", package = "nmrSweeper")
nmr_data <- read_nmr_folder(example_folder)

# 11B overview
plot_nmr(nmr_data, nucleus = "11B")

# 31P — note the recurring peak around -5.3 ppm in researcher CD
plot_nmr(nmr_data, nucleus = "31P")
```

## Current limitations

- MestReNova JCAMP-DX export only (tested on MestReNova 14.2.0)
- Reads picked peaks only — does not parse raw spectral data
- Researcher identity derived from immediate parent folder name

