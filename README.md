# nmrSweeper <img src="man/figures/logo.png" align="right" height="139"/>
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/VJGeiger/nmrSweeper/actions/workflows/r.yml/badge.svg)](https://github.com/VJGeiger/nmrSweeper/actions/workflows/r.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/v/release/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper/releases)
[![Code size](https://img.shields.io/github/languages/code-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)
[![Repo size](https://img.shields.io/github/repo-size/VJGeiger/nmrSweeper)](https://github.com/VJGeiger/nmrSweeper)

**NMR overview for synthetic chemistry groups**

nmrSweeper reads picked peaks from MestReNova-exported JCAMP-DX files across
an entire lab folder structure and provides tools to visualise, accumulate,
and query peak data lab-wide.

Full documentation and interactive examples: <https://vjgeiger.github.io/nmrSweeper/>

---

## A problem that is always ignored

In a busy synthetic chemistry lab, confidence in unknown peaks — especially in
heteroNMR spectra (<sup>13</sup>C, <sup>11</sup>B, <sup>31</sup>P) — can be
low when spectra are checked individually. A peak that appears puzzling in one
reaction may become interpretable when the same shift appears in an independent
reaction weeks or months later.

nmrSweeper aggregates picked peaks lab-wide so these patterns emerge
automatically — even if the researcher who first observed the peak has since
left the group.

## Why JDX?

Non-proprietary file formats are important for research data management.
For NMR, `.jdx` and `.jcamp` (JCAMP-DX) are the open standard. Proprietary
instrument files can usually be batch-converted to JCAMP-DX — in MestReNova
this is available under the Scripts/Automation menu.

---

## Workflow

![nmrSweeper workflow](man/figures/workflow.svg)

---

## Installation

```r
# install.packages("remotes")
remotes::install_github("VJGeiger/nmrSweeper")
```

Dependencies: `ggplot2`, `plotly`, `utils`

---

## Quick start

Organise JDX files with one subfolder per researcher:

```
NMR/
├── Alice/
│   ├── AL001.1.fid.jdx
│   └── AL002.1.fid.jdx
├── Bob/
│   └── BO001.1.fid.jdx
```

```r
library(nmrSweeper)

# read all JDX files recursively -- parses nucleus, solvent, date automatically
nmr_data <- read_nmr_folder("path/to/NMR/")

# interactive peak map coloured by researcher
plot_nmr_map(nmr_data, nucleus = "31P")

# accumulated pseudo-spectrum
plot_all_density(nmr_data, nucleus = "31P", show_regions = TRUE)

# statistical summary -- flags rare and unique peaks
tbl <- summarise_density(nmr_data, nucleus = "31P", full = TRUE)
plot_summarise_density(tbl, nucleus = "31P")

# query a specific shift -- who else had this peak?
find_similar_peaks(nmr_data, nucleus = "31P", shift = 42.1)
```

For large datasets, use the cache parameter to avoid re-parsing on every run:

```r
nmr_data <- read_nmr_folder("path/to/NMR/", cache = "nmr_cache.rda")
```

---

## Example: the 42 ppm mystery

The built-in `example_31P` dataset mimics three researchers working on
phosphine chemistry. The accumulated spectrum immediately reveals a shared
peak near 42 ppm in researchers CD and EF — invisible when checking spectra
individually:

```r
data(example_31P)

plot_all_density(example_31P, nucleus = "31P",
                 show_regions = TRUE, label_peaks = 5)

find_similar_peaks(example_31P, nucleus = "31P", shift = 42.1)
```

For <sup>31</sup>P, 42 ppm is characteristic of triphenylphosphine oxide
(OPPh<sub>3</sub>) — a common contaminant in phosphine chemistry. The
`find_similar_peaks()` output shows that CD first observed this peak in
February 2021 and EF encountered it again in January 2023, two years later.

---

## Function overview

| Function | Description |
|---|---|
| `read_nmr_folder()` | Read all JDX files from a folder recursively |
| `plot_nmr_map()` | Interactive stacked peak map coloured by researcher |
| `plot_all_density()` | Accumulated pseudo-spectrum across all spectra |
| `summarise_density()` | Statistical summary of peak clusters with frequency flags |
| `plot_summarise_density()` | Rarity scatter plot of peak clusters |
| `find_similar_peaks()` | Query a specific shift — returns all matching peaks with provenance |
| `plot_nmr_bulk()` | Generate overview plots for all nuclei and save to a folder |

---

## Current limitations

- MestReNova JCAMP-DX export only. If you have files from other software that
  do not work, please open an issue or send a file if possible.
- Reads picked peaks only — does not parse raw spectral data.
- Reference regions available for <sup>11</sup>B, <sup>31</sup>P, and
  <sup>13</sup>C only. These are preliminary — verify against your target
  compound class before interpreting region assignments.

---

## Contributing

Issues and pull requests welcome. Please open an issue before starting
significant work so we can discuss the approach first.

## Citation

If you use nmrSweeper in a publication, please cite it as:

```
Valentin Geiger (2026). nmrSweeper: NMR overview for synthetic chemistry groups.
R package version 0.2.0. https://github.com/VJGeiger/nmrSweeper
```
