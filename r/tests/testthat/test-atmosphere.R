# Given the atmosphere reference rows of tests/fixtures (read in place), when each function runs on
# the arguments of a row, then the value is inside the bound of tests/atmosphere.rs.
root <- Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = "")
if (root == "") root <- normalizePath(file.path(testthat::test_path(), "..", "..", ".."))
path <- file.path(root, "tests", "fixtures", "atmosphere.tsv")

close <- function(got, want, rel, absolute = 0) abs(got - want) <= max(rel * abs(want), absolute)

test_that("the six atmosphere functions meet the bound of the reference file", {
  testthat::skip_if_not(file.exists(path), paste("no", path))
  lines <- readLines(path)
  lines <- lines[!grepl("^#", lines)]
  d <- utils::read.delim(text = lines, colClasses = "character", quote = "")
  expect_gt(nrow(d), 0)
  for (i in seq_len(nrow(d))) {
    a <- as.numeric(strsplit(d$args[i], ",", fixed = TRUE)[[1]])
    want <- as.numeric(d$value[i])
    f <- d$function.[i]
    if (f == "standard_atmosphere") {
      got <- standard_atmosphere(a[1])[[match(d$case[i], c("T", "P", "rho", "a"))]]
      expect_true(close(got, want, 1e-12), info = paste(f, d$case[i]))
    } else if (f %in% c("geopotential_altitude", "geometric_altitude", "prandtl_glauert")) {
      got <- do.call(f, as.list(a))
      expect_true(close(got, want, 1e-14, 1e-9), info = f)
    } else {
      got <- do.call(f, as.list(a))
      expect_true(close(got, want, 0, 1e-7), info = f)
    }
  }
})

test_that("an invalid input gives an aerobasic_error", {
  expect_error(standard_atmosphere(90000), class = "aerobasic_error")
  expect_error(prandtl_glauert(1, 1.5), class = "aerobasic_error")
})
