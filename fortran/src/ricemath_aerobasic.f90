! Fortran binding of the ricemath-aero-basic C library (capi/include/ricemath_aerobasic.h).
! Two layers: the raw interfaces of the header (names rm_aerobasic_*), and wrapper subroutines
! (names aerobasic_*) that return a status code and, when asked, the name of the bad input.
module ricemath_aerobasic
  use, intrinsic :: iso_c_binding
  implicit none
  private

  integer(c_int32_t), parameter, public :: AEROBASIC_SPACING_EQUAL = 0
  integer(c_int32_t), parameter, public :: AEROBASIC_SPACING_COSINE = 1
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_OK = 0
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_INVALID_INPUT = 1
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_NOT_FINITE = 2
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_NOT_CONVERGED = 3
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_SINGULAR = 4
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_NULL_POINTER = 5
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_PANIC = 6
  integer(c_int32_t), parameter, public :: RM_AEROBASIC_UNKNOWN_ERROR = 7
  !> Trailing edge choices for the NACA functions (the C values 0 and 1).
  integer(c_int32_t), parameter, public :: AEROBASIC_TE_OPEN = 0
  integer(c_int32_t), parameter, public :: AEROBASIC_TE_CLOSED = 1

  !> The detail struct of the C library; the layout is that of RmAerobasicErrorDetail.
  type, bind(C), public :: rm_aerobasic_detail
    integer(c_int32_t) :: code = 0
    integer(c_int32_t) :: set = 0
    integer(c_int64_t) :: expected = 0
    integer(c_int64_t) :: found = 0
    integer(c_int64_t) :: index = 0
    real(c_double) :: expected_value = 0
    real(c_double) :: found_value = 0
    character(kind=c_char) :: field(32) = c_null_char
    character(kind=c_char) :: reason(128) = c_null_char
  end type rm_aerobasic_detail

  interface
    function rm_aerobasic_solve_dense(a, a_len, n, out, detail) &
        bind(C, name="rm_aerobasic_solve_dense") result(rc)
      import
      real(c_double), intent(inout) :: a(*)
      integer(c_size_t), value :: a_len
      integer(c_size_t), value :: n
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_solve_dense
    function rm_aerobasic_solve_dense_f32(a, a_len, n, out, detail) &
        bind(C, name="rm_aerobasic_solve_dense_f32") result(rc)
      import
      real(c_float), intent(inout) :: a(*)
      integer(c_size_t), value :: a_len
      integer(c_size_t), value :: n
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_solve_dense_f32
    function rm_aerobasic_naca4_thickness(t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca4_thickness") result(rc)
      import
      real(c_double), value :: t
      real(c_double), value :: x
      integer(c_int32_t), value :: te
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_thickness
    function rm_aerobasic_naca4_thickness_f32(t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca4_thickness_f32") result(rc)
      import
      real(c_float), value :: t
      real(c_float), value :: x
      integer(c_int32_t), value :: te
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_thickness_f32
    function rm_aerobasic_naca4_camber(m, p, x, out, detail) &
        bind(C, name="rm_aerobasic_naca4_camber") result(rc)
      import
      real(c_double), value :: m
      real(c_double), value :: p
      real(c_double), value :: x
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_camber
    function rm_aerobasic_naca4_camber_f32(m, p, x, out, detail) &
        bind(C, name="rm_aerobasic_naca4_camber_f32") result(rc)
      import
      real(c_float), value :: m
      real(c_float), value :: p
      real(c_float), value :: x
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_camber_f32
    function rm_aerobasic_naca4_surface(m, p, t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca4_surface") result(rc)
      import
      real(c_double), value :: m
      real(c_double), value :: p
      real(c_double), value :: t
      real(c_double), value :: x
      integer(c_int32_t), value :: te
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_surface
    function rm_aerobasic_naca4_surface_f32(m, p, t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca4_surface_f32") result(rc)
      import
      real(c_float), value :: m
      real(c_float), value :: p
      real(c_float), value :: t
      real(c_float), value :: x
      integer(c_int32_t), value :: te
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_surface_f32
    function rm_aerobasic_naca4_thickness_max(t, te, out, detail) &
        bind(C, name="rm_aerobasic_naca4_thickness_max") result(rc)
      import
      real(c_double), value :: t
      integer(c_int32_t), value :: te
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_thickness_max
    function rm_aerobasic_naca4_thickness_max_f32(t, te, out, detail) &
        bind(C, name="rm_aerobasic_naca4_thickness_max_f32") result(rc)
      import
      real(c_float), value :: t
      integer(c_int32_t), value :: te
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_thickness_max_f32
    function rm_aerobasic_joukowski_point(mux, muy, theta, out, detail) &
        bind(C, name="rm_aerobasic_joukowski_point") result(rc)
      import
      real(c_double), value :: mux
      real(c_double), value :: muy
      real(c_double), value :: theta
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_joukowski_point
    function rm_aerobasic_joukowski_point_f32(mux, muy, theta, out, detail) &
        bind(C, name="rm_aerobasic_joukowski_point_f32") result(rc)
      import
      real(c_float), value :: mux
      real(c_float), value :: muy
      real(c_float), value :: theta
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_joukowski_point_f32
    function rm_aerobasic_joukowski_lift(mux, muy, alpha, out, detail) &
        bind(C, name="rm_aerobasic_joukowski_lift") result(rc)
      import
      real(c_double), value :: mux
      real(c_double), value :: muy
      real(c_double), value :: alpha
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_joukowski_lift
    function rm_aerobasic_joukowski_lift_f32(mux, muy, alpha, out, detail) &
        bind(C, name="rm_aerobasic_joukowski_lift_f32") result(rc)
      import
      real(c_float), value :: mux
      real(c_float), value :: muy
      real(c_float), value :: alpha
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_joukowski_lift_f32
    function rm_aerobasic_joukowski_cp(mux, muy, alpha, theta, out, detail) &
        bind(C, name="rm_aerobasic_joukowski_cp") result(rc)
      import
      real(c_double), value :: mux
      real(c_double), value :: muy
      real(c_double), value :: alpha
      real(c_double), value :: theta
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_joukowski_cp
    function rm_aerobasic_joukowski_cp_f32(mux, muy, alpha, theta, out, detail) &
        bind(C, name="rm_aerobasic_joukowski_cp_f32") result(rc)
      import
      real(c_float), value :: mux
      real(c_float), value :: muy
      real(c_float), value :: alpha
      real(c_float), value :: theta
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_joukowski_cp_f32
    function rm_aerobasic_lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work, work_len, out, &
        detail) &
        bind(C, name="rm_aerobasic_lifting_line") result(rc)
      import
      real(c_double), value :: aspect_ratio
      real(c_double), value :: taper
      real(c_double), value :: alpha_root
      real(c_double), value :: washout
      real(c_double), value :: a0
      integer(c_size_t), value :: n
      real(c_double), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_lifting_line
    function rm_aerobasic_lifting_line_f32(aspect_ratio, taper, alpha_root, washout, a0, n, work, work_len, out, &
        detail) &
        bind(C, name="rm_aerobasic_lifting_line_f32") result(rc)
      import
      real(c_float), value :: aspect_ratio
      real(c_float), value :: taper
      real(c_float), value :: alpha_root
      real(c_float), value :: washout
      real(c_float), value :: a0
      integer(c_size_t), value :: n
      real(c_float), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_lifting_line_f32
    function rm_aerobasic_elliptic_wing(aspect_ratio, a0, alpha, out, detail) &
        bind(C, name="rm_aerobasic_elliptic_wing") result(rc)
      import
      real(c_double), value :: aspect_ratio
      real(c_double), value :: a0
      real(c_double), value :: alpha
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_elliptic_wing
    function rm_aerobasic_elliptic_wing_f32(aspect_ratio, a0, alpha, out, detail) &
        bind(C, name="rm_aerobasic_elliptic_wing_f32") result(rc)
      import
      real(c_float), value :: aspect_ratio
      real(c_float), value :: a0
      real(c_float), value :: alpha
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_elliptic_wing_f32
    function rm_aerobasic_naca5_constants(design_cl, p, out, detail) &
        bind(C, name="rm_aerobasic_naca5_constants") result(rc)
      import
      real(c_double), value :: design_cl
      real(c_double), value :: p
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_constants
    function rm_aerobasic_naca5_constants_f32(design_cl, p, out, detail) &
        bind(C, name="rm_aerobasic_naca5_constants_f32") result(rc)
      import
      real(c_float), value :: design_cl
      real(c_float), value :: p
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_constants_f32
    function rm_aerobasic_naca5_camber(design_cl, p, x, out, detail) &
        bind(C, name="rm_aerobasic_naca5_camber") result(rc)
      import
      real(c_double), value :: design_cl
      real(c_double), value :: p
      real(c_double), value :: x
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_camber
    function rm_aerobasic_naca5_camber_f32(design_cl, p, x, out, detail) &
        bind(C, name="rm_aerobasic_naca5_camber_f32") result(rc)
      import
      real(c_float), value :: design_cl
      real(c_float), value :: p
      real(c_float), value :: x
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_camber_f32
    function rm_aerobasic_naca5_surface(design_cl, p, t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca5_surface") result(rc)
      import
      real(c_double), value :: design_cl
      real(c_double), value :: p
      real(c_double), value :: t
      real(c_double), value :: x
      integer(c_int32_t), value :: te
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_surface
    function rm_aerobasic_naca5_surface_f32(design_cl, p, t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca5_surface_f32") result(rc)
      import
      real(c_float), value :: design_cl
      real(c_float), value :: p
      real(c_float), value :: t
      real(c_float), value :: x
      integer(c_int32_t), value :: te
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_surface_f32
    function rm_aerobasic_naca4_nodes(m, p, t, te, out, out_len, detail) &
        bind(C, name="rm_aerobasic_naca4_nodes") result(rc)
      import
      real(c_double), value :: m
      real(c_double), value :: p
      real(c_double), value :: t
      integer(c_int32_t), value :: te
      real(c_double), intent(inout) :: out(*)
      integer(c_size_t), value :: out_len
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_nodes
    function rm_aerobasic_naca4_nodes_f32(m, p, t, te, out, out_len, detail) &
        bind(C, name="rm_aerobasic_naca4_nodes_f32") result(rc)
      import
      real(c_float), value :: m
      real(c_float), value :: p
      real(c_float), value :: t
      integer(c_int32_t), value :: te
      real(c_float), intent(inout) :: out(*)
      integer(c_size_t), value :: out_len
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca4_nodes_f32
    function rm_aerobasic_hess_smith(nodes, nodes_len, alpha, work, work_len, cp, cp_len, out, detail) &
        bind(C, name="rm_aerobasic_hess_smith") result(rc)
      import
      real(c_double), intent(in) :: nodes(*)
      integer(c_size_t), value :: nodes_len
      real(c_double), value :: alpha
      real(c_double), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_double), intent(inout) :: cp(*)
      integer(c_size_t), value :: cp_len
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_hess_smith
    function rm_aerobasic_hess_smith_f32(nodes, nodes_len, alpha, work, work_len, cp, cp_len, out, detail) &
        bind(C, name="rm_aerobasic_hess_smith_f32") result(rc)
      import
      real(c_float), intent(in) :: nodes(*)
      integer(c_size_t), value :: nodes_len
      real(c_float), value :: alpha
      real(c_float), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_float), intent(inout) :: cp(*)
      integer(c_size_t), value :: cp_len
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_hess_smith_f32
    function rm_aerobasic_thin_naca4(m, p, alpha, out, detail) &
        bind(C, name="rm_aerobasic_thin_naca4") result(rc)
      import
      real(c_double), value :: m
      real(c_double), value :: p
      real(c_double), value :: alpha
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thin_naca4
    function rm_aerobasic_thin_naca4_f32(m, p, alpha, out, detail) &
        bind(C, name="rm_aerobasic_thin_naca4_f32") result(rc)
      import
      real(c_float), value :: m
      real(c_float), value :: p
      real(c_float), value :: alpha
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thin_naca4_f32
    function rm_aerobasic_thin_naca4_fourier(m, p, n, out, detail) &
        bind(C, name="rm_aerobasic_thin_naca4_fourier") result(rc)
      import
      real(c_double), value :: m
      real(c_double), value :: p
      integer(c_int32_t), value :: n
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thin_naca4_fourier
    function rm_aerobasic_thin_naca4_fourier_f32(m, p, n, out, detail) &
        bind(C, name="rm_aerobasic_thin_naca4_fourier_f32") result(rc)
      import
      real(c_float), value :: m
      real(c_float), value :: p
      integer(c_int32_t), value :: n
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thin_naca4_fourier_f32
    function rm_aerobasic_vlm(aspect_ratio, taper, sweep, alpha, n, work, work_len, out, detail) &
        bind(C, name="rm_aerobasic_vlm") result(rc)
      import
      real(c_double), value :: aspect_ratio
      real(c_double), value :: taper
      real(c_double), value :: sweep
      real(c_double), value :: alpha
      integer(c_size_t), value :: n
      real(c_double), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_vlm
    function rm_aerobasic_vlm_f32(aspect_ratio, taper, sweep, alpha, n, work, work_len, out, detail) &
        bind(C, name="rm_aerobasic_vlm_f32") result(rc)
      import
      real(c_float), value :: aspect_ratio
      real(c_float), value :: taper
      real(c_float), value :: sweep
      real(c_float), value :: alpha
      integer(c_size_t), value :: n
      real(c_float), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_vlm_f32
    function rm_aerobasic_naca5_reflex_constants(designation, out, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_constants") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_reflex_constants
    function rm_aerobasic_naca5_reflex_constants_f32(designation, out, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_constants_f32") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_reflex_constants_f32
    function rm_aerobasic_naca5_reflex_camber(designation, design_cl, x, out, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_camber") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_double), value :: design_cl
      real(c_double), value :: x
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_reflex_camber
    function rm_aerobasic_naca5_reflex_camber_f32(designation, design_cl, x, out, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_camber_f32") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_float), value :: design_cl
      real(c_float), value :: x
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_reflex_camber_f32
    function rm_aerobasic_naca5_reflex_surface(designation, design_cl, t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_surface") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_double), value :: design_cl
      real(c_double), value :: t
      real(c_double), value :: x
      integer(c_int32_t), value :: te
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_reflex_surface
    function rm_aerobasic_naca5_reflex_surface_f32(designation, design_cl, t, x, te, out, detail) &
        bind(C, name="rm_aerobasic_naca5_reflex_surface_f32") result(rc)
      import
      integer(c_int32_t), value :: designation
      real(c_float), value :: design_cl
      real(c_float), value :: t
      real(c_float), value :: x
      integer(c_int32_t), value :: te
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca5_reflex_surface_f32
    function rm_aerobasic_naca6_mean_line(a, design_cl, x, out, detail) &
        bind(C, name="rm_aerobasic_naca6_mean_line") result(rc)
      import
      real(c_double), value :: a
      real(c_double), value :: design_cl
      real(c_double), value :: x
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_mean_line
    function rm_aerobasic_naca6_mean_line_f32(a, design_cl, x, out, detail) &
        bind(C, name="rm_aerobasic_naca6_mean_line_f32") result(rc)
      import
      real(c_float), value :: a
      real(c_float), value :: design_cl
      real(c_float), value :: x
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_mean_line_f32
    function rm_aerobasic_naca6_mean_line_g_h(a, out, detail) &
        bind(C, name="rm_aerobasic_naca6_mean_line_g_h") result(rc)
      import
      real(c_double), value :: a
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_mean_line_g_h
    function rm_aerobasic_naca6_mean_line_g_h_f32(a, out, detail) &
        bind(C, name="rm_aerobasic_naca6_mean_line_g_h_f32") result(rc)
      import
      real(c_float), value :: a
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_mean_line_g_h_f32
    function rm_aerobasic_naca6_thickness(family, t, x, out, detail) &
        bind(C, name="rm_aerobasic_naca6_thickness") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_double), value :: t
      real(c_double), value :: x
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_thickness
    function rm_aerobasic_naca6_thickness_f32(family, t, x, out, detail) &
        bind(C, name="rm_aerobasic_naca6_thickness_f32") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_float), value :: t
      real(c_float), value :: x
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_thickness_f32
    function rm_aerobasic_naca6_thickness_max(family, out, detail) &
        bind(C, name="rm_aerobasic_naca6_thickness_max") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_thickness_max
    function rm_aerobasic_naca6_thickness_max_f32(family, out, detail) &
        bind(C, name="rm_aerobasic_naca6_thickness_max_f32") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_thickness_max_f32
    function rm_aerobasic_naca6_leading_edge_radius(family, t, out, detail) &
        bind(C, name="rm_aerobasic_naca6_leading_edge_radius") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_double), value :: t
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_leading_edge_radius
    function rm_aerobasic_naca6_leading_edge_radius_f32(family, t, out, detail) &
        bind(C, name="rm_aerobasic_naca6_leading_edge_radius_f32") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_float), value :: t
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_leading_edge_radius_f32
    function rm_aerobasic_naca6_surface(family, t, a, design_cl, x, out, detail) &
        bind(C, name="rm_aerobasic_naca6_surface") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_double), value :: t
      real(c_double), value :: a
      real(c_double), value :: design_cl
      real(c_double), value :: x
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_surface
    function rm_aerobasic_naca6_surface_f32(family, t, a, design_cl, x, out, detail) &
        bind(C, name="rm_aerobasic_naca6_surface_f32") result(rc)
      import
      integer(c_int32_t), value :: family
      real(c_float), value :: t
      real(c_float), value :: a
      real(c_float), value :: design_cl
      real(c_float), value :: x
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_naca6_surface_f32
    function rm_aerobasic_standard_atmosphere(h, out, detail) &
        bind(C, name="rm_aerobasic_standard_atmosphere") result(rc)
      import
      real(c_double), value :: h
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_standard_atmosphere
    function rm_aerobasic_standard_atmosphere_f32(h, out, detail) &
        bind(C, name="rm_aerobasic_standard_atmosphere_f32") result(rc)
      import
      real(c_float), value :: h
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_standard_atmosphere_f32
    function rm_aerobasic_geopotential_altitude(z, r0, out, detail) &
        bind(C, name="rm_aerobasic_geopotential_altitude") result(rc)
      import
      real(c_double), value :: z
      real(c_double), value :: r0
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_geopotential_altitude
    function rm_aerobasic_geopotential_altitude_f32(z, r0, out, detail) &
        bind(C, name="rm_aerobasic_geopotential_altitude_f32") result(rc)
      import
      real(c_float), value :: z
      real(c_float), value :: r0
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_geopotential_altitude_f32
    function rm_aerobasic_geometric_altitude(h, r0, out, detail) &
        bind(C, name="rm_aerobasic_geometric_altitude") result(rc)
      import
      real(c_double), value :: h
      real(c_double), value :: r0
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_geometric_altitude
    function rm_aerobasic_geometric_altitude_f32(h, r0, out, detail) &
        bind(C, name="rm_aerobasic_geometric_altitude_f32") result(rc)
      import
      real(c_float), value :: h
      real(c_float), value :: r0
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_geometric_altitude_f32
    function rm_aerobasic_pressure_altitude(p, out, detail) &
        bind(C, name="rm_aerobasic_pressure_altitude") result(rc)
      import
      real(c_double), value :: p
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_pressure_altitude
    function rm_aerobasic_pressure_altitude_f32(p, out, detail) &
        bind(C, name="rm_aerobasic_pressure_altitude_f32") result(rc)
      import
      real(c_float), value :: p
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_pressure_altitude_f32
    function rm_aerobasic_density_altitude(rho, out, detail) &
        bind(C, name="rm_aerobasic_density_altitude") result(rc)
      import
      real(c_double), value :: rho
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_density_altitude
    function rm_aerobasic_density_altitude_f32(rho, out, detail) &
        bind(C, name="rm_aerobasic_density_altitude_f32") result(rc)
      import
      real(c_float), value :: rho
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_density_altitude_f32
    function rm_aerobasic_prandtl_glauert(value, mach, out, detail) &
        bind(C, name="rm_aerobasic_prandtl_glauert") result(rc)
      import
      real(c_double), value :: value
      real(c_double), value :: mach
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_prandtl_glauert
    function rm_aerobasic_prandtl_glauert_f32(value, mach, out, detail) &
        bind(C, name="rm_aerobasic_prandtl_glauert_f32") result(rc)
      import
      real(c_float), value :: value
      real(c_float), value :: mach
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_prandtl_glauert_f32
    function rm_aerobasic_kp_delta_star_ratio(lambda, out, detail) &
        bind(C, name="rm_aerobasic_kp_delta_star_ratio") result(rc)
      import
      real(c_double), value :: lambda
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kp_delta_star_ratio
    function rm_aerobasic_kp_delta_star_ratio_f32(lambda, out, detail) &
        bind(C, name="rm_aerobasic_kp_delta_star_ratio_f32") result(rc)
      import
      real(c_float), value :: lambda
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kp_delta_star_ratio_f32
    function rm_aerobasic_kp_theta_ratio(lambda, out, detail) &
        bind(C, name="rm_aerobasic_kp_theta_ratio") result(rc)
      import
      real(c_double), value :: lambda
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kp_theta_ratio
    function rm_aerobasic_kp_theta_ratio_f32(lambda, out, detail) &
        bind(C, name="rm_aerobasic_kp_theta_ratio_f32") result(rc)
      import
      real(c_float), value :: lambda
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kp_theta_ratio_f32
    function rm_aerobasic_kp_wall_shear_parameter(lambda, out, detail) &
        bind(C, name="rm_aerobasic_kp_wall_shear_parameter") result(rc)
      import
      real(c_double), value :: lambda
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kp_wall_shear_parameter
    function rm_aerobasic_kp_wall_shear_parameter_f32(lambda, out, detail) &
        bind(C, name="rm_aerobasic_kp_wall_shear_parameter_f32") result(rc)
      import
      real(c_float), value :: lambda
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kp_wall_shear_parameter_f32
    function rm_aerobasic_ludwieg_tillmann_cf(h, re_theta, out, detail) &
        bind(C, name="rm_aerobasic_ludwieg_tillmann_cf") result(rc)
      import
      real(c_double), value :: h, re_theta
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_ludwieg_tillmann_cf
    function rm_aerobasic_ludwieg_tillmann_cf_f32(h, re_theta, out, detail) &
        bind(C, name="rm_aerobasic_ludwieg_tillmann_cf_f32") result(rc)
      import
      real(c_float), value :: h, re_theta
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_ludwieg_tillmann_cf_f32
    function rm_aerobasic_thwaites_lambda(theta, nu, dudx, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_lambda") result(rc)
      import
      real(c_double), value :: theta, nu, dudx
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_lambda
    function rm_aerobasic_thwaites_lambda_f32(theta, nu, dudx, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_lambda_f32") result(rc)
      import
      real(c_float), value :: theta, nu, dudx
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_lambda_f32
    function rm_aerobasic_thwaites_theta(x, u, len, nu, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_theta") result(rc)
      import
      real(c_double), intent(in) :: x(*), u(*)
      integer(c_size_t), value :: len
      real(c_double), value :: nu
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_theta
    function rm_aerobasic_thwaites_theta_f32(x, u, len, nu, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_theta_f32") result(rc)
      import
      real(c_float), intent(in) :: x(*), u(*)
      integer(c_size_t), value :: len
      real(c_float), value :: nu
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_theta_f32
    function rm_aerobasic_vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, &
        dihedral, camber_slope, camber_slope_len, moment_ref, work, work_len, out, detail) &
        bind(C, name="rm_aerobasic_vlm_general") result(rc)
      import
      real(c_double), value :: aspect_ratio
      real(c_double), value :: taper
      real(c_double), value :: sweep
      real(c_double), value :: alpha
      integer(c_size_t), value :: strips
      integer(c_size_t), value :: rows
      integer(c_int32_t), value :: spacing
      real(c_double), value :: dihedral
      real(c_double), intent(in) :: camber_slope(*)
      integer(c_size_t), value :: camber_slope_len
      real(c_double), intent(in) :: moment_ref(*)
      real(c_double), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_vlm_general
    function rm_aerobasic_vlm_general_f32(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, &
        dihedral, camber_slope, camber_slope_len, moment_ref, work, work_len, out, detail) &
        bind(C, name="rm_aerobasic_vlm_general_f32") result(rc)
      import
      real(c_float), value :: aspect_ratio
      real(c_float), value :: taper
      real(c_float), value :: sweep
      real(c_float), value :: alpha
      integer(c_size_t), value :: strips
      integer(c_size_t), value :: rows
      integer(c_int32_t), value :: spacing
      real(c_float), value :: dihedral
      real(c_float), intent(in) :: camber_slope(*)
      integer(c_size_t), value :: camber_slope_len
      real(c_float), intent(in) :: moment_ref(*)
      real(c_float), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_vlm_general_f32
    function rm_aerobasic_lifting_line_general(aspect_ratio, taper, alpha, alpha_len, a0, work, &
        work_len, out, detail) &
        bind(C, name="rm_aerobasic_lifting_line_general") result(rc)
      import
      real(c_double), value :: aspect_ratio
      real(c_double), value :: taper
      real(c_double), intent(in) :: alpha(*)
      integer(c_size_t), value :: alpha_len
      real(c_double), value :: a0
      real(c_double), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_lifting_line_general
    function rm_aerobasic_lifting_line_general_f32(aspect_ratio, taper, alpha, alpha_len, a0, work, &
        work_len, out, detail) &
        bind(C, name="rm_aerobasic_lifting_line_general_f32") result(rc)
      import
      real(c_float), value :: aspect_ratio
      real(c_float), value :: taper
      real(c_float), intent(in) :: alpha(*)
      integer(c_size_t), value :: alpha_len
      real(c_float), value :: a0
      real(c_float), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_lifting_line_general_f32
    function rm_aerobasic_lifting_line_nonlinear(aspect_ratio, taper, alpha, alpha_len, section, &
        context, damping, tolerance, max_steps, work, work_len, out, detail) &
        bind(C, name="rm_aerobasic_lifting_line_nonlinear") result(rc)
      import
      real(c_double), value :: aspect_ratio
      real(c_double), value :: taper
      real(c_double), intent(in) :: alpha(*)
      integer(c_size_t), value :: alpha_len
      type(c_funptr), value :: section
      type(c_ptr), value :: context
      real(c_double), value :: damping
      real(c_double), value :: tolerance
      integer(c_int32_t), value :: max_steps
      real(c_double), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_lifting_line_nonlinear
    function rm_aerobasic_lifting_line_nonlinear_f32(aspect_ratio, taper, alpha, alpha_len, &
        section, context, damping, tolerance, max_steps, work, work_len, out, detail) &
        bind(C, name="rm_aerobasic_lifting_line_nonlinear_f32") result(rc)
      import
      real(c_float), value :: aspect_ratio
      real(c_float), value :: taper
      real(c_float), intent(in) :: alpha(*)
      integer(c_size_t), value :: alpha_len
      type(c_funptr), value :: section
      type(c_ptr), value :: context
      real(c_float), value :: damping
      real(c_float), value :: tolerance
      integer(c_int32_t), value :: max_steps
      real(c_float), intent(inout) :: work(*)
      integer(c_size_t), value :: work_len
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_lifting_line_nonlinear_f32
    function rm_aerobasic_error_kind(code) &
        bind(C, name="rm_aerobasic_error_kind") result(rc)
      import
      integer(c_int32_t), value :: code
      integer(c_int32_t) :: rc
    end function rm_aerobasic_error_kind
    function c_error_kind_name(code) bind(C, name="rm_aerobasic_error_kind_name") result(p)
      import
      integer(c_int32_t), value :: code
      type(c_ptr) :: p
    end function c_error_kind_name
    function c_version() bind(C, name="rm_aerobasic_version") result(p)
      import
      type(c_ptr) :: p
    end function c_version
    function c_strlen(s) bind(C, name="strlen") result(n)
      import
      type(c_ptr), value :: s
      integer(c_size_t) :: n
    end function c_strlen
  end interface

  interface
    function rm_aerobasic_cas_from_mach(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_mach") result(rc)
      import
      real(c_double), value :: mach, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_mach
    function rm_aerobasic_cas_from_mach_f32(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_mach_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_mach_f32
    function rm_aerobasic_cas_from_mach_at_altitude(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_mach_at_altitude") result(rc)
      import
      real(c_double), value :: mach, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_mach_at_altitude
    function rm_aerobasic_cas_from_mach_at_altitude_f32(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_mach_at_altitude_f32") result(rc)
      import
      real(c_float), value :: mach, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_mach_at_altitude_f32
    function rm_aerobasic_cas_from_tas(tas, static_pressure, temperature, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_tas") result(rc)
      import
      real(c_double), value :: tas, static_pressure, temperature
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_tas
    function rm_aerobasic_cas_from_tas_f32(tas, static_pressure, temperature, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_tas_f32") result(rc)
      import
      real(c_float), value :: tas, static_pressure, temperature
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_tas_f32
    function rm_aerobasic_cas_from_tas_at_altitude(tas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_tas_at_altitude") result(rc)
      import
      real(c_double), value :: tas, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_tas_at_altitude
    function rm_aerobasic_cas_from_tas_at_altitude_f32(tas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_cas_from_tas_at_altitude_f32") result(rc)
      import
      real(c_float), value :: tas, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_cas_from_tas_at_altitude_f32
    function rm_aerobasic_compressibility_ratio(mach, out, detail) &
        bind(C, name="rm_aerobasic_compressibility_ratio") result(rc)
      import
      real(c_double), value :: mach
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_compressibility_ratio
    function rm_aerobasic_compressibility_ratio_f32(mach, out, detail) &
        bind(C, name="rm_aerobasic_compressibility_ratio_f32") result(rc)
      import
      real(c_float), value :: mach
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_compressibility_ratio_f32
    function rm_aerobasic_dynamic_pressure(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure") result(rc)
      import
      real(c_double), value :: mach, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure
    function rm_aerobasic_dynamic_pressure_f32(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_f32
    function rm_aerobasic_dynamic_pressure_at_altitude(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_at_altitude") result(rc)
      import
      real(c_double), value :: mach, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_at_altitude
    function rm_aerobasic_dynamic_pressure_at_altitude_f32(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_at_altitude_f32") result(rc)
      import
      real(c_float), value :: mach, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_at_altitude_f32
    function rm_aerobasic_dynamic_pressure_from_tas(tas, density, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_from_tas") result(rc)
      import
      real(c_double), value :: tas, density
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_from_tas
    function rm_aerobasic_dynamic_pressure_from_tas_f32(tas, density, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_from_tas_f32") result(rc)
      import
      real(c_float), value :: tas, density
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_from_tas_f32
    function rm_aerobasic_dynamic_pressure_gamma(mach, static_pressure, gamma, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_gamma") result(rc)
      import
      real(c_double), value :: mach, static_pressure, gamma
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_gamma
    function rm_aerobasic_dynamic_pressure_gamma_f32(mach, static_pressure, gamma, out, detail) &
        bind(C, name="rm_aerobasic_dynamic_pressure_gamma_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure, gamma
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_dynamic_pressure_gamma_f32
    function rm_aerobasic_eas_from_cas(cas, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_cas") result(rc)
      import
      real(c_double), value :: cas, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_cas
    function rm_aerobasic_eas_from_cas_f32(cas, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_cas_f32") result(rc)
      import
      real(c_float), value :: cas, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_cas_f32
    function rm_aerobasic_eas_from_cas_at_altitude(cas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_cas_at_altitude") result(rc)
      import
      real(c_double), value :: cas, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_cas_at_altitude
    function rm_aerobasic_eas_from_cas_at_altitude_f32(cas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_cas_at_altitude_f32") result(rc)
      import
      real(c_float), value :: cas, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_cas_at_altitude_f32
    function rm_aerobasic_eas_from_mach(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_mach") result(rc)
      import
      real(c_double), value :: mach, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_mach
    function rm_aerobasic_eas_from_mach_f32(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_mach_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_mach_f32
    function rm_aerobasic_eas_from_tas(tas, density, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_tas") result(rc)
      import
      real(c_double), value :: tas, density
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_tas
    function rm_aerobasic_eas_from_tas_f32(tas, density, out, detail) &
        bind(C, name="rm_aerobasic_eas_from_tas_f32") result(rc)
      import
      real(c_float), value :: tas, density
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_eas_from_tas_f32
    function rm_aerobasic_feet_to_m(feet, out, detail) &
        bind(C, name="rm_aerobasic_feet_to_m") result(rc)
      import
      real(c_double), value :: feet
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_feet_to_m
    function rm_aerobasic_feet_to_m_f32(feet, out, detail) &
        bind(C, name="rm_aerobasic_feet_to_m_f32") result(rc)
      import
      real(c_float), value :: feet
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_feet_to_m_f32
    function rm_aerobasic_head_entrainment_f_cb(h1, out, detail) &
        bind(C, name="rm_aerobasic_head_entrainment_f_cb") result(rc)
      import
      real(c_double), value :: h1
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_head_entrainment_f_cb
    function rm_aerobasic_head_entrainment_f_cb_f32(h1, out, detail) &
        bind(C, name="rm_aerobasic_head_entrainment_f_cb_f32") result(rc)
      import
      real(c_float), value :: h1
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_head_entrainment_f_cb_f32
    function rm_aerobasic_head_h1_cb(h, out, detail) &
        bind(C, name="rm_aerobasic_head_h1_cb") result(rc)
      import
      real(c_double), value :: h
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_head_h1_cb
    function rm_aerobasic_head_h1_cb_f32(h, out, detail) &
        bind(C, name="rm_aerobasic_head_h1_cb_f32") result(rc)
      import
      real(c_float), value :: h
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_head_h1_cb_f32
    function rm_aerobasic_impact_pressure(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_impact_pressure") result(rc)
      import
      real(c_double), value :: mach, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_impact_pressure
    function rm_aerobasic_impact_pressure_f32(mach, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_impact_pressure_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_impact_pressure_f32
    function rm_aerobasic_impact_pressure_at_altitude(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_impact_pressure_at_altitude") result(rc)
      import
      real(c_double), value :: mach, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_impact_pressure_at_altitude
    function rm_aerobasic_impact_pressure_at_altitude_f32(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_impact_pressure_at_altitude_f32") result(rc)
      import
      real(c_float), value :: mach, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_impact_pressure_at_altitude_f32
    function rm_aerobasic_impact_pressure_gamma(mach, static_pressure, gamma, out, detail) &
        bind(C, name="rm_aerobasic_impact_pressure_gamma") result(rc)
      import
      real(c_double), value :: mach, static_pressure, gamma
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_impact_pressure_gamma
    function rm_aerobasic_impact_pressure_gamma_f32(mach, static_pressure, gamma, out, detail) &
        bind(C, name="rm_aerobasic_impact_pressure_gamma_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure, gamma
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_impact_pressure_gamma_f32
    function rm_aerobasic_knots_to_ms(knots, out, detail) &
        bind(C, name="rm_aerobasic_knots_to_ms") result(rc)
      import
      real(c_double), value :: knots
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_knots_to_ms
    function rm_aerobasic_knots_to_ms_f32(knots, out, detail) &
        bind(C, name="rm_aerobasic_knots_to_ms_f32") result(rc)
      import
      real(c_float), value :: knots
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_knots_to_ms_f32
    function rm_aerobasic_mach_from_cas(cas, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_cas") result(rc)
      import
      real(c_double), value :: cas, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_cas
    function rm_aerobasic_mach_from_cas_f32(cas, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_cas_f32") result(rc)
      import
      real(c_float), value :: cas, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_cas_f32
    function rm_aerobasic_mach_from_cas_at_altitude(cas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_cas_at_altitude") result(rc)
      import
      real(c_double), value :: cas, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_cas_at_altitude
    function rm_aerobasic_mach_from_cas_at_altitude_f32(cas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_cas_at_altitude_f32") result(rc)
      import
      real(c_float), value :: cas, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_cas_at_altitude_f32
    function rm_aerobasic_mach_from_impact_pressure(qc, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_impact_pressure") result(rc)
      import
      real(c_double), value :: qc, static_pressure
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_impact_pressure
    function rm_aerobasic_mach_from_impact_pressure_f32(qc, static_pressure, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_impact_pressure_f32") result(rc)
      import
      real(c_float), value :: qc, static_pressure
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_impact_pressure_f32
    function rm_aerobasic_mach_from_impact_pressure_gamma(qc, static_pressure, gamma, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_impact_pressure_gamma") result(rc)
      import
      real(c_double), value :: qc, static_pressure, gamma
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_impact_pressure_gamma
    function rm_aerobasic_mach_from_impact_pressure_gamma_f32(qc, static_pressure, gamma, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_impact_pressure_gamma_f32") result(rc)
      import
      real(c_float), value :: qc, static_pressure, gamma
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_impact_pressure_gamma_f32
    function rm_aerobasic_mach_from_tas(tas, temperature, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_tas") result(rc)
      import
      real(c_double), value :: tas, temperature
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_tas
    function rm_aerobasic_mach_from_tas_f32(tas, temperature, out, detail) &
        bind(C, name="rm_aerobasic_mach_from_tas_f32") result(rc)
      import
      real(c_float), value :: tas, temperature
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_mach_from_tas_f32
    function rm_aerobasic_reynolds_number(density, speed, length, mu, out, detail) &
        bind(C, name="rm_aerobasic_reynolds_number") result(rc)
      import
      real(c_double), value :: density, speed, length, mu
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_reynolds_number
    function rm_aerobasic_reynolds_number_f32(density, speed, length, mu, out, detail) &
        bind(C, name="rm_aerobasic_reynolds_number_f32") result(rc)
      import
      real(c_float), value :: density, speed, length, mu
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_reynolds_number_f32
    function rm_aerobasic_reynolds_per_length(mach, static_pressure, temperature, mu, out, detail) &
        bind(C, name="rm_aerobasic_reynolds_per_length") result(rc)
      import
      real(c_double), value :: mach, static_pressure, temperature, mu
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_reynolds_per_length
    function rm_aerobasic_reynolds_per_length_f32(mach, static_pressure, temperature, mu, out, detail) &
        bind(C, name="rm_aerobasic_reynolds_per_length_f32") result(rc)
      import
      real(c_float), value :: mach, static_pressure, temperature, mu
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_reynolds_per_length_f32
    function rm_aerobasic_static_temperature(total_temperature, mach, recovery_factor, out, detail) &
        bind(C, name="rm_aerobasic_static_temperature") result(rc)
      import
      real(c_double), value :: total_temperature, mach, recovery_factor
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_static_temperature
    function rm_aerobasic_static_temperature_f32(total_temperature, mach, recovery_factor, out, detail) &
        bind(C, name="rm_aerobasic_static_temperature_f32") result(rc)
      import
      real(c_float), value :: total_temperature, mach, recovery_factor
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_static_temperature_f32
    function rm_aerobasic_sutherland_viscosity(t, mu_ref, t_ref, s, out, detail) &
        bind(C, name="rm_aerobasic_sutherland_viscosity") result(rc)
      import
      real(c_double), value :: t, mu_ref, t_ref, s
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_sutherland_viscosity
    function rm_aerobasic_sutherland_viscosity_f32(t, mu_ref, t_ref, s, out, detail) &
        bind(C, name="rm_aerobasic_sutherland_viscosity_f32") result(rc)
      import
      real(c_float), value :: t, mu_ref, t_ref, s
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_sutherland_viscosity_f32
    function rm_aerobasic_tas_from_cas(cas, static_pressure, temperature, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_cas") result(rc)
      import
      real(c_double), value :: cas, static_pressure, temperature
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_cas
    function rm_aerobasic_tas_from_cas_f32(cas, static_pressure, temperature, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_cas_f32") result(rc)
      import
      real(c_float), value :: cas, static_pressure, temperature
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_cas_f32
    function rm_aerobasic_tas_from_cas_at_altitude(cas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_cas_at_altitude") result(rc)
      import
      real(c_double), value :: cas, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_cas_at_altitude
    function rm_aerobasic_tas_from_cas_at_altitude_f32(cas, altitude, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_cas_at_altitude_f32") result(rc)
      import
      real(c_float), value :: cas, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_cas_at_altitude_f32
    function rm_aerobasic_tas_from_eas(eas, density, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_eas") result(rc)
      import
      real(c_double), value :: eas, density
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_eas
    function rm_aerobasic_tas_from_eas_f32(eas, density, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_eas_f32") result(rc)
      import
      real(c_float), value :: eas, density
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_eas_f32
    function rm_aerobasic_tas_from_mach(mach, temperature, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_mach") result(rc)
      import
      real(c_double), value :: mach, temperature
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_mach
    function rm_aerobasic_tas_from_mach_f32(mach, temperature, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_mach_f32") result(rc)
      import
      real(c_float), value :: mach, temperature
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_mach_f32
    function rm_aerobasic_tas_from_mach_at_altitude(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_mach_at_altitude") result(rc)
      import
      real(c_double), value :: mach, altitude
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_mach_at_altitude
    function rm_aerobasic_tas_from_mach_at_altitude_f32(mach, altitude, out, detail) &
        bind(C, name="rm_aerobasic_tas_from_mach_at_altitude_f32") result(rc)
      import
      real(c_float), value :: mach, altitude
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_tas_from_mach_at_altitude_f32
    function rm_aerobasic_thwaites_h_cb(lambda, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_h_cb") result(rc)
      import
      real(c_double), value :: lambda
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_h_cb
    function rm_aerobasic_thwaites_h_cb_f32(lambda, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_h_cb_f32") result(rc)
      import
      real(c_float), value :: lambda
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_h_cb_f32
    function rm_aerobasic_thwaites_l_cb(lambda, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_l_cb") result(rc)
      import
      real(c_double), value :: lambda
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_l_cb
    function rm_aerobasic_thwaites_l_cb_f32(lambda, out, detail) &
        bind(C, name="rm_aerobasic_thwaites_l_cb_f32") result(rc)
      import
      real(c_float), value :: lambda
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_thwaites_l_cb_f32
    function rm_aerobasic_total_temperature(static_temperature, mach, recovery_factor, out, detail) &
        bind(C, name="rm_aerobasic_total_temperature") result(rc)
      import
      real(c_double), value :: static_temperature, mach, recovery_factor
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_total_temperature
    function rm_aerobasic_total_temperature_f32(static_temperature, mach, recovery_factor, out, detail) &
        bind(C, name="rm_aerobasic_total_temperature_f32") result(rc)
      import
      real(c_float), value :: static_temperature, mach, recovery_factor
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_total_temperature_f32
  end interface

  interface
    function rm_aerobasic_kinematic_viscosity(mu, density, out, detail) &
        bind(C, name="rm_aerobasic_kinematic_viscosity") result(rc)
      import
      real(c_double), value :: mu, density
      real(c_double), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kinematic_viscosity
    function rm_aerobasic_kinematic_viscosity_f32(mu, density, out, detail) &
        bind(C, name="rm_aerobasic_kinematic_viscosity_f32") result(rc)
      import
      real(c_float), value :: mu, density
      real(c_float), intent(inout) :: out(*)
      type(rm_aerobasic_detail), intent(inout) :: detail
      integer(c_int32_t) :: rc
    end function rm_aerobasic_kinematic_viscosity_f32
  end interface

  public :: aerobasic_version, aerobasic_error_kind_name, aerobasic_kind
  public :: aerobasic_solve_dense, aerobasic_lifting_line, aerobasic_vlm
  public :: aerobasic_naca4_nodes, aerobasic_hess_smith
  public :: aerobasic_naca4_thickness, aerobasic_naca4_camber, aerobasic_naca4_surface
  public :: aerobasic_naca4_thickness_max, aerobasic_joukowski_point, aerobasic_joukowski_lift
  public :: aerobasic_joukowski_cp, aerobasic_elliptic_wing, aerobasic_naca5_constants
  public :: aerobasic_naca5_camber, aerobasic_naca5_surface, aerobasic_thin_naca4
  public :: aerobasic_thin_naca4_fourier
  public :: rm_aerobasic_naca5_reflex_constants, rm_aerobasic_naca5_reflex_constants_f32
  public :: rm_aerobasic_naca5_reflex_camber, rm_aerobasic_naca5_reflex_camber_f32
  public :: rm_aerobasic_naca5_reflex_surface, rm_aerobasic_naca5_reflex_surface_f32
  public :: rm_aerobasic_naca6_mean_line, rm_aerobasic_naca6_mean_line_f32
  public :: rm_aerobasic_naca6_mean_line_g_h, rm_aerobasic_naca6_mean_line_g_h_f32
  public :: rm_aerobasic_naca6_thickness, rm_aerobasic_naca6_thickness_f32
  public :: rm_aerobasic_naca6_thickness_max, rm_aerobasic_naca6_thickness_max_f32
  public :: rm_aerobasic_naca6_leading_edge_radius, rm_aerobasic_naca6_leading_edge_radius_f32
  public :: rm_aerobasic_naca6_surface, rm_aerobasic_naca6_surface_f32
  public :: aerobasic_naca6_thickness, aerobasic_naca6_thickness_max
  public :: aerobasic_naca6_leading_edge_radius, aerobasic_naca6_surface
  public :: rm_aerobasic_vlm_general, rm_aerobasic_vlm_general_f32
  public :: rm_aerobasic_lifting_line_general, rm_aerobasic_lifting_line_general_f32
  public :: rm_aerobasic_lifting_line_nonlinear, rm_aerobasic_lifting_line_nonlinear_f32
  public :: aerobasic_naca5_reflex_constants, aerobasic_naca5_reflex_camber, aerobasic_naca5_reflex_surface
  public :: aerobasic_naca6_mean_line, aerobasic_naca6_mean_line_g_h, aerobasic_vlm_general
  public :: aerobasic_lifting_line_general, aerobasic_lifting_line_nonlinear
  public :: rm_aerobasic_kp_delta_star_ratio, rm_aerobasic_kp_delta_star_ratio_f32
  public :: rm_aerobasic_kp_theta_ratio, rm_aerobasic_kp_theta_ratio_f32
  public :: rm_aerobasic_kp_wall_shear_parameter, rm_aerobasic_kp_wall_shear_parameter_f32
  public :: rm_aerobasic_ludwieg_tillmann_cf, rm_aerobasic_ludwieg_tillmann_cf_f32
  public :: rm_aerobasic_thwaites_lambda, rm_aerobasic_thwaites_lambda_f32
  public :: rm_aerobasic_thwaites_theta, rm_aerobasic_thwaites_theta_f32
  public :: aerobasic_kp_delta_star_ratio, aerobasic_kp_theta_ratio, aerobasic_kp_wall_shear_parameter
  public :: aerobasic_ludwieg_tillmann_cf, aerobasic_thwaites_lambda, aerobasic_thwaites_theta
  public :: rm_aerobasic_solve_dense, rm_aerobasic_solve_dense_f32
  public :: rm_aerobasic_naca4_thickness, rm_aerobasic_naca4_thickness_f32
  public :: rm_aerobasic_naca4_camber, rm_aerobasic_naca4_camber_f32
  public :: rm_aerobasic_naca4_surface, rm_aerobasic_naca4_surface_f32
  public :: rm_aerobasic_naca4_thickness_max, rm_aerobasic_naca4_thickness_max_f32
  public :: rm_aerobasic_joukowski_point, rm_aerobasic_joukowski_point_f32
  public :: rm_aerobasic_joukowski_lift, rm_aerobasic_joukowski_lift_f32
  public :: rm_aerobasic_joukowski_cp, rm_aerobasic_joukowski_cp_f32
  public :: rm_aerobasic_lifting_line, rm_aerobasic_lifting_line_f32
  public :: rm_aerobasic_elliptic_wing, rm_aerobasic_elliptic_wing_f32
  public :: rm_aerobasic_naca5_constants, rm_aerobasic_naca5_constants_f32
  public :: rm_aerobasic_naca5_camber, rm_aerobasic_naca5_camber_f32
  public :: rm_aerobasic_naca5_surface, rm_aerobasic_naca5_surface_f32
  public :: rm_aerobasic_naca4_nodes, rm_aerobasic_naca4_nodes_f32
  public :: rm_aerobasic_hess_smith, rm_aerobasic_hess_smith_f32
  public :: rm_aerobasic_thin_naca4, rm_aerobasic_thin_naca4_f32
  public :: rm_aerobasic_thin_naca4_fourier, rm_aerobasic_thin_naca4_fourier_f32
  public :: rm_aerobasic_vlm, rm_aerobasic_vlm_f32, rm_aerobasic_error_kind
  public :: rm_aerobasic_standard_atmosphere, rm_aerobasic_standard_atmosphere_f32
  public :: rm_aerobasic_geopotential_altitude, rm_aerobasic_geopotential_altitude_f32
  public :: rm_aerobasic_geometric_altitude, rm_aerobasic_geometric_altitude_f32
  public :: rm_aerobasic_pressure_altitude, rm_aerobasic_pressure_altitude_f32
  public :: rm_aerobasic_density_altitude, rm_aerobasic_density_altitude_f32
  public :: rm_aerobasic_prandtl_glauert, rm_aerobasic_prandtl_glauert_f32
  public :: aerobasic_standard_atmosphere, aerobasic_geopotential_altitude, aerobasic_geometric_altitude
  public :: aerobasic_pressure_altitude, aerobasic_density_altitude, aerobasic_prandtl_glauert

  public :: rm_aerobasic_cas_from_mach, rm_aerobasic_cas_from_mach_f32
  public :: rm_aerobasic_cas_from_mach_at_altitude, rm_aerobasic_cas_from_mach_at_altitude_f32
  public :: rm_aerobasic_cas_from_tas, rm_aerobasic_cas_from_tas_f32
  public :: rm_aerobasic_cas_from_tas_at_altitude, rm_aerobasic_cas_from_tas_at_altitude_f32
  public :: rm_aerobasic_compressibility_ratio, rm_aerobasic_compressibility_ratio_f32
  public :: rm_aerobasic_dynamic_pressure, rm_aerobasic_dynamic_pressure_f32
  public :: rm_aerobasic_dynamic_pressure_at_altitude, rm_aerobasic_dynamic_pressure_at_altitude_f32
  public :: rm_aerobasic_dynamic_pressure_from_tas, rm_aerobasic_dynamic_pressure_from_tas_f32
  public :: rm_aerobasic_dynamic_pressure_gamma, rm_aerobasic_dynamic_pressure_gamma_f32
  public :: rm_aerobasic_eas_from_cas, rm_aerobasic_eas_from_cas_f32
  public :: rm_aerobasic_eas_from_cas_at_altitude, rm_aerobasic_eas_from_cas_at_altitude_f32
  public :: rm_aerobasic_eas_from_mach, rm_aerobasic_eas_from_mach_f32
  public :: rm_aerobasic_eas_from_tas, rm_aerobasic_eas_from_tas_f32
  public :: rm_aerobasic_feet_to_m, rm_aerobasic_feet_to_m_f32
  public :: rm_aerobasic_head_entrainment_f_cb, rm_aerobasic_head_entrainment_f_cb_f32
  public :: rm_aerobasic_head_h1_cb, rm_aerobasic_head_h1_cb_f32
  public :: rm_aerobasic_impact_pressure, rm_aerobasic_impact_pressure_f32
  public :: rm_aerobasic_impact_pressure_at_altitude, rm_aerobasic_impact_pressure_at_altitude_f32
  public :: rm_aerobasic_impact_pressure_gamma, rm_aerobasic_impact_pressure_gamma_f32
  public :: rm_aerobasic_knots_to_ms, rm_aerobasic_knots_to_ms_f32
  public :: rm_aerobasic_mach_from_cas, rm_aerobasic_mach_from_cas_f32
  public :: rm_aerobasic_mach_from_cas_at_altitude, rm_aerobasic_mach_from_cas_at_altitude_f32
  public :: rm_aerobasic_mach_from_impact_pressure, rm_aerobasic_mach_from_impact_pressure_f32
  public :: rm_aerobasic_mach_from_impact_pressure_gamma, rm_aerobasic_mach_from_impact_pressure_gamma_f32
  public :: rm_aerobasic_mach_from_tas, rm_aerobasic_mach_from_tas_f32
  public :: rm_aerobasic_reynolds_number, rm_aerobasic_reynolds_number_f32
  public :: rm_aerobasic_reynolds_per_length, rm_aerobasic_reynolds_per_length_f32
  public :: rm_aerobasic_static_temperature, rm_aerobasic_static_temperature_f32
  public :: rm_aerobasic_sutherland_viscosity, rm_aerobasic_sutherland_viscosity_f32
  public :: rm_aerobasic_tas_from_cas, rm_aerobasic_tas_from_cas_f32
  public :: rm_aerobasic_tas_from_cas_at_altitude, rm_aerobasic_tas_from_cas_at_altitude_f32
  public :: rm_aerobasic_tas_from_eas, rm_aerobasic_tas_from_eas_f32
  public :: rm_aerobasic_tas_from_mach, rm_aerobasic_tas_from_mach_f32
  public :: rm_aerobasic_tas_from_mach_at_altitude, rm_aerobasic_tas_from_mach_at_altitude_f32
  public :: rm_aerobasic_thwaites_h_cb, rm_aerobasic_thwaites_h_cb_f32
  public :: rm_aerobasic_thwaites_l_cb, rm_aerobasic_thwaites_l_cb_f32
  public :: rm_aerobasic_total_temperature, rm_aerobasic_total_temperature_f32
  public :: aerobasic_cas_from_mach
  public :: aerobasic_cas_from_mach_at_altitude
  public :: aerobasic_cas_from_tas
  public :: aerobasic_cas_from_tas_at_altitude
  public :: aerobasic_compressibility_ratio
  public :: aerobasic_dynamic_pressure
  public :: aerobasic_dynamic_pressure_at_altitude
  public :: aerobasic_dynamic_pressure_from_tas
  public :: aerobasic_dynamic_pressure_gamma
  public :: aerobasic_eas_from_cas
  public :: aerobasic_eas_from_cas_at_altitude
  public :: aerobasic_eas_from_mach
  public :: aerobasic_eas_from_tas
  public :: aerobasic_feet_to_m
  public :: aerobasic_head_entrainment_f_cb
  public :: aerobasic_head_h1_cb
  public :: aerobasic_impact_pressure
  public :: aerobasic_impact_pressure_at_altitude
  public :: aerobasic_impact_pressure_gamma
  public :: aerobasic_knots_to_ms
  public :: aerobasic_mach_from_cas
  public :: aerobasic_mach_from_cas_at_altitude
  public :: aerobasic_mach_from_impact_pressure
  public :: aerobasic_mach_from_impact_pressure_gamma
  public :: aerobasic_mach_from_tas
  public :: aerobasic_reynolds_number
  public :: aerobasic_reynolds_per_length
  public :: aerobasic_static_temperature
  public :: aerobasic_sutherland_viscosity
  public :: aerobasic_tas_from_cas
  public :: aerobasic_tas_from_cas_at_altitude
  public :: aerobasic_tas_from_eas
  public :: aerobasic_tas_from_mach
  public :: aerobasic_tas_from_mach_at_altitude
  public :: aerobasic_thwaites_h_cb
  public :: aerobasic_thwaites_l_cb
  public :: aerobasic_total_temperature

  public :: rm_aerobasic_kinematic_viscosity, rm_aerobasic_kinematic_viscosity_f32
  public :: aerobasic_kinematic_viscosity

  !> Each plain procedure is a specific procedure of a same-name generic; the module
  !> ricemath_aerobasic_uncertain adds the measured form to the same generic names.
  interface aerobasic_naca4_thickness
    module procedure plain_naca4_thickness
  end interface aerobasic_naca4_thickness
  interface aerobasic_naca4_camber
    module procedure plain_naca4_camber
  end interface aerobasic_naca4_camber
  interface aerobasic_naca4_surface
    module procedure plain_naca4_surface
  end interface aerobasic_naca4_surface
  interface aerobasic_naca4_thickness_max
    module procedure plain_naca4_thickness_max
  end interface aerobasic_naca4_thickness_max
  interface aerobasic_joukowski_point
    module procedure plain_joukowski_point
  end interface aerobasic_joukowski_point
  interface aerobasic_joukowski_lift
    module procedure plain_joukowski_lift
  end interface aerobasic_joukowski_lift
  interface aerobasic_joukowski_cp
    module procedure plain_joukowski_cp
  end interface aerobasic_joukowski_cp
  interface aerobasic_elliptic_wing
    module procedure plain_elliptic_wing
  end interface aerobasic_elliptic_wing
  interface aerobasic_naca5_constants
    module procedure plain_naca5_constants
  end interface aerobasic_naca5_constants
  interface aerobasic_naca5_camber
    module procedure plain_naca5_camber
  end interface aerobasic_naca5_camber
  interface aerobasic_naca5_surface
    module procedure plain_naca5_surface
  end interface aerobasic_naca5_surface
  interface aerobasic_thin_naca4
    module procedure plain_thin_naca4
  end interface aerobasic_thin_naca4
  interface aerobasic_thin_naca4_fourier
    module procedure plain_thin_naca4_fourier
  end interface aerobasic_thin_naca4_fourier
  interface aerobasic_naca5_reflex_camber
    module procedure plain_naca5_reflex_camber
  end interface aerobasic_naca5_reflex_camber
  interface aerobasic_naca5_reflex_surface
    module procedure plain_naca5_reflex_surface
  end interface aerobasic_naca5_reflex_surface
  interface aerobasic_naca6_mean_line
    module procedure plain_naca6_mean_line
  end interface aerobasic_naca6_mean_line
  interface aerobasic_naca6_mean_line_g_h
    module procedure plain_naca6_mean_line_g_h
  end interface aerobasic_naca6_mean_line_g_h
  interface aerobasic_naca6_thickness
    module procedure plain_naca6_thickness
  end interface aerobasic_naca6_thickness
  interface aerobasic_naca6_thickness_max
    module procedure plain_naca6_thickness_max
  end interface aerobasic_naca6_thickness_max
  interface aerobasic_naca6_leading_edge_radius
    module procedure plain_naca6_leading_edge_radius
  end interface aerobasic_naca6_leading_edge_radius
  interface aerobasic_naca6_surface
    module procedure plain_naca6_surface
  end interface aerobasic_naca6_surface
  interface aerobasic_standard_atmosphere
    module procedure plain_standard_atmosphere
  end interface aerobasic_standard_atmosphere
  interface aerobasic_geopotential_altitude
    module procedure plain_geopotential_altitude
  end interface aerobasic_geopotential_altitude
  interface aerobasic_geometric_altitude
    module procedure plain_geometric_altitude
  end interface aerobasic_geometric_altitude
  interface aerobasic_pressure_altitude
    module procedure plain_pressure_altitude
  end interface aerobasic_pressure_altitude
  interface aerobasic_density_altitude
    module procedure plain_density_altitude
  end interface aerobasic_density_altitude
  interface aerobasic_prandtl_glauert
    module procedure plain_prandtl_glauert
  end interface aerobasic_prandtl_glauert
  interface aerobasic_kp_delta_star_ratio
    module procedure plain_kp_delta_star_ratio
  end interface aerobasic_kp_delta_star_ratio
  interface aerobasic_kp_theta_ratio
    module procedure plain_kp_theta_ratio
  end interface aerobasic_kp_theta_ratio
  interface aerobasic_kp_wall_shear_parameter
    module procedure plain_kp_wall_shear_parameter
  end interface aerobasic_kp_wall_shear_parameter
  interface aerobasic_ludwieg_tillmann_cf
    module procedure plain_ludwieg_tillmann_cf
  end interface aerobasic_ludwieg_tillmann_cf
  interface aerobasic_thwaites_lambda
    module procedure plain_thwaites_lambda
  end interface aerobasic_thwaites_lambda
  interface aerobasic_thwaites_theta
    module procedure plain_thwaites_theta
  end interface aerobasic_thwaites_theta
  interface aerobasic_cas_from_mach
    module procedure plain_cas_from_mach
  end interface aerobasic_cas_from_mach
  interface aerobasic_cas_from_mach_at_altitude
    module procedure plain_cas_from_mach_at_altitude
  end interface aerobasic_cas_from_mach_at_altitude
  interface aerobasic_cas_from_tas
    module procedure plain_cas_from_tas
  end interface aerobasic_cas_from_tas
  interface aerobasic_cas_from_tas_at_altitude
    module procedure plain_cas_from_tas_at_altitude
  end interface aerobasic_cas_from_tas_at_altitude
  interface aerobasic_compressibility_ratio
    module procedure plain_compressibility_ratio
  end interface aerobasic_compressibility_ratio
  interface aerobasic_dynamic_pressure
    module procedure plain_dynamic_pressure
  end interface aerobasic_dynamic_pressure
  interface aerobasic_dynamic_pressure_at_altitude
    module procedure plain_dynamic_pressure_at_altitude
  end interface aerobasic_dynamic_pressure_at_altitude
  interface aerobasic_dynamic_pressure_from_tas
    module procedure plain_dynamic_pressure_from_tas
  end interface aerobasic_dynamic_pressure_from_tas
  interface aerobasic_dynamic_pressure_gamma
    module procedure plain_dynamic_pressure_gamma
  end interface aerobasic_dynamic_pressure_gamma
  interface aerobasic_eas_from_cas
    module procedure plain_eas_from_cas
  end interface aerobasic_eas_from_cas
  interface aerobasic_eas_from_cas_at_altitude
    module procedure plain_eas_from_cas_at_altitude
  end interface aerobasic_eas_from_cas_at_altitude
  interface aerobasic_eas_from_mach
    module procedure plain_eas_from_mach
  end interface aerobasic_eas_from_mach
  interface aerobasic_eas_from_tas
    module procedure plain_eas_from_tas
  end interface aerobasic_eas_from_tas
  interface aerobasic_feet_to_m
    module procedure plain_feet_to_m
  end interface aerobasic_feet_to_m
  interface aerobasic_head_entrainment_f_cb
    module procedure plain_head_entrainment_f_cb
  end interface aerobasic_head_entrainment_f_cb
  interface aerobasic_head_h1_cb
    module procedure plain_head_h1_cb
  end interface aerobasic_head_h1_cb
  interface aerobasic_impact_pressure
    module procedure plain_impact_pressure
  end interface aerobasic_impact_pressure
  interface aerobasic_impact_pressure_at_altitude
    module procedure plain_impact_pressure_at_altitude
  end interface aerobasic_impact_pressure_at_altitude
  interface aerobasic_impact_pressure_gamma
    module procedure plain_impact_pressure_gamma
  end interface aerobasic_impact_pressure_gamma
  interface aerobasic_knots_to_ms
    module procedure plain_knots_to_ms
  end interface aerobasic_knots_to_ms
  interface aerobasic_mach_from_cas
    module procedure plain_mach_from_cas
  end interface aerobasic_mach_from_cas
  interface aerobasic_mach_from_cas_at_altitude
    module procedure plain_mach_from_cas_at_altitude
  end interface aerobasic_mach_from_cas_at_altitude
  interface aerobasic_mach_from_impact_pressure
    module procedure plain_mach_from_impact_pressure
  end interface aerobasic_mach_from_impact_pressure
  interface aerobasic_mach_from_impact_pressure_gamma
    module procedure plain_mach_from_impact_pressure_gamma
  end interface aerobasic_mach_from_impact_pressure_gamma
  interface aerobasic_mach_from_tas
    module procedure plain_mach_from_tas
  end interface aerobasic_mach_from_tas
  interface aerobasic_reynolds_number
    module procedure plain_reynolds_number
  end interface aerobasic_reynolds_number
  interface aerobasic_reynolds_per_length
    module procedure plain_reynolds_per_length
  end interface aerobasic_reynolds_per_length
  interface aerobasic_static_temperature
    module procedure plain_static_temperature
  end interface aerobasic_static_temperature
  interface aerobasic_sutherland_viscosity
    module procedure plain_sutherland_viscosity
  end interface aerobasic_sutherland_viscosity
  interface aerobasic_tas_from_cas
    module procedure plain_tas_from_cas
  end interface aerobasic_tas_from_cas
  interface aerobasic_tas_from_cas_at_altitude
    module procedure plain_tas_from_cas_at_altitude
  end interface aerobasic_tas_from_cas_at_altitude
  interface aerobasic_tas_from_eas
    module procedure plain_tas_from_eas
  end interface aerobasic_tas_from_eas
  interface aerobasic_tas_from_mach
    module procedure plain_tas_from_mach
  end interface aerobasic_tas_from_mach
  interface aerobasic_tas_from_mach_at_altitude
    module procedure plain_tas_from_mach_at_altitude
  end interface aerobasic_tas_from_mach_at_altitude
  interface aerobasic_thwaites_h_cb
    module procedure plain_thwaites_h_cb
  end interface aerobasic_thwaites_h_cb
  interface aerobasic_thwaites_l_cb
    module procedure plain_thwaites_l_cb
  end interface aerobasic_thwaites_l_cb
  interface aerobasic_total_temperature
    module procedure plain_total_temperature
  end interface aerobasic_total_temperature
  interface aerobasic_kinematic_viscosity
    module procedure plain_kinematic_viscosity
  end interface aerobasic_kinematic_viscosity

contains

  !> Copies a zero-terminated C string to a Fortran string.
  function from_c(p) result(s)
    type(c_ptr), intent(in) :: p
    character(len=:), allocatable :: s
    character(kind=c_char), pointer :: chars(:)
    integer :: i, n
    n = int(c_strlen(p))
    call c_f_pointer(p, chars, [n])
    allocate (character(len=n) :: s)
    do i = 1, n
      s(i:i) = chars(i)
    end do
  end function from_c

  !> The version of the C library.
  function aerobasic_version() result(s)
    character(len=:), allocatable :: s
    s = from_c(c_version())
  end function aerobasic_version

  !> The name of the error kind of a status code, for example "invalid input".
  function aerobasic_error_kind_name(status) result(s)
    integer(c_int32_t), intent(in) :: status
    character(len=:), allocatable :: s
    s = from_c(c_error_kind_name(status))
  end function aerobasic_error_kind_name

  !> The kind (low byte) of a status code.
  pure function aerobasic_kind(status) result(k)
    integer(c_int32_t), intent(in) :: status
    integer(c_int32_t) :: k
    k = iand(status, 255_c_int32_t)
  end function aerobasic_kind

  subroutine finish(status, det, field)
    integer(c_int32_t), intent(in) :: status
    type(rm_aerobasic_detail), intent(in) :: det
    character(len=*), intent(out), optional :: field
    integer :: i
    if (.not. present(field)) return
    field = ' '
    if (status == 0) return
    do i = 1, min(len(field), 32)
      if (det%field(i) == c_null_char) exit
      field(i:i) = det%field(i)
    end do
  end subroutine finish

  subroutine short_output(status, field)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    status = RM_AEROBASIC_INVALID_INPUT
    if (present(field)) field = 'out'
  end subroutine short_output

  !> Solves a dense system; a has n*n matrix values and n right-hand sides (n*(n+1) values).
  !> a is overwritten. out has n values.
  subroutine aerobasic_solve_dense(a, n, out, status, field)
    real(c_double), intent(inout) :: a(:)
    integer, intent(in) :: n
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (n < 0 .or. size(out) < n) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_solve_dense(a, int(size(a), c_size_t), int(n, c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_solve_dense

  !> Lifting-line results (cl, chord, gamma) for n terms. out has 3 values or more.
  subroutine aerobasic_lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, out, status, field)
    real(c_double), intent(in) :: aspect_ratio, taper, alpha_root, washout, a0
    integer, intent(in) :: n
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), allocatable :: work(:)
    type(rm_aerobasic_detail) :: det
    if (n < 0 .or. size(out) < 3) then
      call short_output(status, field)
      return
    end if
    allocate (work(int(n) * (int(n) + 1) + 1))
    status = rm_aerobasic_lifting_line(aspect_ratio, taper, alpha_root, washout, a0, int(n, c_size_t), &
                                       work, int(size(work) - 1, c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_lifting_line

  !> Vortex-lattice lift and induced drag for n panels. out has 2 values or more.
  subroutine aerobasic_vlm(aspect_ratio, taper, sweep, alpha, n, out, status, field)
    real(c_double), intent(in) :: aspect_ratio, taper, sweep, alpha
    integer, intent(in) :: n
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), allocatable :: work(:)
    type(rm_aerobasic_detail) :: det
    if (n < 0 .or. size(out) < 2) then
      call short_output(status, field)
      return
    end if
    allocate (work(int(n) * (int(n) + 1) + 1))
    status = rm_aerobasic_vlm(aspect_ratio, taper, sweep, alpha, int(n, c_size_t), &
                              work, int(size(work) - 1, c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_vlm

  !> Nodes of a NACA 4-digit airfoil as x, y pairs; out has 2 values for each node.
  subroutine aerobasic_naca4_nodes(m, p, t, te, out, status, field)
    real(c_double), intent(in) :: m, p, t
    integer(c_int32_t), intent(in) :: te
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    status = rm_aerobasic_naca4_nodes(m, p, t, te, out, int(size(out) / 2, c_size_t), det)
    call finish(status, det, field)
  end subroutine aerobasic_naca4_nodes

  !> Panel flow. nodes holds x, y pairs; cp gets one value for each panel (nodes - 1);
  !> out has 3 values or more.
  subroutine aerobasic_hess_smith(nodes, alpha, cp, out, status, field)
    real(c_double), intent(in) :: nodes(:), alpha
    real(c_double), intent(inout) :: cp(:), out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), allocatable :: work(:)
    type(rm_aerobasic_detail) :: det
    integer :: nn
    nn = size(nodes) / 2
    if (size(out) < 3) then
      call short_output(status, field)
      return
    end if
    allocate (work(nn * (nn + 1) + 1))
    status = rm_aerobasic_hess_smith(nodes, int(nn, c_size_t), alpha, work, int(size(work) - 1, c_size_t), &
                                     cp, int(size(cp), c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_hess_smith

  subroutine plain_naca4_thickness(t, x, te, out, status, field)
    real(c_double), intent(in) :: t, x
    integer(c_int32_t), intent(in) :: te
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 1) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca4_thickness(t, x, te, out, det)
    call finish(status, det, field)
  end subroutine plain_naca4_thickness

  subroutine plain_naca4_camber(m, p, x, out, status, field)
    real(c_double), intent(in) :: m, p, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca4_camber(m, p, x, out, det)
    call finish(status, det, field)
  end subroutine plain_naca4_camber

  subroutine plain_naca4_surface(m, p, t, x, te, out, status, field)
    real(c_double), intent(in) :: m, p, t, x
    integer(c_int32_t), intent(in) :: te
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 4) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca4_surface(m, p, t, x, te, out, det)
    call finish(status, det, field)
  end subroutine plain_naca4_surface

  subroutine plain_naca4_thickness_max(t, te, out, status, field)
    real(c_double), intent(in) :: t
    integer(c_int32_t), intent(in) :: te
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca4_thickness_max(t, te, out, det)
    call finish(status, det, field)
  end subroutine plain_naca4_thickness_max

  subroutine plain_joukowski_point(mux, muy, theta, out, status, field)
    real(c_double), intent(in) :: mux, muy, theta
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_joukowski_point(mux, muy, theta, out, det)
    call finish(status, det, field)
  end subroutine plain_joukowski_point

  subroutine plain_joukowski_lift(mux, muy, alpha, out, status, field)
    real(c_double), intent(in) :: mux, muy, alpha
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 3) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_joukowski_lift(mux, muy, alpha, out, det)
    call finish(status, det, field)
  end subroutine plain_joukowski_lift

  subroutine plain_joukowski_cp(mux, muy, alpha, theta, out, status, field)
    real(c_double), intent(in) :: mux, muy, alpha, theta
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 1) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_joukowski_cp(mux, muy, alpha, theta, out, det)
    call finish(status, det, field)
  end subroutine plain_joukowski_cp

  subroutine plain_elliptic_wing(aspect_ratio, a0, alpha, out, status, field)
    real(c_double), intent(in) :: aspect_ratio, a0, alpha
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_elliptic_wing(aspect_ratio, a0, alpha, out, det)
    call finish(status, det, field)
  end subroutine plain_elliptic_wing

  subroutine plain_naca5_constants(design_cl, p, out, status, field)
    real(c_double), intent(in) :: design_cl, p
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca5_constants(design_cl, p, out, det)
    call finish(status, det, field)
  end subroutine plain_naca5_constants

  subroutine plain_naca5_camber(design_cl, p, x, out, status, field)
    real(c_double), intent(in) :: design_cl, p, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca5_camber(design_cl, p, x, out, det)
    call finish(status, det, field)
  end subroutine plain_naca5_camber

  subroutine plain_naca5_surface(design_cl, p, t, x, te, out, status, field)
    real(c_double), intent(in) :: design_cl, p, t, x
    integer(c_int32_t), intent(in) :: te
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 4) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca5_surface(design_cl, p, t, x, te, out, det)
    call finish(status, det, field)
  end subroutine plain_naca5_surface

  subroutine plain_thin_naca4(m, p, alpha, out, status, field)
    real(c_double), intent(in) :: m, p, alpha
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 4) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_thin_naca4(m, p, alpha, out, det)
    call finish(status, det, field)
  end subroutine plain_thin_naca4

  subroutine plain_thin_naca4_fourier(m, p, n, out, status, field)
    real(c_double), intent(in) :: m, p
    integer(c_int32_t), intent(in) :: n
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 1) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_thin_naca4_fourier(m, p, n, out, det)
    call finish(status, det, field)
  end subroutine plain_thin_naca4_fourier

  subroutine aerobasic_naca5_reflex_constants(designation, out, status, field)
    integer(c_int32_t), intent(in) :: designation
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 3) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca5_reflex_constants(designation, out, det)
    call finish(status, det, field)
  end subroutine aerobasic_naca5_reflex_constants

  subroutine plain_naca5_reflex_camber(designation, design_cl, x, out, status, field)
    integer(c_int32_t), intent(in) :: designation
    real(c_double), intent(in) :: design_cl, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca5_reflex_camber(designation, design_cl, x, out, det)
    call finish(status, det, field)
  end subroutine plain_naca5_reflex_camber

  subroutine plain_naca5_reflex_surface(designation, design_cl, t, x, te, out, status, field)
    integer(c_int32_t), intent(in) :: designation, te
    real(c_double), intent(in) :: design_cl, t, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 4) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca5_reflex_surface(designation, design_cl, t, x, te, out, det)
    call finish(status, det, field)
  end subroutine plain_naca5_reflex_surface

  subroutine plain_naca6_mean_line(a, design_cl, x, out, status, field)
    real(c_double), intent(in) :: a, design_cl, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca6_mean_line(a, design_cl, x, out, det)
    call finish(status, det, field)
  end subroutine plain_naca6_mean_line

  subroutine plain_naca6_mean_line_g_h(a, out, status, field)
    real(c_double), intent(in) :: a
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca6_mean_line_g_h(a, out, det)
    call finish(status, det, field)
  end subroutine plain_naca6_mean_line_g_h

  subroutine plain_naca6_thickness(family, t, x, out, status, field)
    integer(c_int32_t), intent(in) :: family
    real(c_double), intent(in) :: t, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 2) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca6_thickness(family, t, x, out, det)
    call finish(status, det, field)
  end subroutine plain_naca6_thickness

  subroutine plain_naca6_thickness_max(family, out, status, field)
    integer(c_int32_t), intent(in) :: family
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 1) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca6_thickness_max(family, out, det)
    call finish(status, det, field)
  end subroutine plain_naca6_thickness_max

  subroutine plain_naca6_leading_edge_radius(family, t, out, status, field)
    integer(c_int32_t), intent(in) :: family
    real(c_double), intent(in) :: t
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 1) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca6_leading_edge_radius(family, t, out, det)
    call finish(status, det, field)
  end subroutine plain_naca6_leading_edge_radius

  subroutine plain_naca6_surface(family, t, a, design_cl, x, out, status, field)
    integer(c_int32_t), intent(in) :: family
    real(c_double), intent(in) :: t, a, design_cl, x
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 4) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_naca6_surface(family, t, a, design_cl, x, out, det)
    call finish(status, det, field)
  end subroutine plain_naca6_surface

  subroutine plain_standard_atmosphere(h, out, status, field)
    real(c_double), intent(in) :: h
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    if (size(out) < 4) then
      call short_output(status, field)
      return
    end if
    status = rm_aerobasic_standard_atmosphere(h, out, det)
    call finish(status, det, field)
  end subroutine plain_standard_atmosphere

  subroutine plain_geopotential_altitude(z, r0, out, status, field)
    real(c_double), intent(in) :: z
    real(c_double), intent(in) :: r0
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    real(c_double) :: o(1)
    o(1) = 0.0_c_double
    out = 0.0_c_double
    status = rm_aerobasic_geopotential_altitude(z, r0, o, det)
    if (status == 0) out = o(1)
    call finish(status, det, field)
  end subroutine plain_geopotential_altitude

  subroutine plain_geometric_altitude(h, r0, out, status, field)
    real(c_double), intent(in) :: h
    real(c_double), intent(in) :: r0
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    real(c_double) :: o(1)
    o(1) = 0.0_c_double
    out = 0.0_c_double
    status = rm_aerobasic_geometric_altitude(h, r0, o, det)
    if (status == 0) out = o(1)
    call finish(status, det, field)
  end subroutine plain_geometric_altitude

  subroutine plain_pressure_altitude(p, out, status, field)
    real(c_double), intent(in) :: p
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    real(c_double) :: o(1)
    o(1) = 0.0_c_double
    out = 0.0_c_double
    status = rm_aerobasic_pressure_altitude(p, o, det)
    if (status == 0) out = o(1)
    call finish(status, det, field)
  end subroutine plain_pressure_altitude

  subroutine plain_density_altitude(rho, out, status, field)
    real(c_double), intent(in) :: rho
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    real(c_double) :: o(1)
    o(1) = 0.0_c_double
    out = 0.0_c_double
    status = rm_aerobasic_density_altitude(rho, o, det)
    if (status == 0) out = o(1)
    call finish(status, det, field)
  end subroutine plain_density_altitude

  subroutine plain_prandtl_glauert(value, mach, out, status, field)
    real(c_double), intent(in) :: value
    real(c_double), intent(in) :: mach
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    type(rm_aerobasic_detail) :: det
    real(c_double) :: o(1)
    o(1) = 0.0_c_double
    out = 0.0_c_double
    status = rm_aerobasic_prandtl_glauert(value, mach, o, det)
    if (status == 0) out = o(1)
    call finish(status, det, field)
  end subroutine plain_prandtl_glauert

  !> Vortex lattice with options. spacing is AEROBASIC_SPACING_EQUAL or AEROBASIC_SPACING_COSINE.
  !> camber_slope has 0 or strips*rows values; moment_ref has the x and z of the moment point; out has 3 values.
  subroutine aerobasic_vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, &
                                   camber_slope, moment_ref, out, status, field)
    real(c_double), intent(in) :: aspect_ratio, taper, sweep, alpha, dihedral
    integer, intent(in) :: strips, rows
    integer(c_int32_t), intent(in) :: spacing
    real(c_double), intent(in) :: camber_slope(:), moment_ref(:)
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), allocatable :: work(:)
    real(c_double) :: mref(2)
    type(rm_aerobasic_detail) :: det
    integer :: cells
    if (size(out) < 3 .or. size(moment_ref) < 2 .or. strips < 1 .or. rows < 1 .or. strips > 100 .or. rows > 8) then
      call short_output(status, field)
      return
    end if
    mref = moment_ref(1:2)
    cells = strips * rows
    allocate (work(cells * (cells + 1) + 1))
    status = rm_aerobasic_vlm_general(aspect_ratio, taper, sweep, alpha, int(strips, c_size_t), &
                                      int(rows, c_size_t), spacing, dihedral, camber_slope, &
                                      int(size(camber_slope), c_size_t), mref, work, &
                                      int(size(work) - 1, c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_vlm_general

  !> Lifting line with a station angle for each of n stations (n in 1..500); out has 3 values (CL, CDi, Cl roll).
  subroutine aerobasic_lifting_line_general(aspect_ratio, taper, alpha, a0, out, status, field)
    real(c_double), intent(in) :: aspect_ratio, taper, alpha(:), a0
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), allocatable :: work(:)
    type(rm_aerobasic_detail) :: det
    integer :: n
    n = size(alpha)
    if (size(out) < 3 .or. n < 1 .or. n > 500) then
      call short_output(status, field)
      return
    end if
    allocate (work(n * (n + 1) + 1))
    status = rm_aerobasic_lifting_line_general(aspect_ratio, taper, alpha, int(n, c_size_t), a0, work, &
                                               int(size(work) - 1, c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_lifting_line_general

  !> Nonlinear lifting line. section is a bind(C) function section(station, angle, context) that returns the
  !> section lift; it must not stop the program. station counts from 0. context is passed on unchanged.
  subroutine aerobasic_lifting_line_nonlinear(aspect_ratio, taper, alpha, section, context, damping, tolerance, &
                                              max_steps, out, status, field)
    real(c_double), intent(in) :: aspect_ratio, taper, alpha(:), damping, tolerance
    interface
      function section(station, angle, context) bind(C) result(lift)
        import :: c_size_t, c_double, c_ptr
        integer(c_size_t), value :: station
        real(c_double), value :: angle
        type(c_ptr), value :: context
        real(c_double) :: lift
      end function section
    end interface
    type(c_ptr), intent(in) :: context
    integer(c_int32_t), intent(in) :: max_steps
    real(c_double), intent(inout) :: out(:)
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double), allocatable :: work(:)
    type(rm_aerobasic_detail) :: det
    integer :: n
    n = size(alpha)
    if (size(out) < 3 .or. n < 1 .or. n > 500 .or. max_steps < 1) then
      call short_output(status, field)
      return
    end if
    allocate (work(2 * n + 1))
    status = rm_aerobasic_lifting_line_nonlinear(aspect_ratio, taper, alpha, int(n, c_size_t), c_funloc(section), &
                                                 context, damping, tolerance, max_steps, work, &
                                                 int(size(work) - 1, c_size_t), out, det)
    call finish(status, det, field)
  end subroutine aerobasic_lifting_line_nonlinear

  !> kp_delta_star_ratio: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_kp_delta_star_ratio(lambda, out, status, field)
    real(c_double), intent(in) :: lambda
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_kp_delta_star_ratio(lambda, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_kp_delta_star_ratio

  !> kp_theta_ratio: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_kp_theta_ratio(lambda, out, status, field)
    real(c_double), intent(in) :: lambda
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_kp_theta_ratio(lambda, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_kp_theta_ratio

  !> kp_wall_shear_parameter: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_kp_wall_shear_parameter(lambda, out, status, field)
    real(c_double), intent(in) :: lambda
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_kp_wall_shear_parameter(lambda, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_kp_wall_shear_parameter

  !> ludwieg_tillmann_cf: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_ludwieg_tillmann_cf(h, re_theta, out, status, field)
    real(c_double), intent(in) :: h, re_theta
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_ludwieg_tillmann_cf(h, re_theta, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_ludwieg_tillmann_cf

  !> thwaites_lambda: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_thwaites_lambda(theta, nu, dudx, out, status, field)
    real(c_double), intent(in) :: theta, nu, dudx
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_thwaites_lambda(theta, nu, dudx, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_thwaites_lambda

  !> thwaites_theta: momentum thickness at the last station. x starts at 0 and increases, u is the
  !> edge speed (positive), nu is the kinematic viscosity (positive).
  subroutine plain_thwaites_theta(x, u, nu, out, status, field)
    real(c_double), intent(in) :: x(:), u(:)
    real(c_double), intent(in) :: nu
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    if (size(x) /= size(u)) then
      status = RM_AEROBASIC_INVALID_INPUT
      if (present(field)) field = 'x'
      out = res(1)
      return
    end if
    status = rm_aerobasic_thwaites_theta(x, u, int(size(x), c_size_t), nu, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_thwaites_theta

  !> cas_from_mach: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_cas_from_mach(mach, static_pressure, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_cas_from_mach(mach, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_cas_from_mach

  !> cas_from_mach_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_cas_from_mach_at_altitude(mach, altitude, out, status, field)
    real(c_double), intent(in) :: mach, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_cas_from_mach_at_altitude(mach, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_cas_from_mach_at_altitude

  !> cas_from_tas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_cas_from_tas(tas, static_pressure, temperature, out, status, field)
    real(c_double), intent(in) :: tas, static_pressure, temperature
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_cas_from_tas(tas, static_pressure, temperature, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_cas_from_tas

  !> cas_from_tas_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_cas_from_tas_at_altitude(tas, altitude, out, status, field)
    real(c_double), intent(in) :: tas, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_cas_from_tas_at_altitude(tas, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_cas_from_tas_at_altitude

  !> compressibility_ratio: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_compressibility_ratio(mach, out, status, field)
    real(c_double), intent(in) :: mach
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_compressibility_ratio(mach, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_compressibility_ratio

  !> dynamic_pressure: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_dynamic_pressure(mach, static_pressure, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_dynamic_pressure(mach, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_dynamic_pressure

  !> dynamic_pressure_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_dynamic_pressure_at_altitude(mach, altitude, out, status, field)
    real(c_double), intent(in) :: mach, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_dynamic_pressure_at_altitude(mach, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_dynamic_pressure_at_altitude

  !> dynamic_pressure_from_tas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_dynamic_pressure_from_tas(tas, density, out, status, field)
    real(c_double), intent(in) :: tas, density
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_dynamic_pressure_from_tas(tas, density, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_dynamic_pressure_from_tas

  !> dynamic_pressure_gamma: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_dynamic_pressure_gamma(mach, static_pressure, gamma, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure, gamma
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_dynamic_pressure_gamma(mach, static_pressure, gamma, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_dynamic_pressure_gamma

  !> eas_from_cas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_eas_from_cas(cas, static_pressure, out, status, field)
    real(c_double), intent(in) :: cas, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_eas_from_cas(cas, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_eas_from_cas

  !> eas_from_cas_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_eas_from_cas_at_altitude(cas, altitude, out, status, field)
    real(c_double), intent(in) :: cas, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_eas_from_cas_at_altitude(cas, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_eas_from_cas_at_altitude

  !> eas_from_mach: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_eas_from_mach(mach, static_pressure, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_eas_from_mach(mach, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_eas_from_mach

  !> eas_from_tas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_eas_from_tas(tas, density, out, status, field)
    real(c_double), intent(in) :: tas, density
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_eas_from_tas(tas, density, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_eas_from_tas

  !> feet_to_m: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_feet_to_m(feet, out, status, field)
    real(c_double), intent(in) :: feet
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_feet_to_m(feet, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_feet_to_m

  !> head_entrainment_f_cb: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_head_entrainment_f_cb(h1, out, status, field)
    real(c_double), intent(in) :: h1
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_head_entrainment_f_cb(h1, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_head_entrainment_f_cb

  !> head_h1_cb: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_head_h1_cb(h, out, status, field)
    real(c_double), intent(in) :: h
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_head_h1_cb(h, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_head_h1_cb

  !> impact_pressure: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_impact_pressure(mach, static_pressure, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_impact_pressure(mach, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_impact_pressure

  !> impact_pressure_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_impact_pressure_at_altitude(mach, altitude, out, status, field)
    real(c_double), intent(in) :: mach, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_impact_pressure_at_altitude(mach, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_impact_pressure_at_altitude

  !> impact_pressure_gamma: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_impact_pressure_gamma(mach, static_pressure, gamma, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure, gamma
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_impact_pressure_gamma(mach, static_pressure, gamma, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_impact_pressure_gamma

  !> knots_to_ms: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_knots_to_ms(knots, out, status, field)
    real(c_double), intent(in) :: knots
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_knots_to_ms(knots, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_knots_to_ms

  !> mach_from_cas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_mach_from_cas(cas, static_pressure, out, status, field)
    real(c_double), intent(in) :: cas, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_mach_from_cas(cas, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_mach_from_cas

  !> mach_from_cas_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_mach_from_cas_at_altitude(cas, altitude, out, status, field)
    real(c_double), intent(in) :: cas, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_mach_from_cas_at_altitude(cas, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_mach_from_cas_at_altitude

  !> mach_from_impact_pressure: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_mach_from_impact_pressure(qc, static_pressure, out, status, field)
    real(c_double), intent(in) :: qc, static_pressure
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_mach_from_impact_pressure(qc, static_pressure, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_mach_from_impact_pressure

  !> mach_from_impact_pressure_gamma: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_mach_from_impact_pressure_gamma(qc, static_pressure, gamma, out, status, field)
    real(c_double), intent(in) :: qc, static_pressure, gamma
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_mach_from_impact_pressure_gamma(qc, static_pressure, gamma, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_mach_from_impact_pressure_gamma

  !> mach_from_tas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_mach_from_tas(tas, temperature, out, status, field)
    real(c_double), intent(in) :: tas, temperature
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_mach_from_tas(tas, temperature, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_mach_from_tas

  !> reynolds_number: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_reynolds_number(density, speed, length, mu, out, status, field)
    real(c_double), intent(in) :: density, speed, length, mu
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_reynolds_number(density, speed, length, mu, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_reynolds_number

  !> reynolds_per_length: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_reynolds_per_length(mach, static_pressure, temperature, mu, out, status, field)
    real(c_double), intent(in) :: mach, static_pressure, temperature, mu
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_reynolds_per_length(mach, static_pressure, temperature, mu, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_reynolds_per_length

  !> static_temperature: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_static_temperature(total_temperature, mach, recovery_factor, out, status, field)
    real(c_double), intent(in) :: total_temperature, mach, recovery_factor
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_static_temperature(total_temperature, mach, recovery_factor, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_static_temperature

  !> sutherland_viscosity: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_sutherland_viscosity(t, mu_ref, t_ref, s, out, status, field)
    real(c_double), intent(in) :: t, mu_ref, t_ref, s
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_sutherland_viscosity(t, mu_ref, t_ref, s, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_sutherland_viscosity

  !> tas_from_cas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_tas_from_cas(cas, static_pressure, temperature, out, status, field)
    real(c_double), intent(in) :: cas, static_pressure, temperature
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_tas_from_cas(cas, static_pressure, temperature, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_tas_from_cas

  !> tas_from_cas_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_tas_from_cas_at_altitude(cas, altitude, out, status, field)
    real(c_double), intent(in) :: cas, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_tas_from_cas_at_altitude(cas, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_tas_from_cas_at_altitude

  !> tas_from_eas: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_tas_from_eas(eas, density, out, status, field)
    real(c_double), intent(in) :: eas, density
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_tas_from_eas(eas, density, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_tas_from_eas

  !> tas_from_mach: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_tas_from_mach(mach, temperature, out, status, field)
    real(c_double), intent(in) :: mach, temperature
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_tas_from_mach(mach, temperature, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_tas_from_mach

  !> tas_from_mach_at_altitude: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_tas_from_mach_at_altitude(mach, altitude, out, status, field)
    real(c_double), intent(in) :: mach, altitude
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_tas_from_mach_at_altitude(mach, altitude, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_tas_from_mach_at_altitude

  !> thwaites_h_cb: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_thwaites_h_cb(lambda, out, status, field)
    real(c_double), intent(in) :: lambda
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_thwaites_h_cb(lambda, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_thwaites_h_cb

  !> thwaites_l_cb: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_thwaites_l_cb(lambda, out, status, field)
    real(c_double), intent(in) :: lambda
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_thwaites_l_cb(lambda, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_thwaites_l_cb

  !> total_temperature: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_total_temperature(static_temperature, mach, recovery_factor, out, status, field)
    real(c_double), intent(in) :: static_temperature, mach, recovery_factor
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_total_temperature(static_temperature, mach, recovery_factor, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_total_temperature

  !> kinematic_viscosity: one value in out. Errors give a status and, when asked, the name of the bad input.
  subroutine plain_kinematic_viscosity(mu, density, out, status, field)
    real(c_double), intent(in) :: mu, density
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out), optional :: field
    real(c_double) :: res(1)
    type(rm_aerobasic_detail) :: det
    res = 0.0_c_double
    status = rm_aerobasic_kinematic_viscosity(mu, density, res, det)
    call finish(status, det, field)
    out = res(1)
  end subroutine plain_kinematic_viscosity

end module ricemath_aerobasic
