! Checks the Fortran forms of the airspeed, viscosity and boundary-layer correlation functions
! against the reference files tests/fixtures/airspeed.tsv and tests/fixtures/x38_boundary_layer.tsv
! (read in place, same relative bound as the Rust test: 1e-12), the gamma, altitude and unit
! forms against their parts, and one invalid input each. Run from the folder fortran/.
program airspeed
  use, intrinsic :: iso_c_binding
  use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
  use ricemath_aerobasic
  implicit none

  integer :: failures, rows

  failures = 0
  rows = 0
  call replay_file('../tests/fixtures/airspeed.tsv')
  call replay_file('../tests/fixtures/x38_boundary_layer.tsv')
  call composed_forms()
  call invalid_inputs()
  write (*, '(a,i0,a,i0,a)') 'airspeed: ', rows, ' rows, ', failures, ' differences'
  if (failures /= 0) error stop 'airspeed checks failed'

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

  function count_commas(s) result(n)
    character(len=*), intent(in) :: s
    integer :: n, i
    n = 0
    do i = 1, len(s)
      if (s(i:i) == ',') n = n + 1
    end do
  end function count_commas

  function close_to(got, want, rel) result(ok)
    real(c_double), intent(in) :: got, want, rel
    logical :: ok
    ok = abs(got - want) <= rel * abs(want) + 1.0e-300_c_double
  end function close_to

  !> Calls the function `name` with the arguments v. Gives status 99 for an unknown name.
  subroutine call_function(name, v, out, status, field)
    character(len=*), intent(in) :: name
    real(c_double), intent(in) :: v(:)
    real(c_double), intent(out) :: out
    integer(c_int32_t), intent(out) :: status
    character(len=*), intent(out) :: field
    out = 0.0_c_double
    field = ' '
    status = 99
    select case (name)
    case ('cas_from_mach')
      call aerobasic_cas_from_mach(v(1), v(2), out, status, field)
    case ('cas_from_mach_at_altitude')
      call aerobasic_cas_from_mach_at_altitude(v(1), v(2), out, status, field)
    case ('cas_from_tas')
      call aerobasic_cas_from_tas(v(1), v(2), v(3), out, status, field)
    case ('cas_from_tas_at_altitude')
      call aerobasic_cas_from_tas_at_altitude(v(1), v(2), out, status, field)
    case ('compressibility_ratio')
      call aerobasic_compressibility_ratio(v(1), out, status, field)
    case ('dynamic_pressure')
      call aerobasic_dynamic_pressure(v(1), v(2), out, status, field)
    case ('dynamic_pressure_at_altitude')
      call aerobasic_dynamic_pressure_at_altitude(v(1), v(2), out, status, field)
    case ('dynamic_pressure_from_tas')
      call aerobasic_dynamic_pressure_from_tas(v(1), v(2), out, status, field)
    case ('dynamic_pressure_gamma')
      call aerobasic_dynamic_pressure_gamma(v(1), v(2), v(3), out, status, field)
    case ('eas_from_cas')
      call aerobasic_eas_from_cas(v(1), v(2), out, status, field)
    case ('eas_from_cas_at_altitude')
      call aerobasic_eas_from_cas_at_altitude(v(1), v(2), out, status, field)
    case ('eas_from_mach')
      call aerobasic_eas_from_mach(v(1), v(2), out, status, field)
    case ('eas_from_tas')
      call aerobasic_eas_from_tas(v(1), v(2), out, status, field)
    case ('feet_to_m')
      call aerobasic_feet_to_m(v(1), out, status, field)
    case ('head_entrainment_f_cb')
      call aerobasic_head_entrainment_f_cb(v(1), out, status, field)
    case ('head_h1_cb')
      call aerobasic_head_h1_cb(v(1), out, status, field)
    case ('impact_pressure')
      call aerobasic_impact_pressure(v(1), v(2), out, status, field)
    case ('impact_pressure_at_altitude')
      call aerobasic_impact_pressure_at_altitude(v(1), v(2), out, status, field)
    case ('impact_pressure_gamma')
      call aerobasic_impact_pressure_gamma(v(1), v(2), v(3), out, status, field)
    case ('kinematic_viscosity')
      call aerobasic_kinematic_viscosity(v(1), v(2), out, status, field)
    case ('knots_to_ms')
      call aerobasic_knots_to_ms(v(1), out, status, field)
    case ('mach_from_cas')
      call aerobasic_mach_from_cas(v(1), v(2), out, status, field)
    case ('mach_from_cas_at_altitude')
      call aerobasic_mach_from_cas_at_altitude(v(1), v(2), out, status, field)
    case ('mach_from_impact_pressure')
      call aerobasic_mach_from_impact_pressure(v(1), v(2), out, status, field)
    case ('mach_from_impact_pressure_gamma')
      call aerobasic_mach_from_impact_pressure_gamma(v(1), v(2), v(3), out, status, field)
    case ('mach_from_tas')
      call aerobasic_mach_from_tas(v(1), v(2), out, status, field)
    case ('reynolds_number')
      call aerobasic_reynolds_number(v(1), v(2), v(3), v(4), out, status, field)
    case ('reynolds_per_length')
      call aerobasic_reynolds_per_length(v(1), v(2), v(3), v(4), out, status, field)
    case ('static_temperature')
      call aerobasic_static_temperature(v(1), v(2), v(3), out, status, field)
    case ('sutherland_viscosity')
      call aerobasic_sutherland_viscosity(v(1), v(2), v(3), v(4), out, status, field)
    case ('tas_from_cas')
      call aerobasic_tas_from_cas(v(1), v(2), v(3), out, status, field)
    case ('tas_from_cas_at_altitude')
      call aerobasic_tas_from_cas_at_altitude(v(1), v(2), out, status, field)
    case ('tas_from_eas')
      call aerobasic_tas_from_eas(v(1), v(2), out, status, field)
    case ('tas_from_mach')
      call aerobasic_tas_from_mach(v(1), v(2), out, status, field)
    case ('tas_from_mach_at_altitude')
      call aerobasic_tas_from_mach_at_altitude(v(1), v(2), out, status, field)
    case ('thwaites_h_cb')
      call aerobasic_thwaites_h_cb(v(1), out, status, field)
    case ('thwaites_l_cb')
      call aerobasic_thwaites_l_cb(v(1), out, status, field)
    case ('total_temperature')
      call aerobasic_total_temperature(v(1), v(2), v(3), out, status, field)
    end select
  end subroutine call_function

  subroutine replay_file(path)
    character(len=*), intent(in) :: path
    character(len=1024) :: line
    character(len=64) :: name
    real(c_double) :: v(8), want, out
    integer(c_int32_t) :: status
    character(len=32) :: field
    integer :: unit, ios, t1, t2, t3, nf
    v = 0.0_c_double
    open (newunit=unit, file=path, status='old', action='read', iostat=ios)
    if (ios /= 0) error stop 'cannot open the reference file'
    do
      read (unit, '(a)', iostat=ios) line
      if (ios /= 0) exit
      if (line(1:1) == '#' .or. line(1:8) == 'function') cycle
      t1 = index(line, achar(9))
      t2 = t1 + index(line(t1 + 1:), achar(9))
      t3 = t2 + index(line(t2 + 1:), achar(9))
      name = line(1:t1 - 1)
      nf = count_commas(line(t2 + 1:t3 - 1)) + 1
      read (line(t2 + 1:t3 - 1), *) v(1:nf)
      read (line(t3 + 1:), *) want
      ! ludwieg_tillmann_cf has its own replay in boundary.f90.
      if (trim(name) == 'ludwieg_tillmann_cf') cycle
      call call_function(trim(name), v(1:nf), out, status, field)
      call check(status == RM_AEROBASIC_OK .and. close_to(out, want, 1.0e-12_c_double), trim(line))
    end do
    close (unit)
  end subroutine replay_file

  subroutine composed_forms()
    real(c_double) :: a, b, c, p, t
    integer(c_int32_t) :: status
    ! Given Mach 0.8 at 11000 m, when the altitude form runs, then it equals the form with the
    ! standard pressure of that altitude.
    call aerobasic_dynamic_pressure_at_altitude(0.8_c_double, 11000.0_c_double, a, status)
    call check(status == RM_AEROBASIC_OK, 'dynamic_pressure_at_altitude status')
    call pressure_at(11000.0_c_double, p, t)
    call aerobasic_dynamic_pressure(0.8_c_double, p, b, status)
    call check(close_to(a, b, 1.0e-9_c_double), 'dynamic_pressure_at_altitude value')
    call aerobasic_impact_pressure_at_altitude(0.8_c_double, 11000.0_c_double, a, status)
    call aerobasic_impact_pressure(0.8_c_double, p, b, status)
    call check(close_to(a, b, 1.0e-9_c_double), 'impact_pressure_at_altitude value')
    call aerobasic_cas_from_mach_at_altitude(0.8_c_double, 11000.0_c_double, a, status)
    call aerobasic_cas_from_mach(0.8_c_double, p, b, status)
    call check(close_to(a, b, 1.0e-9_c_double), 'cas_from_mach_at_altitude value')
    call aerobasic_mach_from_cas_at_altitude(a, 11000.0_c_double, c, status)
    call check(status == RM_AEROBASIC_OK .and. close_to(c, 0.8_c_double, 1.0e-9_c_double), &
               'mach_from_cas_at_altitude round trip')
    call aerobasic_tas_from_mach_at_altitude(0.8_c_double, 11000.0_c_double, a, status)
    call aerobasic_tas_from_mach(0.8_c_double, t, b, status)
    call check(close_to(a, b, 1.0e-9_c_double), 'tas_from_mach_at_altitude value')
    call aerobasic_cas_from_tas_at_altitude(a, 11000.0_c_double, b, status)
    call aerobasic_tas_from_cas_at_altitude(b, 11000.0_c_double, c, status)
    call check(status == RM_AEROBASIC_OK .and. close_to(c, a, 1.0e-9_c_double), 'tas_from_cas_at_altitude round trip')
    call aerobasic_eas_from_cas_at_altitude(b, 11000.0_c_double, c, status)
    call check(status == RM_AEROBASIC_OK .and. c > 0.0_c_double .and. c < b, 'eas_from_cas_at_altitude below cas')
    ! Given gamma 1.4, when the gamma forms run, then they equal the default forms.
    call aerobasic_dynamic_pressure_gamma(0.8_c_double, 26436.0_c_double, 1.4_c_double, a, status)
    call aerobasic_dynamic_pressure(0.8_c_double, 26436.0_c_double, b, status)
    call check(close_to(a, b, 1.0e-12_c_double), 'dynamic_pressure_gamma value')
    call aerobasic_impact_pressure_gamma(0.8_c_double, 26436.0_c_double, 1.4_c_double, a, status)
    call aerobasic_impact_pressure(0.8_c_double, 26436.0_c_double, b, status)
    call check(close_to(a, b, 1.0e-12_c_double), 'impact_pressure_gamma value')
    call aerobasic_mach_from_impact_pressure_gamma(a, 26436.0_c_double, 1.4_c_double, c, status)
    call check(status == RM_AEROBASIC_OK .and. close_to(c, 0.8_c_double, 1.0e-12_c_double), &
               'mach_from_impact_pressure_gamma round trip')
    ! Given one knot and one foot, when the unit forms run, then they give the exact factors.
    call aerobasic_knots_to_ms(1.0_c_double, a, status)
    call check(close_to(a, 1852.0_c_double / 3600.0_c_double, 1.0e-15_c_double), 'knots_to_ms')
    call aerobasic_feet_to_m(1.0_c_double, a, status)
    call check(close_to(a, 0.3048_c_double, 1.0e-15_c_double), 'feet_to_m')
    ! Given a total temperature from a static one, when the static form runs, then it comes back.
    call aerobasic_total_temperature(250.0_c_double, 0.6_c_double, 0.9_c_double, a, status)
    call aerobasic_static_temperature(a, 0.6_c_double, 0.9_c_double, b, status)
    call check(close_to(b, 250.0_c_double, 1.0e-12_c_double), 'static_temperature round trip')
    call aerobasic_reynolds_number(1.2_c_double, 50.0_c_double, 2.0_c_double, 1.8e-5_c_double, a, status)
    call check(close_to(a, 1.2_c_double * 50.0_c_double * 2.0_c_double / 1.8e-5_c_double, 1.0e-12_c_double), &
               'reynolds_number value')
    call aerobasic_tas_from_eas(50.0_c_double, 1.225_c_double, a, status)
    call aerobasic_eas_from_tas(a, 1.225_c_double, b, status)
    call check(close_to(b, 50.0_c_double, 1.0e-12_c_double), 'tas_from_eas round trip')
    call aerobasic_thwaites_h_cb(0.03_c_double, a, status)
    call check(status == RM_AEROBASIC_OK .and. a > 0.0_c_double, 'thwaites_h_cb status')
  end subroutine composed_forms

  subroutine pressure_at(h, p, t)
    real(c_double), intent(in) :: h
    real(c_double), intent(out) :: p, t
    real(c_double) :: atm(4)
    integer(c_int32_t) :: status
    call aerobasic_standard_atmosphere(h, atm, status)
    t = atm(1)
    p = atm(2)
  end subroutine pressure_at

  subroutine expect_bad(name, v, bad)
    character(len=*), intent(in) :: name, bad
    real(c_double), intent(in) :: v(:)
    real(c_double) :: out
    integer(c_int32_t) :: status
    character(len=32) :: field
    call call_function(name, v, out, status, field)
    call check(aerobasic_kind(status) == RM_AEROBASIC_INVALID_INPUT, name // ' bad input: kind')
    call check(trim(field) == bad, name // ' bad input: field ' // trim(field))
  end subroutine expect_bad

  subroutine invalid_inputs()
    call expect_bad('impact_pressure', [-0.1_c_double, 1000.0_c_double], 'mach')
    call expect_bad('impact_pressure', [0.5_c_double, 0.0_c_double], 'static_pressure')
    call expect_bad('impact_pressure_gamma', [0.5_c_double, 1000.0_c_double, 1.0_c_double], 'gamma')
    call expect_bad('mach_from_impact_pressure', [-1.0_c_double, 1000.0_c_double], 'qc')
    call expect_bad('mach_from_impact_pressure_gamma', [-1.0_c_double, 1000.0_c_double, 1.4_c_double], 'qc')
    call expect_bad('cas_from_mach', [-1.0_c_double, 1000.0_c_double], 'mach')
    call expect_bad('mach_from_cas', [-1.0_c_double, 1000.0_c_double], 'cas')
    call expect_bad('tas_from_mach', [0.5_c_double, 0.0_c_double], 'temperature')
    call expect_bad('mach_from_tas', [-1.0_c_double, 250.0_c_double], 'tas')
    call expect_bad('cas_from_tas', [1.0_c_double, 1000.0_c_double, 0.0_c_double], 'temperature')
    call expect_bad('tas_from_cas', [-1.0_c_double, 1000.0_c_double, 250.0_c_double], 'cas')
    call expect_bad('cas_from_mach_at_altitude', [0.8_c_double, 90000.0_c_double], 'h')
    call expect_bad('impact_pressure_at_altitude', [0.8_c_double, 90000.0_c_double], 'h')
    call expect_bad('dynamic_pressure_at_altitude', [0.8_c_double, 90000.0_c_double], 'h')
    call expect_bad('mach_from_cas_at_altitude', [100.0_c_double, 90000.0_c_double], 'h')
    call expect_bad('tas_from_mach_at_altitude', [0.8_c_double, 90000.0_c_double], 'h')
    call expect_bad('tas_from_cas_at_altitude', [100.0_c_double, 90000.0_c_double], 'h')
    call expect_bad('cas_from_tas_at_altitude', [100.0_c_double, 90000.0_c_double], 'h')
    call expect_bad('eas_from_cas_at_altitude', [100.0_c_double, 90000.0_c_double], 'h')
    call expect_bad('eas_from_mach', [-1.0_c_double, 1000.0_c_double], 'mach')
    call expect_bad('eas_from_cas', [-1.0_c_double, 1000.0_c_double], 'cas')
    call expect_bad('eas_from_tas', [-1.0_c_double, 1.2_c_double], 'tas')
    call expect_bad('tas_from_eas', [-1.0_c_double, 1.2_c_double], 'eas')
    call expect_bad('dynamic_pressure', [-1.0_c_double, 1000.0_c_double], 'mach')
    call expect_bad('dynamic_pressure_gamma', [0.5_c_double, 1000.0_c_double, 1.0_c_double], 'gamma')
    call expect_bad('dynamic_pressure_from_tas', [-1.0_c_double, 1.2_c_double], 'tas')
    call expect_bad('compressibility_ratio', [-1.0_c_double], 'mach')
    call expect_bad('total_temperature', [-1.0_c_double, 0.5_c_double, 0.9_c_double], 'static_temperature')
    call expect_bad('static_temperature', [-1.0_c_double, 0.5_c_double, 0.9_c_double], 'total_temperature')
    call expect_bad('knots_to_ms', [ieee_value(1.0_c_double, ieee_quiet_nan)], 'knots')
    call expect_bad('feet_to_m', [ieee_value(1.0_c_double, ieee_quiet_nan)], 'feet')
    call expect_bad('sutherland_viscosity', [-1.0_c_double, 1.7e-5_c_double, 288.15_c_double, 110.4_c_double], 't')
    call expect_bad('reynolds_number', [1.2_c_double, 50.0_c_double, 2.0_c_double, 0.0_c_double], 'mu')
    call expect_bad('reynolds_per_length', [0.5_c_double, 101325.0_c_double, -1.0_c_double, 1.8e-5_c_double], 'temperature')
    call expect_bad('kinematic_viscosity', [1.8e-5_c_double, 0.0_c_double], 'density')
    call expect_bad('thwaites_l_cb', [1.0_c_double], 'lambda')
    call expect_bad('thwaites_h_cb', [1.0_c_double], 'lambda')
    call expect_bad('head_h1_cb', [0.5_c_double], 'h')
    call expect_bad('head_entrainment_f_cb', [0.5_c_double], 'h1')
  end subroutine invalid_inputs

end program airspeed
