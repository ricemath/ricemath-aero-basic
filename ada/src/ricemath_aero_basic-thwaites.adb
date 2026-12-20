with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Thwaites is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Elementary is new Ada.Numerics.Generic_Elementary_Functions (Real);
   package Wide is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);

   --  Rust evaluates noninteger powers in f64, then rounds once to the type.
   function Power (X : Real; Exponent : Long_Float) return Real
   is (Real (Wide."**" (Long_Float (X), Exponent)));

   procedure Thwaites_Theta
     (X, U   : Real_Array;
      Nu     : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error)
   is
      Integral, Xp, Fp : Real := 0.0;
      U3, Theta2       : Real;
   begin
      Result := 0.0;
      Ops.Check_Positive ("nu", Nu, Ok, E);
      if not Ok then
         return;
      end if;
      if X'Length /= U'Length or else X'Length < 2 then
         Ok := False;
         E := Invalid ("x", "x and u need the same length, at least 2");
         return;
      end if;
      for K in 0 .. X'Length - 1 loop
         declare
            Xi    : constant Real := X (X'First + K);
            Ui    : constant Real := U (U'First + K);
            U2, F : Real;
         begin
            Ops.Check_Finite ("x", Xi, Ok, E);
            if not Ok then
               return;
            end if;
            Ops.Check_Positive ("u", Ui, Ok, E);
            if not Ok then
               return;
            end if;
            U2 := Ui * Ui;
            F := U2 * U2 * Ui;
            if K = 0 then
               if Xi /= 0.0 then
                  Ok := False;
                  E := Invalid ("x", "the first station must be 0");
                  return;
               end if;
            else
               if Xi <= Xp then
                  Ok := False;
                  E := Invalid ("x", "must be strictly increasing");
                  return;
               end if;
               Integral := Integral + (Xi - Xp) * (F + Fp) * 0.5;
            end if;
            Xp := Xi;
            Fp := F;
         end;
      end loop;
      U3 := U (U'Last) * U (U'Last) * U (U'Last);
      Theta2 := 0.45 * Nu * Integral / (U3 * U3);
      Ops.Finite (Theta2, Ok, E);
      if not Ok then
         return;
      end if;
      Result := Elementary.Sqrt (Theta2);
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thwaites_Theta;

   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Real;
      Result          : out Real;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Result := 0.0;
      Ops.Check_Finite ("theta", Theta, Ok, E);
      if not Ok then
         return;
      end if;
      if Theta < 0.0 then
         Ok := False;
         E := Invalid ("theta", "must not be negative");
         return;
      end if;
      Ops.Check_Positive ("nu", Nu, Ok, E);
      if not Ok then
         return;
      end if;
      Ops.Check_Finite ("dudx", Dudx, Ok, E);
      if not Ok then
         return;
      end if;
      Result := Theta * Theta / Nu * Dudx;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thwaites_Lambda;

   procedure Thwaites_L_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_In ("lambda", Lambda, -0.09, 0.1, Ok, E);
      if not Ok then
         return;
      end if;
      Result :=
        (if Lambda >= 0.0
         then 0.22 + 1.402 * Lambda + 0.018 * Lambda / (Lambda + 0.107)
         else 0.22 + 1.57 * Lambda - 1.8 * Lambda * Lambda);
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thwaites_L_Cb;

   procedure Thwaites_H_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      Coefficients : constant array (1 .. 6) of Real :=
        [4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0];
      Z            : Real;
   begin
      Result := 0.0;
      Ops.Check_In ("lambda", Lambda, -0.09, 0.1, Ok, E);
      if not Ok then
         return;
      end if;
      Z := 0.25 - Lambda;
      Result := 0.0;
      for C of Coefficients loop
         Result := Result * Z + C;
      end loop;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thwaites_H_Cb;

   procedure Kp_Delta_Star_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_In ("lambda", Lambda, -12.0, 12.0, Ok, E);
      if not Ok then
         return;
      end if;
      Result := 0.3 - Lambda / 120.0;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Kp_Delta_Star_Ratio;

   procedure Kp_Theta_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_In ("lambda", Lambda, -12.0, 12.0, Ok, E);
      if not Ok then
         return;
      end if;
      Result :=
        Real (37.0 / 315.0) - Lambda / 945.0 - Lambda * Lambda / 9072.0;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Kp_Theta_Ratio;

   procedure Kp_Wall_Shear_Parameter
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_In ("lambda", Lambda, -12.0, 12.0, Ok, E);
      if not Ok then
         return;
      end if;
      Result := 2.0 + Lambda / 6.0;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Kp_Wall_Shear_Parameter;

   procedure Head_H1_Cb
     (H : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      P : Real;
   begin
      Result := 0.0;
      Ops.Check_Finite ("h", H, Ok, E);
      if not Ok then
         return;
      end if;
      if H <= 1.1 then
         Ok := False;
         E := Invalid ("h", "must be greater than 1.1 (and than 1)");
         return;
      end if;
      if H <= 1.6 then
         P := Power (H - 1.1, -1.287);
         Ops.Finite (P, Ok, E);
         if not Ok then
            return;
         end if;
         Result := 3.3 + 0.8234 * P;
      else
         P := Power (H - 0.6778, -3.064);
         Ops.Finite (P, Ok, E);
         if not Ok then
            return;
         end if;
         Result := 3.3 + 1.5501 * P;
      end if;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Head_H1_Cb;

   procedure Head_Entrainment_F_Cb
     (H1 : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      P : Real;
   begin
      Result := 0.0;
      Ops.Check_Finite ("h1", H1, Ok, E);
      if not Ok then
         return;
      end if;
      if H1 <= 3.0 then
         Ok := False;
         E := Invalid ("h1", "must be greater than 3");
         return;
      end if;
      P := Power (H1 - 3.0, -0.6169);
      Ops.Finite (P, Ok, E);
      if not Ok then
         return;
      end if;
      Result := 0.0306 * P;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Head_Entrainment_F_Cb;

   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      P : Real;
   begin
      Result := 0.0;
      Ops.Check_Finite ("h", H, Ok, E);
      if not Ok then
         return;
      end if;
      if H <= 1.0 then
         Ok := False;
         E := Invalid ("h", "must be greater than 1");
         return;
      end if;
      Ops.Check_Positive ("re_theta", Re_Theta, Ok, E);
      if not Ok then
         return;
      end if;
      P := Power (Re_Theta, -0.268);
      Ops.Finite (P, Ok, E);
      if not Ok then
         return;
      end if;
      Result := Real (0.246 * Wide."**" (10.0, -0.678 * Long_Float (H))) * P;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Ludwieg_Tillmann_Cf;

end Ricemath_Aero_Basic.Thwaites;
