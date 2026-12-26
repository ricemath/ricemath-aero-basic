# Wrappers of the C library. Every function takes numbers (lengths as fractions of the chord,
# angles in radians). A bad input stops with an error of class "aerobasic_error".

.kinds <- c("invalid_input", "not_finite", "not_converged", "singular", "null_pointer",
            "panic", "unknown_error")

.call <- function(fn, ...) {
  args <- list(...)
  for (a in args) {
    if (is.object(a) || is.list(a)) {
      if (.has_u(args)) return(.uncertain_call(fn, args))
      break
    }
  }
  args <- unlist(args, use.names = FALSE)
  if (!is.numeric(args) && !is.logical(args)) {
    stop(structure(class = c("aerobasic_error", "error", "condition"),
                   list(message = "bad call: the inputs must be numbers", call = NULL,
                        kind = "invalid_input", field = "", status = 100L)))
  }
  r <- .Call(C_ab_call, as.integer(fn), as.double(args))
  if (r[[1]] != 0L) {
    code <- r[[1]]
    kind <- if (code == 100L) "invalid_input" else .kinds[bitwAnd(code, 255L)]
    if (is.na(kind)) kind <- "unknown_error"
    field <- r[[3]]
    msg <- paste0(kind, if (nzchar(field)) paste0(" (", field, ")") else "", ": ", r[[4]])
    stop(structure(class = c("aerobasic_error", "error", "condition"),
                   list(message = msg, call = sys.call(-1), kind = kind, field = field,
                        status = code)))
  }
  r[[2]]
}

.named <- function(v, names) { names(v) <- names; as.list(v) }
.edge <- function(te) {
  if (is.object(te) && .has_u(list(te))) {
    .type_error("te", "te is an exact choice and takes no uncertain number")
  }
  te <- match.arg(te, c("open", "closed"))
  as.numeric(te == "closed")
}

#' Version of the C library.
aerobasic_version <- function() .Call(C_ab_version)

#' Solves a dense system. `a` is a square matrix; `b` the right side.
solve_dense <- function(a, b) {
  .reject_u("solve_dense", a, b)
  a <- as.matrix(a)
  if (nrow(a) != ncol(a) || length(b) != nrow(a)) {
    stop(structure(class = c("aerobasic_error", "error", "condition"),
                   list(message = "invalid_input (a): the matrix must be square and fit b",
                        call = NULL, kind = "invalid_input", field = "a", status = 100L)))
  }
  .call(0, as.vector(t(cbind(a, b))))
}

naca4_thickness <- function(t, x, te = "open") .call(1, t, x, .edge(te))
naca4_camber <- function(m, p, x) .named(.call(2, m, p, x), c("yc", "slope"))
naca4_surface <- function(m, p, t, x, te = "open") {
  .named(.call(3, m, p, t, x, .edge(te)), c("xu", "yu", "xl", "yl"))
}
naca4_thickness_max <- function(t, te = "open") {
  .named(.call(4, t, .edge(te)), c("x", "thickness"))
}
joukowski_point <- function(mux, muy, theta) .named(.call(5, mux, muy, theta), c("x", "y"))
joukowski_lift <- function(mux, muy, alpha) {
  .named(.call(6, mux, muy, alpha), c("cl", "chord", "gamma"))
}
joukowski_cp <- function(mux, muy, alpha, theta) .call(7, mux, muy, alpha, theta)
lifting_line <- function(aspect_ratio, taper, alpha_root, washout, a0, n) {
  .named(.call(8, aspect_ratio, taper, alpha_root, washout, a0, n), c("cl", "cdi", "e"))
}
elliptic_wing <- function(aspect_ratio, a0, alpha) {
  .named(.call(9, aspect_ratio, a0, alpha), c("cl", "cdi"))
}
naca5_constants <- function(design_cl, p) .named(.call(10, design_cl, p), c("m", "k1"))
naca5_camber <- function(design_cl, p, x) {
  .named(.call(11, design_cl, p, x), c("yc", "slope"))
}
naca5_surface <- function(design_cl, p, t, x, te = "open") {
  .named(.call(12, design_cl, p, t, x, .edge(te)), c("xu", "yu", "xl", "yl"))
}
#' Gives a matrix with columns x and y; `n` panels give `n + 1` nodes.
naca4_nodes <- function(m, p, t, n, te = "open") {
  v <- .call(13, m, p, t, .edge(te), n)
  matrix(v, ncol = 2, byrow = TRUE, dimnames = list(NULL, c("x", "y")))
}
#' `nodes` is a matrix of x, y rows (at least 2 rows).
hess_smith <- function(nodes, alpha) {
  .reject_u("hess_smith", nodes, alpha)
  nodes <- as.matrix(nodes)
  v <- .call(14, alpha, as.vector(t(nodes)))
  c(.named(v[1:3], c("cl_circulation", "cl_pressure", "cm_origin")), list(cp = v[-(1:3)]))
}
thin_naca4 <- function(m, p, alpha) {
  .named(.call(15, m, p, alpha), c("alpha_l0", "cl", "cm_le", "cm_c4"))
}
thin_naca4_fourier <- function(m, p, n) .call(16, m, p, n)
vlm <- function(aspect_ratio, taper, sweep, alpha, n) {
  .named(.call(17, aspect_ratio, taper, sweep, alpha, n), c("cl", "cdi"))
}

