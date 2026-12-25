! Replays the f64 rows of the fixture results file (the file the Rust crate writes: one row for
! every case of tests/fixtures). Each row runs through the Fortran wrappers; the status code,
! the bits of every result value and the name of the bad input must equal those of the row.
! The file name is in the variable RICEMATH_AERO_BASIC_RESULTS.
program replay
  use, intrinsic :: iso_c_binding
  use, intrinsic :: iso_fortran_env, only: int64
  use, intrinsic :: ieee_arithmetic, only: ieee_is_nan
  use ricemath_aerobasic
  implicit none

  integer, parameter :: maxline = 8192
  character(len=:), allocatable :: line
  character(len=1024) :: path
  character(len=64) :: fieldname
  integer :: unit, ios, plen, rows, bad, ncount(0:17), k
  logical :: have_end
  integer :: declared

  call get_environment_variable('RICEMATH_AERO_BASIC_RESULTS', path, plen)
  if (plen == 0) error stop 'RICEMATH_AERO_BASIC_RESULTS is not set'
  open (newunit=unit, file=path(1:plen), status='old', action='read', iostat=ios)
  if (ios /= 0) error stop 'cannot open the results file'
  allocate (character(len=maxline) :: line)
  rows = 0
  bad = 0
  ncount = 0
  have_end = .false.
  declared = -1
  do
    read (unit, '(a)', iostat=ios) line
    if (ios /= 0) exit
    if (line(1:4) == 'END' // achar(9) .or. line(1:4) == 'END ') then
      read (line(5:), *) declared
      have_end = .true.
    else if (line(1:2) == 'R' // achar(9)) then
      call replay_row(trim(line), bad, rows, ncount)
    end if
  end do
  close (unit)
  fieldname = ' '
  if (.not. have_end) error stop 'the results file has no END line'
  write (*, '(a,i0,a,i0,a)') 'replay: ', rows, ' f64 rows, ', bad, ' differences'
  do k = 0, 17
    if (ncount(k) == 0) error stop 'a function has no row'
  end do
  if (bad /= 0) error stop 'the replay found differences'
  if (declared < rows) error stop 'END line is smaller than the replayed rows'

contains

  !> Splits s at the tab characters into n fixed-length parts (a deferred-length result stopped
  !> the compiler gfortran 15, so the parts have the length maxline).
  subroutine tab_split(s, n, parts)
    character(len=*), intent(in) :: s
    integer, intent(in) :: n
    character(len=maxline), intent(out) :: parts(n)
    integer :: start, cnt, p
    parts = ' '
    start = 1
    cnt = 0
    do while (cnt < n)
      cnt = cnt + 1
      p = index(s(start:), achar(9))
      if (p == 0) then
        parts(cnt) = s(start:)
        exit
      end if
      parts(cnt) = s(start:start + p - 2)
      start = start + p
    end do
  end subroutine tab_split

  function hex_count(s) result(n)
    character(len=*), intent(in) :: s
    integer :: n, i
    if (s == '-' .or. len_trim(s) == 0) then
      n = 0
    else
      n = count([(s(i:i) == ',', i=1, len_trim(s))]) + 1
    end if
  end function hex_count

  !> Reads the doubles of a comma list of 16-digit hexadecimal bit patterns.
  subroutine read_hex(s, v)
    character(len=*), intent(in) :: s
    real(c_double), allocatable, intent(out) :: v(:)
    integer :: n, i, pos
    integer(int64) :: bits
    n = hex_count(s)
    allocate (v(n))
    pos = 1
    do i = 1, n
      read (s(pos:pos + 15), '(z16)') bits
      v(i) = transfer(bits, 1.0_c_double)
      pos = pos + 17
    end do
  end subroutine read_hex

  function as_int(v) result(k)
    real(c_double), intent(in) :: v
    integer :: k
    if (ieee_is_nan(v)) then
      k = 0
    else if (abs(v) > 2.0e9_c_double) then
      k = int(sign(2.0e9_c_double, v))
    else
      k = nint(v)
    end if
  end function as_int

  subroutine replay_row(row, bad, rows, ncount)
    character(len=*), intent(in) :: row
    integer, intent(inout) :: bad, rows, ncount(0:17)
    character(len=maxline) :: parts(8)
    real(c_double), allocatable :: x(:), want(:), out(:), a(:), cp(:), nodes(:)
    integer(c_int32_t) :: status, want_status
    integer :: number, n, nn, ios
    character(len=64) :: field, want_field
    logical :: same

    call tab_split(row, 8, parts)
    if (trim(parts(2)) /= 'f64') return
    read (parts(3), *) number
    if (number > 17) return
    call read_hex(trim(parts(5)), x)
    call read_hex(trim(parts(6)), want)
    read (parts(7), *, iostat=ios) want_status
    want_field = trim(parts(8))
    rows = rows + 1
    ncount(number) = ncount(number) + 1
    field = ' '

    select case (number)
    case (0)
      n = 0
      do while (n * (n + 1) < size(x))
        n = n + 1
      end do
      a = x
      allocate (out(n))
      call aerobasic_solve_dense(a, n, out, status, field)
    case (1)
      allocate (out(1))
      call aerobasic_naca4_thickness(x(1), x(2), as_int(x(3)), out, status, field)
    case (2)
      allocate (out(2))
      call aerobasic_naca4_camber(x(1), x(2), x(3), out, status, field)
    case (3)
      allocate (out(4))
      call aerobasic_naca4_surface(x(1), x(2), x(3), x(4), as_int(x(5)), out, status, field)
    case (4)
      allocate (out(2))
      call aerobasic_naca4_thickness_max(x(1), as_int(x(2)), out, status, field)
    case (5)
      allocate (out(2))
      call aerobasic_joukowski_point(x(1), x(2), x(3), out, status, field)
    case (6)
      allocate (out(3))
      call aerobasic_joukowski_lift(x(1), x(2), x(3), out, status, field)
    case (7)
      allocate (out(1))
      call aerobasic_joukowski_cp(x(1), x(2), x(3), x(4), out, status, field)
    case (8)
      allocate (out(3))
      call aerobasic_lifting_line(x(1), x(2), x(3), x(4), x(5), as_int(x(6)), out, status, field)
    case (9)
      allocate (out(2))
      call aerobasic_elliptic_wing(x(1), x(2), x(3), out, status, field)
    case (10)
      allocate (out(2))
      call aerobasic_naca5_constants(x(1), x(2), out, status, field)
    case (11)
      allocate (out(2))
      call aerobasic_naca5_camber(x(1), x(2), x(3), out, status, field)
    case (12)
      allocate (out(4))
      call aerobasic_naca5_surface(x(1), x(2), x(3), x(4), as_int(x(5)), out, status, field)
    case (13)
      n = max(as_int(x(5)), -1)
      allocate (out(2 * (n + 1)))
      call aerobasic_naca4_nodes(x(1), x(2), x(3), as_int(x(4)), out, status, field)
    case (14)
      nodes = x(2:)
      nn = size(nodes) / 2
      allocate (cp(max(nn - 1, 0)), out(3))
      call aerobasic_hess_smith(nodes, x(1), cp, out, status, field)
      out = [out, cp]
    case (15)
      allocate (out(4))
      call aerobasic_thin_naca4(x(1), x(2), x(3), out, status, field)
    case (16)
      allocate (out(1))
      call aerobasic_thin_naca4_fourier(x(1), x(2), as_int(x(3)), out, status, field)
    case (17)
      allocate (out(2))
      call aerobasic_vlm(x(1), x(2), x(3), x(4), as_int(x(5)), out, status, field)
    case default
      return
    end select

    same = (status == want_status)
    if (same .and. status == 0) then
      same = size(out) == size(want)
      if (same) same = all(transfer(out, [0_int64]) == transfer(want, [0_int64]))
    else if (same) then
      same = (trim(field) == trim(want_field)) .or. (trim(want_field) == '-')
    end if
    if (.not. same) then
      bad = bad + 1
      if (bad <= 10) then
        write (*, '(a,i0,2a,2(a,i0))') 'difference: function ', number, ' case ', trim(parts(4)), &
          ' want status ', want_status, ' got ', status
      end if
    end if
  end subroutine replay_row

end program replay
