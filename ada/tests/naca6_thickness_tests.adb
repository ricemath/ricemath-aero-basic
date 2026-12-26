with AUnit.Assertions; use AUnit.Assertions;
with Ada.Text_IO;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Naca6_Thickness;

package body Naca6_Thickness_Tests is
   --  The bound of the reference file is k * 1e-5 chord (column k).
   generic
      type Real is digits <>;
   procedure Reference_Rows (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Reference_Rows (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N6T is new Ricemath_Aero_Basic.Naca6_Thickness (Real);
      Input : Ada.Text_IO.File_Type;
      Rows  : Natural := 0;

      --  The text between the positions From and To of Line.
      function Field (Line : String; N : Positive; Sep : Character)
        return String
      is
         Start : Positive := Line'First;
         Count : Positive := 1;
      begin
         for I in Line'Range loop
            if Line (I) = Sep then
               if Count = N then
                  return Line (Start .. I - 1);
               end if;
               Count := Count + 1;
               Start := I + 1;
            end if;
         end loop;
         return Line (Start .. Line'Last);
      end Field;
   begin
      Ada.Text_IO.Open
        (Input, Ada.Text_IO.In_File, "tests/data/naca6_thickness.tsv");
      while not Ada.Text_IO.End_Of_File (Input) loop
         declare
            Line : constant String := Ada.Text_IO.Get_Line (Input);
         begin
            if Line'Length > 0
              and then Line (Line'First) /= '#'
              and then Line (Line'First .. Line'First + 7) /= "function"
            then
               declare
                  Args : constant String := Field (Line, 3, ASCII.HT);
                  Fam  : constant String := Field (Args, 1, ',');
                  Th   : constant Long_Float :=
                    Long_Float'Value (Field (Args, 2, ','));
                  Xc   : constant Long_Float :=
                    Long_Float'Value (Field (Args, 3, ','));
                  O    : constant Long_Float :=
                    Long_Float'Value (Field (Line, 5, ASCII.HT));
                  K    : constant Long_Float :=
                    Long_Float'Value (Field (Line, 6, ASCII.HT));
                  F    : constant N6T.Family :=
                    (if Fam = "63"
                     then N6T.S63
                     elsif Fam = "64"
                     then N6T.S64
                     elsif Fam = "65"
                     then N6T.S65
                     else N6T.S66);
                  R    : N6T.Pair;
                  Ok   : Boolean;
                  E    : Error;
               begin
                  N6T.Naca6_Thickness
                    (F, Real (Th / 100.0), Real (Xc / 100.0), R, Ok, E);
                  Assert (Ok, "error on row: " & Line);
                  Assert
                    (abs (Long_Float (R (0)) - O) <= K * 1.0E-5,
                     "outside the bound: " & Line);
                  Rows := Rows + 1;
               end;
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (Input);
      Assert (Rows = 650, "naca6_thickness rows");
   end Reference_Rows;

   procedure Rows_Float is new Reference_Rows (Float);
   procedure Rows_Long is new Reference_Rows (Long_Float);

   procedure Other_Functions (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N6T is new Ricemath_Aero_Basic.Naca6_Thickness (Long_Float);
      Xm : Long_Float;
      Rd : Long_Float;
      Q  : N6T.Quad;
      P  : N6T.Pair;
      Ok : Boolean;
      E  : Error;
   begin
      N6T.Naca6_Thickness (N6T.S64, 0.12, 0.4, P, Ok, E);
      Assert (Ok and then abs (P (0) - 0.0598) < 1.0E-3, "docs example");
      for F in N6T.Family loop
         N6T.Naca6_Thickness_Max (F, Xm, Ok, E);
         Assert (Ok and then Xm > 0.3 and then Xm < 0.5, "max place");
         N6T.Naca6_Leading_Edge_Radius (F, 0.12, Rd, Ok, E);
         Assert (Ok and then Rd > 0.001 and then Rd < 0.02, "radius");
         N6T.Naca6_Surface (F, 0.12, 1.0, 0.4, 0.3, Q, Ok, E);
         Assert
           (Ok and then Q (1) > Q (3) and then Q (0) < Q (2), "surface");
      end loop;
   end Other_Functions;

   procedure Invalid_Inputs (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package N6T is new Ricemath_Aero_Basic.Naca6_Thickness (Long_Float);
      P  : N6T.Pair;
      Q  : N6T.Quad;
      Rd : Long_Float;
      Ok : Boolean;
      E  : Error;
      function Is_Invalid (E : Error; Name : String) return Boolean
      is (E.Kind = Invalid_Input and then E.Name (1 .. E.Name_Length) = Name);
   begin
      N6T.Naca6_Thickness (N6T.S64, 0.3, 0.5, P, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "t"), "t");
      N6T.Naca6_Thickness (N6T.S64, 0.12, 1.5, P, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "x"), "x");
      N6T.Naca6_Leading_Edge_Radius (N6T.S63, 0.01, Rd, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "t"), "radius t");
      N6T.Naca6_Surface (N6T.S63, 0.12, 1.5, 0.4, 0.3, Q, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "a"), "surface a");
   end Invalid_Inputs;

   overriding
   function Name (T : Naca6_Thickness_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("NACA 6-series thickness forms");
   end Name;

   overriding
   procedure Register_Tests (T : in out Naca6_Thickness_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Rows_Float'Access, "reference rows, Float");
      Register_Routine (T, Rows_Long'Access, "reference rows, Long_Float");
      Register_Routine (T, Other_Functions'Access, "other functions");
      Register_Routine (T, Invalid_Inputs'Access, "invalid inputs");
   end Register_Tests;
end Naca6_Thickness_Tests;
