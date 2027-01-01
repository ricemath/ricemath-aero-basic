# Given the C header, when the exported R functions are listed, then each rm_aerobasic_ function is
# exported, except the names in `exceptions` (each has a reason).
root <- Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = "")
if (root == "") root <- normalizePath(file.path(testthat::test_path(), "..", "..", ".."))

exceptions <- c(
  error_kind = "the R wrappers read the error kind in .call",
  error_kind_name = "the R wrappers read the error kind in .call",
  version = "R calls it aerobasic_version"
)

test_that("every function of the C header is in the R package", {
  header <- file.path(root, "capi", "include", "ricemath_aerobasic.h")
  testthat::skip_if_not(file.exists(header), paste("no", header))
  text <- paste(readLines(header), collapse = "\n")
  m <- regmatches(text, gregexpr("rm_aerobasic_[a-z0-9_]+\\(", text))[[1]]
  names <- unique(sub("\\($", "", sub("^rm_aerobasic_", "", m)))
  # The forms of this language come with its own task; require the plain C function.
  deferred <- function(name) grepl("_(ratio|i64)$", name) &&
    sub("_(ratio|i64)$", "", name) %in% names
  expect_true(deferred("naca4_thickness_ratio"))
  expect_true(deferred("naca4_thickness_i64"))
  expect_false(deferred("compressibility_ratio"))
  expect_false(deferred("unknown_i64"))
  expect_false(deferred("naca4_thickness_f32"))
  names <- names[!vapply(names, deferred, logical(1))]
  names <- names[!grepl("_f32$|_propagate$", names)]
  names <- setdiff(names, names(exceptions))
  expect_gt(length(names), 60)
  missing <- names[!vapply(names, exists, logical(1), mode = "function")]
  expect_identical(missing, character(0), info = paste("not in R:", paste(missing, collapse = ", ")))
})
