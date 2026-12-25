! Measured inputs for the Fortran binding. The module re-exports ricemath_aerobasic, so a program
! that uses it keeps every plain procedure. Each plain procedure of an in-scope function is a
! specific procedure of a same-name generic interface; the measured form takes one `measured`
! (value and std_dev) per real input in the plain order, then the exact arguments, the results
! `out` (one `measured_result` per output), status, the optional field and an optional
! correlation matrix. The C `_propagate` functions do the work (full covariance, seams, notes).
module ricemath_aerobasic_uncertain
  use, intrinsic :: iso_c_binding
  use ricemath_aerobasic
  implicit none

  integer(c_int32_t), parameter, public :: AEROBASIC_BAD_STD_DEV = 8
  integer(c_int32_t), parameter, public :: AEROBASIC_BAD_CORRELATION = 9
  integer(c_int32_t), parameter, public :: AEROBASIC_UNAVAILABLE = 10
  integer(c_int32_t), parameter, public :: AEROBASIC_NOTE_NONE = 0
  integer(c_int32_t), parameter, public :: AEROBASIC_NOTE_NEAR_LIMIT = 1
  integer(c_int32_t), parameter, public :: AEROBASIC_NOTE_UNAVAILABLE = 2
  integer, parameter, public :: AEROBASIC_MAX_INPUTS = 8

  !> A measured number. A std_dev of zero means exact.
  type, public :: measured
    real(c_double) :: value = 0
    real(c_double) :: std_dev = 0
  end type measured

  !> One output: value, std_dev, the gradient (one entry per input, n_inputs used), and the note
  !> components. note_kind is AEROBASIC_NOTE_*; note_input is the one-based input of a near-limit
  !> warning (or of an unavailable slope), 0 when none; note_input_name is its name; note_reason is
  !> the reason code of an unavailable output. An unavailable output has NaN value, std_dev and gradient.
  type, public :: measured_result
    real(c_double) :: value = 0
    real(c_double) :: std_dev = 0
    real(c_double) :: gradient(AEROBASIC_MAX_INPUTS) = 0
    integer :: n_inputs = 0
    integer(c_int32_t) :: note = 0
    integer(c_int32_t) :: note_kind = 0
    integer(c_int32_t) :: note_input = 0
    integer(c_int32_t) :: note_reason = 0
    character(len=16) :: note_input_name = ' '
  end type measured_result

  type, bind(C) :: measured_out_c
    real(c_double) :: value
    real(c_double) :: std_dev
    integer(c_int32_t) :: note
    integer(c_int32_t) :: reserved
  end type measured_out_c

  interface
    function c_note_text(note) bind(C, name="rm_aero_basic_note_text") result(p)
      import
      integer(c_int32_t), value :: note
      type(c_ptr) :: p
    end function c_note_text
    function c_strlen_u(s) bind(C, name="strlen") result(n)
      import
      type(c_ptr), value :: s
      integer(c_size_t) :: n
    end function c_strlen_u
    function c_naca4_thickness(values, std_devs, corr, te, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca4_thickness_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      integer(c_int32_t), value :: te
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca4_thickness
    function c_naca4_camber(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca4_camber_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca4_camber
    function c_naca4_surface(values, std_devs, corr, te, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca4_surface_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      integer(c_int32_t), value :: te
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca4_surface
    function c_naca4_thickness_max(values, std_devs, corr, te, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca4_thickness_max_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      integer(c_int32_t), value :: te
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca4_thickness_max
    function c_joukowski_point(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_joukowski_point_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_joukowski_point
    function c_joukowski_lift(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_joukowski_lift_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_joukowski_lift
    function c_joukowski_cp(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_joukowski_cp_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_joukowski_cp
    function c_elliptic_wing(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_elliptic_wing_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_elliptic_wing
    function c_naca5_constants(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca5_constants_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca5_constants
    function c_naca5_camber(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca5_camber_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca5_camber
    function c_naca5_surface(values, std_devs, corr, te, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca5_surface_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      integer(c_int32_t), value :: te
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca5_surface
    function c_thin_naca4(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_thin_naca4_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_thin_naca4
    function c_thin_naca4_fourier(values, std_devs, corr, n, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_thin_naca4_fourier_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      integer(c_int32_t), value :: n
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_thin_naca4_fourier
    function c_naca5_reflex_camber(designation, values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_camber_propagate") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca5_reflex_camber
    function c_naca5_reflex_surface(designation, values, std_devs, corr, te, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_surface_propagate") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      integer(c_int32_t), value :: te
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca5_reflex_surface
    function c_naca6_mean_line(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca6_mean_line_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca6_mean_line
    function c_naca6_mean_line_g_h(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_naca6_mean_line_g_h_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_naca6_mean_line_g_h
    function c_kp_delta_star_ratio(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_kp_delta_star_ratio_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_kp_delta_star_ratio
    function c_kp_theta_ratio(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_kp_theta_ratio_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_kp_theta_ratio
    function c_kp_wall_shear_parameter(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_kp_wall_shear_parameter_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_kp_wall_shear_parameter
    function c_ludwieg_tillmann_cf(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_ludwieg_tillmann_cf_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_ludwieg_tillmann_cf
    function c_thwaites_lambda(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_thwaites_lambda_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_thwaites_lambda
    function c_head_entrainment_f_cb(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_head_entrainment_f_cb_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_head_entrainment_f_cb
    function c_head_h1_cb(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_head_h1_cb_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_head_h1_cb
    function c_thwaites_h_cb(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_thwaites_h_cb_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_thwaites_h_cb
    function c_thwaites_l_cb(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_thwaites_l_cb_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_thwaites_l_cb
    function c_mach_from_impact_pressure(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_mach_from_impact_pressure_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_mach_from_impact_pressure
    function c_cas_from_mach(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_cas_from_mach_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_cas_from_mach
    function c_tas_from_cas(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_tas_from_cas_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_tas_from_cas
    function c_total_temperature(values, std_devs, corr, out, out_grad, detail) &
        bind(C, name="rm_aerobasic_total_temperature_propagate") result(rc)
      import
      real(c_double), intent(in) :: values(*), std_devs(*)
      type(c_ptr), value :: corr
      type(measured_out_c), intent(inout) :: out(*)
      real(c_double), intent(inout) :: out_grad(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function c_total_temperature
  end interface

  private :: c_note_text, c_strlen_u, measured_out_c, finish_u, short_output_u, corr_pointer, unpack, c_text
  private :: measured_elliptic_wing, &
    measured_joukowski_cp, &
    measured_joukowski_lift, &
    measured_joukowski_point, &
    measured_naca4_camber, &
    measured_naca4_surface, &
    measured_naca4_thickness, &
    measured_naca4_thickness_max, &
    measured_naca5_camber, &
    measured_naca5_constants, &
    measured_naca5_reflex_camber, &
    measured_naca5_reflex_surface, &
    measured_naca5_surface, &
    measured_naca6_mean_line, &
    measured_naca6_mean_line_g_h, &
    measured_thin_naca4, &
    measured_thin_naca4_fourier, &
    measured_kp_delta_star_ratio, &
    measured_kp_theta_ratio, &
    measured_kp_wall_shear_parameter, &
    measured_ludwieg_tillmann_cf, &
    measured_thwaites_lambda, &
    measured_head_entrainment_f_cb, &
    measured_head_h1_cb, &
    measured_thwaites_h_cb, &
    measured_thwaites_l_cb
  public :: aerobasic_note_text, aerobasic_available

  interface aerobasic_naca4_thickness
    module procedure measured_naca4_thickness
  end interface aerobasic_naca4_thickness
  interface aerobasic_naca4_camber
    module procedure measured_naca4_camber
  end interface aerobasic_naca4_camber
  interface aerobasic_naca4_surface
    module procedure measured_naca4_surface
  end interface aerobasic_naca4_surface
  interface aerobasic_naca4_thickness_max
    module procedure measured_naca4_thickness_max
  end interface aerobasic_naca4_thickness_max
  interface aerobasic_joukowski_point
    module procedure measured_joukowski_point
  end interface aerobasic_joukowski_point
  interface aerobasic_joukowski_lift
    module procedure measured_joukowski_lift
  end interface aerobasic_joukowski_lift
  interface aerobasic_joukowski_cp
    module procedure measured_joukowski_cp
  end interface aerobasic_joukowski_cp
  interface aerobasic_elliptic_wing
    module procedure measured_elliptic_wing
  end interface aerobasic_elliptic_wing
  interface aerobasic_naca5_constants
    module procedure measured_naca5_constants
  end interface aerobasic_naca5_constants
  interface aerobasic_naca5_camber
    module procedure measured_naca5_camber
  end interface aerobasic_naca5_camber
  interface aerobasic_naca5_surface
    module procedure measured_naca5_surface
  end interface aerobasic_naca5_surface
  interface aerobasic_thin_naca4
    module procedure measured_thin_naca4
  end interface aerobasic_thin_naca4
  interface aerobasic_thin_naca4_fourier
    module procedure measured_thin_naca4_fourier
  end interface aerobasic_thin_naca4_fourier
  interface aerobasic_naca5_reflex_camber
    module procedure measured_naca5_reflex_camber
  end interface aerobasic_naca5_reflex_camber
  interface aerobasic_naca5_reflex_surface
    module procedure measured_naca5_reflex_surface
  end interface aerobasic_naca5_reflex_surface
  interface aerobasic_naca6_mean_line
    module procedure measured_naca6_mean_line
  end interface aerobasic_naca6_mean_line
  interface aerobasic_naca6_mean_line_g_h
    module procedure measured_naca6_mean_line_g_h
  end interface aerobasic_naca6_mean_line_g_h
  interface aerobasic_kp_delta_star_ratio
    module procedure measured_kp_delta_star_ratio
  end interface aerobasic_kp_delta_star_ratio
  interface aerobasic_kp_theta_ratio
    module procedure measured_kp_theta_ratio
  end interface aerobasic_kp_theta_ratio
  interface aerobasic_kp_wall_shear_parameter
    module procedure measured_kp_wall_shear_parameter
  end interface aerobasic_kp_wall_shear_parameter
  interface aerobasic_ludwieg_tillmann_cf
    module procedure measured_ludwieg_tillmann_cf
  end interface aerobasic_ludwieg_tillmann_cf
  interface aerobasic_thwaites_lambda
    module procedure measured_thwaites_lambda
  end interface aerobasic_thwaites_lambda
  interface aerobasic_head_entrainment_f_cb
    module procedure measured_head_entrainment_f_cb
  end interface aerobasic_head_entrainment_f_cb
  interface aerobasic_head_h1_cb
    module procedure measured_head_h1_cb
  end interface aerobasic_head_h1_cb
  interface aerobasic_thwaites_h_cb
    module procedure measured_thwaites_h_cb
  end interface aerobasic_thwaites_h_cb
  interface aerobasic_thwaites_l_cb
    module procedure measured_thwaites_l_cb
  end interface aerobasic_thwaites_l_cb
  interface aerobasic_mach_from_impact_pressure
    module procedure measured_mach_from_impact_pressure
  end interface aerobasic_mach_from_impact_pressure
  interface aerobasic_cas_from_mach
    module procedure measured_cas_from_mach
  end interface aerobasic_cas_from_mach
  interface aerobasic_tas_from_cas
    module procedure measured_tas_from_cas
  end interface aerobasic_tas_from_cas
  interface aerobasic_total_temperature
    module procedure measured_total_temperature
  end interface aerobasic_total_temperature

contains

  subroutine finish_u(status, det, field)
    integer(c_int32_t), intent(in) :: status
    type(rm_aerobasic_detail), intent(in) :: det
    character(len=*), intent(out), optional :: field
    integer :: i
    if (.not. present(field)) return
    field = ' '
    if (status == 0) return
    if (iand(status, 255_c_int32_t) == AEROBASIC_BAD_STD_DEV) then
      field = 'std_dev'
      return
    end if
    do i = 1, min(len(field), 32)
      if (det%field(i) == c_null_char) exit
      field(i:i) = det%field(i)
    end do
  end subroutine finish_u

  subroutine short_output_u(status, field)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    status = RM_AEROBASIC_INVALID_INPUT
    if (present(field)) field = 'out'
  end subroutine short_output_u

  !> Row-major pointer of the optional correlation matrix; the null pointer means identity.
  subroutine corr_pointer(corr, n, ctmp, cp, ok)
    real(c_double), intent(in), optional :: corr(:,:)
    integer, intent(in) :: n
    real(c_double), intent(out), target :: ctmp(n, n)
    type(c_ptr), intent(out) :: cp
    logical, intent(out) :: ok
    integer :: i, j
    ok = .true.
    cp = c_null_ptr
    if (.not. present(corr)) return
    if (size(corr, 1) /= n .or. size(corr, 2) /= n) then
      ok = .false.
      return
    end if
    do j = 1, n
      do i = 1, n
        ctmp(j, i) = corr(i, j)
      end do
    end do
    cp = c_loc(ctmp)
  end subroutine corr_pointer

  !> Copies the C results and the gradient (row-major, one row per output) to the Fortran results.
  subroutine unpack(nout, nin, co, g, names, out)
    integer, intent(in) :: nout, nin
    type(measured_out_c), intent(in) :: co(nout)
    real(c_double), intent(in) :: g(nin, nout)
    character(len=16), intent(in) :: names(nin)
    type(measured_result), intent(inout) :: out(:)
    integer :: i, k
    do i = 1, nout
      out(i)%value = co(i)%value
      out(i)%std_dev = co(i)%std_dev
      out(i)%gradient = 0
      out(i)%gradient(1:nin) = g(:, i)
      out(i)%n_inputs = nin
      out(i)%note = co(i)%note
      out(i)%note_kind = iand(co(i)%note, 255_c_int32_t)
      out(i)%note_input = 0
      out(i)%note_reason = 0
      out(i)%note_input_name = ' '
      if (out(i)%note_kind == AEROBASIC_NOTE_NEAR_LIMIT) then
        out(i)%note_input = iand(ishft(co(i)%note, -8), 255_c_int32_t)
      else if (out(i)%note_kind == AEROBASIC_NOTE_UNAVAILABLE) then
        out(i)%note_reason = iand(ishft(co(i)%note, -8), 255_c_int32_t)
        out(i)%note_input = iand(ishft(co(i)%note, -16), 255_c_int32_t)
      end if
      k = out(i)%note_input
      if (k >= 1 .and. k <= nin) out(i)%note_input_name = names(k)
    end do
  end subroutine unpack

  !> The note of one output as text: "none", "near_limit: <input>" or "unavailable: <reason>".
  function aerobasic_note_text(r) result(s)
    type(measured_result), intent(in) :: r
    character(len=:), allocatable :: s
    character(len=:), allocatable :: why
    character(len=*), parameter :: prefix = 'no standard deviation: '
    select case (r%note_kind)
    case (AEROBASIC_NOTE_NONE)
      s = 'none'
    case (AEROBASIC_NOTE_NEAR_LIMIT)
      if (len_trim(r%note_input_name) > 0) then
        s = 'near_limit: ' // trim(r%note_input_name)
      else
        s = 'near_limit: an input'
      end if
    case default
      why = c_text(r%note)
      if (len(why) > len(prefix)) then
        if (why(1:len(prefix)) == prefix) why = why(len(prefix) + 1:)
      end if
      s = 'unavailable: ' // why
    end select
  end function aerobasic_note_text

  function c_text(note) result(s)
    integer(c_int32_t), intent(in) :: note
    character(len=:), allocatable :: s
    type(c_ptr) :: p
    character(kind=c_char), pointer :: chars(:)
    integer :: i, n
    p = c_note_text(note)
    n = int(c_strlen_u(p))
    call c_f_pointer(p, chars, [n])
    allocate (character(len=n) :: s)
    do i = 1, n
      s(i:i) = chars(i)
    end do
  end function c_text

  !> True when the output has a value and a standard deviation.
  pure function aerobasic_available(r) result(ok)
    type(measured_result), intent(in) :: r
    logical :: ok
    ok = r%note_kind /= AEROBASIC_NOTE_UNAVAILABLE
  end function aerobasic_available

  subroutine measured_naca4_thickness(t, x, te, out, status, field, corr)
    type(measured), intent(in) :: t, x
    integer(c_int32_t), intent(in) :: te
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 1), ctmp(2, 2)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "t", "x"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [t%value, x%value]
    s = [t%std_dev, x%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca4_thickness(v, s, cp, te, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 2, co, g, names, out)
  end subroutine measured_naca4_thickness

  subroutine measured_naca4_camber(m, p, x, out, status, field, corr)
    type(measured), intent(in) :: m, p, x
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 2), ctmp(3, 3)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "m", "p", "x"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [m%value, p%value, x%value]
    s = [m%std_dev, p%std_dev, x%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca4_camber(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 3, co, g, names, out)
  end subroutine measured_naca4_camber

  subroutine measured_naca4_surface(m, p, t, x, te, out, status, field, corr)
    type(measured), intent(in) :: m, p, t, x
    integer(c_int32_t), intent(in) :: te
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(4), s(4), g(4, 4), ctmp(4, 4)
    type(measured_out_c) :: co(4)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(4) = [character(len=16) :: "m", "p", "t", "x"]
    if (size(out) < 4) then
      call short_output_u(status, field)
      return
    end if
    v = [m%value, p%value, t%value, x%value]
    s = [m%std_dev, p%std_dev, t%std_dev, x%std_dev]
    call corr_pointer(corr, 4, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca4_surface(v, s, cp, te, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(4, 4, co, g, names, out)
  end subroutine measured_naca4_surface

  subroutine measured_naca4_thickness_max(t, te, out, status, field, corr)
    type(measured), intent(in) :: t
    integer(c_int32_t), intent(in) :: te
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 2), ctmp(1, 1)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "t"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [t%value]
    s = [t%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca4_thickness_max(v, s, cp, te, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 1, co, g, names, out)
  end subroutine measured_naca4_thickness_max

  subroutine measured_joukowski_point(mux, muy, theta, out, status, field, corr)
    type(measured), intent(in) :: mux, muy, theta
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 2), ctmp(3, 3)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "mux", "muy", "theta"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [mux%value, muy%value, theta%value]
    s = [mux%std_dev, muy%std_dev, theta%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_joukowski_point(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 3, co, g, names, out)
  end subroutine measured_joukowski_point

  subroutine measured_joukowski_lift(mux, muy, alpha, out, status, field, corr)
    type(measured), intent(in) :: mux, muy, alpha
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 3), ctmp(3, 3)
    type(measured_out_c) :: co(3)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "mux", "muy", "alpha"]
    if (size(out) < 3) then
      call short_output_u(status, field)
      return
    end if
    v = [mux%value, muy%value, alpha%value]
    s = [mux%std_dev, muy%std_dev, alpha%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_joukowski_lift(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(3, 3, co, g, names, out)
  end subroutine measured_joukowski_lift

  subroutine measured_joukowski_cp(mux, muy, alpha, theta, out, status, field, corr)
    type(measured), intent(in) :: mux, muy, alpha, theta
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(4), s(4), g(4, 1), ctmp(4, 4)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(4) = [character(len=16) :: "mux", "muy", "alpha", "theta"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [mux%value, muy%value, alpha%value, theta%value]
    s = [mux%std_dev, muy%std_dev, alpha%std_dev, theta%std_dev]
    call corr_pointer(corr, 4, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_joukowski_cp(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 4, co, g, names, out)
  end subroutine measured_joukowski_cp

  subroutine measured_elliptic_wing(aspect_ratio, a0, alpha, out, status, field, corr)
    type(measured), intent(in) :: aspect_ratio, a0, alpha
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 2), ctmp(3, 3)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "aspect_ratio", "a0", "alpha"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [aspect_ratio%value, a0%value, alpha%value]
    s = [aspect_ratio%std_dev, a0%std_dev, alpha%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_elliptic_wing(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 3, co, g, names, out)
  end subroutine measured_elliptic_wing

  subroutine measured_naca5_constants(design_cl, p, out, status, field, corr)
    type(measured), intent(in) :: design_cl, p
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 2), ctmp(2, 2)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "design_cl", "p"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [design_cl%value, p%value]
    s = [design_cl%std_dev, p%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca5_constants(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 2, co, g, names, out)
  end subroutine measured_naca5_constants

  subroutine measured_naca5_camber(design_cl, p, x, out, status, field, corr)
    type(measured), intent(in) :: design_cl, p, x
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 2), ctmp(3, 3)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "design_cl", "p", "x"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [design_cl%value, p%value, x%value]
    s = [design_cl%std_dev, p%std_dev, x%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca5_camber(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 3, co, g, names, out)
  end subroutine measured_naca5_camber

  subroutine measured_naca5_surface(design_cl, p, t, x, te, out, status, field, corr)
    type(measured), intent(in) :: design_cl, p, t, x
    integer(c_int32_t), intent(in) :: te
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(4), s(4), g(4, 4), ctmp(4, 4)
    type(measured_out_c) :: co(4)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(4) = [character(len=16) :: "design_cl", "p", "t", "x"]
    if (size(out) < 4) then
      call short_output_u(status, field)
      return
    end if
    v = [design_cl%value, p%value, t%value, x%value]
    s = [design_cl%std_dev, p%std_dev, t%std_dev, x%std_dev]
    call corr_pointer(corr, 4, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca5_surface(v, s, cp, te, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(4, 4, co, g, names, out)
  end subroutine measured_naca5_surface

  subroutine measured_thin_naca4(m, p, alpha, out, status, field, corr)
    type(measured), intent(in) :: m, p, alpha
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 4), ctmp(3, 3)
    type(measured_out_c) :: co(4)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "m", "p", "alpha"]
    if (size(out) < 4) then
      call short_output_u(status, field)
      return
    end if
    v = [m%value, p%value, alpha%value]
    s = [m%std_dev, p%std_dev, alpha%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_thin_naca4(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(4, 3, co, g, names, out)
  end subroutine measured_thin_naca4

  subroutine measured_thin_naca4_fourier(m, p, n, out, status, field, corr)
    type(measured), intent(in) :: m, p
    integer(c_int32_t), intent(in) :: n
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 1), ctmp(2, 2)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "m", "p"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [m%value, p%value]
    s = [m%std_dev, p%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_thin_naca4_fourier(v, s, cp, n, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 2, co, g, names, out)
  end subroutine measured_thin_naca4_fourier

  subroutine measured_naca5_reflex_camber(designation, design_cl, x, out, status, field, corr)
    type(measured), intent(in) :: design_cl, x
    integer(c_int32_t), intent(in) :: designation
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 2), ctmp(2, 2)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "design_cl", "x"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [design_cl%value, x%value]
    s = [design_cl%std_dev, x%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca5_reflex_camber(designation, v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 2, co, g, names, out)
  end subroutine measured_naca5_reflex_camber

  subroutine measured_naca5_reflex_surface(designation, design_cl, t, x, te, out, status, field, corr)
    type(measured), intent(in) :: design_cl, t, x
    integer(c_int32_t), intent(in) :: designation
    integer(c_int32_t), intent(in) :: te
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 4), ctmp(3, 3)
    type(measured_out_c) :: co(4)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "design_cl", "t", "x"]
    if (size(out) < 4) then
      call short_output_u(status, field)
      return
    end if
    v = [design_cl%value, t%value, x%value]
    s = [design_cl%std_dev, t%std_dev, x%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca5_reflex_surface(designation, v, s, cp, te, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(4, 3, co, g, names, out)
  end subroutine measured_naca5_reflex_surface

  subroutine measured_naca6_mean_line(a, design_cl, x, out, status, field, corr)
    type(measured), intent(in) :: a, design_cl, x
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 2), ctmp(3, 3)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "a", "design_cl", "x"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [a%value, design_cl%value, x%value]
    s = [a%std_dev, design_cl%std_dev, x%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca6_mean_line(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 3, co, g, names, out)
  end subroutine measured_naca6_mean_line

  subroutine measured_naca6_mean_line_g_h(a, out, status, field, corr)
    type(measured), intent(in) :: a
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 2), ctmp(1, 1)
    type(measured_out_c) :: co(2)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "a"]
    if (size(out) < 2) then
      call short_output_u(status, field)
      return
    end if
    v = [a%value]
    s = [a%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_naca6_mean_line_g_h(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(2, 1, co, g, names, out)
  end subroutine measured_naca6_mean_line_g_h

  subroutine measured_kp_delta_star_ratio(lambda, out, status, field, corr)
    type(measured), intent(in) :: lambda
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "lambda"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [lambda%value]
    s = [lambda%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_kp_delta_star_ratio(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_kp_delta_star_ratio

  subroutine measured_kp_theta_ratio(lambda, out, status, field, corr)
    type(measured), intent(in) :: lambda
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "lambda"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [lambda%value]
    s = [lambda%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_kp_theta_ratio(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_kp_theta_ratio

  subroutine measured_kp_wall_shear_parameter(lambda, out, status, field, corr)
    type(measured), intent(in) :: lambda
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "lambda"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [lambda%value]
    s = [lambda%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_kp_wall_shear_parameter(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_kp_wall_shear_parameter

  subroutine measured_ludwieg_tillmann_cf(h, re_theta, out, status, field, corr)
    type(measured), intent(in) :: h, re_theta
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 1), ctmp(2, 2)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "h", "re_theta"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [h%value, re_theta%value]
    s = [h%std_dev, re_theta%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_ludwieg_tillmann_cf(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 2, co, g, names, out)
  end subroutine measured_ludwieg_tillmann_cf

  subroutine measured_thwaites_lambda(theta, nu, dudx, out, status, field, corr)
    type(measured), intent(in) :: theta, nu, dudx
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 1), ctmp(3, 3)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "theta", "nu", "dudx"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [theta%value, nu%value, dudx%value]
    s = [theta%std_dev, nu%std_dev, dudx%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_thwaites_lambda(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 3, co, g, names, out)
  end subroutine measured_thwaites_lambda

  subroutine measured_head_entrainment_f_cb(h1, out, status, field, corr)
    type(measured), intent(in) :: h1
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "h1"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [h1%value]
    s = [h1%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_head_entrainment_f_cb(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_head_entrainment_f_cb

  subroutine measured_head_h1_cb(h, out, status, field, corr)
    type(measured), intent(in) :: h
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "h"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [h%value]
    s = [h%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_head_h1_cb(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_head_h1_cb

  subroutine measured_thwaites_h_cb(lambda, out, status, field, corr)
    type(measured), intent(in) :: lambda
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "lambda"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [lambda%value]
    s = [lambda%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_thwaites_h_cb(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_thwaites_h_cb

  subroutine measured_thwaites_l_cb(lambda, out, status, field, corr)
    type(measured), intent(in) :: lambda
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(1), s(1), g(1, 1), ctmp(1, 1)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(1) = [character(len=16) :: "lambda"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [lambda%value]
    s = [lambda%std_dev]
    call corr_pointer(corr, 1, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_thwaites_l_cb(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 1, co, g, names, out)
  end subroutine measured_thwaites_l_cb

  subroutine measured_mach_from_impact_pressure(qc, static_pressure, out, status, field, corr)
    type(measured), intent(in) :: qc, static_pressure
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 1), ctmp(2, 2)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "qc", "static_pressure"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [qc%value, static_pressure%value]
    s = [qc%std_dev, static_pressure%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_mach_from_impact_pressure(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 2, co, g, names, out)
  end subroutine measured_mach_from_impact_pressure

  subroutine measured_cas_from_mach(mach, static_pressure, out, status, field, corr)
    type(measured), intent(in) :: mach, static_pressure
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(2), s(2), g(2, 1), ctmp(2, 2)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(2) = [character(len=16) :: "mach", "static_pressure"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [mach%value, static_pressure%value]
    s = [mach%std_dev, static_pressure%std_dev]
    call corr_pointer(corr, 2, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_cas_from_mach(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 2, co, g, names, out)
  end subroutine measured_cas_from_mach

  subroutine measured_tas_from_cas(cas, static_pressure, temperature, out, status, field, corr)
    type(measured), intent(in) :: cas, static_pressure, temperature
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 1), ctmp(3, 3)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "cas", "static_pressure", "temperature"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [cas%value, static_pressure%value, temperature%value]
    s = [cas%std_dev, static_pressure%std_dev, temperature%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_tas_from_cas(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 3, co, g, names, out)
  end subroutine measured_tas_from_cas

  subroutine measured_total_temperature(static_temperature, mach, recovery_factor, out, status, field, corr)
    type(measured), intent(in) :: static_temperature, mach, recovery_factor
    type(measured_result), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), intent(in), optional :: corr(:,:)
    real(c_double) :: v(3), s(3), g(3, 1), ctmp(3, 3)
    type(measured_out_c) :: co(1)
    type(c_ptr) :: cp
    type(rm_aerobasic_detail) :: det
    logical :: ok
    character(len=16), parameter :: names(3) = [character(len=16) :: "static_temp", "mach", "recovery_factor"]
    if (size(out) < 1) then
      call short_output_u(status, field)
      return
    end if
    v = [static_temperature%value, mach%value, recovery_factor%value]
    s = [static_temperature%std_dev, mach%std_dev, recovery_factor%std_dev]
    call corr_pointer(corr, 3, ctmp, cp, ok)
    if (.not. ok) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'corr'
      return
    end if
    status = c_total_temperature(v, s, cp, co, g, det)
    call finish_u(status, det, field)
    if (status == 0) call unpack(1, 3, co, g, names, out)
  end subroutine measured_total_temperature

end module ricemath_aerobasic_uncertain
