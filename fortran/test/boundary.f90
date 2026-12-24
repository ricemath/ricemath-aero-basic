! Checks the Fortran forms of the boundary-layer functions kp_delta_star_ratio, kp_theta_ratio,
! kp_wall_shear_parameter, ludwieg_tillmann_cf, thwaites_lambda and thwaites_theta against the
! reference files of tests/data and tests/fixtures (read in place), and one invalid input each.
! Run from the folder fortran/ (run_tests.sh does this). A difference stops the program.
program boundary
  use, intrinsic :: iso_c_binding
  use ricemath_aerobasic
  implicit none

  integer :: failures, rows

  failures = 0
  rows = 0
  call pinned_bits()
  call oracle_rows()
  call theta_closed_form()
  call invalid_inputs()
  write (*, '(a,i0,a,i0,a)') 'boundary: ', rows, ' rows, ', failures, ' differences'
  if (failures /= 0) error stop 'boundary checks failed'

contains

  subroutine check(ok, text)
    logical, intent(in) :: ok
    character(len=*), intent(in) :: text
    rows = rows + 1
    if (.not. ok) then
      failures = failures + 1
      write (*, '(2a)') 'FAIL: ', text
    end if
  end subroutine check

  !> The f64 bits of the file tests/data/plain_api.txt for the key `name|index` (samples x = 0.2, 0.5, 0.8).
  function pinned(name, index) result(v)
    character(len=*), intent(in) :: name
    integer, intent(in) :: index
    real(c_double) :: v
    character(len=256) :: line
    character(len=64) :: key
    integer :: unit, ios, eq
    integer(c_int64_t) :: bits
    v = 0.0_c_double
    write (key, '(a,a,a,i0,a)') 'f64|', name, '|', index, '='
    open (newunit=unit, file='../tests/data/plain_api.txt', status='old', action='read', iostat=ios)
    if (ios /= 0) error stop 'cannot open plain_api.txt'
    do
      read (unit, '(a)', iostat=ios) line
      if (ios /= 0) exit
      if (line(1:len_trim(key)) == trim(key)) then
        eq = index_of_eq(line)
        read (line(eq + 1:), '(z16)') bits
        v = transfer(bits, v)
        close (unit)
        return
      end if
    end do
    close (unit)
    error stop 'pinned key not found'
  end function pinned

  integer function index_of_eq(s)
    character(len=*), intent(in) :: s
    index_of_eq = index(s, '=')
  end function index_of_eq

  logical function same(a, b)
    real(c_double), intent(in) :: a, b
    same = transfer(a, 0_c_int64_t) == transfer(b, 0_c_int64_t)
  end function same

  ! Given the sample points of the pinned file, when each function runs, then the bits are the pinned ones.
  subroutine pinned_bits()
    real(c_double), parameter :: xs(3) = [0.2_c_double, 0.5_c_double, 0.8_c_double]
    real(c_double) :: x, out
    integer(c_int32_t) :: status
    integer :: i
    do i = 1, 3
      x = xs(i)
      call aerobasic_kp_delta_star_ratio(x, out, status)
      call check(status == RM_AEROBASIC_OK .and. same(out, pinned('kp_delta_star_ratio', i - 1)), 'kp_delta_star_ratio bits')
      call aerobasic_kp_theta_ratio(x, out, status)
      call check(status == RM_AEROBASIC_OK .and. same(out, pinned('kp_theta_ratio', i - 1)), 'kp_theta_ratio bits')
      call aerobasic_kp_wall_shear_parameter(x, out, status)
      call check(status == RM_AEROBASIC_OK .and. same(out, pinned('kp_wall_shear_parameter', i - 1)), &
                 'kp_wall_shear_parameter bits')
      call aerobasic_ludwieg_tillmann_cf(1.2_c_double + x, 1000.0_c_double, out, status)
      call check(status == RM_AEROBASIC_OK .and. same(out, pinned('ludwieg_tillmann_cf', i - 1)), 'ludwieg_tillmann_cf bits')
      call aerobasic_thwaites_lambda(x / 1000.0_c_double, 0.00001_c_double, x, out, status)
      call check(status == RM_AEROBASIC_OK .and. same(out, pinned('thwaites_lambda', i - 1)), 'thwaites_lambda bits')
    end do
  end subroutine pinned_bits

  ! Given the rows of the oracle fixture for ludwieg_tillmann_cf, then the value agrees at the
  ! tolerance of the Rust test (relative 1e-12, absolute 1e-15).
  subroutine oracle_rows()
    character(len=1024) :: line
    integer :: unit, ios, t1, t2, t3, n
    real(c_double) :: a(2), want, out
    integer(c_int32_t) :: status
    n = 0
    open (newunit=unit, file='../tests/fixtures/x38_boundary_layer.tsv', status='old', action='read', iostat=ios)
    if (ios /= 0) error stop 'cannot open the oracle fixture'
    do
      read (unit, '(a)', iostat=ios) line
      if (ios /= 0) exit
      if (line(1:19) /= 'ludwieg_tillmann_cf') cycle
      t1 = index(line, achar(9))
      t2 = t1 + index(line(t1 + 1:), achar(9))
      t3 = t2 + index(line(t2 + 1:), achar(9))
      read (line(t2 + 1:t3 - 1), *) a
      read (line(t3 + 1:), *) want
      call aerobasic_ludwieg_tillmann_cf(a(1), a(2), out, status)
      call check(status == RM_AEROBASIC_OK, 'ludwieg status')
      call check(abs(out - want) <= 1.0e-12_c_double * abs(want) + 1.0e-15_c_double, 'ludwieg oracle row')
      n = n + 1
    end do
    close (unit)
    call check(n >= 4, 'ludwieg oracle rows were read')
  end subroutine oracle_rows

  ! Given a constant edge speed U, theta^2 = 0.45 nu x / U exactly (Thwaites integral of U^5), so the
  ! thickness at the last station follows from the closed form.
  subroutine theta_closed_form()
    real(c_double) :: x(3), u(3), out, nu
    integer(c_int32_t) :: status
    x = [0.0_c_double, 0.5_c_double, 1.0_c_double]
    u = 10.0_c_double
    nu = 1.5e-5_c_double
    call aerobasic_thwaites_theta(x, u, nu, out, status)
    call check(status == RM_AEROBASIC_OK, 'thwaites_theta status')
    call check(abs(out - sqrt(0.45_c_double * nu * 1.0_c_double / 10.0_c_double)) <= 1.0e-12_c_double * out, &
               'thwaites_theta closed form')
  end subroutine theta_closed_form

  ! Given a bad input, when a function runs, then the status is invalid input, the field is named
  ! and the program goes on.
  subroutine invalid_inputs()
    real(c_double) :: out, x(3), u(3), u2(2)
    integer(c_int32_t) :: status
    character(len=32) :: field
    call aerobasic_kp_delta_star_ratio(12.5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'kp_delta_star_ratio bad lambda')
    call aerobasic_kp_theta_ratio(-12.5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'kp_theta_ratio bad lambda')
    call aerobasic_kp_wall_shear_parameter(12.5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'kp_wall_shear_parameter bad lambda')
    call aerobasic_ludwieg_tillmann_cf(1.0_c_double, 1000.0_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'ludwieg_tillmann_cf bad h')
    call check(trim(field) == 'h', 'ludwieg_tillmann_cf field name')
    call aerobasic_thwaites_lambda(-1.0_c_double, 1.0e-5_c_double, 1.0_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'thwaites_lambda bad theta')
    call check(trim(field) == 'theta', 'thwaites_lambda field name')
    x = [0.0_c_double, 0.5_c_double, 1.0_c_double]
    u = 10.0_c_double
    call aerobasic_thwaites_theta(x, u, 0.0_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'thwaites_theta bad nu')
    u2 = 10.0_c_double
    call aerobasic_thwaites_theta(x, u2, 1.5e-5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'thwaites_theta length mismatch')
    x(1) = 0.1_c_double
    call aerobasic_thwaites_theta(x, u, 1.5e-5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'thwaites_theta first station not 0')
  end subroutine invalid_inputs

end program boundary
