test_that("rewrite() replaces the literal for a matching alias", {
  path <- write_source("value <- 0.95 %aka% confidence")
  on.exit(unlink(path), add = TRUE)

  out <- rewrite(path, confidence = 0.99)

  env <- eval_source(out)
  expect_identical(env$value, 0.99)
})

test_that("rewrite() leaves the source file unchanged when override is FALSE", {
  path <- write_source("value <- 0.95 %aka% confidence")
  on.exit(unlink(path), add = TRUE)
  before <- readLines(path)

  rewrite(path, confidence = 0.99)

  expect_identical(readLines(path), before)
})

test_that("rewrite() overwrites the file when override is TRUE", {
  path <- write_source("value <- 0.95 %aka% confidence")
  on.exit(unlink(path), add = TRUE)

  rewrite(path, confidence = 0.99, override = TRUE)

  env <- eval_source(readLines(path))
  expect_identical(env$value, 0.99)
})

test_that("rewrite() skips a comment between the literal and the operator", {
  path <- write_source(c(
    "f <- function(x, y) y",
    "res <- f(1,  # first note",
    "         (60 + 2)# second note",
    "         %aka% max.iter)"
  ))
  on.exit(unlink(path), add = TRUE)

  out <- rewrite(path, max.iter = 100L)

  env <- eval_source(out)
  expect_identical(env$res, 100L)
  expect_true(any(grepl("second note", out)))
})

test_that("rewrite() skips a comment between the operator and the name", {
  path <- write_source(c(
    "v <- 1 %aka% # why not",
    "      name"
  ))
  on.exit(unlink(path), add = TRUE)

  out <- rewrite(path, name = 42L)

  env <- eval_source(out)
  expect_identical(env$v, 42L)
  expect_true(any(grepl("why not", out)))
})

test_that("rewrite() handles a literal spanning multiple lines", {
  path <- write_source(c(
    "p <- c(1,",
    "       2) %aka% pair"
  ))
  on.exit(unlink(path), add = TRUE)

  out <- rewrite(path, pair = c(3, 4))

  env <- eval_source(out)
  expect_identical(env$p, c(3, 4))
})

test_that("rewrite() accepts a replacement value that deparse splits across lines", {
  path <- write_source("v <- 1L %aka% big")
  on.exit(unlink(path), add = TRUE)

  value <- as.list(setNames(1:25, letters[1:25]))
  out <- rewrite(path, big = value)

  env <- eval_source(out)
  expect_identical(env$v, value)
})
