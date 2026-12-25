with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Fixed;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Thwaites;
with Ricemath_Aero_Basic.Lifting_Line;
with Ricemath_Aero_Basic.Naca4;
package body Uncertain_Tests is
   --  Given measured inputs, the overloads keep the plain bits and add the
   --  deviation, the gradient and the note.
   generic
      type Real is digits <>;
   procedure Check (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Check (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package B is new Ricemath_Aero_Basic.Thwaites (Real);
      use type B.Unc.Note_Kind;
      Plain, Y : Real;
      R        : B.Measured_Result;
      R2       : B.Measured_Result;
      Ok       : Boolean;
      E        : Error;
      Raised   : Boolean := False;
      function Has (S, Sub : String) return Boolean
      is (Ada.Strings.Fixed.Index (S, Sub) > 0);
   begin
      --  Plain call with unqualified literals still resolves.
      B.Thwaites_L_Cb (0.02, Plain, Ok, E);
      Assert (Ok, "plain call");
      --  Value bits and the derivative.
      B.Thwaites_L_Cb ((Value => 0.02, Std_Dev => 0.001), R, Ok, E);
      Assert (Ok and then R.Value = Plain, "nominal equals plain");
      Y := 1.402 + 0.018 * 0.107 / ((0.02 + 0.107) * (0.02 + 0.107));
      Assert (abs (R.Gradient (1) - Y) < 1.0E-5, "gradient");
      Assert (abs (R.Std_Dev - Y * 0.001) < 1.0E-7, "deviation");
      Assert (B.Unc.Image (R.Note) = "none", "no note");
      --  Exact input.
      B.Thwaites_L_Cb ((0.02, 0.0), R, Ok, E);
      Assert (Ok and then R.Std_Dev = 0.0, "exact");
      --  Invalid deviations name std_dev.
      for Bad in 1 .. 2 loop
         B.Thwaites_L_Cb
           ((0.02, (if Bad = 1 then -1.0 else Real'Last * 2.0)), R, Ok, E);
         Assert
           (not Ok and then E.Kind = Invalid_Input
            and then E.Name (1 .. E.Name_Length) = "std_dev",
            "bad std_dev");
      end loop;
      --  A nominal range error keeps its plain reason.
      B.Thwaites_L_Cb ((0.5, 0.01), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "lambda",
         "nominal error");
      --  Near a limit: warning with the input name.
      B.Thwaites_L_Cb ((0.095, 0.01), R, Ok, E);
      Assert
        (Ok and then Has (B.Unc.Image (R.Note), "near_limit")
         and then Has (B.Unc.Image (R.Note), "lambda"), "near limit");
      --  A corner at lambda = 0: u + s, with the larger side slope.
      B.Thwaites_L_Cb ((0.0, 0.01), R, Ok, E);
      Assert
        (Ok and then R.Note.Kind = B.Unc.Near_Limit
         and then abs (R.Std_Dev - 0.01 * R.Gradient (1)) < 1.0E-6,
         "corner");
      --  A jump leaves no output: the binding exception.
      begin
         B.Head_H1_Cb ((1.6, 0.01), R, Ok, E);
      exception
         when B.Unc.Unavailable_Output =>
            Raised := True;
      end;
      Assert (Raised, "jump raises");
      --  Zero deviation at the jump is exact: no seam.
      B.Head_H1_Cb ((1.6, 0.0), R, Ok, E);
      Assert (Ok and then R.Std_Dev = 0.0, "exact at a jump");
      --  Covariance: full correlation adds the weighted deviations.
      B.Ludwieg_Tillmann_Cf ((2.0, 0.1), (1000.0, 10.0), R, Ok, E);
      B.Ludwieg_Tillmann_Cf
        ((2.0, 0.1), (1000.0, 10.0), [[1.0, 1.0], [1.0, 1.0]], R2, Ok, E);
      Assert
        (Ok
         and then abs (R2.Std_Dev
           - abs (R.Gradient (1) * 0.1 + R.Gradient (2) * 10.0))
           < 1.0E-4 * R2.Std_Dev,
         "full covariance");
      B.Ludwieg_Tillmann_Cf
        ((2.0, 0.1), (1000.0, 10.0), [[1.0, 2.0], [2.0, 1.0]], R2, Ok, E);
      Assert (not Ok and then E.Name (1 .. E.Name_Length) = "corr", "corr");
      --  All exact inputs.
      B.Thwaites_Lambda ((0.001, 0.0), (1.0E-5, 0.0), (10.0, 0.0), R, Ok, E);
      Assert (Ok and then R.Std_Dev = 0.0, "all exact");
   end Check;

   --  Given measured inputs of Elliptic_Wing and Naca4.Thickness, the
   --  value keeps the plain bits and the deviation uses the full gradient.
   generic
      type Real is digits <>;
   procedure Check_More (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Check_More (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package W is new Ricemath_Aero_Basic.Lifting_Line (Real);
      package N is new Ricemath_Aero_Basic.Naca4 (Real);
      P      : W.Pair;
      Cl, Cd : W.Measured_Result;
      Cl2    : W.Measured_Result;
      Ok     : Boolean;
      E      : Error;
      Plain  : Real;
      Ry, Rz : N.Measured_Result;
      Raised : Boolean := False;
      use type W.Unc.Note_Kind;
      use type N.Unc.Note_Kind;
      Pi     : constant Real := 3.14159265358979323846;
      Pa     : constant Real := Pi * 8.0;
      D      : constant Real := 1.0 + 6.3 / Pa;
   begin
      W.Elliptic_Wing (8.0, 6.3, 0.1, P, Ok, E);
      W.Elliptic_Wing
        ((8.0, 0.0), (6.3, 0.0), (0.1, 0.01), Cl, Cd, Ok, E);
      Assert
        (Ok and then Cl.Value = P (0) and then Cd.Value = P (1),
         "wing bits");
      Assert (abs (Cl.Gradient (3) - 6.3 / D) < 1.0E-4, "wing gradient");
      Assert
        (abs (Cl.Std_Dev - Cl.Gradient (3) * 0.01) < 1.0E-5, "wing sigma");
      Assert (Cd.Gradient'Length = 3 and then Cd.Std_Dev > 0.0, "cdi");
      --  Correlated alpha and a0 add the cross term.
      W.Elliptic_Wing
        ((8.0, 0.0), (6.3, 0.1), (0.1, 0.01),
         [[1.0, 0.0, 0.0], [0.0, 1.0, 1.0], [0.0, 1.0, 1.0]], Cl2, Cd, Ok, E);
      Assert
        (Ok
         and then abs (Cl2.Std_Dev
           - abs (Cl2.Gradient (2) * 0.1 + Cl2.Gradient (3) * 0.01))
           < 1.0E-4 * Cl2.Std_Dev,
         "wing correlated");
      --  Near the limit of a0.
      W.Elliptic_Wing ((8.0, 0.0), (0.05, 0.1), (0.1, 0.0), Cl, Cd, Ok, E);
      Assert (Ok and then Cl.Note.Kind = W.Unc.Near_Limit, "wing near limit");
      W.Elliptic_Wing ((-8.0, 0.0), (6.3, 0.0), (0.1, 0.0), Cl, Cd, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "aspect_ratio",
         "wing plain error");
      --  Thickness.
      Plain := N.Thickness (0.12, 0.3, Open);
      N.Thickness ((0.12, 0.001), (0.3, 0.01), Open, Ry, Ok, E);
      Assert (Ok and then Ry.Value = Plain, "thickness bits");
      Assert
        (abs (Ry.Gradient (1) - Plain / 0.12) < 1.0E-4
         and then Ry.Std_Dev > 0.0,
         "thickness gradient");
      N.Thickness
        ((0.12, 0.001), (0.3, 0.01), Open,
         [[1.0, 1.0], [1.0, 1.0]], Rz, Ok, E);
      Assert
        (Ok
         and then abs (Rz.Std_Dev
           - abs (Ry.Gradient (1) * 0.001 + Ry.Gradient (2) * 0.01))
           < 1.0E-4 * Rz.Std_Dev,
         "thickness correlated");
      N.Thickness ((0.12, 0.0), (0.01, 0.02), Open, Ry, Ok, E);
      Assert (Ok and then Ry.Note.Kind = N.Unc.Near_Limit, "thickness near");
      begin
         N.Thickness ((0.12, 0.0), (0.0, 0.01), Open, Ry, Ok, E);
      exception
         when N.Unc.Unavailable_Output =>
            Raised := True;
      end;
      Assert (Raised, "thickness unavailable at x = 0");
   end Check_More;

   --  Given measured inputs of Naca4.Surface, the values keep the plain bits,
   --  the gradient matches a central difference of the plain call, the
   --  correlations change the deviation, and the seam and the limit warn.
   procedure Check_Surface (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Naca4 (Long_Float);
      use type N.Unc.Note_Kind;
      R, R2  : N.Unc.Result_List (1 .. 4);
      Q, Qa, Qb : N.Quad;
      Ok     : Boolean;
      E      : Error;
      In4    : constant array (1 .. 4) of Long_Float :=
        [0.04, 0.4, 0.12, 0.7];
      H      : constant Long_Float := 1.0E-6;
      Sds    : constant array (1 .. 4) of Long_Float :=
        [0.001, 0.01, 0.002, 0.01];
      Raised : Boolean := False;
      Full   : constant N.Correlation_Matrix :=
        [[1.0, 0.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0],
         [0.0, 0.0, 1.0, 1.0], [0.0, 0.0, 1.0, 1.0]];
      Sum    : Long_Float;
   begin
      N.Surface (0.04, 0.4, 0.12, 0.7, Open, Q, Ok, E);
      N.Surface
        ((0.04, 0.001), (0.4, 0.01), (0.12, 0.002), (0.7, 0.01), Open, R,
         Ok, E);
      Assert (Ok, "surface ok");
      for K in 1 .. 4 loop
         Assert (R (K).Value = Q (K - 1), "surface bits");
         Assert (N.Unc.Image (R (K).Note) = "none", "surface no note");
      end loop;
      for J in 1 .. 4 loop
         declare
            A : array (1 .. 4) of Long_Float := In4;
            B : array (1 .. 4) of Long_Float := In4;
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Surface (A (1), A (2), A (3), A (4), Open, Qa, Ok, E);
            N.Surface (B (1), B (2), B (3), B (4), Open, Qb, Ok, E);
            for K in 1 .. 4 loop
               Assert
                 (abs (R (K).Gradient (J) - (Qb (K - 1) - Qa (K - 1)) / (2.0 * H))
                  < 1.0E-6,
                  "surface gradient");
            end loop;
         end;
      end loop;
      --  The deviation uses the full gradient with no correlation.
      Sum := 0.0;
      for J in 1 .. 4 loop
         Sum := Sum + (R (1).Gradient (J) * Sds (J)) ** 2;
      end loop;
      Assert (abs (R (1).Std_Dev ** 2 - Sum) < 1.0E-12, "surface variance");
      --  Full correlation of t and x adds the cross term.
      N.Surface
        ((0.04, 0.001), (0.4, 0.01), (0.12, 0.002), (0.7, 0.01), Open, Full,
         R2, Ok, E);
      Assert
        (Ok
         and then abs
           (R2 (2).Std_Dev ** 2 - R (2).Std_Dev ** 2
            - 2.0 * R (2).Gradient (3) * R (2).Gradient (4) * 0.002 * 0.01)
           < 1.0E-12,
         "surface correlated");
      --  A corner at the seam x = p: a near_limit warning on x.
      N.Surface
        ((0.04, 0.0), (0.4, 0.0), (0.12, 0.0), (0.4, 0.001), Open, R, Ok, E);
      Assert
        (Ok and then R (2).Note.Kind = N.Unc.Near_Limit
         and then N.Unc.Image (R (2).Note) = "near_limit: x",
         "surface seam");
      --  Near a limit of m.
      N.Surface
        ((0.49, 0.01), (0.4, 0.0), (0.12, 0.0), (0.7, 0.0), Open, R, Ok, E);
      Assert (N.Unc.Image (R (1).Note) = "near_limit: m", "surface near");
      --  The plain error comes back unchanged.
      N.Surface
        ((0.04, 0.0), (0.4, 0.0), (2.0, 0.0), (0.7, 0.0), Open, R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "t", "surface error");
      --  At x = 0 with a deviation in x the outputs have no value.
      begin
         N.Surface
           ((0.04, 0.0), (0.4, 0.0), (0.12, 0.0), (0.0, 0.01), Open, R, Ok, E);
      exception
         when N.Unc.Unavailable_Output =>
            Raised := True;
      end;
      Assert (Raised or else R (1).Note.Kind = N.Unc.Unavailable, "surface x0");
   end Check_Surface;

   procedure Check_More_Float is new Check_More (Float);
   procedure Check_More_Long is new Check_More (Long_Float);
   procedure Check_Float is new Check (Float);
   procedure Check_Long is new Check (Long_Float);

   overriding function Name (T : Uncertain_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Uncertain");
   end Name;

   overriding procedure Register_Tests (T : in out Uncertain_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Check_Float'Access, "measured Thwaites f32");
      Register_Routine (T, Check_Long'Access, "measured Thwaites f64");
      Register_Routine (T, Check_More_Float'Access, "measured wing f32");
      Register_Routine (T, Check_More_Long'Access, "measured wing f64");
      Register_Routine (T, Check_Surface'Access, "measured naca4 surface");
   end Register_Tests;
end Uncertain_Tests;
