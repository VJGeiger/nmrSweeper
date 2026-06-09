# Read a single MestReNova JDX file and extract picked peaks

Read a single MestReNova JDX file and extract picked peaks

## Usage

``` r
read_mestreanova_jdx(filepath)
```

## Arguments

- filepath:

  Path to a .jdx or .jcamp file exported by MestReNova

## Value

A data frame with columns: shift, height, width, nucleus, solvent, date,
filename, researcher. Returns NULL if no peak table is found or the file
cannot be parsed. The `date` column is of class `Date`, parsed from the
`##LONGDATE=` field if present, otherwise `NA`.
