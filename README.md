# alsoknownas

## Overview

Some values change frequently and are therefore better kept in configuration
files. Others are sufficiently stable to be written directly into the source
code.

There is, however, a third category: values that are expected to remain
unchanged for the foreseeable future, although it would be unwise to rule out
one or two modifications before the universe comes to an end. For such values,
the two obvious alternatives both disappoint. A few constants at the top of the
file work well; once there are many, nobody remembers what is in them, and
reading the code turns into scrolling up to look one up and back down to find
where you were. A configuration file works too, but it drags in default values,
file ownership, serialization, and a pile of problems that a handful of
constants never caused.

`alsoknownas` allows constant expressions to be associated with symbolic names,
so that their default values remain directly in the source code while still
being easy to modify when needed.

## Installation

```r
# Install from GitHub
# remotes::install_github("RestlessTail/alsoknownas")
```

## Usage

Use `%aka%` to associate an expression with a symbolic name:

```r
result <- awesome.algorithm(data, 1000L %aka% max_iterations)
cl <- 0.95 %aka% confidence_level
```

The expression on the left is evaluated normally. The name on the right
identifies it for later rewriting.

When a value needs to change, use `rewrite_aka()`:

```r
alsoknownas::rewrite_aka("R/analysis.R", max_iterations = 2000L)
```

By default, `rewrite_aka()` returns the rewritten source code without modifying the
original file. Set `override = TRUE` to overwrite it.

```r
alsoknownas::rewrite_aka("R/analysis.R", max_iterations = 2000L, override = TRUE)
```

## Checking

Use `check_aka()` to verify the conventions of `%aka%` expressions:

```r
alsoknownas::check_aka("R/analysis.R")
```

It checks that:

- The right-hand side is a symbolic name.
- The default expression can be evaluated in `baseenv()`.
- Expressions sharing the same name have identical defaults.
- `%aka%` expressions are not nested inside one another, e.g.,
`1 %aka% a %aka% b`.

## Notes

`alsoknownas` is a source-code rewriting tool, not a configuration management
framework.

`check_aka()` evaluates default expressions in `baseenv()`. This means expressions
are actually evaluated during checking; it does not guarantee that they are pure
or deterministic.

Use it for values whose defaults you want to keep close to the code, and whose
occasional modification you would rather not turn into a whole project.
