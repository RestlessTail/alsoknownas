#' Rewrite Source Code Using Aliases
#'
#' Replace literals marked with `\%aka\%` in an R source file.
#' Each argument in ... specifies a replacement, where the argument
#' name identifies the alias and its value provides the new literal.
#'
#' @param file A character string specifying the path to an R source file.
#' @param ... Named replacement values. Each argument name must match
#'   the name on the right-hand side of a `\%aka\%` expression.
#' @param override Whether to overwrite the original source file with
#'   the rewritten code. If FALSE, the rewritten source is returned
#'   as a single character string without modifying the file.
#'
#' @returns
#' If override is TRUE, returns NULL invisibly.
#' Otherwise, returns the rewritten source code as a single character string.
#'
#' @export
#'
#' @importFrom utils getParseData
#'
#' @examples
#' \dontrun{
#' # Suppose model.R contains:
#' # fit(data, confidence = 0.95 %aka% confidence)
#'
#' rewrite_aka("model.R", confidence = 0.99)
#'
#' # Overwrite the original file
#' rewrite_aka("model.R", confidence = 0.99, override = TRUE)
#' }
rewrite_aka <- function (file, ..., override = FALSE) {
  lines <- readLines(file, warn = FALSE)
  replacements <- list(...)

  pd <- getParseData(parse(text = paste(lines, collapse = "\n"),
                           keep.source = TRUE))
  pd$newval <- NA_character_
  ops <- which(pd$token == "SPECIAL" & pd$text == "%aka%")

  for (i in ops) {
    j <- i - 1L
    while (j >= 1L &&
           (pd$parent[j] != pd$parent[i] || pd$token[j] == "COMMENT")) {
      j <- j - 1L
    }
    if (j < 1L) {
      next
    }

    k <- i + 1L
    while (k <= nrow(pd) &&
           (pd$parent[k] != pd$parent[i] || pd$token[k] == "COMMENT")) {
      k <- k + 1L
    }
    if (k > nrow(pd)) {
      next
    }

    if (pd$token[k] == "expr") {
      k <- which(pd$parent == pd$id[k] & pd$token == "SYMBOL")
    }
    if (length(k) == 1 && pd$token[k] == "SYMBOL") {
      key <- sub("^`(.*)`$", "\\1", pd$text[k])
    } else {
      warning("%aka%: rhs must be a name; not replaced.")
      next
    }

    if (!key %in% names(replacements)) {
      next
    }
    pd$newval[j] <- paste(deparse(replacements[[key]]), collapse = "\n")
  }

  pd <- pd[!is.na(pd$newval), ]
  lines.keep <- rep(TRUE, length(lines))
  if (nrow(pd) > 0) {
    pd <- pd[order(pd$line1, pd$col1, decreasing = TRUE), ]
    for (idx in seq_len(nrow(pd))) {
      l1 <- pd$line1[idx]; c1 <- pd$col1[idx]
      l2 <- pd$line2[idx]; c2 <- pd$col2[idx]

      b1 <- charToRaw(lines[l1])
      b2 <- charToRaw(lines[l2])
      prefix <- if (c1 > 1L) {
        b1[seq_len(c1 - 1L)]
      } else {
        raw(0)
      }
      suffix <- if (c2 < length(b2)) {
        b2[seq.int(c2 + 1L, length(b2))]
      } else {
        raw(0)
      }

      merged <- rawToChar(c(prefix, charToRaw(pd$newval[idx]), suffix))
      lines[l1] <- merged
      if (l1 < l2) {
        lines.keep[seq(l1 + 1, l2, by = 1)] <- FALSE
      }
    }
  }
  lines <- lines[lines.keep]

  if (override) {
    writeLines(lines, file, useBytes = TRUE)
    invisible(NULL)
  } else {
    paste(lines, collapse = "\n")
  }
}