# Momentum thickness from equal-length station and edge-speed vectors.
thwaites_theta <- function(x, u, nu) {
  .reject_u("thwaites_theta", x, u, nu)
  if (length(x) != length(u)) {
    stop(structure(class = c("aerobasic_error", "error", "condition"),
                   list(message = "invalid_input (x): x and u must have equal lengths",
                        call = NULL, kind = "invalid_input", field = "x", status = 257L)))
  }
  .call(18, nu, x, u)
}
thwaites_lambda <- function(theta, nu, dudx) .call(19, theta, nu, dudx)
thwaites_l_cb <- function(lambda_) .call(20, lambda_)
thwaites_h_cb <- function(lambda_) .call(21, lambda_)
kp_delta_star_ratio <- function(lambda_) .call(22, lambda_)
kp_theta_ratio <- function(lambda_) .call(23, lambda_)
kp_wall_shear_parameter <- function(lambda_) .call(24, lambda_)
head_h1_cb <- function(h) .call(25, h)
head_entrainment_f_cb <- function(h1) .call(26, h1)
ludwieg_tillmann_cf <- function(h, re_theta) .call(27, h, re_theta)

# Reflexed NACA 5-digit sections; `designation` is the whole number (for example 221).
naca5_reflex_constants <- function(designation) {
  .named(.call(28, designation), c("m", "k1", "k2_k1"))
}
naca5_reflex_camber <- function(designation, design_cl, x) {
  .named(.call(29, designation, design_cl, x), c("yc", "slope"))
}
naca5_reflex_surface <- function(designation, design_cl, t, x, te = "open") {
  .named(.call(30, designation, design_cl, t, x, .edge(te)), c("xu", "yu", "xl", "yl"))
}
# NACA 6-series mean line with the chord fraction `a` of the loading.
naca6_mean_line <- function(a, design_cl, x) .named(.call(31, a, design_cl, x), c("yc", "slope"))
naca6_mean_line_g_h <- function(a) .named(.call(32, a), c("g", "h"))

# 1976 standard atmosphere (m, K, Pa, kg/m^3, m/s) and the Prandtl-Glauert correction.
standard_atmosphere <- function(h) .named(.call(35, h), c("temperature", "pressure", "density", "speed_of_sound"))
geopotential_altitude <- function(z, r0 = 6356766) .call(36, z, r0)[[1]]
geometric_altitude <- function(h, r0 = 6356766) .call(37, h, r0)[[1]]
pressure_altitude <- function(p) .call(38, p)[[1]]
density_altitude <- function(rho) .call(39, rho)[[1]]
prandtl_glauert <- function(value, mach) .call(40, value, mach)[[1]]

# General vortex lattice. `spacing` is "equal" or "cosine"; `moment_ref` is c(x, z);
# `camber_slope` is empty or has strips * rows values. The result has cl, cdi and cm.
vlm_general <- function(aspect_ratio, taper, sweep, alpha, strips, rows = 1, spacing = "equal",
                        dihedral = 0, camber_slope = numeric(0), moment_ref = c(0, 0)) {
  spacing <- match.arg(spacing, c("equal", "cosine"))
  if (length(moment_ref) != 2) {
    stop(structure(class = c("aerobasic_error", "error", "condition"),
                   list(message = "invalid_input (moment_ref): needs x and z", call = NULL,
                        kind = "invalid_input", field = "moment_ref", status = 100L)))
  }
  .named(.call(33, aspect_ratio, taper, sweep, alpha, strips, rows, as.numeric(spacing == "cosine"),
               dihedral, moment_ref, camber_slope), c("cl", "cdi", "cm"))
}

# `alpha` has the station angles in the order of the library; `a0` is the section slope.
lifting_line_general <- function(aspect_ratio, taper, alpha, a0) {
  .named(.call(34, aspect_ratio, taper, a0, alpha), c("cl", "cdi", "roll"))
}
# `section(station, angle)` gives the section lift as one number; stations count from 1.
# An error in `section` is caught and becomes an aerobasic_error of kind not_finite.
lifting_line_nonlinear <- function(aspect_ratio, taper, alpha, section, damping = 0.5,
                                   tolerance = 1e-10, max_steps = 2000) {
  .reject_u("lifting_line_nonlinear", aspect_ratio, taper, alpha, damping, tolerance, max_steps)
  args <- as.double(c(aspect_ratio, taper, damping, tolerance, max_steps, alpha))
  r <- .Call(C_ab_lifting_line_nonlinear, args, section, environment())
  if (r[[1]] != 0L) {
    code <- r[[1]]
    kind <- if (code == 100L) "invalid_input" else .kinds[bitwAnd(code, 255L)]
    if (is.na(kind)) kind <- "unknown_error"
    field <- r[[3]]
    msg <- paste0(kind, if (nzchar(field)) paste0(" (", field, ")") else "", ": ", r[[4]])
    stop(structure(class = c("aerobasic_error", "error", "condition"),
                   list(message = msg, call = sys.call(), kind = kind, field = field, status = code)))
  }
  .named(r[[2]], c("cl", "cdi", "roll"))
}

