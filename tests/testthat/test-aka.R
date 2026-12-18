test_that("%aka% returns the left-hand side value", {
  expect_identical(100L %aka% max_size, 100L)
  expect_identical(0.95 %aka% confidence, 0.95)
  expect_identical("high" %aka% level, "high")
})

test_that("%aka% does not evaluate the right-hand side", {
  expect_identical(42L %aka% stop("rhs should not be evaluated"), 42L)
  expect_identical("value" %aka% undefined_alias, "value")
})
