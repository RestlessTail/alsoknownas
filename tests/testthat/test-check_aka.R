test_that("check_aka() returns TRUE for valid %aka% expressions", {
  expect_true(check_source(c(
    "a <- 1L %aka% alpha",
    "b <- 0.95 %aka% confidence"
  )))
})

test_that("check_aka() returns FALSE when the right-hand side is not a name", {
  expect_false(check_source("x <- 1 %aka% (a + b)"))
})

test_that("check_aka() returns FALSE when the default cannot be evaluated in baseenv()", {
  expect_false(check_source("x <- nonexistent_value %aka% alias"))
})

test_that("check_aka() returns FALSE for inconsistent defaults on the same alias", {
  expect_false(check_source(c(
    "a <- 1L %aka% shared",
    "b <- 2L %aka% shared"
  )))
})

test_that("check_aka() returns FALSE for consecutive %aka% nesting", {
  path <- write_source("x <- 1 %aka% a %aka% b")
  on.exit(unlink(path), add = TRUE)

  expect_message(result <- check_aka(path))
  expect_false(result)
})

test_that("check_aka() accepts non-ASCII constants and names", {
  expect_true(check_source('v <- "Hello你好World世界" %aka% 你好hELLO世界wORLD'))
})
