
test_that("configurations inherit from default", {
  conf <- config::get(config = "development")
  expect_identical(conf$color, "red")
  expect_identical(conf$shape, "triangle")
})

test_that("configurations can inherit from other configurations", {
  conf <- config::get(config = "test")
  expect_identical(conf$shape, "triangle")
})

test_that("configuration inheriting from itself is an error", {
  expect_error(config::get(config = "test", file = "config-inheritself.yml"),
               regexp = "inherits from itself")
})

test_that("configurations can inherit from multiple other configurations", {
  config <- config::get(config = "west", file = "config-multiple.yml")
  expect_identical(config$shape, "hexagon")
  expect_identical(config$log, TRUE)
})

test_that("inheritance can be an expression", {
  expect_equal(
    config::get("letter", file = "config-inherits-expr.yml"),
    "a"
  )
  withr::with_envvar(c(CONFIG = "b"), {
    expect_equal(
      config::get("letter", config = "b", file = "config-inherits-expr.yml"),
      "b"
    )
  })
  withr::with_envvar(c(CONFIG = "b"), {
    expect_equal(
      config::get("letter", config = "shinyapps", file = "config-inherits-expr.yml"),
      "b"
    )
  })
  withr::with_envvar(c(CONFIG = "b"), {
    expect_equal(
      config::get("letter", config = "noinherit", file = "config-inherits-expr.yml"),
      "c"
    )
  })

  yml_file <- "config-inherits-expr.yml"
  expect_identical(
    config::get(file = "config-inherits-expr.yml"),
    structure(
      list(
        letter = "a"
      ),
      config = "default",
      class = c("config", "list"),
      file = normalizePath(yml_file)
    )
  )
  withr::with_envvar(c(CONFIG = "b"), {
    expect_identical(
    config::get(file = "config-inherits-expr.yml"),
    structure(
      list(
        letter = "a"
      ),
      config = "default",
      class = c("config", "list"),
      file = normalizePath(yml_file)
    )
  )
  })
})

test_that("unknown configuration warns and uses the default (#59)", {
  expect_snapshot(value <- config::get("color", config = "developmnt"))
  expect_identical(value, "red")
})

test_that("unknown R_CONFIG_ACTIVE warns (#59)", {
  withr::local_envvar(R_CONFIG_ACTIVE = "PRODUCTION")
  expect_warning(config::get("color"), "Unknown configuration 'PRODUCTION'")
})

test_that("inheriting from an unknown configuration warns (#59)", {
  yaml <- "
default:
  a: 1
prod:
  inherits: tset
  b: 2
"
  expect_warning(
    b <- with_config(yaml, config::get("b", config = "prod")),
    "Configuration 'prod' inherits from unknown configuration 'tset'"
  )
  expect_identical(b, 2L)
})

test_that("a configuration that exists but is empty does not warn (#59)", {
  yaml <- "
default:
  a: 1
prod:
"
  expect_no_warning(
    a <- with_config(yaml, config::get("a", config = "prod"))
  )
  expect_identical(a, 1L)
})
