# Given the fixture results of the C library, when every f64 row runs through the package,
# then status, result bits and detail field equal those of the results file.
hex_of <- function(v) {
  vapply(v, function(x) paste(format(writeBin(x, raw(), endian = "big")), collapse = ""), "")
}
from_hex <- function(s) {
  if (s == "-") return(numeric(0))
  vapply(strsplit(s, ",", fixed = TRUE)[[1]], function(h) {
    readBin(as.raw(strtoi(substring(h, seq(1, 15, 2), seq(2, 16, 2)), 16L)), "double", endian = "big")
  }, 0, USE.NAMES = FALSE)
}

test_that("every f64 fixture row agrees with the C library", {
  path <- Sys.getenv("RICEMATH_AERO_BASIC_RESULTS")
  skip_if(path == "", "RICEMATH_AERO_BASIC_RESULTS is not set")
  lines <- readLines(path)
  lines <- lines[nzchar(trimws(lines))]
  end_line <- grep("^END", lines, value = TRUE)
  declared <- as.integer(strsplit(trimws(end_line[length(end_line)]), "[[:space:]]+")[[1]][2])
  rows <- strsplit(lines[!grepl("^END", lines)], "\t", fixed = TRUE)
  rows <- Filter(function(r) r[1] == "R", rows)
  expect_equal(length(rows), declared)
  seen <- integer(0)
  diffs <- character(0)
  for (r in rows) {
    if (r[2] != "f64") next
    fn <- as.integer(r[3])
    seen <- union(seen, fn)
    got <- .Call(ricemathaerobasic:::C_ab_call, fn, from_hex(r[5]))
    if (fn >= 18L && fn <= 27L) {
      names <- c("thwaites_theta", "thwaites_lambda", "thwaites_l_cb", "thwaites_h_cb",
                 "kp_delta_star_ratio", "kp_theta_ratio", "kp_wall_shear_parameter",
                 "head_h1_cb", "head_entrainment_f_cb", "ludwieg_tillmann_cf")
      a <- from_hex(r[5])
      args <- as.list(a)
      if (fn == 18L) {
        n <- (length(a) - 1L) / 2L
        args <- list(a[seq_len(n) + 1L], a[seq_len(n) + 1L + n], a[1])
      }
      got <- tryCatch(list(0L, do.call(get(names[fn - 17L]), args), "", ""),
                      aerobasic_error = function(e) list(e$status, numeric(0), e$field, ""))
    }
    status <- as.integer(r[7])
    want <- from_hex(r[6])
    bad <- got[[1]] != status ||
      (status == 0L && !identical(hex_of(got[[2]]), hex_of(want))) ||
      (status != 0L && got[[3]] != sub("^-$", "", r[8]))
    if (bad) diffs <- c(diffs, paste("function", fn, "case", r[4]))
  }
  expect_equal(sort(seen), 0:27)
  expect_equal(diffs, character(0))
})

test_that("a bad input gives an error and the process goes on", {
  e <- tryCatch(naca4_thickness(1.5, 0.5), error = function(e) e)
  expect_s3_class(e, "aerobasic_error")
  expect_equal(e$kind, "invalid_input")
  expect_error(naca4_surface(0.02, 0.4, 0.12, NaN), class = "aerobasic_error")
  expect_error(solve_dense(matrix(0, 2, 2), c(1, 1)), class = "aerobasic_error")
  expect_error(vlm(6, 0.5, 0.2, 0.1, 1e12), class = "aerobasic_error")
  expect_error(hess_smith(matrix(c(1, 0), 1), 0.1), class = "aerobasic_error")
  expect_error(naca4_thickness("a", 0.5), class = "aerobasic_error")
  expect_length(naca4_thickness(0.12, 0.3), 1)
})

test_that("each function runs and gives the shape of the result", {
  expect_equal(solve_dense(matrix(c(2, 1, 1, 3), 2, byrow = TRUE), c(5, 10)), c(1, 3))
  expect_named(naca4_surface(0.02, 0.4, 0.12, 0.5), c("xu", "yu", "xl", "yl"))
  expect_equal(naca4_surface(0.02, 0.4, 0.12, 0.5)$xu, 0.500588, tolerance = 1e-5)
  nodes <- naca4_nodes(0.02, 0.4, 0.12, 8, "closed")
  expect_equal(dim(nodes), c(9L, 2L))
  r <- hess_smith(nodes, 0.05)
  expect_length(r$cp, 8)
  expect_type(aerobasic_version(), "character")
  expect_length(naca4_camber(0.02, 0.4, 0.3), 2)
  expect_length(naca4_thickness_max(0.12), 2)
  expect_length(joukowski_point(0.1, 0.05, 0.3), 2)
  expect_length(joukowski_lift(0.1, 0.05, 0.1), 3)
  expect_length(joukowski_cp(0.1, 0.05, 0.1, 0.3), 1)
  expect_length(lifting_line(6, 0.5, 0.1, 0.02, 6.2, 6), 3)
  expect_length(elliptic_wing(6, 6.2, 0.1), 2)
  expect_length(naca5_constants(0.3, 0.15), 2)
  expect_length(naca5_camber(0.3, 0.15, 0.3), 2)
  expect_length(naca5_surface(0.3, 0.15, 0.12, 0.3), 4)
  expect_length(thin_naca4(0.02, 0.4, 0.1), 4)
  expect_length(thin_naca4_fourier(0.02, 0.4, 1), 1)
  expect_length(vlm(6, 0.5, 0.2, 0.1, 6), 2)
})

test_that("station vector lengths are checked before the C call", {
  expect_error(thwaites_theta(c(0, 1), 1, 1e-5), class = "aerobasic_error")
  expect_error(thwaites_theta(numeric(0), numeric(0), 1e-5), class = "aerobasic_error")
})
