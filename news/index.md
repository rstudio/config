# Changelog

## config 0.3.2.9000 (development version)

New features:

- Allow expressions in the `inherits:` line of the yaml file
  ([\#38](https://github.com/rstudio/config/issues/38))

- [`config::get()`](https://rstudio.github.io/config/reference/get.md)
  now finds `config.yaml` as well as `config.yml` by default. Each
  directory is checked for `config.yml` and then `config.yaml` before
  moving to its parent, so a `config.yaml` is now used in preference to
  a `config.yml` further up ([@M-Colley](https://github.com/M-Colley),
  [\#51](https://github.com/rstudio/config/issues/51)).

- `config::get("value")` now only evaluates the R expressions in the
  requested value. An expression that fails elsewhere in the
  configuration no longer causes an error unless you request that value
  or the whole configuration
  ([\#57](https://github.com/rstudio/config/issues/57)).

Bug fixes:

- Fixes bug introduced in v0.3.2 where the result of
  [`config::get()`](https://rstudio.github.io/config/reference/get.md)
  doesn’t have the correct class, resulting in problems converting to
  JSON ([\#49](https://github.com/rstudio/config/issues/49))

- [`config::get()`](https://rstudio.github.io/config/reference/get.md)
  now warns if the requested configuration, or one named in `inherits:`,
  isn’t defined in the file. Previously it silently used the default
  configuration ([\#59](https://github.com/rstudio/config/issues/59)).

- [`config::get()`](https://rstudio.github.io/config/reference/get.md)
  now returns a sequence that mixes integers and decimals, e.g.
  `[-25, -11.5]`, as a numeric vector rather than a list
  ([\#55](https://github.com/rstudio/config/issues/55)).

- [`config::get()`](https://rstudio.github.io/config/reference/get.md)
  and
  [`config::merge()`](https://rstudio.github.io/config/reference/merge.md)
  now replace unnamed lists, e.g. a YAML sequence of mappings, instead
  of ignoring the new values
  ([@vpanfilov](https://github.com/vpanfilov),
  [\#24](https://github.com/rstudio/config/issues/24)).

Other:

- New package logo

## config 0.3.2

CRAN release: 2023-08-30

New features:

- Better handling of R expressions in the `config.yml`. In particular,
  you can now refer to other configuration values in the R expression.

- Check if package is attached and throw message to use `config::ge()`
  instead.

- New function
  [`with_config()`](https://rstudio.github.io/config/reference/with_config.md)
  that might be useful for testing and in vignettes.

- Allow using a string for `.active_config` in
  [`with_config()`](https://rstudio.github.io/config/reference/with_config.md)

Documentation:

- New vignettes, in particular using `config` with Posit Connect.
- Better documentation to not attach the package and use
  [`config::get()`](https://rstudio.github.io/config/reference/get.md)
  instead.

## config 0.3.1 (2020-12-15)

CRAN release: 2020-12-17

- Bug fix: evaluate expressions only for the active config (not all
  configs). In previous versions of `config`, all expressions in the
  `yml` file were evaluated, regardless whether these expressions were
  used in the active config. In this version, the appropriate config is
  selected, and only then are the expressions evaluated. Fixes
  [\#20](https://github.com/rstudio/config/issues/20)

## config 0.3.0 (2018-03-27)

- Improved handling of expressions

- Bug fixes

## config 0.2.0 (2016-08-02)

- Add `merge` function to merge one configuration into another.

## config 0.1.0 (2016-06-08)

CRAN release: 2016-06-08

Initial release to CRAN
