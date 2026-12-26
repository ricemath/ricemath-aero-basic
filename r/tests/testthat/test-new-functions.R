# Given the reference files of tests/data (read in place), when each new function runs on the
# arguments of a row, then every value is inside the bound of the Rust test of that file.
data_file <- function(name) {
  root <- Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = "")
  if (root == "") root <- normalizePath(file.path(testthat::test_path(), "..", "..", ".."))
  path <- file.path(root, "tests", "data", name)
  skip_if_not(file.exists(path), paste("no", path))
  lines <- readLines(path)
  lines <- lines[!grepl("^#", lines)]
  utils::read.delim(text = lines, colClasses = "character", quote = "")
}
nums <- function(s) as.numeric(strsplit(s, ",", fixed = TRUE)[[1]])
eps <- .Machine$double.eps

test_that("NACA 5-digit reflex functions meet the bound of the reference file", {
  d <- data_file("naca5_reflexed.tsv")
  expect_gt(nrow(d), 0)
  for (i in seq_len(nrow(d))) {
    a <- nums(d$args[i])
    got <- switch(d$function.[i],
      naca5_reflex_constants = unlist(naca5_reflex_constants(a[1])),
      naca5_reflex_camber = unlist(naca5_reflex_camber(a[1], a[2], a[3])),
      naca5_reflex_surface = unlist(naca5_reflex_surface(a[1], a[2], a[3], a[4], if (a[5] == 1) "closed" else "open")),
      stop("unknown function"))
    o <- as.numeric(d$o[i])
    bound <- as.numeric(d$k[i]) * eps * max(0.01, abs(o))
    expect_lte(abs(got[[as.integer(d$index[i]) + 1L]] - o), bound)
  }
})

test_that("NACA 6-series mean line functions meet the bound of the reference file", {
  d <- data_file("naca6.tsv")
  expect_gt(nrow(d), 0)
  for (i in seq_len(nrow(d))) {
    a <- nums(d$args[i])
    got <- if (d$function.[i] == "naca6_mean_line_g_h") unlist(naca6_mean_line_g_h(a[1]))
           else unlist(naca6_mean_line(a[1], a[2], a[3]))
    o <- as.numeric(d$o[i])
    bound <- as.numeric(d$k[i]) * eps * max(0.01, abs(o))
    expect_lte(abs(got[[as.integer(d$index[i]) + 1L]] - o), bound)
  }
})

test_that("NACA 6-series thickness meets the bound of the reference file", {
  d <- data_file("naca6_thickness.tsv")
  expect_gt(nrow(d), 500)
  for (i in seq_len(nrow(d))) {
    a <- nums(d$args[i])
    got <- naca6_thickness(a[1], a[2] / 100, a[3] / 100)$y
    expect_lte(abs(got - as.numeric(d$o[i])), as.numeric(d$k[i]) * 1e-5)
  }
  expect_gt(naca6_thickness_max(64), 0.3)
  expect_gt(naca6_leading_edge_radius(63, 0.09), 0)
  expect_gt(naca6_surface(64, 0.12, 1, 0.4, 0.5)$yu, 0)
  e <- tryCatch(naca6_thickness(62, 0.12, 0.5), error = function(e) e)
  expect_equal(e$kind, "invalid_input")
})

test_that("lifting_line_general and lifting_line_nonlinear meet the bound of the reference file", {
  d <- data_file("lifting_line_general.tsv")
  expect_gt(nrow(d), 0)
  for (i in seq_len(nrow(d))) {
    a <- nums(d$args[i])
    alpha <- a[5:length(a)]
    got <- if (d$function.[i] == "lifting_line_general") {
      unlist(lifting_line_general(a[1], a[2], alpha, a[3]))
    } else {
      unlist(lifting_line_nonlinear(a[1], a[2], alpha, function(j, x) a[3] * x / (1 + a[4] * x * x),
                                    damping = 0.025, tolerance = eps * 0.5, max_steps = 20000))
    }
    o <- as.numeric(d$o[i])
    bound <- as.numeric(d$k[i]) * eps * max(0.01, abs(o))
    expect_lte(abs(got[[as.integer(d$index[i]) + 1L]] - o), bound)
  }
})

test_that("vlm_general meets the bound of the reference file", {
  d <- data_file("vlm_general.tsv")
  expect_gt(nrow(d), 0)
  for (i in seq_len(nrow(d))) {
    f <- strsplit(d$args[i], ",", fixed = TRUE)[[1]]
    slopes <- if (f[11] == "-") numeric(0) else as.numeric(strsplit(f[11], ";", fixed = TRUE)[[1]])
    got <- unlist(vlm_general(as.numeric(f[1]), as.numeric(f[2]), as.numeric(f[3]), as.numeric(f[4]),
                              as.numeric(f[6]), as.numeric(f[7]), f[8], as.numeric(f[5]), slopes,
                              c(as.numeric(f[9]), as.numeric(f[10]))))
    v <- as.numeric(d$value[i])
    expect_lt(abs(got[[as.integer(d$index[i]) + 1L]] - v) / max(abs(v), 1e-3), 1e-10)
  }
})

test_that("a bad input gives an aerobasic_error of kind invalid_input", {
  expect_error(naca5_reflex_constants(210), class = "aerobasic_error")
  expect_error(naca5_reflex_camber(222, 0.3, 0.5), class = "aerobasic_error")
  expect_error(naca5_reflex_surface(221, 0.3, 0, 0.5), class = "aerobasic_error")
  expect_error(naca6_mean_line(1.5, 0.4, 0.5), class = "aerobasic_error")
  expect_error(naca6_mean_line_g_h(1.5), class = "aerobasic_error")
  e <- tryCatch(vlm_general(6, 0.5, 0.2, 0.1, 3, 1), error = function(e) e)
  expect_equal(e$kind, "invalid_input")
  expect_equal(e$field, "strips")
  e <- tryCatch(lifting_line_general(-1, 0.5, c(0.1, 0.1), 6), error = function(e) e)
  expect_equal(e$kind, "invalid_input")
  e <- tryCatch(lifting_line_nonlinear(8, 0.4, c(0.1), function(j, a) 6 * a, damping = 0),
                error = function(e) e)
  expect_equal(e$field, "damping")
})

test_that("an error in the section function does not cross the C call", {
  e <- tryCatch(lifting_line_nonlinear(8, 0.4, c(0.1, 0.1), function(j, a) stop("boom")),
                error = function(e) e)
  expect_s3_class(e, "aerobasic_error")
  expect_equal(e$kind, "not_finite")
})
