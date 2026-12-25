with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Multi;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Joukowski
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Slv is new Ricemath_Aero_Basic.Solve (Real);
   package Slv_L is new Ricemath_Aero_Basic.Solve (Long_Float);
   package Mu is new Ricemath_Aero_Basic.Multi (Unc);
   use type Mu.Dual;

   Pi_L    : constant Long_Float := Ada.Numerics.Pi;
   Pi_R    : constant Real := Real (Pi_L);
   Half_Pi : constant Real := Real (Pi_L / 2.0);

   procedure Check_Offsets (Mux, Muy : Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ops.Check_In ("mux", Mux, 0.0, 0.5, Ok, E);
      if Ok then
         Ops.Check_In ("muy", Muy, 0.0, 0.5, Ok, E);
      end if;
   end Check_Offsets;

   function Circle (Mux, Muy, R, Theta : Real) return Pair
   is ([R * Ops.Cos (Theta) - Mux, Muy + R * Ops.Sin (Theta)]);

   function Map (Xi, Eta : Real) return Pair is
      D : constant Real := Xi * Xi + Eta * Eta;
   begin
      return [Xi + Xi / D, Eta - Eta / D];
   end Map;

   procedure Point
     (Mux, Muy, Theta : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Result := [0.0, 0.0];
      Check_Offsets (Mux, Muy, Ok, E);
      if Ok then
         Ops.Check_Finite ("theta", Theta, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         R : constant Real := Ops.Hypot (1.0 + Mux, Muy);
         C : constant Pair := Circle (Mux, Muy, R, Theta);
      begin
         Result := Map (C (0), C (1));
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Point;

   procedure Lift
     (Mux, Muy, Alpha : Real;
      Result          : out Lift_Result;
      Ok              : out Boolean;
      E               : out Error)
   is
      R     : Real;
      Gamma : Real;
      Theta : Real;
      Chord : Real;

      --  dx/dtheta of the mapped surface.
      function Dx (Th : Real) return Real is
         C    : constant Pair := Circle (Mux, Muy, R, Th);
         Dxi  : constant Real := -R * Ops.Sin (Th);
         Deta : constant Real := R * Ops.Cos (Th);
         Rho  : constant Real := C (0) * C (0) + C (1) * C (1);
         Drho : constant Real := 2.0 * (C (0) * Dxi + C (1) * Deta);
      begin
         return Dxi + (Dxi * Rho - C (0) * Drho) / (Rho * Rho);
      end Dx;

      procedure Find is new Slv.Bisect (Dx);
   begin
      Result := [others => 0.0];
      Check_Offsets (Mux, Muy, Ok, E);
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      R := Ops.Hypot (1.0 + Mux, Muy);
      Gamma := 4.0 * Pi_R * R * Ops.Sin (Alpha + Ops.Atan2 (Muy, 1.0 + Mux));
      Find (Half_Pi, 3.0 * Half_Pi, Theta, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         C : constant Pair := Circle (Mux, Muy, R, Theta);
         P : constant Pair := Map (C (0), C (1));
      begin
         Chord := 2.0 - P (0);
      end;
      Result := [(Gamma + Gamma) / Chord, Chord, Gamma];
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Lift;

   procedure Cp
     (Mux, Muy, Alpha, Theta : Real;
      Result                 : out Real;
      Ok                     : out Boolean;
      E                      : out Error) is
   begin
      Result := 0.0;
      Check_Offsets (Mux, Muy, Ok, E);
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("theta", Theta, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         R    : constant Real := Ops.Hypot (1.0 + Mux, Muy);
         C    : constant Pair := Circle (Mux, Muy, R, Theta);
         Xi   : constant Real := C (0);
         Eta  : constant Real := C (1);
         Beta : constant Real := Ops.Atan2 (Muy, 1.0 + Mux);
         Q    : constant Real :=
           2.0 * (Ops.Sin (Theta - Alpha) + Ops.Sin (Alpha + Beta));
         D    : constant Real :=
           Ops.Hypot ((Xi * Xi - Eta * Eta) - 1.0, 2.0 * Xi * Eta)
           / (Xi * Xi + Eta * Eta);
         V    : constant Real := Q / D;
      begin
         Result := 1.0 - V * V;
      end;
      Ops.Finite (Result, Ok, E);
   end Cp;

   --  The measured forms: forward-mode slopes of the plain formulas.
   subtype Dual is Mu.Dual;
   type Dual_Pair is array (0 .. 1) of Dual;

   function Radius_D (Mux, Muy : Dual) return Dual
   is (Mu.Root ((Mux + Mu.Cn (1.0)) * (Mux + Mu.Cn (1.0)) + Muy * Muy));

   function Circle_D (Mux, Muy, R, Theta : Dual) return Dual_Pair
   is ([R * Mu.Cos (Theta) - Mux, Muy + R * Mu.Sin (Theta)]);

   function Map_D (Xi, Eta : Dual) return Dual_Pair is
      D : constant Dual := Xi * Xi + Eta * Eta;
   begin
      return [Xi + Xi / D, Eta - Eta / D];
   end Map_D;

   function Dx_L (Mux, Muy, R, Th : Long_Float) return Long_Float is
      package Fn renames Ada.Numerics.Long_Elementary_Functions;
      Xi   : constant Long_Float := R * Fn.Cos (Th) - Mux;
      Eta  : constant Long_Float := Muy + R * Fn.Sin (Th);
      Dxi  : constant Long_Float := -R * Fn.Sin (Th);
      Deta : constant Long_Float := R * Fn.Cos (Th);
      Rho  : constant Long_Float := Xi * Xi + Eta * Eta;
      Drho : constant Long_Float := 2.0 * (Xi * Dxi + Eta * Deta);
   begin
      return Dxi + (Dxi * Rho - Xi * Drho) / (Rho * Rho);
   end Dx_L;

   function Offset_Inputs
     (Count : Mu.Slot; Names : Mu.Name_List; Vs, Sds : Mu.Slopes)
      return Mu.Inputs
   is (Count   => Count,
       Names   => Names,
       Values  => Vs,
       Sds     => Sds,
       Lo      => [0.0, 0.0, -Long_Float'Last, -Long_Float'Last],
       Hi      => [0.5, 0.5, Long_Float'Last, Long_Float'Last],
       Lo_Open => <>);

   --  One output with no seam.
   procedure Emit
     (Value  : Real;
      D      : Dual;
      Inp    : Mu.Inputs;
      Corr   : Correlation_Matrix;
      Result : out Measured_Result;
      Any    : in out Boolean)
   is
      Avail : Boolean;
      G     : constant Mu.Slopes := Mu.Clean (D.G);
   begin
      Mu.Output
        (Value,
         G,
         G,
         0.0,
         0.0,
         False,
         0.0,
         [others => 0.0],
         "",
         "",
         Inp,
         Corr,
         Result,
         Avail);
      Any := Any or else Avail;
   end Emit;

   procedure Point
     (Mux, Muy, Theta : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error)
   is
      Inp : constant Mu.Inputs :=
        Offset_Inputs
          (3,
           [Mu.Pad ("mux"), Mu.Pad ("muy"), Mu.Pad ("theta"), Mu.Pad ("")],
           [Long_Float (Mux.Value),
            Long_Float (Muy.Value),
            Long_Float (Theta.Value),
            0.0],
           [Long_Float (Mux.Std_Dev),
            Long_Float (Muy.Std_Dev),
            Long_Float (Theta.Std_Dev),
            0.0]);
      P   : Pair;
      Any : Boolean := False;
   begin
      if Result'Length /= 2 then
         raise Constraint_Error with "Result must have two outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Point (Mux.Value, Muy.Value, Theta.Value, P, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         Dmx : constant Dual := Mu.Var (Inp.Values (1), 1);
         Dmy : constant Dual := Mu.Var (Inp.Values (2), 2);
         Dth : constant Dual := Mu.Var (Inp.Values (3), 3);
         C   : constant Dual_Pair :=
           Circle_D (Dmx, Dmy, Radius_D (Dmx, Dmy), Dth);
         M   : constant Dual_Pair := Map_D (C (0), C (1));
      begin
         for K in 0 .. 1 loop
            Emit (P (K), M (K), Inp, Corr, Result (Result'First + K), Any);
         end loop;
      end;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Point;

   procedure Point
     (Mux, Muy, Theta : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Point (Mux, Muy, Theta, Unc.Identity (3), Result, Ok, E);
   end Point;

   procedure Lift
     (Mux, Muy, Alpha : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error)
   is
      Inp : constant Mu.Inputs :=
        Offset_Inputs
          (3,
           [Mu.Pad ("mux"), Mu.Pad ("muy"), Mu.Pad ("alpha"), Mu.Pad ("")],
           [Long_Float (Mux.Value),
            Long_Float (Muy.Value),
            Long_Float (Alpha.Value),
            0.0],
           [Long_Float (Mux.Std_Dev),
            Long_Float (Muy.Std_Dev),
            Long_Float (Alpha.Std_Dev),
            0.0]);
      L   : Lift_Result;
      Any : Boolean := False;
      Th  : Long_Float;
   begin
      if Result'Length /= 3 then
         raise Constraint_Error with "Result must have three outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Lift (Mux.Value, Muy.Value, Alpha.Value, L, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         Dmx   : constant Dual := Mu.Var (Inp.Values (1), 1);
         Dmy   : constant Dual := Mu.Var (Inp.Values (2), 2);
         Da    : constant Dual := Mu.Var (Inp.Values (3), 3);
         Rad   : constant Dual := Radius_D (Dmx, Dmy);
         Beta  : constant Dual := Mu.Atan2 (Dmy, Dmx + Mu.Cn (1.0));
         Gamma : constant Dual := Rad * Mu.Sin (Da + Beta) * (4.0 * Pi_L);

         function Dx_Root (T : Long_Float) return Long_Float
         is (Dx_L (Inp.Values (1), Inp.Values (2), Rad.V, T));

         procedure Find is new Slv_L.Bisect (Dx_Root);
      begin
         Find (Long_Float (Half_Pi), Long_Float (3.0 * Half_Pi), Th, Ok, E);
         if not Ok then
            return;
         end if;
         declare
            C     : constant Dual_Pair := Circle_D (Dmx, Dmy, Rad, Mu.Cn (Th));
            Chord : constant Dual := Mu.Cn (2.0) - Map_D (C (0), C (1)) (0);
            Cl    : constant Dual := (Gamma + Gamma) / Chord;
         begin
            Emit (L (0), Cl, Inp, Corr, Result (Result'First), Any);
            Emit (L (1), Chord, Inp, Corr, Result (Result'First + 1), Any);
            Emit (L (2), Gamma, Inp, Corr, Result (Result'First + 2), Any);
         end;
      end;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Lift;

   procedure Lift
     (Mux, Muy, Alpha : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Lift (Mux, Muy, Alpha, Unc.Identity (3), Result, Ok, E);
   end Lift;

   procedure Cp
     (Mux, Muy, Alpha, Theta : Measured;
      Corr                   : Correlation_Matrix;
      Result                 : out Measured_Result;
      Ok                     : out Boolean;
      E                      : out Error)
   is
      Inp   : constant Mu.Inputs :=
        Offset_Inputs
          (4,
           [Mu.Pad ("mux"),
            Mu.Pad ("muy"),
            Mu.Pad ("alpha"),
            Mu.Pad ("theta")],
           [Long_Float (Mux.Value),
            Long_Float (Muy.Value),
            Long_Float (Alpha.Value),
            Long_Float (Theta.Value)],
           [Long_Float (Mux.Std_Dev),
            Long_Float (Muy.Std_Dev),
            Long_Float (Alpha.Std_Dev),
            Long_Float (Theta.Std_Dev)]);
      Plain : Real;
      Avail : Boolean;
   begin
      Result := (Inputs => 4, others => <>);
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Cp (Mux.Value, Muy.Value, Alpha.Value, Theta.Value, Plain, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         Dmx  : constant Dual := Mu.Var (Inp.Values (1), 1);
         Dmy  : constant Dual := Mu.Var (Inp.Values (2), 2);
         Da   : constant Dual := Mu.Var (Inp.Values (3), 3);
         Dt   : constant Dual := Mu.Var (Inp.Values (4), 4);
         C    : constant Dual_Pair :=
           Circle_D (Dmx, Dmy, Radius_D (Dmx, Dmy), Dt);
         Xi   : constant Dual := C (0);
         Eta  : constant Dual := C (1);
         Beta : constant Dual := Mu.Atan2 (Dmy, Dmx + Mu.Cn (1.0));
         Q    : constant Dual := (Mu.Sin (Dt - Da) + Mu.Sin (Da + Beta)) * 2.0;
         Xx   : constant Dual := Xi * Xi;
         Ee   : constant Dual := Eta * Eta;
         A    : constant Dual := (Xx - Ee) - Mu.Cn (1.0);
         B    : constant Dual := Xi * Eta * 2.0;
         Dd   : constant Dual := Mu.Root (A * A + B * B) / (Xx + Ee);
         Vel  : constant Dual := Q / Dd;
         Y    : constant Dual := Mu.Cn (1.0) - Vel * Vel;
         G    : constant Mu.Slopes := Mu.Clean (Y.G);
         Two  : constant Long_Float := 2.0 * Pi_L;
         Raw  : constant Long_Float := Inp.Values (4) + Beta.V;
         Dist : constant Long_Float :=
           Raw - Two * Long_Float'Rounding (Raw / Two);
      begin
         Mu.Output
           (Plain,
            G,
            G,
            0.0,
            Mu.Big,
            True,
            Dist,
            [Beta.G (1), Beta.G (2), 0.0, 1.0],
            "theta",
            "no single slope near the trailing edge theta = -beta",
            Inp,
            Corr,
            Result,
            Avail);
      end;
      if not Avail then
         raise Unc.Unavailable_Output
           with Result.Note.Text (1 .. Result.Note.Text_Length);
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Cp;

   procedure Cp
     (Mux, Muy, Alpha, Theta : Measured;
      Result                 : out Measured_Result;
      Ok                     : out Boolean;
      E                      : out Error) is
   begin
      Cp (Mux, Muy, Alpha, Theta, Unc.Identity (4), Result, Ok, E);
   end Cp;
end Ricemath_Aero_Basic.Joukowski;
