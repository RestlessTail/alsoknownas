#' Check Alias Expressions in a Source File
#'
#' Check whether `\%aka\%` expressions in an R source file follow the
#' conventions of the `alsoknownas` package.
#'
#' The check verifies that the right-hand side of each `\%aka\%` expression
#' is a name, that the default expression can be evaluated in
#' `baseenv()`, and that expressions sharing the same alias name have
#' identical default expressions.
#'
#' @param file A character string specifying the path to an R source file.
#'
#' @returns
#' `TRUE` if all `\%aka\%` expressions pass the checks; otherwise, `FALSE`.
#' Diagnostic messages are emitted for detected problems.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' check_aka("R/constants.R")
#' }
check_aka <- function (file) {
  ast <- parse(file, keep.source = FALSE)
  alias.list <- new.env(parent = emptyenv())

  check_ast <- function(node) {
    is.aka <- is.call(node) && identical(node[[1L]], as.name("%aka%"))

    if (is.aka) {
      if (length(node) != 3L) {
        message("%aka%: expected exactly two arguments.")
        return(FALSE)
      }

      value <- node[[2L]]
      name <- node[[3L]]

      if (!is.name(name)) {
        message("%aka%: rhs must be a name.")
        return(FALSE)
      }
      name.char <- as.character(name)

      is.constexpr <- tryCatch({
        eval(value, envir = baseenv())
        TRUE
      }, error = function(e) FALSE)
      if (!is.constexpr) {
        message("%aka%: default expression for `", name.char,
                "` cannot be evaluated in baseenv().")
        return(FALSE)
      }

      if (exists(name.char, alias.list, inherits = FALSE)) {
        if (!identical(value, alias.list[[name.char]])) {
          message("%aka%: inconsistent default expressions for `",
                  name.char, "`.")
          return(FALSE)
        }
      } else {
        alias.list[[name.char]] <- value
      }
    }

    if (!is.recursive(node)) {
      return(TRUE)
    }

    children <- as.list(node)
    for (i in seq_along(children)) {
      if (identical(children[[i]], quote(expr = ))) {
        next
      }
      if (!check_ast(children[[i]])) {
        return(FALSE)
      }
    }

    return(TRUE)
  }

  return(check_ast(ast))
}
