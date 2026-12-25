--  Viscosity and Reynolds number (src/viscosity.rs; go/viscosity.go guides).
--  Units: K, Pa s, kg/m^3, m/s, m. Results are one number each, so no result
--  record is needed. Errors: Invalid_Input for t, mu_ref, t_ref, mu, density
--  or length <= 0, s < 0 or a speed or Mach number < 0.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Viscosity with
    SPARK_Mode => Off  --  Float arithmetic.
is
   --  Sutherland's law: mu = mu_ref (t/t_ref)^(3/2) (t_ref + s) / (t + s).
   procedure Sutherland_Viscosity
     (T, Mu_Ref, T_Ref, S : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error);
   --  nu = mu / rho in m^2/s.
   procedure Kinematic_Viscosity
     (Mu, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  rho V L / mu, no unit.
   procedure Reynolds_Number
     (Density, Speed, Length, Mu : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error);
   --  Reynolds number per metre for air; the density is P / (R T).
   procedure Reynolds_Per_Length
     (Mach, Static_Pressure, Temperature, Mu : Real;
      Result                                 : out Real;
      Ok                                     : out Boolean;
      E                                      : out Error);
end Ricemath_Aero_Basic.Viscosity;