# Airspeed, temperature, unit and viscosity functions (SI units). Each gives one number.
impact_pressure_gamma <- function(mach, static_pressure, gamma) .call(41, mach, static_pressure, gamma)[[1]]
impact_pressure <- function(mach, static_pressure) .call(42, mach, static_pressure)[[1]]
mach_from_impact_pressure_gamma <- function(qc, static_pressure, gamma) .call(43, qc, static_pressure, gamma)[[1]]
mach_from_impact_pressure <- function(qc, static_pressure) .call(44, qc, static_pressure)
cas_from_mach <- function(mach, static_pressure) .call(45, mach, static_pressure)
mach_from_cas <- function(cas, static_pressure) .call(46, cas, static_pressure)[[1]]
tas_from_mach <- function(mach, temperature) .call(47, mach, temperature)[[1]]
mach_from_tas <- function(tas, temperature) .call(48, tas, temperature)[[1]]
cas_from_tas <- function(tas, static_pressure, temperature) .call(49, tas, static_pressure, temperature)[[1]]
tas_from_cas <- function(cas, static_pressure, temperature) .call(50, cas, static_pressure, temperature)
eas_from_mach <- function(mach, static_pressure) .call(51, mach, static_pressure)[[1]]
eas_from_tas <- function(tas, density) .call(52, tas, density)[[1]]
tas_from_eas <- function(eas, density) .call(53, eas, density)[[1]]
eas_from_cas <- function(cas, static_pressure) .call(54, cas, static_pressure)[[1]]
dynamic_pressure_gamma <- function(mach, static_pressure, gamma) .call(55, mach, static_pressure, gamma)[[1]]
dynamic_pressure <- function(mach, static_pressure) .call(56, mach, static_pressure)[[1]]
dynamic_pressure_from_tas <- function(tas, density) .call(57, tas, density)[[1]]
compressibility_ratio <- function(mach) .call(58, mach)[[1]]
total_temperature <- function(static_temperature, mach, recovery_factor) .call(59, static_temperature, mach, recovery_factor)
static_temperature <- function(total_temperature, mach, recovery_factor) .call(60, total_temperature, mach, recovery_factor)[[1]]
knots_to_ms <- function(knots) .call(61, knots)[[1]]
feet_to_m <- function(feet) .call(62, feet)[[1]]
impact_pressure_at_altitude <- function(mach, altitude) .call(63, mach, altitude)[[1]]
cas_from_mach_at_altitude <- function(mach, altitude) .call(64, mach, altitude)[[1]]
mach_from_cas_at_altitude <- function(cas, altitude) .call(65, cas, altitude)[[1]]
tas_from_mach_at_altitude <- function(mach, altitude) .call(66, mach, altitude)[[1]]
tas_from_cas_at_altitude <- function(cas, altitude) .call(67, cas, altitude)[[1]]
cas_from_tas_at_altitude <- function(tas, altitude) .call(68, tas, altitude)[[1]]
eas_from_cas_at_altitude <- function(cas, altitude) .call(69, cas, altitude)[[1]]
dynamic_pressure_at_altitude <- function(mach, altitude) .call(70, mach, altitude)[[1]]
sutherland_viscosity <- function(t, mu_ref, t_ref, s) .call(71, t, mu_ref, t_ref, s)[[1]]
kinematic_viscosity <- function(mu, density) .call(72, mu, density)[[1]]
reynolds_number <- function(density, speed, length, mu) .call(73, density, speed, length, mu)[[1]]
reynolds_per_length <- function(mach, static_pressure, temperature, mu) .call(74, mach, static_pressure, temperature, mu)[[1]]

# NACA 6-series sections: the family is 63, 64, 65 or 66; t and x are fractions of the chord.
naca6_thickness <- function(family, t, x) .named(.call(75, family, t, x), c("y", "slope"))
naca6_thickness_max <- function(family) .call(76, family)[[1]]
naca6_leading_edge_radius <- function(family, t) .call(77, family, t)[[1]]
naca6_surface <- function(family, t, a, design_cl, x) .named(.call(78, family, t, a, design_cl, x), c("xu", "yu", "xl", "yl"))
