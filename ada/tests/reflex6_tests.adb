with AUnit.Assertions;    use AUnit.Assertions;
with Ada.Text_IO;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Naca5_Reflexed;
with Ricemath_Aero_Basic.Naca6;

package body Reflex6_Tests is
   --  Split Line at Sep into at most 8 fields; N gets the count.
   type Str_Ref is access constant String;
   type Fields is array (1 .. 8) of Str_Ref;

   procedure Split
     (Line : String; Sep : Character; F : out Fields; N : out Natural)
   is
      Start : Positive := Line'First;
   begin
      F := [others => null];
      N := 0;
      for I in Line'First .. Line'Last + 1 loop
         if I > Line'Last or else Line (I) = Sep then
            N := N + 1;
            F (N) := new String'(Line (Start .. I - 1));
            Start := I + 1;
         end if;
      end loop;
   end Split;

   --  The replay of a tests/data file: Real is the type under test.
   generic
      type Real is digits <>;
      File : String;
      with
        procedure Call
          (Func : String;
           A    : Fields;
           N    : Natural;
           Idx  : Natural;
           Got  : out Long_Float;
           Ok   : out Boolean);
   function Replay return Natural;

   function Replay return Natural is
      Input : Ada.Text_IO.File_Type;
      Rows  : Natural := 0;
   begin
      Ada.Text_IO.Open (Input, Ada.Text_IO.In_File, "tests/data/" & File);
      while not Ada.Text_IO.End_Of_File (Input) loop
         declare
            Line : constant String := Ada.Text_IO.Get_Line (Input);
            F, A : Fields;
            N, M : Natural;
            Got  : Long_Float;
            Ok   : Boolean;
         begin
            if Line'Length > 0
              and then Line (Line'First) /= '#'
              and then Line (Line'First .. Line'First + 7) /= "function"
            then
               Split (Line, ASCII.HT, F, N);
               Split (F (3).all, ',', A, M);
               declare
                  Idx : constant Natural := Natural'Value (F (4).all);
                  O   : constant Long_Float := Long_Float'Value (F (5).all);
                  K   : constant Long_Float := Long_Float'Value (F (6).all);
                  Eps : constant Long_Float := Long_Float (Real'Epsilon);
               begin
                  Call (F (1).all, A, M, Idx, Got, Ok);
                  Assert (Ok, "error on row: " & Line);
                  Assert
                    (abs (Got - O) <= K * Eps * Long_Float'Max (0.01, abs O),
                     "outside the bound: " & Line);
                  Rows := Rows + 1;
               end;
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (Input);
      return Rows;
   end Replay;

   generic
      type Real is digits <>;
   procedure Reference_Rows (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Reference_Rows (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package R5 is new Ricemath_Aero_Basic.Naca5_Reflexed (Real);
      package N6 is new Ricemath_Aero_Basic.Naca6 (Real);

      procedure Call5
        (Func : String;
         A    : Fields;
         N    : Natural;
         Idx  : Natural;
         Got  : out Long_Float;
         Ok   : out Boolean)
      is
         pragma Unreferenced (N);
         E : Error;
         D : constant Integer := Integer (Long_Float'Value (A (1).all));
         C : R5.Pair;
         K : R5.Triple;
      begin
         Got := 0.0;
         if Func = "naca5_reflex_constants" then
            R5.Naca5_Reflex_Constants (D, K, Ok, E);
            Got := Long_Float (K (Idx));
         else
            R5.Naca5_Reflex_Camber
              (D, Real'Value (A (2).all), Real'Value (A (3).all), C, Ok, E);
            Got := Long_Float (C (Idx));
         end if;
      end Call5;

      procedure Call6
        (Func : String;
         A    : Fields;
         N    : Natural;
         Idx  : Natural;
         Got  : out Long_Float;
         Ok   : out Boolean)
      is
         pragma Unreferenced (N);
         E : Error;
         C : N6.Pair;
      begin
         if Func = "naca6_mean_line_g_h" then
            N6.Naca6_Mean_Line_G_H (Real'Value (A (1).all), C, Ok, E);
         else
            N6.Naca6_Mean_Line
              (Real'Value (A (1).all),
               Real'Value (A (2).all),
               Real'Value (A (3).all),
               C,
               Ok,
               E);
         end if;
         Got := Long_Float (C (Idx));
      end Call6;

      function Rows5 is new Replay (Real, "naca5_reflexed.tsv", Call5);
      function Rows6 is new Replay (Real, "naca6.tsv", Call6);
   begin
      Assert (Rows5 = 252, "naca5_reflexed rows");
      Assert (Rows6 = 152, "naca6 rows");
   end Reference_Rows;

   procedure Rows_Float is new Reference_Rows (Float);
   procedure Rows_Long is new Reference_Rows (Long_Float);

   procedure Invalid_Inputs (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package R5 is new Ricemath_Aero_Basic.Naca5_Reflexed (Long_Float);
      package N6 is new Ricemath_Aero_Basic.Naca6 (Long_Float);
      K  : R5.Triple;
      P  : R5.Pair;
      Q  : R5.Quad;
      G  : N6.Pair;
      Ok : Boolean;
      E  : Error;
      function Is_Invalid (E : Error; Name : String) return Boolean
      is (E.Kind = Invalid_Input and then E.Name (1 .. E.Name_Length) = Name);
   begin
      R5.Naca5_Reflex_Constants (222, K, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "designation"), "designation");
      R5.Naca5_Reflex_Camber (221, 0.0, 0.5, P, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "design_cl"), "design_cl");
      R5.Naca5_Reflex_Camber (221, 0.3, 1.5, P, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "x"), "x");
      R5.Naca5_Reflex_Surface (221, 0.3, 0.0, 0.5, Open, Q, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "t"), "t");
      N6.Naca6_Mean_Line_G_H (1.0, G, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "a"), "a");
      N6.Naca6_Mean_Line (0.8, 0.4, 0.0, G, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "x"), "6 x");
      N6.Naca6_Mean_Line (0.8, 2.5, 0.5, G, Ok, E);
      Assert (not Ok and then Is_Invalid (E, "design_cl"), "6 design_cl");
   end Invalid_Inputs;

   overriding
   function Name (T : Reflex6_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Reflexed 5-digit and 6-series mean lines");
   end Name;

   overriding
   procedure Register_Tests (T : in out Reflex6_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Rows_Float'Access, "reference rows, Float");
      Register_Routine (T, Rows_Long'Access, "reference rows, Long_Float");
      Register_Routine (T, Invalid_Inputs'Access, "invalid inputs");
   end Register_Tests;
end Reflex6_Tests;
