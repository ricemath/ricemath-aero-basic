# Given the airspeed reference rows of tests/fixtures (read in place), when each function runs on
# the arguments of a row, then the value is inside the bound of tests/airspeed.rs (1e-12 relative).
root <- Sys.getenv("RICEMATH_AERO_BASIC_ROOT", unset = "")
if (root == "") root <- normalizePath(file.path(testthat::test_path(), "..", "..", ".."))

test_that("the airspeed and viscosity functions meet the bound of the reference file", {
  path <- file.path(root, "tests", "fixtures", "airspeed.tsv")
  testthat::skip_if_not(file.exists(path), paste("no", path))
  lines <- readLines(path)
  lines <- lines[!grepl("^#", lines)]
  d <- utils::read.delim(text = lines, colClasses = "character", quote = "")
  expect_gt(nrow(d), 1000)
  for (i in seq_len(nrow(d))) {
    a <- as.numeric(strsplit(d$args[i], ",", fixed = TRUE)[[1]])
    want <- as.numeric(d$value[i])
    got <- do.call(d$function.[i], as.list(a))
    expect_true(abs(got - want) <= 1e-12 * abs(want) + 1e-300, info = paste(d$function.[i], d$args[i]))
  }
})

test_that("the functions without reference rows agree with their definitions", {
  expect_equal(knots_to_ms(1), 1852 / 3600, tolerance = 1e-14)
  expect_equal(feet_to_m(1), 0.3048, tolerance = 1e-14)
  expect_equal(kinematic_viscosity(2e-5, 2), 1e-5, tolerance = 1e-14)
  expect_equal(reynolds_number(1.225, 50, 1, 1.8e-5), 1.225 * 50 / 1.8e-5, tolerance = 1e-13)
  expect_equal(tas_from_eas(eas_from_tas(100, 1.1), 1.1), 100, tolerance = 1e-12)
  expect_equal(dynamic_pressure_gamma(0.5, 101325, 1.4), dynamic_pressure(0.5, 101325), tolerance = 1e-12)
  expect_equal(impact_pressure_gamma(0.5, 101325, 1.4), impact_pressure(0.5, 101325), tolerance = 1e-12)
  expect_equal(mach_from_impact_pressure_gamma(impact_pressure(0.7, 90000), 90000, 1.4), 0.7,
               tolerance = 1e-10)
  expect_equal(static_temperature(total_temperature(250, 0.8, 1), 0.8, 1), 250, tolerance = 1e-13)
  expect_equal(mach_from_cas_at_altitude(cas_from_mach_at_altitude(0.6, 5000), 5000), 0.6, tolerance = 1e-10)
  expect_equal(cas_from_tas_at_altitude(tas_from_cas_at_altitude(150, 3000), 3000), 150, tolerance = 1e-10)
  expect_equal(tas_from_mach_at_altitude(0.6, 0) , tas_from_mach(0.6, 288.15), tolerance = 1e-12)
  expect_gt(impact_pressure_at_altitude(0.6, 5000), 0)
  expect_gt(eas_from_cas_at_altitude(150, 5000), 0)
  expect_gt(dynamic_pressure_at_altitude(0.6, 5000), 0)
})

test_that("an invalid input gives an aerobasic_error", {
  expect_error(compressibility_ratio(-1), class = "aerobasic_error")
  expect_error(cas_from_mach(0.5, 0), class = "aerobasic_error")
  expect_error(sutherland_viscosity(0, 1.716e-5, 273.15, 110.4), class = "aerobasic_error")
  expect_error(kinematic_viscosity(1e-5, 0), class = "aerobasic_error")
  expect_error(reynolds_number(1, 1, 0, 1e-5), class = "aerobasic_error")
  expect_error(dynamic_pressure_from_tas(10, 0), class = "aerobasic_error")
})
