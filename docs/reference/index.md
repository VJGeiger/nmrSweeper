# Package index

## Reading data

Functions for reading MestReNova JCAMP-DX files

- [`read_nmr_folder()`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md)
  : Read all JDX/JCAMP files from a folder recursively
- [`read_mestreanova_jdx()`](https://vjgeiger.github.io/nmrSweeper/reference/read_mestreanova_jdx.md)
  : Read a single MestReNova JDX file and extract picked peaks

## Visualisation

Interactive and static NMR plots

- [`plot_nmr_map()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_nmr_map.md)
  : Plot stacked NMR peaks coloured by researcher
- [`plot_all_density()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_all_density.md)
  : Plot an accumulated pseudo-spectrum across all spectra
- [`plot_nmr_bulk()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_nmr_bulk.md)
  : Generate overview plots for all nuclei in a given high-level folder

## Analysis

Peak clustering, summarisation and querying

- [`summarise_density()`](https://vjgeiger.github.io/nmrSweeper/reference/summarise_density.md)
  : Summarise recurring and unusual peaks across all spectra
- [`plot_summarise_density()`](https://vjgeiger.github.io/nmrSweeper/reference/plot_summarise_density.md)
  : Plot a scatter plot of peak clusters by chemical shift and frequency
- [`find_similar_peaks()`](https://vjgeiger.github.io/nmrSweeper/reference/find_similar_peaks.md)
  : Find peaks across all spectra near a given chemical shift and
  tolerance

## Reference regions

Chemical shift reference data and annotations

- [`nmr_reference_regions()`](https://vjgeiger.github.io/nmrSweeper/reference/nmr_reference_regions.md)
  : Get reference shift regions for a nucleus
- [`add_reference_regions()`](https://vjgeiger.github.io/nmrSweeper/reference/add_reference_regions.md)
  : Add reference region annotations to a ggplot NMR spectrum
- [`nmr_regions`](https://vjgeiger.github.io/nmrSweeper/reference/nmr_regions.md)
  : NMR chemical shift reference regions

## Example data

Built-in datasets for testing and demonstration

- [`example_31P`](https://vjgeiger.github.io/nmrSweeper/reference/example_31P.md)
  :

  Synthetic ³¹P NMR example dataset
