! Checks of the Fortran API: a known result, error status and field name, a short output array,
! the kind helpers and the version text. A bad input must return a status, never stop the program.
program api
  use, intrinsic :: iso_c_binding
  use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
  use ricemath_aerobasic
  implicit none

  real(c_double) :: out(4), small(1), a(6), sol(2), eight(8)
  integer(c_int32_t) :: status
  character(len=32) :: field
  integer :: failures

  failures = 0

  ! Given a NACA 2412 airfoil, when the surface point at x = 0.5 is asked, then it is the printed one.
  call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double, 0.5_c_double, &
                               AEROBASIC_TE_OPEN, out, status, field)
  call check(status == RM_AEROBASIC_OK, 'surface status is ok')
  call check(abs(out(1) - 0.500588_c_double) < 5.0e-7_c_double, 'surface xu')
  call check(abs(out(2) - 0.072381_c_double) < 5.0e-7_c_double, 'surface yu')
  call check(abs(out(4) + 0.033493_c_double) < 5.0e-7_c_double, 'surface yl')

  ! Given a thickness of 1.5, when the thickness function runs, then the status says invalid input
  ! and the field name is t, and the program goes on.
  call aerobasic_naca4_thickness(1.5_c_double, 0.3_c_double, AEROBASIC_TE_OPEN, small, status, field)
  call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'bad thickness: kind')
  call check(trim(field) == 't', 'bad thickness: field name')
  call check(aerobasic_error_kind_name(status) /= '', 'kind name is not empty')

  ! Given a not finite input, when a function runs, then the status is an error and no stop happens.
  call aerobasic_naca4_camber(0.02_c_double, 0.4_c_double, ieee_value(1.0_c_double, ieee_quiet_nan), out, status)
  call check(status /= RM_AEROBASIC_OK, 'infinite input gives a status')

  ! Given an output array that is too short, when a function runs, then the status is invalid input.
  call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double, 0.5_c_double, &
                               AEROBASIC_TE_OPEN, small, status, field)
  call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'short output: kind')

  ! Given the system 2x + y = 5 and x + 3y = 10 (row-major, the right side in the last column),
  ! when it is solved, then x = 1 and y = 3.
  a = [2.0_c_double, 1.0_c_double, 5.0_c_double, 1.0_c_double, 3.0_c_double, 10.0_c_double]
  call aerobasic_solve_dense(a, 2, sol, status, field)
  call check(status == RM_AEROBASIC_OK, 'solve status')
  call check(abs(sol(1) - 1.0_c_double) < 1.0e-12_c_double .and. abs(sol(2) - 3.0_c_double) < 1.0e-12_c_double, &
             'solve values')

  ! Given a system with two equal rows, when it is solved, then the status is singular.
  a = [1.0_c_double, 1.0_c_double, 2.0_c_double, 1.0_c_double, 1.0_c_double, 2.0_c_double]
  call aerobasic_solve_dense(a, 2, sol, status, field)
  call check(aerobasic_kind(status) == RM_AEROBASIC_SINGULAR, 'singular system')

  ! Given a bad panel list, when the panel flow runs, then the status is an error.
  eight = 0.0_c_double
  call aerobasic_hess_smith(eight(1:2), 0.0_c_double, small(1:0), out, status, field)
  call check(status /= RM_AEROBASIC_OK, 'one node gives a status')

  call check(len(aerobasic_version()) > 0, 'version text')

  if (failures /= 0) error stop 'api checks failed'
  write (*, '(a)') 'api: all checks passed'

contains

  subroutine check(ok, name)
    logical, intent(in) :: ok
    character(len=*), intent(in) :: name
    if (.not. ok) then
      failures = failures + 1
      write (*, '(2a)') 'FAILED: ', name
    end if
  end subroutine check

end program api
