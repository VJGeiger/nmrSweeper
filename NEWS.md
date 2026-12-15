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

## Behaviour changes
- **Renamed** `read_mestreanova_jdx()` to `read_proc_file()` (file `R/read_proc_file.R`). The old name is gone, there is no alias.
- A spectrum is now identified by researcher + file name everywhere.
  `summarise_density()` used to count file names only, so equal file names of
  different researchers were one spectrum there and two in the co-occurrence plots.
- `read_nmr_folder(cache =)` stores size and modification time of each file and
  re-reads files that changed. Caches written by earlier versions are rebuilt once.
- The shift sanity check no longer uses a fixed [-300, 300] ppm window. The
  expected range of a nucleus is that of its reference regions (`nmr_regions`)
  widened by `shift_tol` (default 5% of the range). Nuclei without reference
  regions are not checked.

## Internal
- The flag rule (common / rare / unique) is written once (`.flag_freq()`).
- One Gaussian pseudo-spectrum function and one grid helper instead of three
  copies; `plot_nmr_map(highlight = TRUE)` now uses the same grid size as the
  other plots. Removed `<<-` from `plot_cooccurrence()`.
- `DESCRIPTION` text updated; `stats`, `utils` and `grid` added to Imports;
  `.Rbuildignore` fixed (trailing comments made the patterns not match);
  committed LibreOffice lock file removed.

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
