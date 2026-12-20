# Wrappers of the C library. Every function takes numbers (lengths as fractions of the chord,
# angles in radians). A bad input stops with an error of class "aerobasic_error".

.kinds <- c("invalid_input", "not_finite", "not_converged", "singular", "null_pointer",
            "panic", "unknown_error")

.call <- function(fn, ...) {
  args <- unlist(list(...), use.names = FALSE)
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
  te <- match.arg(te, c("open", "closed"))
  as.numeric(te == "closed")
}

#' Version of the C library.
aerobasic_version <- function() .Call(C_ab_version)

#' Solves a dense system. `a` is a square matrix; `b` the right side.
solve_dense <- function(a, b) {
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
