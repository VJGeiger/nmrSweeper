# nmrSweeper 0.2.0

## New functions
- `summarise_density()` - statistical summary of peak clusters with frequency 
  flags (common, rare, unique)
- `plot_summarise_density()` - rarity scatter plot of peak clusters with 
  reciprocal frequency scoring and optional log scale
- `find_similar_peaks()` - nearest-neighbour search returning all peaks within 
  a tolerance window of a query shift, sorted by distance
- `plot_nmr_bulk()` - generate map and density plots for all nuclei of a high-level
folder and save to a output folder in one call.

## New features in existing functions
- `read_nmr_folder()` - added `cache` parameter for incremental parsing of 
  large folder structures
- `read_mestreanova_jdx()` - now extracts acquisition date from `##LONGDATE=` 
  field. Output data frame gains a `date` column of class `Date`.
- `plot_nmr_map()` - renamed from `plot_nmr()`. Added `interactive` parameter 
  (default TRUE) and `show_legend` parameter
- `plot_all_density()` - added `interactive`, `vary_linewidth`, `vline`, 
  `baseline`, `colour`, and `exclude_ranges` parameters. Binning now uses 
  hierarchical clustering (`hclust`) for order-independent results. 

## Internal changes
- Shared helpers extracted to `zzz.R`: `.subset_nucleus()`, 
  `.exclude_ranges()`, `.bin_peaks()`, `.select_sigma()`.
- All `globalVariables()` declarations consolidated in `globals.R`.
- Input validation added consistently across all functions.

## Bug fixes
- Fixed `geom_line()` grouping issue in `plot_all_density()` caused by `text` 
  aesthetic creating implicit groups.
- Fixed `Date` column type coercion after `rbind` in `read_nmr_folder()`.
- Fixed cache filepath tracking using `normalizePath()` for reliable 
  cross-platform comparison.


# nmrSweeper 0.1.0

- Initial release.
- `read_mestreanova_jdx()` and `read_nmr_folder()` for parsing MestReNova JCAMP-DX exports.
- `plot_nmr()` for interactive stacked peak plots coloured by researcher.
- `plot_all_density()` for accumulated pseudo-spectrum across all spectra with optional reference region annotations.
- `nmr_regions` dataset with reference chemical shift windows for 11B, 31P, and 13C.
