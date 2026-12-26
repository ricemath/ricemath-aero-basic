! Compares the new Fortran wrappers with the reference files of tests/data (read in place) at the
! tolerance of the Rust tests, and checks one invalid input for each function.
! Run from the folder fortran/ (run_tests.sh does this). A difference stops the program.
program reference
  use, intrinsic :: iso_c_binding
  use ricemath_aerobasic
  implicit none

  real(c_double), parameter :: eps = epsilon(1.0_c_double)
  integer :: failures, rows

  failures = 0
  rows = 0
  call run_file('../tests/data/naca6.tsv', 1)
  call run_file('../tests/data/naca5_reflexed.tsv', 2)
  call run_file('../tests/data/naca6_thickness.tsv', 6)
  call run_file('../tests/data/vlm_general.tsv', 3)
  call run_file('../tests/data/lifting_line_general.tsv', 4)
  call run_file('../tests/fixtures/atmosphere.tsv', 5)
  if (rows < 150) error stop 'too few reference rows'
  write (*, '(a,i0,a,i0,a)') 'reference: ', rows, ' rows, ', failures, ' differences'
  call invalid_inputs()
  if (failures /= 0) error stop 'reference checks failed'

contains

  !> The nonlinear section curve of the reference file: slope * e / (1 + beta * e**2).
  !> The context points to the two values slope and beta.
  function curve(station, angle, context) bind(C) result(lift)
    integer(c_size_t), value :: station
    real(c_double), value :: angle
    type(c_ptr), value :: context
    real(c_double) :: lift
    real(c_double), pointer :: p(:)
    call c_f_pointer(context, p, [2])
    lift = p(1) * angle / (1.0_c_double + p(2) * angle * angle)
    if (station < 0) lift = 0.0_c_double
  end function curve

  subroutine check(ok, text)
    logical, intent(in) :: ok
    character(len=*), intent(in) :: text
    if (.not. ok) then
      failures = failures + 1
      write (*, '(2a)') 'FAIL: ', text
    end if
  end subroutine check

  !> Splits s at the character sep into n parts (at most size(parts)).
  subroutine split(s, sep, parts, n)
    character(len=*), intent(in) :: s
    character(len=1), intent(in) :: sep
    character(len=*), intent(out) :: parts(:)
    integer, intent(out) :: n
    integer :: start, p
    parts = ' '
    n = 0
    start = 1
    do
      n = n + 1
      p = index(s(start:), sep)
      if (p == 0) then
        parts(n) = s(start:)
        exit
      end if
      parts(n) = s(start:start + p - 2)
      start = start + p
      if (n == size(parts)) exit
    end do
  end subroutine split

  subroutine run_file(path, kind)
    character(len=*), intent(in) :: path
    integer, intent(in) :: kind
    character(len=:), allocatable :: line
    integer :: unit, ios
    open (newunit=unit, file=path, status='old', action='read', iostat=ios)
    if (ios /= 0) error stop 'cannot open a reference file'
    allocate (character(len=32768) :: line)
    do
      read (unit, '(a)', iostat=ios) line
      if (ios /= 0) exit
      if (line(1:1) == '#' .or. line(1:8) == 'function') cycle
      if (len_trim(line) == 0) cycle
      select case (kind)
      case (1); call row_naca6(trim(line))
      case (2); call row_naca5(trim(line))
      case (3); call row_vlm(trim(line))
      case (4); call row_lifting(trim(line))
      case (5); call row_atmosphere(trim(line))
      case (6); call row_naca6_thickness(trim(line))
      end select
    end do
    close (unit)
  end subroutine run_file

  subroutine compare(got, want, bound, text)
    real(c_double), intent(in) :: got, want, bound
    character(len=*), intent(in) :: text
    rows = rows + 1
    call check(abs(got - want) <= bound, text)
  end subroutine compare

  subroutine row_naca6_thickness(line)
    character(len=*), intent(in) :: line
    character(len=2048) :: f(16), a(32)
    integer :: nf, na
    real(c_double) :: v(3), o, k, out(2)
    integer(c_int32_t) :: status
    call split(line, achar(9), f, nf)
    call split(trim(f(3)), ',', a, na)
    read (a(1), *) v(1)
    read (a(2), *) v(2)
    read (a(3), *) v(3)
    read (f(5), *) o
    read (f(6), *) k
    call aerobasic_naca6_thickness(int(v(1), c_int32_t), v(2) / 100.0_c_double, v(3) / 100.0_c_double, out, status)
    call check(status == RM_AEROBASIC_OK, 'naca6_thickness status')
    call compare(out(1), o, k * 1.0e-5_c_double, trim(line))
  end subroutine row_naca6_thickness

  subroutine row_naca6(line)
    character(len=*), intent(in) :: line
    character(len=2048) :: f(16), a(32)
    integer :: nf, na, index
    real(c_double) :: v(3), o, k, out(2)
    integer(c_int32_t) :: status
    call split(line, achar(9), f, nf)
    call split(trim(f(3)), ',', a, na)
    read (a(1), *) v(1)
    read (f(4), *) index
    read (f(5), *) o
    read (f(6), *) k
    if (trim(f(1)) == 'naca6_mean_line_g_h') then
      call aerobasic_naca6_mean_line_g_h(v(1), out, status)
    else
      read (a(2), *) v(2)
      read (a(3), *) v(3)
      call aerobasic_naca6_mean_line(v(1), v(2), v(3), out, status)
    end if
    call check(status == RM_AEROBASIC_OK, 'naca6 status')
    call compare(out(index + 1), o, k * eps * max(abs(o), 0.01_c_double), trim(line))
  end subroutine row_naca6

  subroutine row_naca5(line)
    character(len=*), intent(in) :: line
    character(len=2048) :: f(16), a(32)
    integer :: nf, na, index, des
    real(c_double) :: cl, x, o, k, out(4)
    integer(c_int32_t) :: status
    call split(line, achar(9), f, nf)
    call split(trim(f(3)), ',', a, na)
    read (a(1), *) des
    read (f(4), *) index
    read (f(5), *) o
    read (f(6), *) k
    if (trim(f(1)) == 'naca5_reflex_constants') then
      call aerobasic_naca5_reflex_constants(int(des, c_int32_t), out, status)
    else
      read (a(2), *) cl
      read (a(3), *) x
      call aerobasic_naca5_reflex_camber(int(des, c_int32_t), cl, x, out, status)
    end if
    call check(status == RM_AEROBASIC_OK, 'naca5 status')
    call compare(out(index + 1), o, k * eps * max(abs(o), 0.01_c_double), trim(line))
  end subroutine row_naca5

  subroutine row_vlm(line)
    character(len=*), intent(in) :: line
    character(len=2048) :: f(16), a(32)
    character(len=64) :: s(256)
    integer :: nf, na, ns, index, strips, rows_, sp, i
    real(c_double) :: ar, taper, sweep, alpha, dih, mref(2), o, out(3)
    real(c_double), allocatable :: slopes(:)
    integer(c_int32_t) :: status
    call split(line, achar(9), f, nf)
    call split(trim(f(3)), ',', a, na)
    read (a(1), *) ar
    read (a(2), *) taper
    read (a(3), *) sweep
    read (a(4), *) alpha
    read (a(5), *) dih
    read (a(6), *) strips
    read (a(7), *) rows_
    sp = AEROBASIC_SPACING_EQUAL
    if (trim(a(8)) == 'cosine') sp = AEROBASIC_SPACING_COSINE
    read (a(9), *) mref(1)
    read (a(10), *) mref(2)
    if (trim(a(11)) == '-') then
      allocate (slopes(0))
    else
      call split(trim(a(11)), ';', s, ns)
      allocate (slopes(ns))
      do i = 1, ns
        read (s(i), *) slopes(i)
      end do
    end if
    read (f(4), *) index
    read (f(5), *) o
    call aerobasic_vlm_general(ar, taper, sweep, alpha, strips, rows_, sp, dih, slopes, mref, out, status)
    call check(status == RM_AEROBASIC_OK, 'vlm_general status')
    ! The Rust test bound: relative 1e-10 with a floor of 1e-3 for the size of the value.
    call compare(out(index + 1), o, 1.0e-10_c_double * max(abs(o), 1.0e-3_c_double), trim(line))
  end subroutine row_vlm

  subroutine row_lifting(line)
    character(len=*), intent(in) :: line
    character(len=2048) :: f(16), a(32)
    integer :: nf, na, index, i
    real(c_double) :: ar, taper, o, k, out(3), slope, beta
    real(c_double), target :: ctx(2)
    real(c_double), allocatable :: alpha(:)
    integer(c_int32_t) :: status
    call split(line, achar(9), f, nf)
    call split(trim(f(4)), ',', a, na)
    read (a(1), *) ar
    read (a(2), *) taper
    read (a(3), *) slope
    read (a(4), *) beta
    allocate (alpha(na - 4))
    do i = 5, na
      read (a(i), *) alpha(i - 4)
    end do
    read (f(5), *) index
    read (f(6), *) o
    read (f(8), *) k
    if (trim(f(1)) == 'lifting_line_general') then
      call aerobasic_lifting_line_general(ar, taper, alpha, slope, out, status)
    else
      ctx = [slope, beta]
      call aerobasic_lifting_line_nonlinear(ar, taper, alpha, curve, c_loc(ctx), 0.025_c_double, &
                                            0.5_c_double * eps, 20000_c_int32_t, out, status)
    end if
    call check(status == RM_AEROBASIC_OK, 'lifting line status')
    call compare(out(index + 1), o, k * eps * max(abs(o), 0.01_c_double), trim(line))
  end subroutine row_lifting

  subroutine row_atmosphere(line)
    character(len=*), intent(in) :: line
    character(len=2048) :: f(16), a(32)
    integer :: nf, na, index
    real(c_double) :: v(2), want, got, out4(4), out1
    integer(c_int32_t) :: status
    call split(line, achar(9), f, nf)
    call split(trim(f(3)), ',', a, na)
    read (a(1), *) v(1)
    v(2) = 0.0_c_double
    if (na > 1) read (a(2), *) v(2)
    read (f(4), *) want
    select case (trim(f(1)))
    case ('standard_atmosphere')
      call aerobasic_standard_atmosphere(v(1), out4, status)
      index = index_of(trim(f(2)))
      got = out4(index)
      call check(status == RM_AEROBASIC_OK, 'atmosphere status')
      call compare(got, want, 1.0e-12_c_double * abs(want), trim(line))
      return
    case ('geopotential_altitude')
      call aerobasic_geopotential_altitude(v(1), v(2), out1, status)
    case ('geometric_altitude')
      call aerobasic_geometric_altitude(v(1), v(2), out1, status)
    case ('pressure_altitude')
      call aerobasic_pressure_altitude(v(1), out1, status)
    case ('density_altitude')
      call aerobasic_density_altitude(v(1), out1, status)
    case default
      call aerobasic_prandtl_glauert(v(1), v(2), out1, status)
    end select
    call check(status == RM_AEROBASIC_OK, 'atmosphere status')
    select case (trim(f(1)))
    case ('geopotential_altitude', 'geometric_altitude')
      call compare(out1, want, max(1.0e-14_c_double * abs(want), 1.0e-9_c_double), trim(line))
    case ('prandtl_glauert')
      call compare(out1, want, 1.0e-14_c_double * abs(want), trim(line))
    case default
      call compare(out1, want, 1.0e-7_c_double, trim(line))
    end select
  end subroutine row_atmosphere

  !> Position of a result name of standard_atmosphere: T, P, rho, a.
  integer function index_of(name)
    character(len=*), intent(in) :: name
    select case (name)
    case ('T'); index_of = 1
    case ('P'); index_of = 2
    case ('rho'); index_of = 3
    case default; index_of = 4
    end select
  end function index_of

  subroutine invalid_inputs()
    real(c_double) :: out(4), none(0), mref(2)
    real(c_double), target :: ctx(2)
    integer(c_int32_t) :: status
    character(len=32) :: field
    ! Given a bad input, when a new function runs, then the status is invalid input and the program goes on.
    call aerobasic_naca6_mean_line(2.0_c_double, 0.4_c_double, 0.5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'naca6_mean_line bad a')
    ! Given an altitude out of range, when the atmosphere runs, then the status is invalid input.
    call aerobasic_standard_atmosphere(90000.0_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'standard_atmosphere bad h')
    call aerobasic_prandtl_glauert(1.0_c_double, 1.5_c_double, out(1), status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'prandtl_glauert bad mach')
    call aerobasic_naca6_mean_line_g_h(-1.0_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'naca6_mean_line_g_h bad a')
    call aerobasic_naca6_thickness(62_c_int32_t, 0.12_c_double, 0.5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'naca6_thickness bad family')
    call aerobasic_naca6_thickness_max(64_c_int32_t, out, status, field)
    call check(status == RM_AEROBASIC_OK .and. out(1) > 0.3_c_double, 'naca6_thickness_max')
    call aerobasic_naca6_leading_edge_radius(63_c_int32_t, 0.09_c_double, out, status, field)
    call check(status == RM_AEROBASIC_OK .and. out(1) > 0.0_c_double, 'naca6_leading_edge_radius')
    call aerobasic_naca6_surface(64_c_int32_t, 0.12_c_double, 1.0_c_double, 0.4_c_double, 0.5_c_double, out, status, field)
    call check(status == RM_AEROBASIC_OK .and. out(2) > 0.0_c_double, 'naca6_surface')
    call aerobasic_naca5_reflex_constants(999_c_int32_t, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'naca5_reflex_constants bad designation')
    call aerobasic_naca5_reflex_camber(221_c_int32_t, 0.3_c_double, 1.5_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'naca5_reflex_camber bad x')
    call aerobasic_naca5_reflex_surface(221_c_int32_t, 0.3_c_double, 0.12_c_double, 1.5_c_double, &
                                        AEROBASIC_TE_OPEN, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'naca5_reflex_surface bad x')
    mref = 0.0_c_double
    call aerobasic_vlm_general(-1.0_c_double, 0.5_c_double, 0.0_c_double, 0.1_c_double, 4, 1, &
                               AEROBASIC_SPACING_EQUAL, 0.0_c_double, none, mref, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'vlm_general bad aspect ratio')
    call aerobasic_lifting_line_general(-1.0_c_double, 0.4_c_double, [0.1_c_double], 6.0_c_double, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'lifting_line_general bad aspect ratio')
    ctx = [6.0_c_double, 0.0_c_double]
    call aerobasic_lifting_line_nonlinear(8.0_c_double, 0.4_c_double, [0.1_c_double], curve, c_loc(ctx), &
                                          0.0_c_double, 1.0e-10_c_double, 100_c_int32_t, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'lifting_line_nonlinear bad damping')
    call check(trim(field) == 'damping', 'lifting_line_nonlinear field name')
  end subroutine invalid_inputs

end program reference
