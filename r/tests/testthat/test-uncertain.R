# Scenarios of tests/features/aerobasic_r_uncertainty.feature, with an offline S3 test class.
# The class holds a nominal value and the coefficients of independent unit sources.
.src <- new.env()
.src$n <- 0L
u_new <- function(nominal, sd) {
  .src$n <- .src$n + 1L
  structure(list(nominal = nominal, terms = stats::setNames(sd, paste0("s", .src$n))),
            class = "uncertain")
}
u_lift <- function(x) if (inherits(x, "uncertain")) x else structure(list(nominal = x, terms = c()), class = "uncertain")
u_coef <- function(x, keys) vapply(keys, function(k) if (k %in% names(x$terms)) x$terms[[k]] else 0, 0)
nominal <- function(x) x$nominal
std_dev <- function(x) if (is.null(x$raw_sd)) sqrt(sum(x$terms^2)) else x$raw_sd
covariance <- function(a, b) sum(u_coef(a, names(a$terms)) * u_coef(b, names(a$terms)))
Ops.uncertain <- function(e1, e2) {
  if (missing(e2)) return(structure(list(nominal = -e1$nominal, terms = -e1$terms), class = "uncertain"))
  a <- u_lift(e1)
  b <- u_lift(e2)
  keys <- union(names(a$terms), names(b$terms))
  ta <- u_coef(a, keys)
  tb <- u_coef(b, keys)
  out <- switch(.Generic,
    "+" = list(a$nominal + b$nominal, ta + tb),
    "-" = list(a$nominal - b$nominal, ta - tb),
    "*" = list(a$nominal * b$nominal, ta * b$nominal + tb * a$nominal),
    stop("unsupported"))
  structure(list(nominal = out[[1]], terms = stats::setNames(out[[2]], keys)), class = "uncertain")
}
registerS3method("Ops", "uncertain", Ops.uncertain)
for (nm in c("nominal", "std_dev", "covariance")) assign(nm, get(nm), envir = globalenv())

bare <- function(f) function(...) suppressWarnings(f(...))

test_that("Plain R calls remain unchanged", {
  expect_equal(thwaites_l_cb(0.03), 0.26600160583941607, tolerance = 1e-15)
  expect_type(naca4_camber(0.02, 0.4, 0.3), "list")
  expect_named(naca4_camber(0.02, 0.4, 0.3), c("yc", "slope"))
  expect_error(thwaites_l_cb(NaN), class = "aerobasic_error")
  root <- Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = "")
  if (root == "") root <- normalizePath(file.path(testthat::test_path(), "..", "..", ".."))
  desc <- readLines(file.path(root, "r", "DESCRIPTION"))
  expect_false(any(grepl("^(Imports|Depends):", desc)))
})

test_that("R propagates measured inputs", {
  path <- file.path(Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = normalizePath(
    file.path(testthat::test_path(), "..", "..", ".."))), "tests", "data", "uncertain_reference.tsv")
  skip_if_not(file.exists(path))
  rows <- strsplit(readLines(path), "\t", fixed = TRUE)
  rows <- Filter(function(r) length(r) == 6L && !grepl(":", r[1], fixed = TRUE) &&
                   !grepl(",", r[3], fixed = TRUE), rows)
  expect_gte(length(rows), 10L)
  for (r in rows) {
    f <- get(if (r[1] == "thwaites_l_cb") "thwaites_l_cb" else r[1])
    got <- suppressWarnings(f(u_new(as.numeric(r[3]), as.numeric(r[4]))))
    plain <- f(as.numeric(r[3]))
    k <- as.integer(r[2]) + 1L
    obj <- if (inherits(got, "uncertain")) got else got[[k]]
    expect_identical(nominal(obj), if (is.list(plain)) plain[[k]] else plain)
    expect_equal(std_dev(obj), as.numeric(r[6]), tolerance = 1e-9)
  }
  mixed <- naca4_camber(0.02, 0.4, u_new(0.3, 0.01))
  expect_equal(std_dev(mixed$yc), 0.00025, tolerance = 1e-9)
  expect_length(attr(mixed, "unavailable"), 0L)
  exact <- naca4_camber(u_new(0.02, 0), 0.4, u_new(0.3, 0))
  expect_equal(std_dev(exact$yc), 0)
})

