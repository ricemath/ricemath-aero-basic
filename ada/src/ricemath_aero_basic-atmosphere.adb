with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Atmosphere
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package W is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);

   G0     : constant Long_Float := 9.80665;
   Molar  : constant Long_Float := 0.0289644;
   Gas_R  : constant Long_Float := 8.31432;
   Gamma  : constant Long_Float := 1.4;
   T0     : constant Long_Float := 288.15;
   P0     : constant Long_Float := 101325.0;
   H_Min  : constant Long_Float := -5000.0;
   H_Max  : constant Long_Float := 84852.0;
   Layers : constant := 7;

   type Pair is array (1 .. 2) of Long_Float;
   type Layer_Table is array (1 .. Layers) of Pair;
   --  Base altitude (m) and temperature gradient (K/m) of each layer.
   Table : constant Layer_Table :=
     [[0.0, -0.0065],
      [11_000.0, 0.0],
      [20_000.0, 0.001],
      [32_000.0, 0.0028],
      [47_000.0, 0.0],
      [51_000.0, -0.0028],
      [71_000.0, -0.002]];

   type TP is record
      T, P : Long_Float;
   end record;

   function Advance (T, P, L, Dh : Long_Float) return TP is
      T1 : constant Long_Float := T + L * Dh;
   begin
      if abs L <= 0.0 then
         return (T1, P * W.Exp (-G0 * Molar * Dh / (Gas_R * T)));
      end if;
      return (T1, P * W."**" (T / T1, G0 * Molar / (Gas_R * L)));
   end Advance;

   type Base_State is record
      Hb, L, T, P : Long_Float;
   end record;

   --  The base state of layer I (1 .. Layers).
   function Base (I : Positive) return Base_State is
      S   : TP := (T0, P0);
      Cur : Pair := Table (1);
   begin
      for K in 1 .. Layers - 1 loop
         exit when K >= I;
         S :=
           Advance
             (S.T, S.P, Table (K) (2), Table (K + 1) (1) - Table (K) (1));
         Cur := Table (K + 1);
      end loop;
      return (Cur (1), Cur (2), S.T, S.P);
   end Base;

   function State_At (H : Long_Float) return TP is
      Idx : Positive := 1;
   begin
      for K in 1 .. Layers loop
         if Table (K) (1) <= H then
            Idx := K;
         end if;
      end loop;
      declare
         B : constant Base_State := Base (Idx);
      begin
         return Advance (B.T, B.P, B.L, H - B.Hb);
      end;
   end State_At;

   function Density_Of (T, P : Long_Float) return Long_Float
   is (P * Molar / (Gas_R * T));

   --  The altitude at which P (or the density) equals Target; both fall with
   --  altitude, so the layer is the last whose base is at or above Target.
   function Invert (Target : Long_Float; Density : Boolean) return Long_Float
   is
      function Key (T, P : Long_Float) return Long_Float
      is (if Density then Density_Of (T, P) else P);
      Idx : Positive := 1;
   begin
      for I in 2 .. Layers loop
         declare
            B : constant Base_State := Base (I);
         begin
            if Key (B.T, B.P) >= Target then
               Idx := I;
            end if;
         end;
      end loop;
      declare
         B     : constant Base_State := Base (Idx);
         Ratio : constant Long_Float := Target / Key (B.T, B.P);
      begin
         if abs B.L <= 0.0 then
            return B.Hb - Gas_R * B.T * W.Log (Ratio) / (G0 * Molar);
         end if;
         declare
            N  : constant Long_Float := G0 * Molar / (Gas_R * B.L);
            Ex : constant Long_Float := (if Density then N + 1.0 else N);
            T  : constant Long_Float := B.T * W."**" (Ratio, -1.0 / Ex);
         begin
            return B.Hb + (T - B.T) / B.L;
         end;
      end;
   end Invert;

   --  Gives V as the result when it is finite in Real, else Not_Finite.
   procedure Output
     (V : Long_Float; Result : out Real; Ok : in out Boolean; E : in out Error)
   is
   begin
      Result := 0.0;
      if not Ok then
         return;
      end if;
      if V /= V or else abs V > Long_Float (Real'Last) then
         Ok := False;
         E := (Kind => Not_Finite);
      else
         Result := Real (V);
      end if;
   end Output;

   procedure Standard_Atmosphere
     (H : Real; Result : out State; Ok : out Boolean; E : out Error)
   is
      S : TP;
   begin
      Result := [others => 0.0];
      Ops.Check_In ("h", H, Real (H_Min), Real (H_Max), Ok, E);
      if not Ok then
         return;
      end if;
      S := State_At (Long_Float (H));
      declare
         V : constant array (0 .. 3) of Long_Float :=
           [S.T,
            S.P,
            Density_Of (S.T, S.P),
            W.Sqrt (Gamma * Gas_R * S.T / Molar)];
      begin
         for K in V'Range loop
            Output (V (K), Result (K), Ok, E);
            exit when not Ok;
         end loop;
      end;
      if not Ok then
         Result := [others => 0.0];
      end if;
   end Standard_Atmosphere;

   procedure Geopotential_Altitude
     (Z, R0 : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_Positive ("r0", R0, Ok, E);
      if Ok then
         Ops.Check_Finite ("z", Z, Ok, E);
      end if;
      if Ok and then Z <= -R0 then
         Ok := False;
         E := Invalid ("z", "must be greater than -r0");
      end if;
      if Ok then
         Output
           (Long_Float (R0)
            * Long_Float (Z)
            / (Long_Float (R0) + Long_Float (Z)),
            Result,
            Ok,
            E);
      end if;
   end Geopotential_Altitude;

   procedure Geometric_Altitude
     (H, R0 : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_Positive ("r0", R0, Ok, E);
      if Ok then
         Ops.Check_Finite ("h", H, Ok, E);
      end if;
      if Ok and then H >= R0 then
         Ok := False;
         E := Invalid ("h", "must be less than r0");
      end if;
      if Ok then
         Output
           (Long_Float (R0)
            * Long_Float (H)
            / (Long_Float (R0) - Long_Float (H)),
            Result,
            Ok,
            E);
      end if;
   end Geometric_Altitude;

   procedure Pressure_Altitude
     (P : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_Positive ("p", P, Ok, E);
      if Ok
        and then (Long_Float (P) > State_At (H_Min).P
                  or else Long_Float (P) < State_At (H_Max).P)
      then
         Ok := False;
         E := Invalid ("p", "is outside its stated range");
      end if;
      if Ok then
         Output (Invert (Long_Float (P), False), Result, Ok, E);
      end if;
   end Pressure_Altitude;

   procedure Density_Altitude
     (Rho : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      Lo : constant TP := State_At (H_Min);
      Hi : constant TP := State_At (H_Max);
   begin
      Result := 0.0;
      Ops.Check_Positive ("rho", Rho, Ok, E);
      if Ok
        and then (Long_Float (Rho) > Density_Of (Lo.T, Lo.P)
                  or else Long_Float (Rho) < Density_Of (Hi.T, Hi.P))
      then
         Ok := False;
         E := Invalid ("rho", "is outside its stated range");
      end if;
      if Ok then
         Output (Invert (Long_Float (Rho), True), Result, Ok, E);
      end if;
   end Density_Altitude;

   procedure Prandtl_Glauert
     (Value, Mach : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Result := 0.0;
      Ops.Check_Finite ("value", Value, Ok, E);
      if Ok then
         Ops.Check_In ("mach", Mach, 0.0, 1.0, Ok, E);
      end if;
      if Ok and then Mach >= 1.0 then
         Ok := False;
         E := Invalid ("mach", "must be less than 1");
      end if;
      if Ok then
         Output
           (Long_Float (Value)
            / W.Sqrt (1.0 - Long_Float (Mach) * Long_Float (Mach)),
            Result,
            Ok,
            E);
      end if;
   end Prandtl_Glauert;
end Ricemath_Aero_Basic.Atmosphere;
