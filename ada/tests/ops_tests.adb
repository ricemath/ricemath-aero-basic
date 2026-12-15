with AUnit.Assertions; use AUnit.Assertions;
with Ada.Exceptions;
with Ada.Numerics;
with Ada.Strings.Fixed;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Text_IO;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Float_Ops;

package body Ops_Tests is
   --  The row count that the header of each file states; the Go reader reads
   --  the same count.
   Header_Rows : constant := 1448;

   procedure Row_Counts (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin
      for Name of ["cases.tsv", "cases_f32.tsv"] loop
         declare
            Rows : constant Table := Read ("tests/fixtures/" & Name);
            C    : constant Row := To_Row (Rows, Rows.Rows.Last_Index);
         begin
            Assert (Integer (Rows.Rows.Length) = Header_Rows, "row count");
            Assert
              (C.Error /= "-" or else Check (C, C.O, "", 1.0) = "",
               "a row replays its own value");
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
      Ada.Text_IO.Put_Line (File, "3");
      Ada.Text_IO.Close (File);
      begin
         Assert (Read (Path).Rows.Is_Empty, "no table for a bad row");
      exception
         when E : Fixture_Error =>
            Seen :=
              Ada.Strings.Fixed.Index
                (Ada.Exceptions.Exception_Message (E), "line 3")
              > 0;
      end;
      Assert (Seen, "the error names line 3");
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
      Parse_Float ("-inf", V, Ok);
      Assert (V < -Long_Float'Last, "-inf");
      Assert (Integer (Floats ("1.5,2,-").Length) = 3, "list");
      Assert (Floats ("-").Is_Empty, "no list");
   end Numbers;

   --  Float helpers against identities, within 16 eps.
   generic
      type Real is digits <>;
   procedure Check_Ops;

   procedure Check_Ops is
      package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
      use Ops;
      Tol : constant Real := 16.0 * Real'Epsilon;
      Pi  : constant Real := Real (Ada.Numerics.Pi);
      Nan : constant Real := Ln (-1.0);
      Ok  : Boolean;
      E   : Error;
      function Near (A, B : Real) return Boolean
      is (abs (A - B) <= Tol * (abs B + 1.0));
   begin
      Assert (Near (Hypot (-6.0, 8.0), 10.0), "hypot");
      Assert (Near (Sin (0.5)**2 + Cos (0.5)**2, 1.0), "sin cos");
      Assert (Near (Tan (0.5), Sin (0.5) / Cos (0.5)), "tan");
      Assert (Near (Atan2 (1.0, -1.0), 0.75 * Pi), "atan2");
      Assert (Near (Ln (4.0), 2.0 * Ln (2.0)), "ln");
      Assert (Is_NaN (Nan) and not Is_Finite (Nan), "nan");
      Assert (not Is_Finite (Ln (0.0)) and Is_NaN (Sin (Ln (0.0))), "ln 0");
      Assert (Fmin (1.0, 2.0) = 1.0 and Fmax (1.0, 2.0) = 2.0, "min max");
      Check_Positive ("t", 0.0, Ok, E);
      Assert
        (not Ok
         and then Message (E)
                  = "invalid input t: must be finite and greater than 0",
         "positive");
      Check_In ("t", 2.0, 0.0, 1.0, Ok, E);
      Assert
        (not Ok
         and then Message (E) = "invalid input t: is outside its stated range",
         "in");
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

   overriding
   function Name (T : Reader_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Fixture reader and replay");
   end Name;

   overriding
   function Name (T : Helper_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Float helpers");
   end Name;

   overriding
   procedure Register_Tests (T : in out Reader_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Row_Counts'Access, "fixture rows");
      Register_Routine (T, Bad_Row'Access, "a bad row names its line");
      Register_Routine (T, Numbers'Access, "number fields");
   end Register_Tests;

   overriding
   procedure Register_Tests (T : in out Helper_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Ops_Float'Access, "helpers for Float");
      Register_Routine (T, Ops_Long'Access, "helpers for Long_Float");
   end Register_Tests;
end Ops_Tests;