test_that("R preserves correlations across calls", {
  lam <- u_new(0.03, 0.004)
  expect_equal(std_dev(thwaites_l_cb(lam) - thwaites_l_cb(lam)), 0)
  h <- 1e-6
  d <- function(f) (f(0.03 + h) - f(0.03 - h)) / (2 * h)
  want <- abs(d(thwaites_l_cb) - d(thwaites_h_cb)) * 0.004
  expect_equal(std_dev(thwaites_l_cb(lam) - thwaites_h_cb(lam)), want, tolerance = 1e-5)
  # Two inputs that share a source: the correlation matrix reaches C.
  m <- structure(list(nominal = 0.02, terms = c(a = 0.001, b = 0.002)), class = "uncertain")
  p <- structure(list(nominal = 0.4, terms = c(a = 0.01)), class = "uncertain")
  got <- std_dev(thin_naca4_fourier(m, p, 3))
  f <- function(mm, pp) thin_naca4_fourier(mm, pp, 3)
  gm <- (f(0.02 + h, 0.4) - f(0.02 - h, 0.4)) / (2 * h)
  gp <- (f(0.02, 0.4 + h) - f(0.02, 0.4 - h)) / (2 * h)
  var <- (gm * std_dev(m))^2 + (gp * std_dev(p))^2 + 2 * gm * gp * covariance(m, p)
  expect_equal(got, sqrt(var), tolerance = 1e-5)
})

test_that("R rejects invalid measured inputs", {
  for (bad in c(-1, Inf, NaN)) {
    bad_u <- structure(list(nominal = 0.03, terms = c(), raw_sd = bad), class = "uncertain")
    expect_error(thwaites_l_cb(bad_u), "std_dev", class = "aerobasic_error")
  }
  e <- tryCatch(thwaites_l_cb(u_new(5, 0.1)), error = function(e) e)
  expect_s3_class(e, "aerobasic_error")
  expect_identical(e$kind, "invalid_input")
  expect_true(nzchar(e$field))
  expect_error(solve_dense(list(list(u_new(1, 0.1))), 1), class = "aerobasic_type_error")
  expect_error(vlm(u_new(5, 0.1), 1, 0, 0.1, 4), class = "aerobasic_type_error")
  expect_error(thwaites_l_cb(list(u_new(0.03, 0.1), u_new(0.04, 0.1))),
               class = "aerobasic_type_error")
  expect_error(naca4_thickness(0.12, 0.3, u_new(0, 0)), "exact", class = "aerobasic_type_error")
})

test_that("R reports limits and corners", {
  expect_warning(r <- naca4_thickness(u_new(0.12, 0.01), u_new(0.001, 0.01), "open"),
                 class = "near_limit")
  w <- tryCatch(naca4_thickness(u_new(0.12, 0.01), u_new(0.001, 0.01), "open"),
                warning = function(w) w)
  expect_s3_class(w, "aerobasic_near_limit")
  expect_match(conditionMessage(w), "x")
  expect_gt(std_dev(r), 0)
})

test_that("R reports unavailable outputs", {
  expect_error(thwaites_l_cb(u_new(NaN, 0.1)), class = "aerobasic_error")
  r <- suppressWarnings(naca4_camber(0.02, 0.4, u_new(0.3, 0.01)))
  expect_true(is.character(attr(r, "unavailable")))
})

test_that("R uncertain airspeed functions match plain values and reject invalid inputs", {
  r1 <- mach_from_impact_pressure(u_new(13861.45, 30.0), u_new(26436.0, 40.0))
  expect_identical(nominal(r1), mach_from_impact_pressure(13861.45, 26436.0))
  expect_gt(std_dev(r1), 0)
  r2 <- cas_from_mach(u_new(0.8, 0.01), u_new(26436.0, 50.0))
  expect_identical(nominal(r2), cas_from_mach(0.8, 26436.0))
  expect_gt(std_dev(r2), 0)
  r3 <- tas_from_cas(u_new(150.0, 1.0), u_new(26436.0, 100.0), u_new(223.15, 1.0))
  expect_identical(nominal(r3), tas_from_cas(150.0, 26436.0, 223.15))
  expect_gt(std_dev(r3), 0)
  r4 <- total_temperature(u_new(223.15, 0.5), u_new(0.8, 0.01), u_new(0.9, 0.02))
  expect_identical(nominal(r4), total_temperature(223.15, 0.8, 0.9))
  expect_gt(std_dev(r4), 0)
  expect_error(mach_from_impact_pressure(u_new(-1.0, 1.0), u_new(26436.0, 1.0)),
               class = "aerobasic_error")
  expect_error(mach_from_impact_pressure(u_new(0.0, 1.0), u_new(26436.0, 1.0)),
               class = "aerobasic_error")
})

rm(list = c("nominal", "std_dev", "covariance"), envir = globalenv())
