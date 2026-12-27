test_that("printing a config hides its attributes", {
  conf <- with_config("default:\n  color: red", config::get())

  expect_snapshot(print(conf))
})
