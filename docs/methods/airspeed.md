# Methods: airspeed

Symbols: M Mach number, p static pressure (Pa), qc impact pressure (Pa), T static temperature (K),
gamma ratio of specific heats (1.4 for air), R = 8.31432 / 0.0289644 J/(kg K), a = sqrt(gamma R T)
speed of sound (m/s), a0 and P0 and rho0 sea-level values (T0 = 288.15 K, P0 = 101325 Pa,
rho0 = P0 / (R T0)). All speeds are in m/s. The code computes in `f64` and rounds once to `T`.
Every function here checks its inputs first and returns `Error::InvalidInput` naming the argument
(a Mach number, speed, pressure, temperature or density that is not finite or is negative, a
pressure, temperature or density that is not above 0, gamma that is not above 1, a recovery
factor outside 0 to 1). A result that is not finite gives `Error::NotFinite`.

## impact_pressure_gamma

Calculates qc, the pressure that a pitot tube adds to the static pressure.
Equation: qc / p = (1 + (gamma - 1) / 2 M^2)^(gamma/(gamma - 1)) - 1 for M <= 1, and
qc / p = [(gamma + 1)^2 M^2 / (4 gamma M^2 - 2 (gamma - 1))]^(gamma/(gamma - 1)) (1 - gamma + 2 gamma M^2) / (gamma + 1) - 1
for M > 1 (a normal shock ahead of the tube). Steps: for M <= 1 the code evaluates
`expm1(e * log1p((gamma - 1) / 2 M^2))` with e = gamma/(gamma - 1), to keep small M exact;
above 1 it evaluates the shock form with `pow`. The result is p times the ratio.
Range: M >= 0, p > 0, gamma > 1. Source: the relations are the isentropic and normal-shock pitot
relations; the register keeps them as a gap (read through the task text, no locator).

## mach_from_impact_pressure_gamma

Calculates M from qc and p by inverting the relation of impact_pressure_gamma.
With x = qc / p, the ratio at M = 1 is limit = ((gamma + 1)/2)^e - 1. For x <= limit the
inverse is closed: M = sqrt(2/(gamma - 1) * expm1(log1p(x) / e)). For larger x the code
first fails if the ratio at M = 10 is below x ("gives a Mach number above 10"), and otherwise
searches M in [1, 10] with the shared bisection `crate::solve::bisect` on ratio(M) - x.
Range: qc >= 0, p > 0, gamma > 1, result M <= 10. Errors: `InvalidInput` for the arguments or for
M above 10; `NotConverged` from the bisection.

## cas_from_mach

Calculates calibrated airspeed: the speed that gives the same impact pressure at sea level.
Steps: x = ratio(M, 1.4) p / P0; M_c = inverse ratio of x (as in mach_from_impact_pressure_gamma,
with gamma = 1.4); CAS = a0 M_c. Range: M >= 0, p > 0, M_c <= 10.

## mach_from_cas

Inverse of cas_from_mach. Steps: fail if CAS / a0 > 10; x = ratio(CAS / a0, 1.4) P0 / p;
M = inverse ratio of x. Range: CAS >= 0, p > 0.

## cas_from_tas

Steps: M = TAS / a(T); then the steps of cas_from_mach with p. Range: TAS >= 0, p > 0, T > 0.

## tas_from_cas

Steps: M = mach_from_cas(CAS, p); TAS = M a(T). Range: CAS >= 0, p > 0, T > 0.

## eas_from_cas

Steps: M = mach_from_cas(CAS, p); EAS = a0 M sqrt(p / P0) (the formula of eas_from_mach).

## compressibility_ratio

Calculates the ratio of the impact pressure to the dynamic pressure gamma/2 p M^2 at gamma = 1.4:
ratio(M, 1.4) / (gamma/2 M^2). At M = 0 the code returns 1 without dividing. Range: M >= 0.

## tas_from_mach

**Derivation.** Start from the definition of the Mach number, M = V / a, and the speed of sound of an
ideal gas, a = sqrt(gamma R T) (from a^2 = gamma p / rho and p = rho R T). Then V = M sqrt(gamma R T).
The code returns `M * sqrt(1.4 R T)`. Range: M >= 0, T > 0.

## mach_from_tas

**Derivation.** From M = V / a and a = sqrt(gamma R T): M = V / sqrt(gamma R T). Range: V >= 0, T > 0.

## eas_from_tas

**Derivation.** The equivalent airspeed V_e is the speed at sea-level density rho0 that gives the same dynamic
pressure as the true speed V at density rho: rho V^2 / 2 = rho0 V_e^2 / 2. So V_e = V sqrt(rho / rho0),
with rho0 = P0 / (R T0). Range: V >= 0, rho > 0.

## tas_from_eas

**Derivation.** Solve rho V^2 / 2 = rho0 V_e^2 / 2 for V: V = V_e sqrt(rho0 / rho). Range: V_e >= 0, rho > 0.

## eas_from_mach

**Derivation.** The dynamic pressure is q = rho V^2 / 2. With rho = gamma p / a^2 and V = M a this is
q = gamma p M^2 / 2. Equating q with rho0 V_e^2 / 2 gives V_e = M sqrt(gamma p / rho0). At sea level
a0^2 = gamma P0 / rho0 (the same ideal gas relations with p = P0, rho = rho0). So gamma / rho0 = a0^2 / P0 and
V_e = a0 M sqrt(p / P0). The code returns `a0 M sqrt(p / P0)`. Range: M >= 0, p > 0.

## dynamic_pressure_gamma

**Derivation.** q = rho V^2 / 2 (definition of dynamic pressure). With rho = gamma p / a^2 (from a^2 = gamma p / rho)
and V = M a: q = gamma p M^2 / 2. The code returns `gamma / 2 * p * M * M`. Range: M >= 0, p > 0, gamma > 1.

## dynamic_pressure_from_tas

**Definition.** q = rho V^2 / 2, the definition of dynamic pressure. The code returns `density * tas * tas / 2`.
Range: V >= 0, rho > 0.

## total_temperature

**Derivation.** The energy equation for steady adiabatic flow is c_p T + V^2 / 2 = c_p T_t, with c_p = gamma R / (gamma - 1),
so T_t = T (1 + (gamma - 1) / 2 M^2) when the gas is brought to rest with no loss (V^2 = M^2 gamma R T). A real probe
recovers only a part r of this rise; the recovery factor is defined by r = (T_aw - T) / (T_t - T), so
T_aw = T (1 + r (gamma - 1) / 2 M^2). The code returns this with gamma = 1.4. Range: T > 0, M >= 0, 0 <= r <= 1.

## static_temperature

**Derivation.** Solve T_aw = T (1 + r (gamma - 1) / 2 M^2) of total_temperature for T:
T = T_aw / (1 + r (gamma - 1) / 2 M^2). Range: T_aw > 0, M >= 0, 0 <= r <= 1.

## knots_to_ms

**Definition.** One knot is one nautical mile per hour, and the nautical mile is defined as 1852 m, so
1 kn = 1852 / 3600 m/s. The code multiplies by `1852 / 3600`. Range: any finite value.

## feet_to_m

**Definition.** The international foot is defined as 0.3048 m exactly. The code multiplies by 0.3048.
Range: any finite value.
