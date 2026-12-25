--  Native viscosity functions: src/viscosity.rs defines them.
--  Units: K, Pa s, kg/m^3, m/s, m, Pa. Every procedure gives Ok = False and
--  an Error value for a bad input.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Viscosity with
    SPARK_Mode => Off  --  Float arithmetic and elementary functions.
is
   --  Sutherland: mu = Mu_Ref (T / T_Ref)^1.5 (T_Ref + S) / (T + S), Pa s.
   procedure Sutherland_Viscosity
     (T, Mu_Ref, T_Ref, S : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error);

   --  Kinematic viscosity Mu / Density, m^2/s.
   procedure Kinematic_Viscosity
     (Mu, Density : Real;
      Result      : out Real;
      Ok          : out Boolean;
      E           : out Error);

   --  Reynolds number Density Speed Length / Mu, no unit.
   procedure Reynolds_Number
     (Density, Speed, Length, Mu : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error);

   --  Reynolds number per metre in air, density P / (R T).
   procedure Reynolds_Per_Length
     (Mach, Static_Pressure, Temperature, Mu : Real;
      Result                                 : out Real;
      Ok                                     : out Boolean;
      E                                      : out Error);
end Ricemath_Aero_Basic.Viscosity;
