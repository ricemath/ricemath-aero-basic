# Given the examples of r/README.md, when the R blocks that run are evaluated in order in one new
# environment, then each one finishes without an error. The installation commands are sh blocks and
# are not read. An R block runs when it calls library() or when a text block with its output follows
# it; an R block that only shows how a function is called is left out. A missing page fails the test.
root <- Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = "")
if (root == "") root <- normalizePath(file.path(testthat::test_path(), "..", "..", ".."))
readme <- file.path(root, "r", "README.md")

# Returns a list of list(lang, code, next_lang) for each fenced block, in page order.
fenced_blocks <- function(lines) {
  fences <- which(grepl("^```", lines))
  out <- list()
  i <- 1
  while (i + 1 <= length(fences)) {
    open <- fences[i]
    close <- fences[i + 1]
    next_lang <- if (i + 2 <= length(fences)) trimws(sub("^```", "", lines[fences[i + 2]])) else ""
    out[[length(out) + 1]] <- list(
      lang = trimws(sub("^```", "", lines[open])),
      code = if (close > open + 1) paste(lines[(open + 1):(close - 1)], collapse = "\n") else "",
      next_lang = next_lang
    )
    i <- i + 2
  }
  out
}

test_that("the examples of r/README.md run in order in one new environment", {
  if (!file.exists(readme)) {
    fail(paste("the page r/README.md is missing:", readme))
    return(invisible())
  }
  blocks <- fenced_blocks(readLines(readme, warn = FALSE))
  runs <- Filter(function(b) {
    b$lang == "r" && (grepl("library(", b$code, fixed = TRUE) || b$next_lang == "text")
  }, blocks)
  expect_gt(length(runs), 0)
  env <- new.env(parent = globalenv())
  for (b in runs) {
    exprs <- parse(text = b$code, keep.source = FALSE)
    for (e in exprs) {
      tryCatch(
        eval(e, envir = env),
        error = function(err) {
          fail(paste0("example stopped: ", conditionMessage(err), "\n", b$code))
        }
      )
    }
  }
})
