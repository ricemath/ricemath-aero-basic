# Methods: viscosity

Units: temperature in K, dynamic viscosity mu in Pa s, density rho in kg/m^3, speed in m/s, length in m, pressure in Pa;
the Reynolds number has no unit. The code computes in `f64` where it needs `pow`, `sqrt` and rounds once to `T`. A
result that is not finite gives `Error::NotFinite`; an argument outside its range gives `Error::InvalidInput`.

## sutherland_viscosity

Calculates the dynamic viscosity at temperature T. Equation: mu = mu_ref (T / T_ref)^(3/2) (T_ref + S) / (T + S), with
mu_ref the viscosity at T_ref and S the Sutherland temperature (K). Steps: check T, mu_ref and T_ref above 0 and S finite
and 0 or more; r = T / T_ref; the result is mu_ref r sqrt(r) (T_ref + S) / (T + S). The constants are arguments: this
crate holds no table of air constants. Source: the law as stated by the article named in the register, read only through
the task text, with no locator; the function stays in the gap list.

## kinematic_viscosity

**Definition.** nu = mu / rho (m^2/s), the dynamic viscosity divided by the density. Both must be above 0 and finite.

## reynolds_number

**Definition.** Re = rho V L / mu, with V the speed (0 or more), L a length (above 0), rho and mu above 0. The code
returns density * speed * length / mu.

## reynolds_per_length

Calculates Re / L = rho V / mu for a Mach number M, the static pressure p, the temperature T and the viscosity mu.
**Derivation.** Start from: the ideal gas law rho = p / (R T) with R = gas constant / molar mass of the atmosphere
module; the speed of sound a = sqrt(gamma R T); V = M a; and the definition Re / L = rho V / mu. Substituting gives
Re / L = M sqrt(gamma R T) p / (R T mu). The code computes rho = p / (R T), V = M sqrt(gamma R T) and rho V / mu in `f64`.
The gas constant, the molar mass and gamma are the constants of the atmosphere module; they are not traced to a source
that was read, so this function waits for `standard_atmosphere`. Range: M 0 or more, p, T and mu above 0.
