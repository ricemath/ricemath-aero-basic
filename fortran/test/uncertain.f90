! Checks of the measured Fortran procedures: plain calls still resolve to the plain procedures,
! the nominal values equal the plain results bit for bit, the optional correlation matrix, the
! errors, the near-limit and seam notes, and the reference file of the C ABI.
program uncertain
  use, intrinsic :: iso_c_binding
  use ricemath_aerobasic_uncertain
  implicit none

  integer :: failures
  failures = 0

  call plain_calls_keep_working()
  call nominal_bits_and_gradient()
  call correlation()
  call errors_and_notes()
  call seams()
  call reference_file()

  if (failures /= 0) then
    print '(a,i0,a)', 'FAILED: ', failures, ' checks'
    error stop 1
  end if
  print '(a)', 'uncertain: all checks passed'

contains

  subroutine check(ok, what)
    logical, intent(in) :: ok
    character(len=*), intent(in) :: what
    if (.not. ok) then
      failures = failures + 1
      print '(2a)', 'FAIL: ', what
    end if
  end subroutine check

  ! Given the plain arguments, when a same-name generic is called, then the plain procedure runs.
  subroutine plain_calls_keep_working()
    real(c_double) :: out(2)
    integer(c_int32_t) :: status
    character(len=32) :: field
    call aerobasic_naca4_camber(0.02_c_double, 0.4_c_double, 0.2_c_double, out, status, field)
    call check(status == RM_AEROBASIC_OK, 'plain camber status')
    call check(out(1) > 0, 'plain camber value')
    call aerobasic_naca4_thickness(1.5_c_double, 0.3_c_double, AEROBASIC_TE_OPEN, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'plain error kind')
    call check(trim(field) == 't', 'plain error field')
  end subroutine plain_calls_keep_working

  ! Given exact and measured inputs, when both forms run, then the nominal values are the same bits.
  subroutine nominal_bits_and_gradient()
    real(c_double) :: plain(4), up, down, h
    type(measured_result) :: res(4)
    integer(c_int32_t) :: status
    character(len=32) :: field
    integer :: i
    call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double, 0.5_c_double, &
                                 AEROBASIC_TE_OPEN, plain, status, field)
    call aerobasic_naca4_surface(measured(0.02_c_double, 0.001_c_double), measured(0.4_c_double, 0.02_c_double), &
                                 measured(0.12_c_double, 0.005_c_double), measured(0.5_c_double, 0.0_c_double), &
                                 AEROBASIC_TE_OPEN, res, status, field)
    call check(status == RM_AEROBASIC_OK, 'measured surface status')
    do i = 1, 4
      call check(same(res(i)%value, plain(i)), 'surface nominal bits')
      call check(res(i)%std_dev > 0, 'surface std_dev')
      call check(res(i)%n_inputs == 4, 'surface n_inputs')
      call check(res(i)%note_kind == AEROBASIC_NOTE_NONE, 'surface no note')
      call check(aerobasic_note_text(res(i)) == 'none', 'surface note text')
    end do
    ! Given a central difference of the plain call, then the gradient entry for t agrees.
    h = 1.0e-6_c_double
    call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double + h, 0.5_c_double, &
                                 AEROBASIC_TE_OPEN, plain, status)
    up = plain(2)
    call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double - h, 0.5_c_double, &
                                 AEROBASIC_TE_OPEN, plain, status)
    down = plain(2)
    call check(abs(res(2)%gradient(3) - (up - down) / (2 * h)) < 1.0e-6_c_double, 'surface gradient of t')
    ! Given inputs without any deviation, then every deviation is exactly zero.
    call aerobasic_naca4_surface(measured(0.02_c_double), measured(0.4_c_double), measured(0.12_c_double), &
                                 measured(0.5_c_double), AEROBASIC_TE_OPEN, res, status, field)
    call check(status == RM_AEROBASIC_OK, 'exact status')
    do i = 1, 4
      call check(same(res(i)%std_dev, 0.0_c_double), 'exact inputs give zero deviation')
    end do
  end subroutine nominal_bits_and_gradient

  ! Given an omitted, an identity and a linked matrix, then omitted equals identity and the link changes u.
  subroutine correlation()
    type(measured_result) :: a(1), b(1), c(1)
    integer(c_int32_t) :: status
    real(c_double) :: ident(2, 2), linked(2, 2), u2
    type(measured) :: t, x
    t = measured(0.12_c_double, 0.01_c_double)
    x = measured(0.3_c_double, 0.02_c_double)
    ident = reshape([1.0_c_double, 0.0_c_double, 0.0_c_double, 1.0_c_double], [2, 2])
    linked = reshape([1.0_c_double, 0.5_c_double, 0.5_c_double, 1.0_c_double], [2, 2])
    call aerobasic_naca4_thickness(t, x, AEROBASIC_TE_OPEN, a, status)
    call aerobasic_naca4_thickness(t, x, AEROBASIC_TE_OPEN, b, status, corr=ident)
    call aerobasic_naca4_thickness(t, x, AEROBASIC_TE_OPEN, c, status, corr=linked)
    call check(status == RM_AEROBASIC_OK, 'linked status')
    call check(same(a(1)%std_dev, b(1)%std_dev), 'omitted equals identity')
    u2 = (a(1)%gradient(1) * t%std_dev)**2 + (a(1)%gradient(2) * x%std_dev)**2
    call check(abs(a(1)%std_dev**2 - u2) < 1.0e-12_c_double * u2, 'identity sum of squares')
    u2 = u2 + 2 * 0.5_c_double * a(1)%gradient(1) * a(1)%gradient(2) * t%std_dev * x%std_dev
    call check(abs(c(1)%std_dev**2 - u2) < 1.0e-12_c_double * abs(u2), 'full covariance sum')
    call aerobasic_naca4_thickness(t, x, AEROBASIC_TE_OPEN, c, status, corr=ident(1:1, 1:1))
    call check(status /= RM_AEROBASIC_OK, 'wrong matrix size is refused')
  end subroutine correlation

  subroutine errors_and_notes()
    type(measured_result) :: r(1)
    integer(c_int32_t) :: status
    character(len=32) :: field
    real(c_double) :: nan, inf
    nan = transfer(int(z'7FF8000000000000', c_int64_t), 1.0_c_double)
    inf = transfer(int(z'7FF0000000000000', c_int64_t), 1.0_c_double)
    ! Given a bad deviation, then the status names std_dev.
    call aerobasic_naca4_thickness(measured(0.12_c_double, -0.01_c_double), measured(0.3_c_double), &
                                   AEROBASIC_TE_OPEN, r, status, field)
    call check(aerobasic_kind(status) == AEROBASIC_BAD_STD_DEV, 'negative deviation kind')
    call check(index(field, 'std_dev') > 0, 'negative deviation field')
    call aerobasic_naca4_thickness(measured(0.12_c_double, inf), measured(0.3_c_double), &
                                   AEROBASIC_TE_OPEN, r, status, field)
    call check(aerobasic_kind(status) == AEROBASIC_BAD_STD_DEV, 'infinite deviation kind')
    call aerobasic_naca4_thickness(measured(0.12_c_double, nan), measured(0.3_c_double), &
                                   AEROBASIC_TE_OPEN, r, status, field)
    call check(aerobasic_kind(status) == AEROBASIC_BAD_STD_DEV, 'nan deviation kind')
    ! Given a bad nominal input, then the core reason is kept.
    call aerobasic_naca4_thickness(measured(1.5_c_double, 0.01_c_double), measured(0.3_c_double), &
                                   AEROBASIC_TE_OPEN, r, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'nominal error kind')
    call check(trim(field) == 't', 'nominal error field')
    ! Given an interval across the limit x = 1, then the call succeeds with a near-limit note.
    call aerobasic_naca4_thickness(measured(0.12_c_double, 0.001_c_double), measured(0.99_c_double, 0.01_c_double), &
                                   AEROBASIC_TE_OPEN, r, status, field)
    call check(status == RM_AEROBASIC_OK, 'near limit status')
    call check(r(1)%note_kind == AEROBASIC_NOTE_NEAR_LIMIT, 'near limit kind')
    call check(aerobasic_note_text(r(1)) == 'near_limit: x', 'near limit text')
    call check(r(1)%std_dev > 0, 'near limit std_dev')
    ! Given a short result array, then the status is invalid input.
    call aerobasic_naca4_thickness_max(measured(0.12_c_double, 0.001_c_double), AEROBASIC_TE_OPEN, r, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, 'short result array')
  end subroutine errors_and_notes

  ! Given a deviation across the camber seam x = p, then the result stays available (corner) and the
  ! step is small against u, so the note is a plain value with a gradient.
  subroutine seams()
    type(measured_result) :: r(2)
    integer(c_int32_t) :: status
    call aerobasic_naca4_camber(measured(0.02_c_double, 0.001_c_double), measured(0.4_c_double), &
                                measured(0.4_c_double, 0.01_c_double), r, status)
    call check(status == RM_AEROBASIC_OK, 'seam status')
    call check(aerobasic_available(r(1)) .and. aerobasic_available(r(2)), 'seam outputs available')
    call check(r(2)%std_dev > 0, 'seam slope deviation')
    call check(abs(r(2)%gradient(3)) > 0, 'seam gradient')
    call thin_seam()
  end subroutine seams

  ! Given the camber seam x = p inside the interval of x, then the slope step is a corner: the call
  ! succeeds, every output stays usable, a near-limit note names an input, and the gradient is scaled
  ! so that the deviation is the propagated sum of the gradient and the input deviations. With exact
  ! inputs there is no deviation and no note.
  subroutine thin_seam()
    type(measured_result) :: r(2), e(2)
    integer(c_int32_t) :: status
    real(c_double) :: sd(3), u2
    integer :: i
    logical :: named
    sd = [0.001_c_double, 0.0_c_double, 0.01_c_double]
    call aerobasic_naca4_camber(measured(0.02_c_double, sd(1)), measured(0.4_c_double, sd(2)), &
                                measured(0.405_c_double, sd(3)), r, status)
    call check(status == RM_AEROBASIC_OK, 'camber seam status')
    named = .false.
    do i = 1, 2
      call check(aerobasic_available(r(i)), 'camber seam output available')
      call check(r(i)%std_dev > 0 .and. r(i)%std_dev < huge(1.0_c_double), 'camber seam std_dev finite')
      u2 = sum((r(i)%gradient(1:3) * sd)**2)
      call check(abs(r(i)%std_dev**2 - u2) <= 1.0e-9_c_double * u2, 'seam gradient is scaled to std_dev')
      if (r(i)%note_kind == AEROBASIC_NOTE_NEAR_LIMIT) then
        named = named .or. index(aerobasic_note_text(r(i)), 'near_limit: ') == 1
      end if
    end do
    call check(named, 'camber seam note names an input')
    call aerobasic_naca4_camber(measured(0.02_c_double), measured(0.4_c_double), measured(0.405_c_double), e, status)
    call check(status == RM_AEROBASIC_OK, 'exact seam status')
    do i = 1, 2
      call check(e(i)%note_kind == AEROBASIC_NOTE_NONE, 'exact inputs give no note')
    end do
  end subroutine thin_seam

  ! Given the reference file of the C ABI, then every in-scope row agrees (relative 1e-9).
  subroutine reference_file()
    integer :: unit, ios, rows
    character(len=4000) :: line
    character(len=64) :: name
    integer :: t1, t2, t3, t4, t5, colon, n
    real(c_double) :: v(3), s(3), g(3), want_sd
    type(measured_result) :: r(4)
    integer(c_int32_t) :: status
    integer :: out
    rows = 0
    open (newunit=unit, file='../tests/data/uncertain_reference.tsv', status='old', action='read', iostat=ios)
    call check(ios == 0, 'reference file opens')
    if (ios /= 0) return
    do
      read (unit, '(a)', iostat=ios) line
      if (ios /= 0) exit
      t1 = index(line, achar(9))
      name = line(1:t1 - 1)
      t2 = t1 + index(line(t1 + 1:), achar(9))
      t3 = t2 + index(line(t2 + 1:), achar(9))
      t4 = t3 + index(line(t3 + 1:), achar(9))
      t5 = t4 + index(line(t4 + 1:), achar(9))
      read (line(t1 + 1:t2 - 1), *) out
      v = 0
      s = 0
      g = 0
      colon = index(name, ':')
      n = 0
      if (colon > 0) then
        read (name(colon + 1:), *) n
        name = name(1:colon - 1)
      end if
      select case (trim(name))
      case ('naca6_mean_line_g_h')
        read (line(t2 + 1:t3 - 1), *) v(1)
        read (line(t3 + 1:t4 - 1), *) s(1)
        read (line(t4 + 1:t5 - 1), *) g(1)
        read (line(t5 + 1:), *) want_sd
        call aerobasic_naca6_mean_line_g_h(measured(v(1), s(1)), r, status)
        call agree(r(out + 1)%gradient(1), g(1), 'g_h gradient')
        call agree(r(out + 1)%std_dev, want_sd, 'g_h std_dev')
      case ('naca6_mean_line')
        read (line(t2 + 1:t3 - 1), *) v
        read (line(t3 + 1:t4 - 1), *) s
        read (line(t4 + 1:t5 - 1), *) g
        read (line(t5 + 1:), *) want_sd
        call aerobasic_naca6_mean_line(measured(v(1), s(1)), measured(v(2), s(2)), measured(v(3), s(3)), r, status)
        call agree(r(out + 1)%gradient(1), g(1), 'mean_line gradient 1')
        call agree(r(out + 1)%gradient(2), g(2), 'mean_line gradient 2')
        call agree(r(out + 1)%gradient(3), g(3), 'mean_line gradient 3')
        call agree(r(out + 1)%std_dev, want_sd, 'mean_line std_dev')
      case ('thin_naca4')
        read (line(t2 + 1:t3 - 1), *) v
        read (line(t3 + 1:t4 - 1), *) s
        read (line(t4 + 1:t5 - 1), *) g
        read (line(t5 + 1:), *) want_sd
        call aerobasic_thin_naca4(measured(v(1), s(1)), measured(v(2), s(2)), measured(v(3), s(3)), r, status)
        call agree(r(out + 1)%gradient(1), g(1), 'thin gradient 1')
        call agree(r(out + 1)%gradient(2), g(2), 'thin gradient 2')
        call agree(r(out + 1)%gradient(3), g(3), 'thin gradient 3')
        call agree(r(out + 1)%std_dev, want_sd, 'thin std_dev')
      case ('thin_naca4_fourier')
        read (line(t2 + 1:t3 - 1), *) v(1:2)
        read (line(t3 + 1:t4 - 1), *) s(1:2)
        read (line(t4 + 1:t5 - 1), *) g(1:2)
        read (line(t5 + 1:), *) want_sd
        call aerobasic_thin_naca4_fourier(measured(v(1), s(1)), measured(v(2), s(2)), int(n, c_int32_t), r, status)
        call agree(r(1)%gradient(1), g(1), 'fourier gradient 1')
        call agree(r(1)%gradient(2), g(2), 'fourier gradient 2')
        call agree(r(1)%std_dev, want_sd, 'fourier std_dev')
      case ('kp_delta_star_ratio', 'kp_theta_ratio', 'kp_wall_shear_parameter')
        read (line(t2 + 1:t3 - 1), *) v(1)
        read (line(t3 + 1:t4 - 1), *) s(1)
        read (line(t4 + 1:t5 - 1), *) g(1)
        read (line(t5 + 1:), *) want_sd
        select case (trim(name))
        case ('kp_delta_star_ratio')
          call aerobasic_kp_delta_star_ratio(measured(v(1), s(1)), r, status)
        case ('kp_theta_ratio')
          call aerobasic_kp_theta_ratio(measured(v(1), s(1)), r, status)
        case default
          call aerobasic_kp_wall_shear_parameter(measured(v(1), s(1)), r, status)
        end select
        call agree(r(out + 1)%gradient(1), g(1), 'kp gradient')
        call agree(r(out + 1)%std_dev, want_sd, 'kp std_dev')
      case ('ludwieg_tillmann_cf')
        read (line(t2 + 1:t3 - 1), *) v(1:2)
        read (line(t3 + 1:t4 - 1), *) s(1:2)
        read (line(t4 + 1:t5 - 1), *) g(1:2)
        read (line(t5 + 1:), *) want_sd
        call aerobasic_ludwieg_tillmann_cf(measured(v(1), s(1)), measured(v(2), s(2)), r, status)
        call agree(r(out + 1)%gradient(1), g(1), 'ludwieg gradient 1')
        call agree(r(out + 1)%gradient(2), g(2), 'ludwieg gradient 2')
        call agree(r(out + 1)%std_dev, want_sd, 'ludwieg std_dev')
      case ('thwaites_lambda')
        read (line(t2 + 1:t3 - 1), *) v
        read (line(t3 + 1:t4 - 1), *) s
        read (line(t4 + 1:t5 - 1), *) g
        read (line(t5 + 1:), *) want_sd
        call aerobasic_thwaites_lambda(measured(v(1), s(1)), measured(v(2), s(2)), measured(v(3), s(3)), r, status)
        call agree(r(out + 1)%gradient(1), g(1), 'lambda gradient 1')
        call agree(r(out + 1)%gradient(2), g(2), 'lambda gradient 2')
        call agree(r(out + 1)%gradient(3), g(3), 'lambda gradient 3')
        call agree(r(out + 1)%std_dev, want_sd, 'lambda std_dev')
      case default
        cycle
      end select
      call check(status == RM_AEROBASIC_OK, 'reference status')
      rows = rows + 1
    end do
    close (unit)
    call check(rows >= 20, 'reference rows were read')
    call airspeed_uncertain()
  end subroutine reference_file

  subroutine airspeed_uncertain()
    type(measured_result) :: r(1)
    real(c_double) :: p(1)
    integer(c_int32_t) :: st
    call aerobasic_mach_from_impact_pressure(13861.45_c_double, 26436.0_c_double, p, st)
    call aerobasic_mach_from_impact_pressure(measured(13861.45_c_double, 30.0_c_double), &
        measured(26436.0_c_double, 40.0_c_double), r, st)
    call check(st == RM_AEROBASIC_OK .and. same(r(1)%value, p(1)) .and. r(1)%std_dev > 0.0_c_double, 'mach_u')
    call aerobasic_cas_from_mach(0.8_c_double, 26436.0_c_double, p, st)
    call aerobasic_cas_from_mach(measured(0.8_c_double, 0.01_c_double), &
        measured(26436.0_c_double, 50.0_c_double), r, st)
    call check(st == RM_AEROBASIC_OK .and. same(r(1)%value, p(1)) .and. r(1)%std_dev > 0.0_c_double, 'cas_u')
    call aerobasic_tas_from_cas(150.0_c_double, 26436.0_c_double, 223.15_c_double, p, st)
    call aerobasic_tas_from_cas(measured(150.0_c_double, 1.0_c_double), &
        measured(26436.0_c_double, 100.0_c_double), measured(223.15_c_double, 1.0_c_double), r, st)
    call check(st == RM_AEROBASIC_OK .and. same(r(1)%value, p(1)) .and. r(1)%std_dev > 0.0_c_double, 'tas_u')
    call aerobasic_total_temperature(223.15_c_double, 0.8_c_double, 0.9_c_double, p, st)
    call aerobasic_total_temperature(measured(223.15_c_double, 0.5_c_double), &
        measured(0.8_c_double, 0.01_c_double), measured(0.9_c_double, 0.02_c_double), r, st)
    call check(st == RM_AEROBASIC_OK .and. same(r(1)%value, p(1)) .and. r(1)%std_dev > 0.0_c_double, 'tt_u')
    call aerobasic_mach_from_impact_pressure(measured(-1.0_c_double, 1.0_c_double), &
        measured(26436.0_c_double, 1.0_c_double), r, st)
    call check(iand(st, 255_c_int32_t) == RM_AEROBASIC_INVALID_INPUT, 'mach_u invalid')
    call aerobasic_mach_from_impact_pressure(measured(0.0_c_double, 1.0_c_double), &
        measured(26436.0_c_double, 1.0_c_double), r, st)
    call check(iand(st, 255_c_int32_t) == AEROBASIC_UNAVAILABLE, 'mach_u unavailable')
  end subroutine airspeed_uncertain

  logical function same(a, b)
    real(c_double), intent(in) :: a, b
    same = transfer(a, 0_c_int64_t) == transfer(b, 0_c_int64_t)
  end function same

  subroutine agree(got, want, what)
    real(c_double), intent(in) :: got, want
    character(len=*), intent(in) :: what
    call check(abs(got - want) <= 1.0e-9_c_double * max(abs(want), 1.0e-12_c_double), what)
  end subroutine agree

end program uncertain
