test_that("expressions can use previously assigned parameters", {
  config::get("color", config = "assigned") |>
    expect_identical("black")

  config::get("color_shape", config = "assigned") |>
    expect_identical("black dotted")

  config::get("nested", config = "assigned")$nested_color_shape |>
    expect_equal("black dotted")
})

test_that("expressions can use previously assigned parameters", {
  config::get(config = "assigned_error") |>
    expect_error(".*Attempt to assign nested list value from expression..*")

  # the broken expressions don't affect other values
  config::get("color", config = "assigned_error") |>
    expect_identical("black")

  config::get("new_nested_not_found", config = "assigned_error") |>
    expect_error(".*Attempt to assign nested list value from expression..*")
})

test_that("requesting a value only evaluates that value (#57)", {
  yaml <- '
default:
  plain: 1
  prefix: a
  fine: !expr paste0(prefix, "b")
  broken: !expr stop("should not be evaluated")
  nested:
    broken: !expr stop("should not be evaluated")
'
  expect_identical(with_config(yaml, config::get("plain")), 1L)
  expect_identical(with_config(yaml, config::get("fine")), "ab")
  expect_null(with_config(yaml, config::get("missing")))

  expect_error(with_config(yaml, config::get("broken")), "should not be evaluated")
  expect_error(with_config(yaml, config::get("nested")), "should not be evaluated")
  expect_error(with_config(yaml, config::get()), "should not be evaluated")
})

test_that("nested values can be requested by path (#57)", {
  yaml <- '
default:
  name: x
  db:
    host: !expr paste0(name, "-host")
'
  expect_identical(with_config(yaml, config::get(c("db", "host"))), "x-host")
})

test_that("expressions are evaluated when a value is requested by position (#57)", {
  yaml <- "default:\n  x: !expr 1 + 1"
  expect_identical(with_config(yaml, config::get(1)), 2)
})
