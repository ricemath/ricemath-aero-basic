with AUnit.Assertions; use AUnit.Assertions;
with Ada.Numerics.Long_Elementary_Functions;
with Ada.Strings.Fixed;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Thwaites;
with Ricemath_Aero_Basic.Lifting_Line;
with Ricemath_Aero_Basic.Naca4;
with Ricemath_Aero_Basic.Joukowski;
with Ricemath_Aero_Basic.Naca5;
with Ricemath_Aero_Basic.Naca5_Reflexed;
with Ricemath_Aero_Basic.Naca6;
with Ricemath_Aero_Basic.Thin_Airfoil;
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
      type Vec is array (1 .. 4) of Long_Float;
      In4    : constant Vec :=
        [0.04, 0.4, 0.12, 0.7];
      H      : constant Long_Float := 1.0E-6;
      Sds    : constant Vec :=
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
            A : Vec := In4;
            B : Vec := In4;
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


   --  Given measured inputs of Joukowski Point, Lift and Cp, the values keep
   --  the plain bits, the gradient matches a central difference of the
   --  plain call, the correlation changes the deviation, and the limit and
   --  the trailing edge warn.
   procedure Check_Joukowski (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package J is new Ricemath_Aero_Basic.Joukowski (Long_Float);
      H      : constant Long_Float := 1.0E-6;
      Ok     : Boolean;
      E      : Error;
      Pt, Pa, Pb : J.Pair;
      Lf, La, Lb : J.Lift_Result;
      Cp0, Ca, Cb : Long_Float;
      Rp, Rp2 : J.Unc.Result_List (1 .. 2);
      Rl     : J.Unc.Result_List (1 .. 3);
      Rc, Rc2 : J.Measured_Result;
      Raised : Boolean := False;
      Full   : constant J.Correlation_Matrix :=
        [[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0]];
      Four   : constant J.Correlation_Matrix :=
        [[1.0, 0.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0],
         [0.0, 0.0, 1.0, 1.0], [0.0, 0.0, 1.0, 1.0]];
   begin
      --  Point.
      J.Point (0.1, 0.12, 1.0, Pt, Ok, E);
      J.Point ((0.1, 0.01), (0.12, 0.01), (1.0, 0.02), Rp, Ok, E);
      Assert (Ok, "joukowski point ok");
      for K in 0 .. 1 loop
         Assert (Rp (K + 1).Value = Pt (K), "point bits");
      end loop;
      J.Point (0.1 + H, 0.12, 1.0, Pb, Ok, E);
      J.Point (0.1 - H, 0.12, 1.0, Pa, Ok, E);
      Assert
        (abs (Rp (1).Gradient (1) - (Pb (0) - Pa (0)) / (2.0 * H)) < 1.0E-6,
         "point gradient mux");
      J.Point (0.1, 0.12, 1.0 + H, Pb, Ok, E);
      J.Point (0.1, 0.12, 1.0 - H, Pa, Ok, E);
      Assert
        (abs (Rp (2).Gradient (3) - (Pb (1) - Pa (1)) / (2.0 * H)) < 1.0E-6,
         "point gradient theta");
      J.Point
        ((0.1, 0.01), (0.12, 0.01), (1.0, 0.02),
         [[1.0, 1.0, 0.0], [1.0, 1.0, 0.0], [0.0, 0.0, 1.0]], Rp2, Ok, E);
      Assert
        (Ok
         and then abs (Rp2 (1).Std_Dev ** 2 - Rp (1).Std_Dev ** 2
           - 2.0 * Rp (1).Gradient (1) * Rp (1).Gradient (2) * 1.0E-4)
           < 1.0E-12,
         "point correlated");
      J.Point ((0.1, 0.0), (0.12, 0.0), (1.0, 0.0), Full, Rp, Ok, E);
      Assert (Ok and then Rp (1).Std_Dev = 0.0, "point exact");
      J.Point ((0.1, 0.0), (0.12, 0.0), (1.0, 0.0), Rp, Ok, E);
      J.Point ((0.7, 0.01), (0.12, 0.0), (1.0, 0.0), Rp, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "mux",
         "point error");
      J.Point ((0.49, 0.01), (0.12, 0.0), (1.0, 0.0), Rp, Ok, E);
      Assert
        (Ok and then J.Unc.Image (Rp (1).Note) = "near_limit: mux",
         "point near limit");
      --  Lift.
      J.Lift (0.1, 0.12, 0.05, Lf, Ok, E);
      J.Lift ((0.1, 0.01), (0.12, 0.01), (0.05, 0.02), Rl, Ok, E);
      Assert (Ok, "joukowski lift ok");
      for K in 0 .. 2 loop
         Assert (Rl (K + 1).Value = Lf (K), "lift bits");
      end loop;
      for J_In in 1 .. 3 loop
         declare
            A : array (1 .. 3) of Long_Float := [0.1, 0.12, 0.05];
            B : array (1 .. 3) of Long_Float := [0.1, 0.12, 0.05];
         begin
            A (J_In) := A (J_In) - H;
            B (J_In) := B (J_In) + H;
            J.Lift (A (1), A (2), A (3), La, Ok, E);
            J.Lift (B (1), B (2), B (3), Lb, Ok, E);
            for K in 0 .. 2 loop
               Assert
                 (abs (Rl (K + 1).Gradient (J_In)
                       - (Lb (K) - La (K)) / (2.0 * H))
                  < 1.0E-5,
                  "lift gradient");
            end loop;
         end;
      end loop;
      J.Lift ((0.1, 0.01), (0.12, 0.01), (0.05, 0.02), Full, Rl, Ok, E);
      Assert (Ok, "lift with identity");
      --  Cp.
      J.Cp (0.1, 0.12, 0.05, 1.0, Cp0, Ok, E);
      J.Cp ((0.1, 0.01), (0.12, 0.01), (0.05, 0.02), (1.0, 0.02), Rc, Ok, E);
      Assert (Ok and then Rc.Value = Cp0, "cp bits");
      for J_In in 1 .. 4 loop
         declare
            A : array (1 .. 4) of Long_Float := [0.1, 0.12, 0.05, 1.0];
            B : array (1 .. 4) of Long_Float := [0.1, 0.12, 0.05, 1.0];
         begin
            A (J_In) := A (J_In) - H;
            B (J_In) := B (J_In) + H;
            J.Cp (A (1), A (2), A (3), A (4), Ca, Ok, E);
            J.Cp (B (1), B (2), B (3), B (4), Cb, Ok, E);
            Assert
              (abs (Rc.Gradient (J_In) - (Cb - Ca) / (2.0 * H)) < 1.0E-5,
               "cp gradient");
         end;
      end loop;
      J.Cp
        ((0.1, 0.01), (0.12, 0.01), (0.05, 0.02), (1.0, 0.02), Four, Rc2,
         Ok, E);
      Assert
        (Ok
         and then abs (Rc2.Std_Dev ** 2 - Rc.Std_Dev ** 2
           - 2.0 * Rc.Gradient (3) * Rc.Gradient (4) * 0.02 * 0.02)
           < 1.0E-12,
         "cp correlated");
      J.Cp ((0.49, 0.01), (0.12, 0.0), (0.05, 0.0), (1.0, 0.0), Rc, Ok, E);
      Assert
        (Ok and then J.Unc.Image (Rc.Note) = "near_limit: mux", "cp near");
      --  Trailing edge: theta = -beta has no single slope.
      begin
         J.Cp
           ((0.1, 0.0), (0.12, 0.0), (0.05, 0.0),
            (0.005 - Ada.Numerics.Long_Elementary_Functions.Arctan (0.12, 1.1),
             0.01),
            Rc, Ok, E);
      exception
         when J.Unc.Unavailable_Output =>
            Raised := True;
      end;
      Assert (Raised, "cp trailing edge");
   end Check_Joukowski;

   procedure Check_Joukowski_Float
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      package J is new Ricemath_Aero_Basic.Joukowski (Float);
      Ok  : Boolean;
      E   : Error;
      P   : J.Pair;
      L   : J.Lift_Result;
      C   : Float;
      Rp  : J.Unc.Result_List (1 .. 2);
      Rl  : J.Unc.Result_List (1 .. 3);
      Rc  : J.Measured_Result;
   begin
      J.Point (0.1, 0.12, 1.0, P, Ok, E);
      J.Point ((0.1, 0.01), (0.12, 0.01), (1.0, 0.02), Rp, Ok, E);
      Assert (Ok and then Rp (1).Value = P (0), "f32 point bits");
      J.Lift (0.1, 0.12, 0.05, L, Ok, E);
      J.Lift ((0.1, 0.01), (0.12, 0.01), (0.05, 0.02), Rl, Ok, E);
      Assert (Ok and then Rl (2).Value = L (1), "f32 lift bits");
      J.Cp (0.1, 0.12, 0.05, 1.0, C, Ok, E);
      J.Cp ((0.1, 0.01), (0.12, 0.01), (0.05, 0.02), (1.0, 0.02), Rc, Ok, E);
      Assert (Ok and then Rc.Value = C, "f32 cp bits");
   end Check_Joukowski_Float;

   --  Given measured inputs of Naca4 Camber and Thickness_Max, the values
   --  keep the plain bits, the gradient matches a central difference of the
   --  plain call, the correlation changes the deviation, and the seam and
   --  the limits warn.
   procedure Check_Naca4_Camber (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Naca4 (Long_Float);
      use type N.Unc.Note_Kind;
      H       : constant Long_Float := 1.0E-6;
      Ok      : Boolean;
      E       : Error;
      Pl, Pa, Pb : N.Pair;
      R, R2   : N.Unc.Result_List (1 .. 2);
      Full    : constant N.Correlation_Matrix :=
        [[1.0, 1.0, 0.0], [1.0, 1.0, 0.0], [0.0, 0.0, 1.0]];
   begin
      N.Camber (0.04, 0.4, 0.7, Pl, Ok, E);
      N.Camber ((0.04, 0.001), (0.4, 0.01), (0.7, 0.01), R, Ok, E);
      Assert (Ok, "camber ok");
      for K in 0 .. 1 loop
         Assert (R (K + 1).Value = Pl (K), "camber bits");
         Assert (N.Unc.Image (R (K + 1).Note) = "none", "camber no note");
      end loop;
      for J in 1 .. 3 loop
         declare
            A : array (1 .. 3) of Long_Float := [0.04, 0.4, 0.7];
            B : array (1 .. 3) of Long_Float := [0.04, 0.4, 0.7];
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Camber (A (1), A (2), A (3), Pa, Ok, E);
            N.Camber (B (1), B (2), B (3), Pb, Ok, E);
            for K in 0 .. 1 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Pb (K) - Pa (K)) / (2.0 * H))
                  < 1.0E-5,
                  "camber gradient");
            end loop;
         end;
      end loop;
      N.Camber ((0.04, 0.001), (0.4, 0.01), (0.7, 0.01), Full, R2, Ok, E);
      Assert
        (Ok
         and then abs (R2 (1).Std_Dev ** 2 - R (1).Std_Dev ** 2
           - 2.0 * R (1).Gradient (1) * R (1).Gradient (2) * 1.0E-5)
           < 1.0E-12,
         "camber correlated");
      --  The seam x = p: a corner of the slope jumps, so the slope output
      --  has no value; the height is continuous (a corner).
      N.Camber ((0.04, 0.0), (0.4, 0.0), (0.4, 0.001), R, Ok, E);
      Assert
        (Ok and then R (1).Note.Kind = N.Unc.Near_Limit
         and then N.Unc.Image (R (1).Note) = "near_limit: x",
         "camber seam corner");
      N.Camber ((0.49, 0.01), (0.4, 0.0), (0.7, 0.0), R, Ok, E);
      Assert (N.Unc.Image (R (1).Note) = "near_limit: m", "camber near");
      N.Camber ((0.6, 0.0), (0.4, 0.0), (0.7, 0.0), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "m", "camber error");
      N.Camber ((0.04, 0.0), (0.4, 0.0), (0.4, 0.0), R, Ok, E);
      Assert (Ok and then R (1).Std_Dev = 0.0, "camber exact at the seam");
      --  Thickness_Max.
      declare
         Mx  : N.Pair;
         Rm  : N.Unc.Result_List (1 .. 2);
      begin
         N.Thickness_Max (0.12, Open, Mx, Ok, E);
         N.Thickness_Max ((0.12, 0.01), Open, Rm, Ok, E);
         Assert
           (Ok and then Rm (1).Value = Mx (0) and then Rm (2).Value = Mx (1),
            "thickness max bits");
         Assert
           (Rm (1).Std_Dev = 0.0
            and then abs (Rm (2).Gradient (1) - Mx (1) / 0.12) < 1.0E-12
            and then abs (Rm (2).Std_Dev - Mx (1) / 0.12 * 0.01) < 1.0E-9,
            "thickness max deviation");
         N.Thickness_Max ((0.12, 0.1), Closed, Rm, Ok, E);
         Assert
           (Ok and then N.Unc.Image (Rm (2).Note) = "near_limit: t",
            "thickness max near");
         N.Thickness_Max ((1.5, 0.0), Open, Rm, Ok, E);
         Assert
           (not Ok and then E.Name (1 .. E.Name_Length) = "t",
            "thickness max error");
         N.Thickness_Max ((0.12, -1.0), Open, Rm, Ok, E);
         Assert
           (not Ok and then E.Name (1 .. E.Name_Length) = "std_dev",
            "thickness max std_dev");
      end;
   end Check_Naca4_Camber;

   --  Given measured inputs of Naca5 Naca5_Constants and Naca5_Camber, the
   --  values keep the plain bits, the gradient matches a central
   --  difference of the plain call, the correlation changes the deviation,
   --  and the seam and the limits warn.
   procedure Check_Naca5 (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Naca5 (Long_Float);
      H          : constant Long_Float := 1.0E-6;
      Ok         : Boolean;
      E          : Error;
      Pl, Pa, Pb : N.Pair;
      R, R2      : N.Unc.Result_List (1 .. 2);
      Cor2       : constant N.Correlation_Matrix :=
        [[1.0, 1.0], [1.0, 1.0]];
      Cor3       : constant N.Correlation_Matrix :=
        [[1.0, 1.0, 0.0], [1.0, 1.0, 0.0], [0.0, 0.0, 1.0]];
   begin
      N.Naca5_Constants (0.3, 0.15, Pl, Ok, E);
      N.Naca5_Constants ((0.3, 0.01), (0.15, 0.005), R, Ok, E);
      Assert (Ok, "naca5 constants ok");
      for K in 0 .. 1 loop
         Assert (R (K + 1).Value = Pl (K), "constants bits");
      end loop;
      for J in 1 .. 2 loop
         declare
            A : array (1 .. 2) of Long_Float := [0.3, 0.15];
            B : array (1 .. 2) of Long_Float := [0.3, 0.15];
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Naca5_Constants (A (1), A (2), Pa, Ok, E);
            N.Naca5_Constants (B (1), B (2), Pb, Ok, E);
            for K in 0 .. 1 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Pb (K) - Pa (K)) / (2.0 * H))
                  < 1.0E-5,
                  "constants gradient");
            end loop;
         end;
      end loop;
      N.Naca5_Constants ((0.3, 0.01), (0.15, 0.005), Cor2, R2, Ok, E);
      Assert
        (Ok
         and then abs (R2 (2).Std_Dev
           - abs (R (2).Gradient (1) * 0.01 + R (2).Gradient (2) * 0.005))
           < 1.0E-9,
         "constants correlated");
      N.Naca5_Constants ((0.3, 0.0), (0.39, 0.02), R, Ok, E);
      Assert (N.Unc.Image (R (1).Note) = "near_limit: p", "constants near");
      N.Naca5_Constants ((3.0, 0.0), (0.15, 0.0), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "design_cl",
         "constants error");
      --  Camber.
      N.Naca5_Camber (0.3, 0.15, 0.5, Pl, Ok, E);
      N.Naca5_Camber ((0.3, 0.01), (0.15, 0.005), (0.5, 0.01), R, Ok, E);
      Assert (Ok, "naca5 camber ok");
      for K in 0 .. 1 loop
         Assert (R (K + 1).Value = Pl (K), "camber bits");
      end loop;
      for J in 1 .. 3 loop
         declare
            A : array (1 .. 3) of Long_Float := [0.3, 0.15, 0.5];
            B : array (1 .. 3) of Long_Float := [0.3, 0.15, 0.5];
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Naca5_Camber (A (1), A (2), A (3), Pa, Ok, E);
            N.Naca5_Camber (B (1), B (2), B (3), Pb, Ok, E);
            for K in 0 .. 1 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Pb (K) - Pa (K)) / (2.0 * H))
                  < 1.0E-4,
                  "naca5 camber gradient");
            end loop;
         end;
      end loop;
      N.Naca5_Camber
        ((0.3, 0.01), (0.15, 0.005), (0.5, 0.01), Cor3, R2, Ok, E);
      Assert
        (Ok
         and then abs (R2 (1).Std_Dev ** 2 - R (1).Std_Dev ** 2
           - 2.0 * R (1).Gradient (1) * R (1).Gradient (2) * 0.01 * 0.005)
           < 1.0E-12,
         "naca5 camber correlated");
      --  The seam x = m is a corner.
      N.Naca5_Constants (0.3, 0.15, Pl, Ok, E);
      N.Naca5_Camber ((0.3, 0.0), (0.15, 0.0), (Pl (0), 0.001), R, Ok, E);
      Assert
        (Ok and then N.Unc.Image (R (1).Note) = "near_limit: x",
         "naca5 camber seam");
      N.Naca5_Camber ((0.3, 0.0), (0.15, 0.0), (1.2, 0.0), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "x", "naca5 error");
   end Check_Naca5;

   --  Given measured inputs of Naca6_Mean_Line_G_H and Naca6_Mean_Line, the
   --  values keep the plain bits, the gradient matches a central difference
   --  of the plain call, the correlation changes the deviation, and the
   --  seam x = a makes the slope unavailable.
   procedure Check_Naca6 (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Naca6 (Long_Float);
      use type N.Unc.Note_Kind;
      H          : constant Long_Float := 1.0E-6;
      Ok         : Boolean;
      E          : Error;
      Pl, Pa, Pb : N.Pair;
      R, R2      : N.Unc.Result_List (1 .. 2);
      Cor3       : constant N.Correlation_Matrix :=
        [[1.0, 0.0, 1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 1.0]];
   begin
      N.Naca6_Mean_Line_G_H (0.8, Pl, Ok, E);
      N.Naca6_Mean_Line_G_H ((0.8, 0.01), R, Ok, E);
      Assert (Ok, "naca6 g h ok");
      for K in 0 .. 1 loop
         Assert (R (K + 1).Value = Pl (K), "g h bits");
      end loop;
      N.Naca6_Mean_Line_G_H (0.8 - H, Pa, Ok, E);
      N.Naca6_Mean_Line_G_H (0.8 + H, Pb, Ok, E);
      for K in 0 .. 1 loop
         Assert
           (abs (R (K + 1).Gradient (1) - (Pb (K) - Pa (K)) / (2.0 * H))
            < 1.0E-5,
            "g h gradient");
      end loop;
      Assert
        (abs (R (1).Std_Dev - abs (R (1).Gradient (1)) * 0.01) < 1.0E-12,
         "g h deviation");
      N.Naca6_Mean_Line_G_H ((1.5, 0.0), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "a", "g h error");
      N.Naca6_Mean_Line_G_H ((0.99, 0.01), R, Ok, E);
      Assert (N.Unc.Image (R (1).Note) = "near_limit: a", "g h near");
      --  Mean line.
      N.Naca6_Mean_Line (0.8, 0.4, 0.5, Pl, Ok, E);
      N.Naca6_Mean_Line ((0.8, 0.01), (0.4, 0.01), (0.5, 0.01), R, Ok, E);
      Assert (Ok, "naca6 line ok");
      for K in 0 .. 1 loop
         Assert (R (K + 1).Value = Pl (K), "line bits");
      end loop;
      for J in 1 .. 3 loop
         declare
            A : array (1 .. 3) of Long_Float := [0.8, 0.4, 0.5];
            B : array (1 .. 3) of Long_Float := [0.8, 0.4, 0.5];
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Naca6_Mean_Line (A (1), A (2), A (3), Pa, Ok, E);
            N.Naca6_Mean_Line (B (1), B (2), B (3), Pb, Ok, E);
            for K in 0 .. 1 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Pb (K) - Pa (K)) / (2.0 * H))
                  < 1.0E-4,
                  "naca6 line gradient");
            end loop;
         end;
      end loop;
      N.Naca6_Mean_Line
        ((0.8, 0.01), (0.4, 0.01), (0.5, 0.01), Cor3, R2, Ok, E);
      Assert
        (Ok
         and then abs (R2 (1).Std_Dev ** 2 - R (1).Std_Dev ** 2
           - 2.0 * R (1).Gradient (1) * R (1).Gradient (3) * 0.0001)
           < 1.0E-12,
         "naca6 line correlated");
      --  The seam x = a: the slope is unavailable, yc stays.
      N.Naca6_Mean_Line ((0.8, 0.0), (0.4, 0.0), (0.805, 0.01), R, Ok, E);
      Assert
        (Ok
         and then R (2).Note.Kind = N.Unc.Unavailable
         and then R (1).Note.Kind /= N.Unc.Unavailable,
         "naca6 line seam");
      N.Naca6_Mean_Line ((0.8, 0.0), (0.4, 0.0), (1.5, 0.0), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "x", "naca6 error");
   end Check_Naca6;

   --  Given measured inputs of Thin_Naca4 and Thin_Naca4_Fourier, the values
   --  keep the plain bits, the gradient matches a central difference of the
   --  plain call, the correlation changes the deviation, and a limit warns.
   procedure Check_Thin (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Thin_Airfoil (Long_Float);
      H          : constant Long_Float := 1.0E-6;
      Ok         : Boolean;
      E          : Error;
      Pl, Pa, Pb : N.Quad;
      Fl, Fa, Fb : Long_Float;
      R, R2      : N.Unc.Result_List (1 .. 4);
      F, F2      : N.Measured_Result;
      Cor3       : constant N.Correlation_Matrix :=
        [[1.0, 0.0, 1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 1.0]];
      Cor2       : constant N.Correlation_Matrix := [[1.0, 1.0], [1.0, 1.0]];
   begin
      N.Thin_Naca4 (0.04, 0.4, 0.05, Pl, Ok, E);
      N.Thin_Naca4 ((0.04, 0.001), (0.4, 0.01), (0.05, 0.002), R, Ok, E);
      Assert (Ok, "thin ok");
      for K in 0 .. 3 loop
         Assert (R (K + 1).Value = Pl (K), "thin bits");
      end loop;
      for J in 1 .. 3 loop
         declare
            A : array (1 .. 3) of Long_Float := [0.04, 0.4, 0.05];
            B : array (1 .. 3) of Long_Float := [0.04, 0.4, 0.05];
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Thin_Naca4 (A (1), A (2), A (3), Pa, Ok, E);
            N.Thin_Naca4 (B (1), B (2), B (3), Pb, Ok, E);
            for K in 0 .. 3 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Pb (K) - Pa (K)) / (2.0 * H))
                  < 1.0E-4,
                  "thin gradient");
            end loop;
         end;
      end loop;
      N.Thin_Naca4
        ((0.04, 0.001), (0.4, 0.01), (0.05, 0.002), Cor3, R2, Ok, E);
      Assert
        (Ok
         and then abs (R2 (2).Std_Dev ** 2 - R (2).Std_Dev ** 2
           - 2.0 * R (2).Gradient (1) * R (2).Gradient (3) * 0.001 * 0.002)
           < 1.0E-12,
         "thin correlated");
      N.Thin_Naca4 ((0.0, 0.01), (0.4, 0.0), (0.05, 0.0), R, Ok, E);
      Assert
        (Ok and then N.Unc.Image (R (2).Note) = "near_limit: m",
         "thin near limit");
      N.Thin_Naca4 ((0.8, 0.0), (0.4, 0.0), (0.05, 0.0), R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "m", "thin error");
      --  Fourier.
      for Order in 1 .. 3 loop
         N.Thin_Naca4_Fourier (0.04, 0.4, Order, Fl, Ok, E);
         N.Thin_Naca4_Fourier ((0.04, 0.001), (0.4, 0.01), Order, F, Ok, E);
         Assert (Ok and then F.Value = Fl, "fourier bits");
         for J in 1 .. 2 loop
            declare
               A : array (1 .. 2) of Long_Float := [0.04, 0.4];
               B : array (1 .. 2) of Long_Float := [0.04, 0.4];
            begin
               A (J) := A (J) - H;
               B (J) := B (J) + H;
               N.Thin_Naca4_Fourier (A (1), A (2), Order, Fa, Ok, E);
               N.Thin_Naca4_Fourier (B (1), B (2), Order, Fb, Ok, E);
               Assert
                 (abs (F.Gradient (J) - (Fb - Fa) / (2.0 * H)) < 1.0E-4,
                  "fourier gradient");
            end;
         end loop;
      end loop;
      N.Thin_Naca4_Fourier ((0.04, 0.001), (0.4, 0.01), 2, F, Ok, E);
      N.Thin_Naca4_Fourier ((0.04, 0.001), (0.4, 0.01), 2, Cor2, F2, Ok, E);
      Assert
        (Ok
         and then abs (F2.Std_Dev
           - abs (F.Gradient (1) * 0.001 + F.Gradient (2) * 0.01))
           < 1.0E-12,
         "fourier correlated");
      N.Thin_Naca4_Fourier ((0.04, 0.001), (0.4, 0.01), 0, F, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "n",
         "fourier error");
   end Check_Thin;

   --  Given measured inputs of Naca5_Surface, the values keep the plain
   --  bits, the gradient matches a central difference of the plain call, the
   --  correlation changes the deviation, and the seam x = m warns or is
   --  unavailable.
   procedure Check_Naca5_Surface (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Naca5 (Long_Float);
      use type N.Unc.Note_Kind;
      H          : constant Long_Float := 1.0E-6;
      Ok         : Boolean;
      E          : Error;
      Pl, Pa, Pb : N.Quad;
      Cn         : N.Pair;
      R, R2      : N.Unc.Result_List (1 .. 4);
      type Vec is array (1 .. 4) of Long_Float;
      Base       : constant Vec := [0.3, 0.15, 0.12, 0.5];
      Cor4       : constant N.Correlation_Matrix :=
        [[1.0, 0.0, 0.0, 0.0],
         [0.0, 1.0, 0.0, 1.0],
         [0.0, 0.0, 1.0, 0.0],
         [0.0, 1.0, 0.0, 1.0]];
   begin
      N.Naca5_Surface (0.3, 0.15, 0.12, 0.5, Open, Pl, Ok, E);
      Assert (Ok, "naca5 surface plain");
      N.Naca5_Surface
        ((0.3, 0.01), (0.15, 0.005), (0.12, 0.002), (0.5, 0.01), Open, R,
         Ok, E);
      Assert (Ok, "naca5 surface ok");
      for K in 0 .. 3 loop
         Assert (R (K + 1).Value = Pl (K), "surface bits");
      end loop;
      for J in 1 .. 4 loop
         declare
            A : Vec := Base;
            B : Vec := Base;
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Naca5_Surface (A (1), A (2), A (3), A (4), Open, Pa, Ok, E);
            N.Naca5_Surface (B (1), B (2), B (3), B (4), Open, Pb, Ok, E);
            for K in 0 .. 3 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Pb (K) - Pa (K)) / (2.0 * H))
                  < 1.0E-4,
                  "naca5 surface gradient");
            end loop;
         end;
      end loop;
      N.Naca5_Surface
        ((0.3, 0.01), (0.15, 0.005), (0.12, 0.002), (0.5, 0.01), Open, Cor4,
         R2, Ok, E);
      Assert
        (Ok
         and then abs (R2 (2).Std_Dev ** 2 - R (2).Std_Dev ** 2
           - 2.0 * R (2).Gradient (2) * R (2).Gradient (4) * 0.005 * 0.01)
           < 1.0E-12,
         "naca5 surface correlated");
      N.Naca5_Constants (0.3, 0.15, Cn, Ok, E);
      N.Naca5_Surface
        ((0.3, 0.0), (0.15, 0.0), (0.12, 0.0), (Cn (0) + 0.001, 0.01), Open,
         R, Ok, E);
      Assert
        (Ok
         and then (for some K in R'Range =>
                     R (K).Note.Kind /= N.Unc.None),
         "naca5 surface seam");
      N.Naca5_Surface
        ((0.3, 0.0), (0.15, 0.0), (1.5, 0.0), (0.5, 0.0), Open, R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "t",
         "naca5 surface error");
   end Check_Naca5_Surface;

   --  Given measured inputs of Naca5_Reflex_Camber and Naca5_Reflex_Surface,
   --  the values keep the plain bits, the gradient matches a central
   --  difference of the plain call, the correlation changes the deviation,
   --  and the seam x = m warns or is unavailable.
   procedure Check_Reflex (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N is new Ricemath_Aero_Basic.Naca5_Reflexed (Long_Float);
      use type N.Unc.Note_Kind;
      H          : constant Long_Float := 1.0E-6;
      Ok         : Boolean;
      E          : Error;
      Pl, Pa, Pb : N.Pair;
      Ql, Qa, Qb : N.Quad;
      C          : N.Triple;
      R2         : N.Unc.Result_List (1 .. 2);
      R, R4      : N.Unc.Result_List (1 .. 4);
      type Vec is array (1 .. 3) of Long_Float;
      Base       : constant Vec := [0.3, 0.12, 0.5];
      Cor2       : constant N.Correlation_Matrix := [[1.0, 1.0], [1.0, 1.0]];
      Cor3       : constant N.Correlation_Matrix :=
        [[1.0, 0.0, 1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 1.0]];
   begin
      N.Naca5_Reflex_Camber (231, 0.3, 0.5, Pl, Ok, E);
      N.Naca5_Reflex_Camber (231, (0.3, 0.01), (0.5, 0.01), R2, Ok, E);
      Assert (Ok, "reflex camber ok");
      for K in 0 .. 1 loop
         Assert (R2 (K + 1).Value = Pl (K), "reflex camber bits");
      end loop;
      N.Naca5_Reflex_Camber (231, 0.3 - H, 0.5, Pa, Ok, E);
      N.Naca5_Reflex_Camber (231, 0.3 + H, 0.5, Pb, Ok, E);
      for K in 0 .. 1 loop
         Assert
           (abs (R2 (K + 1).Gradient (1) - (Pb (K) - Pa (K)) / (2.0 * H))
            < 1.0E-5,
            "reflex camber gradient cl");
      end loop;
      N.Naca5_Reflex_Camber (231, 0.3, 0.5 - H, Pa, Ok, E);
      N.Naca5_Reflex_Camber (231, 0.3, 0.5 + H, Pb, Ok, E);
      for K in 0 .. 1 loop
         Assert
           (abs (R2 (K + 1).Gradient (2) - (Pb (K) - Pa (K)) / (2.0 * H))
            < 1.0E-5,
            "reflex camber gradient x");
      end loop;
      declare
        R3 : N.Unc.Result_List (1 .. 2);
      begin
         N.Naca5_Reflex_Camber (231, (0.3, 0.01), (0.5, 0.01), Cor2, R3, Ok, E);
         Assert
           (Ok
            and then abs (R3 (1).Std_Dev
              - abs (R2 (1).Gradient (1) * 0.01 + R2 (1).Gradient (2) * 0.01))
              < 1.0E-12,
            "reflex camber correlated");
      end;
      N.Naca5_Reflex_Constants (231, C, Ok, E);
      N.Naca5_Reflex_Camber (231, (0.3, 0.0), (C (0) + 0.001, 0.01), R2, Ok, E);
      Assert
        (Ok
         and then (R2 (1).Note.Kind /= N.Unc.None
                   or else R2 (2).Note.Kind /= N.Unc.None),
         "reflex camber seam");
      N.Naca5_Reflex_Camber (999, (0.3, 0.0), (0.5, 0.0), R2, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "designation",
         "reflex camber error");
      --  Surface.
      N.Naca5_Reflex_Surface (231, 0.3, 0.12, 0.5, Open, Ql, Ok, E);
      N.Naca5_Reflex_Surface
        (231, (0.3, 0.01), (0.12, 0.002), (0.5, 0.01), Open, R, Ok, E);
      Assert (Ok, "reflex surface ok");
      for K in 0 .. 3 loop
         Assert (R (K + 1).Value = Ql (K), "reflex surface bits");
      end loop;
      for J in 1 .. 3 loop
         declare
            A : Vec := Base;
            B : Vec := Base;
         begin
            A (J) := A (J) - H;
            B (J) := B (J) + H;
            N.Naca5_Reflex_Surface (231, A (1), A (2), A (3), Open, Qa, Ok, E);
            N.Naca5_Reflex_Surface (231, B (1), B (2), B (3), Open, Qb, Ok, E);
            for K in 0 .. 3 loop
               Assert
                 (abs (R (K + 1).Gradient (J) - (Qb (K) - Qa (K)) / (2.0 * H))
                  < 1.0E-4,
                  "reflex surface gradient");
            end loop;
         end;
      end loop;
      N.Naca5_Reflex_Surface
        (231, (0.3, 0.01), (0.12, 0.002), (0.5, 0.01), Open, Cor3, R4, Ok, E);
      Assert
        (Ok
         and then abs (R4 (2).Std_Dev ** 2 - R (2).Std_Dev ** 2
           - 2.0 * R (2).Gradient (1) * R (2).Gradient (3) * 0.0001)
           < 1.0E-12,
         "reflex surface correlated");
      N.Naca5_Reflex_Surface
        (231, (0.3, 0.0), (0.12, 0.0), (C (0) + 0.001, 0.01), Open, R, Ok, E);
      Assert
        (Ok and then (for some K in R'Range => R (K).Note.Kind /= N.Unc.None),
         "reflex surface seam");
      N.Naca5_Reflex_Surface
        (231, (0.3, 0.0), (1.5, 0.0), (0.5, 0.0), Open, R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "t",
         "reflex surface error");
   end Check_Reflex;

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
      Register_Routine
        (T, Check_Naca4_Camber'Access, "measured naca4 camber and max");
      Register_Routine (T, Check_Naca5'Access, "measured naca5");
      Register_Routine (T, Check_Naca6'Access, "measured naca6");
      Register_Routine (T, Check_Reflex'Access, "measured naca5 reflexed");
      Register_Routine
        (T, Check_Naca5_Surface'Access, "measured naca5 surface");
      Register_Routine (T, Check_Thin'Access, "measured thin airfoil");
      Register_Routine (T, Check_Joukowski'Access, "measured joukowski f64");
      Register_Routine
        (T, Check_Joukowski_Float'Access, "measured joukowski f32");
   end Register_Tests;
end Uncertain_Tests;
