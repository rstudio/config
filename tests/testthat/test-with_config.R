test_that("with_config leaves env vars intact", {
  yaml <- '
  default:
    key: value
    eval_1: !expr Sys.getenv("extra_1")
    eval_2: !expr Sys.getenv("extra_2")
  prod:
    key: prod_value
  '
  old_envs <- Sys.getenv()
  expect_equal(old_envs, Sys.getenv())

  expect_equal(
    with_config(yaml, config::get("key")),
    "value"
  )

  # test different specifications of .active_config
  expect_equal(
    with_config(yaml, config::get("key"), .active_config = "default"),
    "value"
  )

  expect_equal(
    with_config(yaml, config::get("key"), .active_config = "prod"),
    "prod_value"
  )

  expect_equal(
    with_config(
      yaml,
      config::get("eval_1"),
      .extra_env_vars = c(extra_1 = "extra_value")
    ),
    "extra_value"
  )

  expect_equal(
    with_config(
      yaml,
      config::get("eval_2"),
      .extra_env_vars = c(
        c(extra_1 = "extra_value"),
        c(extra_2 = "extra_value_2")
      )
    ),
    "extra_value_2"
  )

  expect_equal(old_envs, Sys.getenv())

  config::get("color", config = "assigned") |>
    expect_identical("black")
})

test_that("with_config() handles R object", {
  yaml_object <- list(
    default = list(
      key = "value"
    ),
    prod = list(
      key = "prod_value"
    )
  )

  expect_equal(
    with_config(yaml_object, config::get("key")),
    "value"
  )

  expect_equal(
    with_config(yaml_object, config::get("key"), .active_config = "prod"),
    "prod_value"
  )
})

test_that("with_config() accepts a path to a config file", {
  path <- withr::local_tempfile(
    fileext = ".yml",
    lines = c("default:", "  key: from_file")
  )

  expect_equal(with_config(path, config::get("key")), "from_file")
  expect_true(file.exists(path))
})

test_that("with_config() restores environment variables that were already set", {
  withr::local_envvar(
    R_CONFIG_ACTIVE = "original",
    R_CONFIG_FILE = "original.yml",
    CONFIG_TEST_SET = "original",
    CONFIG_TEST_UNSET = NA
  )
  vars <- c(
    "R_CONFIG_ACTIVE", "R_CONFIG_FILE", "CONFIG_TEST_SET", "CONFIG_TEST_UNSET"
  )
  before <- Sys.getenv(vars, unset = NA)
  yaml <- "default:\n  key: value"
  extra <- c(CONFIG_TEST_SET = "temporary", CONFIG_TEST_UNSET = "temporary")

  during <- with_config(yaml, Sys.getenv(vars), .extra_env_vars = extra)
  expect_equal(during[["R_CONFIG_ACTIVE"]], "default")
  expect_equal(during[["CONFIG_TEST_SET"]], "temporary")
  expect_equal(during[["CONFIG_TEST_UNSET"]], "temporary")
  expect_identical(Sys.getenv(vars, unset = NA), before)

  # also restored if the code fails
  expect_error(with_config(yaml, stop("oops"), .extra_env_vars = extra), "oops")
  expect_identical(Sys.getenv(vars, unset = NA), before)
})
