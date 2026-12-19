#' Associate a Constant Expression with a Symbolic Name
#'
#' Associate a default constant expression with a symbolic name using
#' `\%aka\%`.
#'
#' The operator evaluates and returns the expression on the left-hand
#' side. The name on the right-hand side is not evaluated. It serves
#' as an identifier for source-code rewriting by [rewrite_aka()].
#'
#' Whether the expression and name follow the package conventions can
#' be checked with [check_aka()].
#'
#' @param literal A default constant expression.
#' @param name A symbolic name identifying the expression.
#'
#' @returns The evaluated value of `literal`.
#'
#' @export
#'
#' @examples
#' max_size <- 100L %aka% max_size
#' max_size
`%aka%` <- function(literal, name) {
  literal
}
