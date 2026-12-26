test_that("configuration file can be loaded", {
  config::get() |>
    expect_type("list")
})

test_that("default configuration can be read", {
  color <- config::get("color")
  expect_identical(color, "red")
  shape <- config::get("shape")
  expect_identical(shape, "square")
})

test_that("configuration can be accessed as a list", {
  conf <- config::get()
  expect_identical(conf$color, "red")
  expect_identical(conf$shape, "square")
})

test_that("configurations override default", {
  conf <- config::get(config = "production")
  expect_identical(conf$color, "green")
  expect_identical(conf$shape, "circle")
})

test_that("configuration can be read from alternate file", {
  expect_identical(config::get("color", file = "config/conf.yml"), "red")
})

test_that("active configuration can be changed via an environment variable", {
  # restore previous state of environment after test
  previous_config <- Sys.getenv("R_CONFIG_ACTIVE", unset = NA)
  on.exit(
    {
      if (!is.na(previous_config)) {
        Sys.setenv(R_CONFIG_ACTIVE = previous_config)
      } else {
        Sys.unsetenv("R_CONFIG_ACTIVE")
      }
    },
    add = TRUE
  )

  Sys.setenv(R_CONFIG_ACTIVE = "production")
  expect_identical(config::get("shape"), "circle")
})

test_that("R code is executed when reading configurations", {
  expect_identical(config::get("color", config = "dynamic"), "orange")
  #expect_error(config::get("color", config = "error"))
})

test_that("expressions are evaluated recursively", {
  expect_identical(
    config::get("nested", config = "dynamic"),
    list(shape = "circle", taste = "sweet")
  )
})

test_that("sequences mixing integers and decimals are numeric vectors (#55)", {
  yaml <- "
default:
  limits: [-25, -11.5]
  nested:
    limits: [1, 2.5]
  records:
    - range: [0, 0.5]
"
  config <- with_config(yaml, config::get())
  expect_identical(config$limits, c(-25, -11.5))
  expect_identical(config$nested$limits, c(1, 2.5))
  expect_identical(config$records[[1]]$range, c(0, 0.5))
})

test_that("other sequences keep their type (#55)", {
  yaml <- "
default:
  integers: [1, 2]
  mixed: [1, x]
  mapping: {a: 1, b: 2.5}
"
  config <- with_config(yaml, config::get())
  expect_identical(config$integers, 1:2)
  expect_identical(config$mixed, list(1L, "x"))
  expect_identical(config$mapping, list(a = 1L, b = 2.5))
})

test_that("config.yaml is discovered by default (#51)", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  withr::local_envvar(R_CONFIG_FILE = NA)

  writeLines(c("default:", "  source: yaml"), "config.yaml")
  expect_identical(config::get("source"), "yaml")

  writeLines(c("default:", "  source: yml"), "config.yml")
  expect_identical(config::get("source"), "yml")
})

test_that("explicit file argument does not substitute .yaml for .yml (#51)", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  withr::local_envvar(R_CONFIG_FILE = NA)

  writeLines(c("default:", "  source: yaml"), "config.yaml")
  expect_error(
    config::get("source", file = "config.yml", use_parent = FALSE),
    regexp = "not found in current working"
  )
})

test_that("R_CONFIG_FILE takes priority over the default files (#51)", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)

  writeLines(c("default:", "  source: yaml"), "config.yaml")
  writeLines(c("default:", "  source: custom"), "custom.yml")

  withr::local_envvar(R_CONFIG_FILE = "custom.yml")
  expect_identical(config::get("source"), "custom")

  # no fallback to config.yaml if the named file is missing
  withr::local_envvar(R_CONFIG_FILE = "config.yml")
  expect_error(config::get("source"), regexp = "not found in current working")
})
