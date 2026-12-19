# Helpers for tests that operate on R source files.

# Write lines to a temporary .R file and return its path.
write_source <- function(lines) {
  path <- tempfile(fileext = ".R")
  writeLines(lines, path)
  path
}

# Run check_aka() on a temporary .R file, then remove it.
check_source <- function(lines) {
  path <- write_source(lines)
  on.exit(unlink(path), add = TRUE)
  suppressMessages(check_aka(path))
}

# Evaluate code in an environment where the package's exports are available.
eval_source <- function(lines) {
  env <- new.env(parent = asNamespace("alsoknownas"))
  eval(parse(text = lines), envir = env)
  env
}
