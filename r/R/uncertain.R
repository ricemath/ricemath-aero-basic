# Uncertain numbers for the existing functions, over the C function ab_propagate.
# An uncertain number is an S3 object of class "uncertain". Its nominal value and standard
# deviation come from the accessors `nominal()` and `std_dev()` when the caller has them, else
# from the elements of that names. If the caller also has `covariance(a, b)`, the correlation
# matrix goes to C. A result is value + sum(g * (x - nominal(x))) in the caller's arithmetic.

.u_class <- "uncertain"

# One row per function number of `.call`: name, all positional inputs, exact inputs, outputs.
.u_table <- list(
  "1" = list("naca4_thickness", c("t", "x", "te"), "te", "value"),
  "2" = list("naca4_camber", c("m", "p", "x"), NULL, c("yc", "slope")),
  "3" = list("naca4_surface", c("m", "p", "t", "x", "te"), "te", c("xu", "yu", "xl", "yl")),
  "4" = list("naca4_thickness_max", c("t", "te"), "te", c("x", "thickness")),
  "5" = list("joukowski_point", c("mux", "muy", "theta"), NULL, c("x", "y")),
  "6" = list("joukowski_lift", c("mux", "muy", "alpha"), NULL, c("cl", "chord", "gamma")),
  "7" = list("joukowski_cp", c("mux", "muy", "alpha", "theta"), NULL, "value"),
  "9" = list("elliptic_wing", c("aspect_ratio", "a0", "alpha"), NULL, c("cl", "cdi")),
  "10" = list("naca5_constants", c("design_cl", "p"), NULL, c("m", "k1")),
  "11" = list("naca5_camber", c("design_cl", "p", "x"), NULL, c("yc", "slope")),
  "12" = list("naca5_surface", c("design_cl", "p", "t", "x", "te"), "te",
              c("xu", "yu", "xl", "yl")),
  "15" = list("thin_naca4", c("m", "p", "alpha"), NULL, c("alpha_l0", "cl", "cm_le", "cm_c4")),
  "16" = list("thin_naca4_fourier", c("m", "p", "n"), "n", "value"),
  "19" = list("thwaites_lambda", c("theta", "nu", "dudx"), NULL, "value"),
  "20" = list("thwaites_l_cb", "lambda_", NULL, "value"),
  "21" = list("thwaites_h_cb", "lambda_", NULL, "value"),
  "22" = list("kp_delta_star_ratio", "lambda_", NULL, "value"),
  "23" = list("kp_theta_ratio", "lambda_", NULL, "value"),
  "24" = list("kp_wall_shear_parameter", "lambda_", NULL, "value"),
  "25" = list("head_h1_cb", "h", NULL, "value"),
  "26" = list("head_entrainment_f_cb", "h1", NULL, "value"),
  "27" = list("ludwieg_tillmann_cf", c("h", "re_theta"), NULL, "value"),
  "29" = list("naca5_reflex_camber", c("designation", "design_cl", "x"), "designation",
              c("yc", "slope")),
  "30" = list("naca5_reflex_surface", c("designation", "design_cl", "t", "x", "te"),
              c("designation", "te"), c("xu", "yu", "xl", "yl")),
  "31" = list("naca6_mean_line", c("a", "design_cl", "x"), NULL, c("yc", "slope")),
  "32" = list("naca6_mean_line_g_h", "a", NULL, c("g", "h")),
  "44" = list("mach_from_impact_pressure", c("qc", "static_pressure"), NULL, "value"),
  "45" = list("cas_from_mach", c("mach", "static_pressure"), NULL, "value"),
  "50" = list("tas_from_cas", c("cas", "static_pressure", "temperature"), NULL, "value"),
  "59" = list("total_temperature", c("static_temperature", "mach", "recovery_factor"), NULL, "value")
)

.u_error <- function(kind, field, message, status = 100L, extra = character()) {
  stop(structure(class = c(extra, "aerobasic_error", "error", "condition"),
                 list(message = message, call = NULL, kind = kind, field = field,
                      status = status)))
}

.is_u <- function(a) is.object(a) && inherits(a, .u_class)

# Tells whether an argument is, or holds in a plain list, an uncertain number.
.has_u <- function(args) {
  for (a in args) {
    if (.is_u(a)) return(TRUE)
    if (is.list(a) && !is.object(a) && .has_u(a)) return(TRUE)
  }
  FALSE
}

.type_error <- function(name, what) {
  .u_error("invalid_input", name, paste0("invalid_input (", name, "): ", what),
           extra = "aerobasic_type_error")
}

# Plain-only functions: an uncertain argument stops with a clear type error.
.reject_u <- function(name, ...) {
  if (.has_u(list(...))) {
    .type_error(name, paste0(name, " takes plain numbers only, not uncertain numbers"))
  }
  invisible(NULL)
}

# The function `name` in a frame of the call stack, else on the search path, else NULL.
.u_fn <- function(name) {
  for (e in rev(sys.frames())) {
    f <- get0(name, envir = e, mode = "function", inherits = TRUE)
    if (!is.null(f)) return(f)
  }
  get0(name, envir = globalenv(), mode = "function", inherits = TRUE)
}

.u_field <- function(x, name) {
  f <- .u_fn(name)
  if (is.null(f)) unclass(x)[[name]] else f(x)
}

