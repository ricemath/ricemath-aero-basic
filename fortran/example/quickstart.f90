program quickstart
  use, intrinsic :: iso_c_binding
  use ricemath_aerobasic
  implicit none

  real(c_double) :: out(4), one(1)
  integer(c_int32_t) :: status
  character(len=32) :: field

  ! One point on the top and the bottom surface of a NACA 2412 airfoil, at x = 0.5 of the chord.
  call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double, 0.5_c_double, &
                               AEROBASIC_TE_OPEN, out, status)
  write (*, '(4f10.6)') out

  ! A thickness of 1.5 is too large: read the status and the name of the bad input.
  call aerobasic_naca4_thickness(1.5_c_double, 0.3_c_double, AEROBASIC_TE_OPEN, one, status, field)
  write (*, '(a,i0)') 'status: ', status
  write (*, '(2a)') 'kind: ', aerobasic_error_kind_name(status)
  write (*, '(2a)') 'bad input: ', trim(field)
end program quickstart
