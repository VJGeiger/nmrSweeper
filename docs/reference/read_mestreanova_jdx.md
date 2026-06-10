# Read a single MestReNova JDX file and extract picked peaks

Reads a single JCAMP-DX file as exported by MestReNova and extracts the
picked peak table. Nucleus, solvent, and acquisition date are parsed
automatically from the file header.

## Usage

``` r
read_mestreanova_jdx(filepath)
```

## Arguments

- filepath:

  Character string. Path to a `.jdx`, `.jcamp`, or `.dx` file exported
  by MestReNova.

## Value

A data frame with columns `shift`, `height`, `width`, `nucleus`,
`solvent`, `date`, `filename`, `researcher`. Returns `NULL` if no peak
table is found or the file cannot be parsed. The `date` column is of
class `Date`, parsed from the `##LONGDATE=` field if present, otherwise
`NA`.

## See also

[`read_nmr_folder`](https://vjgeiger.github.io/nmrSweeper/reference/read_nmr_folder.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# read a single JDX file
df <- read_mestreanova_jdx("path/to/AB001.1.fid.jdx")
head(df)
} # }

# using the built-in example data
f <- system.file("example_data", "AB", "AB001.1.fid.jdx",
                 package = "nmrSweeper")
if (nzchar(f)) read_mestreanova_jdx(f)
#>     shift    height  width nucleus solvent       date        filename
#> 1 28.5012 512000.12 0.2341     11B   CDCl3 2025-03-10 AB001.1.fid.jdx
#> 2  6.2198  98000.44 0.1102     11B   CDCl3 2025-03-10 AB001.1.fid.jdx
#>   researcher
#> 1         AB
#> 2         AB
```