.uncertain_call <- function(fn, args) {
  row <- .u_table[[as.character(fn)]]
  if (is.null(row)) {
    .type_error("input", "this function takes plain numbers only, not uncertain numbers")
  }
  name <- row[[1]]
  inputs <- row[[2]]
  exact_names <- row[[3]]
  if (length(args) != length(inputs)) .type_error(name, "wrong number of arguments")
  values <- numeric(0)
  sds <- numeric(0)
  objs <- list()
  names_in <- character(0)
  exact <- numeric(0)
  for (i in seq_along(inputs)) {
    a <- args[[i]]
    if (inputs[i] %in% exact_names) {
      if (.has_u(list(a))) {
        .type_error(inputs[i], paste0(inputs[i], " is an exact choice and takes no uncertain number"))
      }
      exact <- c(exact, as.double(a))
      next
    }
    names_in <- c(names_in, inputs[i])
    if (is.list(a) && !is.object(a)) {
      .type_error(name, "batch elements cannot be uncertain numbers")
    }
    if (.is_u(a)) {
      nom <- .u_field(a, "nominal")
      sd <- .u_field(a, "std_dev")
      if (length(nom) != 1L || length(sd) != 1L) {
        .type_error(name, "an uncertain number must be a scalar, not a batch")
      }
      if (!is.numeric(sd) || is.na(sd) || !is.finite(sd) || sd < 0) {
        .u_error("invalid_input", "std_dev",
                 paste0("invalid_input (std_dev): std_dev of ", inputs[i],
                        " must be finite and not negative"), status = 8L)
      }
      values <- c(values, as.double(nom))
      sds <- c(sds, as.double(sd))
      objs[length(objs) + 1L] <- list(a)
    } else {
      if (!is.numeric(a) && !is.logical(a)) {
        .u_error("invalid_input", inputs[i], "bad call: the inputs must be numbers")
      }
      if (length(a) != 1L) .type_error(name, "batch elements cannot be mixed with uncertain numbers")
      values <- c(values, as.double(a))
      sds <- c(sds, 0)
      objs[length(objs) + 1L] <- list(NULL)
    }
  }
  corr <- .u_corr(objs, sds)
  r <- .Call(C_ab_propagate, name, values, sds, corr, as.double(exact))
  code <- r[[1]]
  if (code != 0L) {
    kind <- if (code %in% c(8L, 9L)) {
      "invalid_input"
    } else if (code == 10L) {
      "not_finite"
    } else {
      .kinds[bitwAnd(code, 255L)]
    }
    if (is.na(kind)) kind <- "unknown_error"
    field <- r[[6]]
    .u_error(kind, field,
             paste0(kind, if (nzchar(field)) paste0(" (", field, ")") else "", ": ", r[[7]]),
             status = code)
  }
  .u_build(row, names_in, objs, r)
}

# Row-major correlation matrix when the caller can give covariances, else NULL.
.u_corr <- function(objs, sds) {
  cov_fn <- .u_fn("covariance")
  n <- length(objs)
  if (is.null(cov_fn) || n < 2L || all(vapply(objs, is.null, NA))) return(NULL)
  m <- diag(1, n)
  for (i in seq_len(n)) {
    for (j in seq_len(n)) {
      if (i != j && !is.null(objs[[i]]) && !is.null(objs[[j]]) && sds[i] > 0 && sds[j] > 0) {
        m[i, j] <- as.double(cov_fn(objs[[i]], objs[[j]])) / (sds[i] * sds[j])
      }
    }
  }
  as.double(t(m))
}

.u_build <- function(row, names_in, objs, r) {
  count <- length(names_in)
  outs <- row[[4]]
  note_text <- attr(r, "note_text")
  unavailable <- character(0)
  result <- vector("list", length(outs))
  nominal <- .u_fn("nominal")
  for (k in seq_along(outs)) {
    note <- r[[4]][k]
    kind <- bitwAnd(note, 255L)
    if (kind == 2L) {
      unavailable[outs[k]] <- note_text[k]
      result[[k]] <- NA_real_
      next
    }
    if (kind == 1L) {
      at <- bitwAnd(bitwShiftR(note, 8L), 255L)
      target <- if (at >= 1L && at <= count) names_in[at] else "unknown"
      msg <- paste0(row[[1]], ": input ", target, ": ", note_text[k])
      warning(structure(class = c("aerobasic_near_limit", "near_limit", "warning", "condition"),
                        list(message = msg, call = NULL, input = target, note = note)))
    }
    total <- r[[2]][k]
    for (j in seq_len(count)) {
      x <- objs[[j]]
      if (!is.null(x)) {
        nom <- if (is.null(nominal)) unclass(x)[["nominal"]] else nominal(x)
        total <- total + r[[5]][(k - 1L) * count + j] * (x - nom)
      }
    }
    result[[k]] <- total
  }
  if (length(unavailable) > 0L && (length(outs) == 1L || length(unavailable) == length(outs))) {
    f <- names(unavailable)[1]
    .u_error("not_finite", f, paste0("not_finite (", f, "): ", unavailable[[1]]), status = 10L)
  }
  if (length(outs) == 1L && outs == "value") return(result[[1]])
  structure(result, unavailable = unavailable)
}
