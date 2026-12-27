# Getting started with the config package

## Overview

The `config` package makes it easy to manage environment specific
configuration values. For example, you might want to use distinct values
for development, testing, and production environments.

## Usage

Configurations are defined using a [YAML](https://yaml.org/) text file
and are read by default from a file named **config.yml** (or
**config.yaml**) in the current working directory or its nearest parent
directory. See [Configuration files](#configuration-files) for details.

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

The [`config::get()`](https://rstudio.github.io/config/reference/get.md)
function takes an optional `config` argument which determines which
configuration to read values from. If you don’t specify it, the active
configuration is used, as described in the next section.

## Configurations

You can specify which configuration is currently active by setting the
`R_CONFIG_ACTIVE` environment variable. If it isn’t set, the `default`
configuration is active. The `R_CONFIG_ACTIVE` variable is typically set
within a site-wide `Renviron` or `Rprofile` (see [R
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

If the configuration you ask for isn’t defined in the file,
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
uses the `default` configuration and gives a warning:

R

``` r

config::get("trials", config = "staging")
#> Warning: Unknown configuration 'staging', using 'default'.
#> config.yml defines: default, production.
#> [1] 5
```

## Configuration files

By default,
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
looks for a file named **config.yml** and then **config.yaml** in the
current working directory. If it finds neither, it looks for both in the
parent directory, and so on. The nearest file is used, so a
**config.yaml** in the working directory takes precedence over a
**config.yml** in a parent directory.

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

To change the file without changing your code, set the `R_CONFIG_FILE`
environment variable, for example in `.Renviron`. It’s used whenever you
don’t specify the `file` argument:

    R_CONFIG_FILE=/path/to/config.yml

## Overriding values locally

You may want to change some values on your own machine, e.g. to use a
local database, without editing the shared **config.yml**. You can do
this by keeping your own values in a second file and combining the two
with
[`config::merge()`](https://rstudio.github.io/config/reference/merge.md).

For example, if this is the shared file:

config.yml

``` yaml
default:
  trials: 5
  database:
    host: "db.example.com"
    port: 5432
```

then your own file only needs the values you want to change, in a
`default` section:

config.user.yml

``` yaml
default:
  database:
    host: "localhost"
```

Read the shared configuration, then merge your own values into it if the
file exists:

R

``` r

config <- config::get()
if (file.exists("config.user.yml")) {
  user <- config::get(file = "config.user.yml", config = "default")
  config <- config::merge(config, user)
}
```

Here `config$database$host` is `"localhost"`, while `trials` and
`database$port` keep their shared values.

Add **config.user.yml** to `.gitignore` so that you don’t commit it.
Because this is ordinary code in your project, it’s clear to others that
a local file can change the configuration.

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
