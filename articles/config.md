# Getting started with the config package

## Overview

The `config` package makes it easy to manage environment specific
configuration values. For example, you might want to use distinct values
for development, testing, and production environments.

## Usage

Configurations are defined using a [YAML](https://yaml.org/about.html)
text file and are read by default from a file named **config.yml** in
the current working directory (or parent directories if no config file
is found in the initially specified directory).

Configuration files include default values as well as values for
arbitrary other named configurations, for example:

config.yml

``` yaml
default:
  trials: 5
  dataset: "data-sampled.csv"
  
production:
  trials: 30
  dataset: "data.csv"
```

To read configuration values you call the
[`config::get`](https://rstudio.github.io/config/reference/get.md)
function, which returns a list containing all of the values for the
currently active configuration:

R

``` r

config <- config::get()
config$trials
```

    ## [1] 5

``` r

config$dataset
```

    ## [1] "data-sampled.csv"

You can also read a single value from the configuration as follows:

R

``` r

config::get("trials")
```

    ## [1] 5

``` r

config::get("dataset")
```

    ## [1] "data-sampled.csv"

The `get` function takes an optional `config` argument which determines
which configuration to read values from (the “default” configuration is
used if none is specified).

## Configurations

You can specify which configuration is currently active by setting the
`R_CONFIG_ACTIVE` environment variable. The `R_CONFIG_ACTIVE` variable
is typically set within a site-wide `Renviron` or `Rprofile` (see [R
Startup](https://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html)
for details on these files).

R

``` r

# set the active configuration globally via Renviron.site or Rprofile.site
Sys.setenv(R_CONFIG_ACTIVE = "production")

# read configuration value (will return 30 from the "production" config)
config::get("trials")
```

    ## [1] 30

You can check whether a particular configuration is active using the
[`config::is_active`](https://rstudio.github.io/config/reference/is_active.md)
function:

R

``` r

config::is_active("production")
```

    ## [1] TRUE

R

``` r

Sys.setenv(R_CONFIG_ACTIVE = "default")
```

## Configuration Files

By default configuration data is read from a file named **config.yml**
within the current working directory (or parent directories if no config
file is found in the initially specified directory).

You can use the `file` argument of
[`config::get`](https://rstudio.github.io/config/reference/get.md) to
read from an alternate location. For example:

R

``` r

config <- config::get(file = "conf/config.yml")
```

If you don’t want to ever scan parent directories for configuration
files then you can specify `use_parent = FALSE`:

R

``` r

config <- config::get(file = "conf/config.yml", use_parent = FALSE)
```

## Do not attach the package using `library(config)`

We strongly recommend you use
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
rather than attaching the package using
[`library(config)`](https://rstudio.github.io/config/).

In fact, we strongly recommend you never use
[`library(config)`](https://rstudio.github.io/config/).

The underlying reason is that the
[`get()`](https://rstudio.github.io/config/reference/get.md) and
[`merge()`](https://rstudio.github.io/config/reference/merge.md)
functions in [config](https://rstudio.github.io/config/) will mask these
functions with the same names in base R.
