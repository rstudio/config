test_that("a sequence of mappings replaces the inherited sequence (#24)", {
  yaml <- "
default:
  servers:
    - id: a
    - id: b
    - id: c
prod:
  servers:
    - id: d
    - id: e
"
  expect_identical(
    with_config(yaml, config::get("servers", config = "prod")),
    list(list(id = "d"), list(id = "e"))
  )
})

test_that("sequences and mappings replace each other (#24)", {
  yaml <- "
default:
  host:
    url: dev
  port:
    - id: a
prod:
  host:
    - url: prod
  port:
    id: b
"
  prod <- with_config(yaml, config::get(config = "prod"))
  expect_identical(prod$host, list(list(url = "prod")))
  expect_identical(prod$port, list(id = "b"))
})

test_that("an empty sequence replaces the inherited sequence (#24)", {
  yaml <- "
default:
  servers:
    - id: a
prod:
  servers: []
"
  expect_identical(
    with_config(yaml, config::get("servers", config = "prod")),
    list()
  )
})

test_that("nested mappings are still merged by name", {
  yaml <- "
default:
  db:
    host: dev
    port: 1
prod:
  db:
    host: prod
"
  expect_mapequal(
    with_config(yaml, config::get("db", config = "prod")),
    list(host = "prod", port = 1L)
  )
})

test_that("merge() replaces unnamed lists (#24)", {
  expect_identical(
    config::merge(
      list(x = list(list(key = 1), list(key = 2))),
      list(x = list(list(key = 3)))
    ),
    list(x = list(list(key = 3)))
  )
})
