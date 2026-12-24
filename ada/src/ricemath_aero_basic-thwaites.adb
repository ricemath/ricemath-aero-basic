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
            if (K = 0 and then Xi /= 0.0) or else (K > 0 and then Xi <= Xp)
            then
               Ok := False;
               E := Invalid ("x", "must start at zero and increase strictly");
               return;
            end if;
            if K > 0 then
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
      Ops.Check_In ("theta", Theta, 0.0, Real'Last, Ok, E);
      if not Ok then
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
   --  Shared checked evaluation for the seven one-argument correlations.
   generic
      with function Formula (X : Real) return Real;
      Name : String := "lambda";
      Lo, Hi : Real;
      Open_Lower : Boolean := False;
   procedure Correlation
     (X : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Correlation
     (X : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Result := 0.0;
      Ops.Check_In (Name, X, Lo, Hi, Ok, E);
      if not Ok or else (Open_Lower and then X = Lo) then
         Ok := False;
         E := Invalid (Name, "must be finite and in the stated range");
         return;
      end if;
      Result := Formula (X);
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Correlation;
   function Shear (X : Real) return Real
   is (if X >= 0.0
       then 0.22 + 1.402 * X + 0.018 * X / (X + 0.107)
       else 0.22 + 1.57 * X - 1.8 * X * X);
   function Shape (X : Real) return Real is
      Z : constant Real := 0.25 - X;
      V : Real := 0.0;
   begin
      for C of Real_Array'[4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0] loop
         V := V * Z + C;
      end loop;
      return V;
   end Shape;
   function Displacement (X : Real) return Real
   is (0.3 - X / 120.0);
   function Momentum (X : Real) return Real
   is (Real (37.0 / 315.0) - X / 945.0 - X * X / 9072.0);
   function Wall_Shear (X : Real) return Real
   is (2.0 + X / 6.0);
   function Head_Shape (X : Real) return Real
   is (if X <= 1.6
       then 3.3 + 0.8234 * Power (X - 1.1, -1.287)
       else 3.3 + 1.5501 * Power (X - 0.6778, -3.064));
   function Entrainment (X : Real) return Real
   is (0.0306 * Power (X - 3.0, -0.6169));
   procedure L is new Correlation (Shear, "lambda", -0.09, 0.1);
   procedure H is new Correlation (Shape, "lambda", -0.09, 0.1);
   procedure D is new Correlation (Displacement, "lambda", -12.0, 12.0);
   procedure M is new Correlation (Momentum, "lambda", -12.0, 12.0);
   procedure W is new Correlation (Wall_Shear, "lambda", -12.0, 12.0);
   procedure H1 is new Correlation (Head_Shape, "h", 1.1, Real'Last, True);
   procedure F is new Correlation (Entrainment, "h1", 3.0, Real'Last, True);
   procedure Thwaites_L_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames L;
   procedure Thwaites_H_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames H;
   procedure Kp_Delta_Star_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames D;
   procedure Kp_Theta_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames M;
   procedure Kp_Wall_Shear_Parameter
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames W;
   procedure Head_H1_Cb
     (H : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames H1;
   procedure Head_Entrainment_F_Cb
     (H1 : Real; Result : out Real; Ok : out Boolean; E : out Error)
   renames F;
   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Result := 0.0;
      Ops.Check_In ("h", H, 1.0, Real'Last, Ok, E);
      if not Ok or else H = 1.0 then
         Ok := False;
         E := Invalid ("h", "must be finite and greater than 1");
         return;
      end if;
      Ops.Check_Positive ("re_theta", Re_Theta, Ok, E);
      if not Ok then
         return;
      end if;
      Result :=
        Real (0.246 * Wide."**" (10.0, -0.678 * Long_Float (H)))
        * Power (Re_Theta, -0.268);
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Ludwieg_Tillmann_Cf;

   --  Measured overloads. The derivatives are written here in Ada.
   function Lcb_Lo_Grad (X : Real) return Real
   is (1.57 - 3.6 * X);
   function Lcb_Hi_Grad (X : Real) return Real
   is (1.402 + 0.018 * 0.107 / ((X + 0.107) * (X + 0.107)));
   function Lcb_Grad (X : Real) return Real
   is (if X >= 0.0 then Lcb_Hi_Grad (X) else Lcb_Lo_Grad (X));
   function Shape_Grad (X : Real) return Real is
      Z    : constant Real := 0.25 - X;
      V, D : Real := 0.0;
   begin
      for C of Real_Array'[4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0] loop
         D := D * Z + V;
         V := V * Z + C;
      end loop;
      return -D;
   end Shape_Grad;
   function Displacement_Grad (X : Real) return Real
   is (-1.0 / 120.0 + 0.0 * X);
   function Momentum_Grad (X : Real) return Real
   is (-1.0 / 945.0 - 2.0 * X / 9072.0);
   function Wall_Shear_Grad (X : Real) return Real
   is (1.0 / 6.0 + 0.0 * X);
   function H1_Lo_Grad (X : Real) return Real
   is (-1.287 * 0.8234 * Power (X - 1.1, -2.287));
   function H1_Hi_Grad (X : Real) return Real
   is (-3.064 * 1.5501 * Power (X - 0.6778, -4.064));
   function H1_Grad (X : Real) return Real
   is (if X <= 1.6 then H1_Lo_Grad (X) else H1_Hi_Grad (X));
   function H1_Step return Real
   is (abs ((3.3 + 1.5501 * Power (1.6 - 0.6778, -3.064))
            - (3.3 + 0.8234 * Power (1.6 - 1.1, -1.287))));
   function Entrainment_Grad (X : Real) return Real
   is (0.0306 * (-0.6169) * Power (X - 3.0, -1.6169));

   generic
      with
        procedure Plain
          (X : Real; R : out Real; Ok : out Boolean; E : out Error);
      with function Grad (X : Real) return Real;
      Name : String;
      Lo, Hi : Real;
      Has_Seam : Boolean := False;
      At_X, Step : Real := 0.0;
      with function G_Lo (X : Real) return Real is Grad;
      with function G_Hi (X : Real) return Real is Grad;
      Reason : String := "";
   procedure Measured_One
     (X   : Measured;
      Res : out Measured_Result;
      Ok  : out Boolean;
      E   : out Error);

   procedure Measured_One
     (X : Measured; Res : out Measured_Result; Ok : out Boolean; E : out Error)
   is
      V, G, Total, Seam_Grad : Real;
      Hit, Jump              : Boolean;
   begin
      Res := (Inputs => 1, others => <>);
      Unc.Check_Std_Devs ([1 => X.Std_Dev], Ok, E);
      if not Ok then
         return;
      end if;
      Plain (X.Value, V, Ok, E);
      if not Ok then
         return;
      end if;
      G := Grad (X.Value);
      Ops.Finite (G, Ok, E);
      if not Ok then
         return;
      end if;
      Res.Value := V;
      if Has_Seam then
         Unc.Seam_One
           (X.Value,
            X.Std_Dev,
            At_X,
            Step,
            G_Lo (X.Value),
            G_Hi (X.Value),
            Hit,
            Jump,
            Total,
            Seam_Grad);
         if Jump then
            Res.Value := 0.0;
            Res.Note := Unc.Gone (Reason);
            raise Unc.Unavailable_Output with Reason;
         elsif Hit then
            Res.Std_Dev := Total;
            Res.Gradient := [Seam_Grad];
            Res.Note := Unc.Near (Name);
            return;
         end if;
      end if;
      Res.Gradient := [G];
      Res.Std_Dev := abs G * X.Std_Dev;
      if Unc.Near_Limit_Of (X.Value, X.Std_Dev, Lo, Hi) then
         Res.Note := Unc.Near (Name);
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Measured_One;

   procedure ML is new
     Measured_One
       (L,
        Lcb_Grad,
        "lambda",
        -0.09,
        0.1,
        True,
        0.0,
        0.0,
        Lcb_Lo_Grad,
        Lcb_Hi_Grad,
        "jump in the output near lambda = 0");
   procedure MH is new Measured_One (H, Shape_Grad, "lambda", -0.09, 0.1);
   procedure MD is new
     Measured_One (D, Displacement_Grad, "lambda", -12.0, 12.0);
   procedure MM is new Measured_One (M, Momentum_Grad, "lambda", -12.0, 12.0);
   procedure MW is new
     Measured_One (W, Wall_Shear_Grad, "lambda", -12.0, 12.0);
   procedure MH1 is new
     Measured_One
       (H1,
        H1_Grad,
        "h",
        1.1,
        Real'Last,
        True,
        1.6,
        H1_Step,
        H1_Lo_Grad,
        H1_Hi_Grad,
        "jump in the output near h = 1.6");
   procedure MF is new
     Measured_One (F, Entrainment_Grad, "h1", 3.0, Real'Last);

   procedure Thwaites_L_Cb
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames ML;
   procedure Thwaites_H_Cb
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames MH;
   procedure Kp_Delta_Star_Ratio
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames MD;
   procedure Kp_Theta_Ratio
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames MM;
   procedure Kp_Wall_Shear_Parameter
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames MW;
   procedure Head_H1_Cb
     (H      : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames MH1;
   procedure Head_Entrainment_F_Cb
     (H1     : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   renames MF;

   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Measured_Result;
      Ok              : out Boolean;
      E               : out Error)
   is
      V, T2 : Real;
      S     : constant Unc.Real_Array :=
        [Theta.Std_Dev, Nu.Std_Dev, Dudx.Std_Dev];
      G     : Unc.Real_Array (1 .. 3);
   begin
      Result := (Inputs => 3, others => <>);
      Unc.Check_Std_Devs (S, Ok, E);
      if not Ok then
         return;
      end if;
      Unc.Check_Corr (Corr, 3, Ok, E);
      if not Ok then
         return;
      end if;
      Thwaites_Lambda (Theta.Value, Nu.Value, Dudx.Value, V, Ok, E);
      if not Ok then
         return;
      end if;
      T2 := Theta.Value * Theta.Value;
      G :=
        [2.0 * Theta.Value * Dudx.Value / Nu.Value,
         -T2 * Dudx.Value / (Nu.Value * Nu.Value),
         T2 / Nu.Value];
      Result.Value := V;
      Result.Gradient := G;
      Result.Std_Dev := Unc.Deviation (G, S, Corr);
      if Unc.Near_Limit_Of (Theta.Value, Theta.Std_Dev, 0.0, Real'Last) then
         Result.Note := Unc.Near ("theta");
      elsif Unc.Near_Limit_Of (Nu.Value, Nu.Std_Dev, 0.0, Real'Last) then
         Result.Note := Unc.Near ("nu");
      end if;
      Ops.Finite (Result.Std_Dev, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thwaites_Lambda;

   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Measured;
      Result          : out Measured_Result;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Thwaites_Lambda (Theta, Nu, Dudx, Unc.Identity (3), Result, Ok, E);
   end Thwaites_Lambda;

   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Measured;
      Corr        : Correlation_Matrix;
      Result      : out Measured_Result;
      Ok          : out Boolean;
      E           : out Error)
   is
      V : Real;
      S : constant Unc.Real_Array := [H.Std_Dev, Re_Theta.Std_Dev];
      G : Unc.Real_Array (1 .. 2);
   begin
      Result := (Inputs => 2, others => <>);
      Unc.Check_Std_Devs (S, Ok, E);
      if not Ok then
         return;
      end if;
      Unc.Check_Corr (Corr, 2, Ok, E);
      if not Ok then
         return;
      end if;
      Ludwieg_Tillmann_Cf (H.Value, Re_Theta.Value, V, Ok, E);
      if not Ok then
         return;
      end if;
      G := [-0.678 * Real (Wide.Log (10.0)) * V, -0.268 * V / Re_Theta.Value];
      Result.Value := V;
      Result.Gradient := G;
      Result.Std_Dev := Unc.Deviation (G, S, Corr);
      if Unc.Near_Limit_Of (H.Value, H.Std_Dev, 1.0, Real'Last) then
         Result.Note := Unc.Near ("h");
      elsif Unc.Near_Limit_Of
              (Re_Theta.Value, Re_Theta.Std_Dev, 0.0, Real'Last)
      then
         Result.Note := Unc.Near ("re_theta");
      end if;
      Ops.Finite (Result.Std_Dev, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Ludwieg_Tillmann_Cf;

   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Measured;
      Result      : out Measured_Result;
      Ok          : out Boolean;
      E           : out Error) is
   begin
      Ludwieg_Tillmann_Cf (H, Re_Theta, Unc.Identity (2), Result, Ok, E);
   end Ludwieg_Tillmann_Cf;
end Ricemath_Aero_Basic.Thwaites;
