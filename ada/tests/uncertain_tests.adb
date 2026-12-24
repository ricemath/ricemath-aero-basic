with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Fixed;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Thwaites;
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
   end Register_Tests;
end Uncertain_Tests;
