
test_that("config file is discovered in parent directory", {
  expect_identical(config::get("color", file = "parent/child/config.yml"),
                   "red")
})

test_that("use_parent prevents scanning of parent directories", {
  expect_error(config::get("color",
                           file = "parent/child/config.yml",
                           use_parent = FALSE),
               regexp = "not found in current working")

})

test_that("search for config file properly terminates", {
  expect_error(config::get("color", file = "parent/child/notexists.yml"),
               regexp = "not found in current working")
})

test_that("search for config file works without directory", {
  withr::local_dir("parent")
  expect_identical(config::get("color", file = "config-multiple.yml"),
                   "red")
})

test_that("config.yaml is discovered in parent directories by default (#51)", {
  root <- withr::local_tempdir()
  sub <- file.path(root, "a", "b")
  dir.create(sub, recursive = TRUE)
  withr::local_envvar(R_CONFIG_FILE = NA)

  writeLines(c("default:", "  source: root-yml"), file.path(root, "config.yml"))
  writeLines(c("default:", "  source: a-yaml"), file.path(root, "a", "config.yaml"))

  withr::local_dir(sub)
  expect_identical(config::get("source"), "a-yaml")
  expect_error(
    config::get("source", use_parent = FALSE),
    regexp = "config\\.yml or config\\.yaml not found in current working directory$"
  )
})
