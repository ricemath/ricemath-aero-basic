with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases.Registration;
with Ada.Exceptions;
with Ada.Numerics;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Float_Ops;

package body Ops_Tests is
   --  The row counts that the headers state; the Go reader reads the same files.
   procedure Row_Counts (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin
      for Is_32 in Boolean loop
         declare
            Path : constant String := "tests/fixtures/" & File_Name (Is_32);
            N    : constant Integer := Header_Rows (Path);
         begin
            Assert (N > 0, Path & ": header has a row count");
            Assert (Integer (Read (Path).Rows.Length) = N, Path & ": reader rows");
            Assert (Integer (Read_Cases (Is_32).Length) = N, Path & ": cases");
         end;
      end loop;
   end Row_Counts;

   procedure Bad_Row (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Path : constant String := "target/ada/bad_fixture.tsv";
      File : Ada.Text_IO.File_Type;
      Seen : Boolean := False;
   begin
      Ada.Text_IO.Create (File, Ada.Text_IO.Out_File, Path);
      Ada.Text_IO.Put_Line (File, "# comment");
      Ada.Text_IO.Put_Line (File, "a" & ASCII.HT & "b");
      Ada.Text_IO.Put_Line (File, "1" & ASCII.HT & "2");
      Ada.Text_IO.Put_Line (File, "3");
      Ada.Text_IO.Close (File);
      begin
         declare
            Ignore : constant Table := Read (Path);
         begin
            Assert (Ignore.Rows.Is_Empty, "no table for a bad row");
         end;
      exception
         when E : Fixture_Error =>
            Seen := Ada.Strings.Fixed.Index
              (Ada.Exceptions.Exception_Message (E), "line 4") > 0;
      end;
      Assert (Seen, "the error names line 4");
   end Bad_Row;

   procedure Numbers (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      V  : Long_Float;
      Ok : Boolean;
   begin
      Parse_Float ("-", V, Ok);
      Assert (not Ok, "dash is empty");
      Parse_Float ("nan", V, Ok);
      Assert (Ok and then V /= V, "nan");
      Parse_Float ("inf", V, Ok);
      Assert (V > Long_Float'Last, "inf");
      Parse_Float ("-inf", V, Ok);
      Assert (V < -Long_Float'Last, "-inf");
      Parse_Float ("1e-05", V, Ok);
      Assert (V = 1.0E-5, "exponent");
      Assert (Integer (Floats ("1.5,2,-").Length) = 3, "list");
      Assert (Floats ("-").Is_Empty and then Floats ("").Is_Empty, "no list");
   end Numbers;

   --  The replay accepts the oracle value and rejects a wrong one.
   function Oracle (C : Case) return Result is (Value => C.O, others => <>);
   function Wrong (C : Case) return Result is (Value => C.O + 1.0, others => <>);

   procedure Replay_Rules (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Cases : constant Case_Vectors.Vector := Read_Cases (False);
      Good  : constant Report :=
        Replay (Cases, "naca4_thickness", False, Oracle'Access);
      Bad   : constant Report :=
        Replay (Cases, "naca4_thickness", False, Wrong'Access);
   begin
      Assert (Good.Rows > 0 and then Good.Failures = Good.Error_Rows,
              "oracle values pass; only error rows fail");
      Assert (Bad.Failures > Good.Failures, "wrong values fail");
   end Replay_Rules;

   --  Float helpers against identities, within 16 eps.
   generic
      type Real is digits <>;
   procedure Check_Ops;

   procedure Check_Ops is
      package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
      use Ops;
      Tol : constant Real := 16.0 * Epsilon;
      Pi  : constant Real := Real (Ada.Numerics.Pi);
      Nan : constant Real := Ln (-1.0);
      Ok  : Boolean;
      E   : Error;
      function Near (A, B : Real) return Boolean is (abs (A - B) <= Tol * (abs B + 1.0));
   begin
      Assert (Epsilon = Real'Epsilon, "epsilon");
      Assert (To_F64 (From_F64 (0.5)) = 0.5, "conversion");
      Assert (Near (Hypot (3.0, 4.0), 5.0) and Near (Hypot (-6.0, 8.0), 10.0), "hypot");
      Assert (Near (Sin (0.5) * Sin (0.5) + Cos (0.5) * Cos (0.5), 1.0), "sin cos");
      Assert (Near (Tan (0.5), Sin (0.5) / Cos (0.5)), "tan");
      Assert (Near (4.0 * Atan2 (1.0, 1.0), Pi), "atan2");
      Assert (Near (Atan2 (1.0, -1.0), 0.75 * Pi) and Atan2 (0.0, 0.0) = 0.0, "atan2 edge");
      Assert (Near (Ln (4.0), 2.0 * Ln (2.0)) and Ln (1.0) = 0.0, "ln");
      Assert (Is_NaN (Nan) and not Is_Finite (Nan), "nan");
      Assert (not Is_Finite (Ln (0.0)) and not Is_NaN (Ln (0.0)), "ln 0");
      Assert (Is_NaN (Sin (Ln (0.0))), "sin of inf");
      Assert (Fmin (1.0, 2.0) = 1.0 and Fmax (1.0, 2.0) = 2.0, "min max");
      Check_Positive ("t", 0.0, Ok, E);
      Assert (not Ok and then Message (E) = "invalid input t: must be finite and greater than 0", "positive");
      Check_Finite ("t", Nan, Ok, E);
      Assert (not Ok and then Message (E) = "invalid input t: must be finite", "finite");
      Check_In ("t", 2.0, 0.0, 1.0, Ok, E);
      Assert (not Ok and then Message (E) = "invalid input t: is outside its stated range", "in");
      Check_In ("t", 1.0, 0.0, 1.0, Ok, E);
      Assert (Ok, "in range");
   end Check_Ops;

   procedure Ops_Float (T : in out AUnit.Test_Cases.Test_Case'Class) is
      procedure Run is new Check_Ops (Float);
      pragma Unreferenced (T);
   begin
      Run;
   end Ops_Float;

   procedure Ops_Long (T : in out AUnit.Test_Cases.Test_Case'Class) is
      procedure Run is new Check_Ops (Long_Float);
      pragma Unreferenced (T);
   begin
      Run;
   end Ops_Long;

   overriding function Name (T : Reader_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Fixture reader and replay");
   end Name;

   overriding function Name (T : Helper_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Float helpers");
   end Name;

   overriding procedure Register_Tests (T : in out Reader_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Row_Counts'Access, "row counts equal the headers");
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Bad_Row'Access, "a bad row names its line");
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Numbers'Access, "number fields");
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Replay_Rules'Access, "replay rules");
   end Register_Tests;

   overriding procedure Register_Tests (T : in out Helper_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Ops_Float'Access, "helpers for Float");
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Ops_Long'Access, "helpers for Long_Float");
   end Register_Tests;
end Ops_Tests;
