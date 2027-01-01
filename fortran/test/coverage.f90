! Coverage test: reads the C header capi/include/ricemath_aerobasic.h and fails, naming the function,
! when a function of the header has no raw interface and no generic wrapper in the Fortran source.
! Optional argument 1: the path of the Fortran source (default src/ricemath_aerobasic.f90), so that a
! copy of the source without one function can be tested. Run from the folder fortran/.
program coverage
  implicit none

  ! Functions of the header that the Fortran package does not offer. Each has a reason.
  ! error_kind: the C helper that maps a code to a kind; the package gives it as aerobasic_kind.
  character(len=64) :: exceptions(1) = 'error_kind'

  character(len=4096) :: header_line
  character(len=256) :: source_path
  character(len=64) :: name
  character(len=:), allocatable :: source, header
  integer :: unit, ios, p, q, missing, seen, k
  logical :: skip

  source_path = 'src/ricemath_aerobasic.f90'
  if (command_argument_count() >= 1) call get_command_argument(1, source_path)
  call read_all(trim(source_path), source)
  call read_all('../capi/include/ricemath_aerobasic.h', header)

  missing = 0
  seen = 0
  open (newunit=unit, file='../capi/include/ricemath_aerobasic.h', status='old', action='read', iostat=ios)
  if (ios /= 0) error stop 'cannot open the C header'
  do
    read (unit, '(a)', iostat=ios) header_line
    if (ios /= 0) exit
    if (header_line(1:21) /= 'int32_t rm_aerobasic_') cycle
    p = 22
    q = index(header_line(p:), '(') + p - 2
    name = header_line(p:q)
    ! The forms of this language come with its own task; require the plain C function.
    k = len_trim(name)
    if (k > 6) then
      if (name(k - 5:k) == '_ratio') then
        if (index(header, 'rm_aerobasic_' // name(:k - 6) // '(') /= 0) cycle
      end if
    end if
    if (k > 4) then
      if (name(k - 3:k) == '_i64') then
        if (index(header, 'rm_aerobasic_' // name(:k - 4) // '(') /= 0) cycle
      end if
    end if
    if (len_trim(name) > 4) then
      if (name(len_trim(name) - 3:len_trim(name)) == '_f32') cycle
    end if
    skip = .false.
    do k = 1, size(exceptions)
      if (len_trim(exceptions(k)) > 0 .and. trim(exceptions(k)) == trim(name)) skip = .true.
    end do
    if (skip) cycle
    seen = seen + 1
    ! The raw interface is `function rm_aerobasic_<name>(`; the wrapper is the public generic.
    if (index(source, 'function rm_aerobasic_' // trim(name) // '(') == 0) then
      missing = missing + 1
      write (*, '(2a)') 'MISSING in Fortran (raw interface): ', trim(name)
    else if (index(source, 'interface aerobasic_' // trim(name) // new_line('a')) == 0 .and. &
             index(source, 'subroutine aerobasic_' // trim(name) // '(') == 0) then
      missing = missing + 1
      write (*, '(2a)') 'MISSING in Fortran (wrapper): ', trim(name)
    end if
  end do
  close (unit)
  write (*, '(a,i0,a,i0,a)') 'coverage: ', seen, ' header functions, ', missing, ' missing'
  if (missing /= 0) error stop 'coverage check failed'

contains

  subroutine read_all(path, text)
    character(len=*), intent(in) :: path
    character(len=:), allocatable, intent(out) :: text
    integer :: u, st
    integer(8) :: size
    open (newunit=u, file=path, status='old', action='read', access='stream', form='unformatted', iostat=st)
    if (st /= 0) error stop 'cannot open the Fortran source'
    inquire (unit=u, size=size)
    allocate (character(len=size) :: text)
    read (u) text
    close (u)
  end subroutine read_all

end program coverage
