# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

`config` is a small CRAN package that reads environment-specific values from a `config.yml` file. Its only hard dependency is `yaml`. Dozens of CRAN packages depend on it, so treat any change to what `config::get()` returns as potentially breaking.

## Commands

```r
devtools::test()                          # all tests
devtools::test(filter = "^merge$")        # one file: tests/testthat/test-merge.R
devtools::test_active_file(               # one test
  "tests/testthat/test-merge.R",
  desc = "nested mappings are still merged by name"
)
devtools::document()                      # after changing roxygen comments
devtools::check()                         # full R CMD check
devtools::build_readme()                  # README.md is generated from README.Rmd
pkgdown::check_pkgdown()                  # new exports must be listed in _pkgdown.yml
```

On Windows, `devtools::check()` may print `Unknown command "TMPDIR=..."` from Quarto. This comes from `sessioninfo`, not this package, and is harmless.

## Never attach the package

`config` exports `get()` and `merge()`, which mask base R. Always call `config::get()` and `config::merge()` in tests, examples and documentation, and never use `library(config)`. Inside the package, a bare `get()` or `merge()` is the package's own function, so use `base::get()` when you need the base version.

## How `config::get()` works

The order of these steps in `R/get.R` matters:

1. **Find the file.** Uses the `file` argument or `R_CONFIG_FILE`, then searches parent directories if `use_parent = TRUE`.
2. **Parse without evaluating.** `!expr` values are parsed into R expressions, not run. `simplify_numeric()` then turns sequences that mix integers and decimals into numeric vectors, because `yaml` returns those as lists.
3. **Resolve inheritance.** `do_get()` follows `inherits:` recursively and detects cycles. `inherits:` can itself be an expression. The result is then merged over `default`, which must exist.
4. **Evaluate expressions.** This happens after merging, so expressions in unused configurations never run. Expressions can only refer to top-level values that are neither lists nor expressions themselves. If a single `value` is requested by name, only the expressions in that top-level value are evaluated.

Merging is done by `merge_lists()` in `R/merge.R`, which `config::merge()` also uses. Named lists are merged by name. Everything else, including unnamed lists (YAML sequences), is replaced. Overridden values move to the end of the list, so don't rely on element order.

### Unknown configurations warn, and must not become an error

Asking for a configuration that isn't in the file gives a warning and returns `default`. Posit Connect sets `R_CONFIG_ACTIVE` to `rsconnect` for every app, including those with no `rsconnect` section, so an error would break deployed apps.

## Tests

- `tests/testthat/config.yml` is the shared fixture, found through the working directory. Adding a configuration to it changes the `inherit.md` snapshot, which lists the configuration names.
- For anything new, prefer an inline YAML string with `with_config()`.

## Documentation

`README.Rmd` and the vignettes share fragments in `man/fragments/`. `knitr_with_config_hooks.Rmd` defines a `yaml` chunk engine and a `with_config` chunk option: a `yaml` chunk with `output.var="config_yaml"` stores its text, and an R chunk with `with_config=TRUE, config_yml="config_yaml"` runs against it. These hooks call internal functions from `R/with_config.R` using `config:::`, so renaming those functions breaks the README and vignettes.
