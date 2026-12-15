# nmrSweeper (development version)

## New arguments
- `silent` in `summarise_density()`, `plot_all_density()`, `plot_summarise_density()`,
  `plot_cooccurrence()`, `plot_cooccurrence_tiers()`, `read_nmr_folder()` and
  `plot_nmr_bulk()` (`find_similar_peaks()` already had it). It suppresses
  informational messages, not warnings. `options(nmrSweeper.silent = TRUE)`
  silences all functions.
- `total_spectra` in `summarise_density()`, `plot_cooccurrence()` and
  `plot_cooccurrence_tiers()`: number of spectra that frequencies are divided by.
  Use it when the data were filtered (ppm window, researchers) before the call
  but the frequencies should still refer to all spectra.

## Documentation
- Documented `tooltip_researchers`, `tooltip_files`, `log_size`, `ppm_step`,
  `exclude_ranges` and the missing legend of the interactive co-occurrence plots.
- `bw` default is the median (not the mean) of the reported peak widths.
- Clarified `trim` and `fill_regions`, the `cache` argument of
  `read_nmr_folder()` (changed files are not re-read), `nuclei` of
  `plot_nmr_bulk()`, and that `peak_experiments()` needs `full = TRUE`.
- Flag thresholds are inclusive: common is at least `thresh_common`, unique is
  at most `thresh_rare`. The console summary now says so.
- Corrected the arc colours in the help of `plot_cooccurrence()` (rare yellow,
  unique red).

## Bug fixes
- `plot_cooccurrence()` and `plot_cooccurrence_tiers()` no longer warn
  "Ignoring unknown aesthetics: text".
- The hover text of `plot_cooccurrence_tiers(interactive = TRUE)` showed a
  literal `\n` instead of a line break.
- The reference-region bands of `plot_all_density(interactive = TRUE)` no
  longer take part in hovering.
- Two outdated tests fixed (`nmr_reference_regions()` columns, `min_freq` in the
  `plot_summarise_density()` message test).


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
