# Merge two configurations. Always use as `config::merge()`.

Merge one configuration into another recursively. Named lists are merged
by name. Unnamed lists are replaced, not combined.

## Usage

``` r
merge(base_config, merge_config)
```

## Arguments

- base_config:

  Configuration to merge values into

- merge_config:

  Configuration to merge values from

## Value

Configuration which includes the values from `merge_config` merged into
`base_config`.

## Warning - Do not attach the package using library(config)

We strongly recommend you use
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
rather than attaching the package using
[`library(config)`](https://rstudio.github.io/config/).

In fact, we strongly recommend you never use
[`library(config)`](https://rstudio.github.io/config/).

The underlying reason is that the
[`get()`](https://rstudio.github.io/config/reference/get.md) and
`merge()` functions in `{config}` will mask these functions with the
same names in base R.

## See also

[`get()`](https://rstudio.github.io/config/reference/get.md)
