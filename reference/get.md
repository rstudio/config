# Read configuration values. Always use as `config::get()`.

Read from the currently active configuration, retrieving either a single
named value or all values as a list.

## Usage

``` r
get(
  value = NULL,
  config = Sys.getenv("R_CONFIG_ACTIVE", "default"),
  file = Sys.getenv("R_CONFIG_FILE", "config.yml"),
  use_parent = TRUE
)
```

## Arguments

- value:

  Name of value (`NULL` to read all values). If you request a single
  value, R expressions in other values aren't evaluated.

- config:

  Name of configuration to read from. Defaults to the value of the
  `R_CONFIG_ACTIVE` environment variable ("default" if the variable does
  not exist). If the configuration isn't defined in the file, the
  default configuration is used, with a warning.

- file:

  Configuration file to read from. Defaults to the value of the
  `R_CONFIG_FILE` environment variable. If that isn't set, each
  directory is checked for `"config.yml"` and then `"config.yaml"`,
  starting with the working directory, and the nearest file is used. If
  you specify a file and it isn't found, parent directories are searched
  for a file of the same name.

- use_parent:

  `TRUE` to scan parent directories for configuration files if the
  specified config file isn't found.

## Value

The requested configuration value (or all values as a list of `NULL` is
passed for `value`).

A list, or vector, corresponding to the contents of the config file.

## Details

For additional details see <https://rstudio.github.io/config/>.

## Warning - Do not attach the package using library(config)

We strongly recommend you use `config::get()` rather than attaching the
package using [`library(config)`](https://rstudio.github.io/config/).

In fact, we strongly recommend you never use
[`library(config)`](https://rstudio.github.io/config/).

The underlying reason is that the `get()` and
[`merge()`](https://rstudio.github.io/config/reference/merge.md)
functions in `{config}` will mask these functions with the same names in
base R.

## See also

[`is_active()`](https://rstudio.github.io/config/reference/is_active.md),
[`merge()`](https://rstudio.github.io/config/reference/merge.md)

## Examples

``` r

yaml <- "
default:
  trials: 5
  dataset: 'data-sampled.csv'

production:
  trials: 30
  dataset: 'data.csv'
"

get <- base::get



with_config(yaml, config::get())
#> $trials
#> [1] 5
#> 
#> $dataset
#> [1] "data-sampled.csv"
#> 
with_config(yaml, config::get("trials"))
#> [1] 5
```
