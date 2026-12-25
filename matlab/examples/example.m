% Example calls through the C library, with both error forms available.
% Copyright (c) 2026 Kevin J. Rice
thickness = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
fprintf('half thickness: %.12g\n', thickness);
camber = ricemath.aerobasic.naca5_camber(0.3, 0.15, 0.25);
fprintf('mean line: %.12g %.12g\n', camber.yc, camber.slope);
lift = ricemath.aerobasic.joukowski_lift(0.1, 0.1, 0.05);
fprintf('Joukowski lift: %.12g chord: %.12g\n', lift.cl, lift.chord);
wing = ricemath.aerobasic.elliptic_wing(8, 6.28, 0.05);
fprintf('wing lift: %.12g induced drag: %.12g\n', wing.CL, wing.CDi);
thin = ricemath.aerobasic.thin_naca4(single(0.02), single(0.4), single(0.05));
fprintf('single thin airfoil lift: %.12g\n', thin.cl);
[result, err] = ricemath.aerobasic.naca4_thickness(0, 0.3, 0);
assert(isempty(result));
fprintf('error %.12g %s: %s\n', err.status, err.kind_name, err.message);
% The plain functions take SI units: change knots and feet with the unit helpers first.
cas = ricemath.aerobasic.knots_to_ms(250);
altitude = ricemath.aerobasic.feet_to_m(35000);
tas = ricemath.aerobasic.tas_from_cas_at_altitude(cas, altitude);
fprintf('true airspeed: %.12g m/s\n', tas);
