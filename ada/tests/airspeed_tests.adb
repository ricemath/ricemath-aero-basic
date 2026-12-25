with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Fixed;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Text_IO;
with Fixture_Reader;
with Interfaces.C;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Airspeed;
with Ricemath_Aero_Basic.Solve;
with Ricemath_Aero_Basic.Viscosity;

package body Airspeed_Tests is
   --  The reference file of the Rust tests, read in place. Columns:
   --  function, case, arguments (comma list), value.
   Path : constant String := "tests/fixtures/airspeed.tsv";

   function Field (S : String; N : Natural) return String is
      First : Positive := S'First;
      Last  : Natural;
   begin
      for K in 0 .. N loop
         Last := Ada.Strings.Fixed.Index (S, "" & ASCII.HT, First);
         if K = N then
            return S (First .. (if Last = 0 then S'Last else Last - 1));
         end if;
         First := Last + 1;
      end loop;
      raise Program_Error;
   end Field;

   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Airspeed (Real);
      package V is new Ricemath_Aero_Basic.Viscosity (Real);
      --  The Rust test bound is 1e-12 relative for f64; a result of Float is
      --  rounded once, so its bound is four units of the last place.
      Rel  : constant Long_Float :=
        (if Real'Digits < 7 then 4.0 * Long_Float (Real'Epsilon) else 1.0E-12);
      File : Ada.Text_IO.File_Type;
      Hits : Natural := 0;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Path);
      while not Ada.Text_IO.End_Of_File (File) loop
         declare
            S    : constant String := Ada.Text_IO.Get_Line (File);
            Skip : constant Boolean :=
              S'Length = 0 or else S (S'First) = '#'
              or else Field (S, 0) = "function";
         begin
            if not Skip then
               declare
                  Func : constant String := Field (S, 0);
                  Raw  : constant Fixture_Reader.Float_Vectors.Vector :=
                    Fixture_Reader.Floats (Field (S, 2));
                  Want : Long_Float;
                  Pres : Boolean;
                  function Arg (K : Natural) return Real
                  is (Real (Raw.Element (K)));
                  R    : Real := 0.0;
                  Ok   : Boolean := False;
                  E    : Error;
                  Done : Boolean := True;
               begin
                  Fixture_Reader.Parse_Float (Field (S, 3), Want, Pres);
                  if Func = "impact_pressure" then
                     A.Impact_Pressure (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "mach_from_impact_pressure" then
                     A.Mach_From_Impact_Pressure (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "cas_from_mach" then
                     A.Cas_From_Mach (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "mach_from_cas" then
                     A.Mach_From_Cas (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "tas_from_mach" then
                     A.Tas_From_Mach (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "mach_from_tas" then
                     A.Mach_From_Tas (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "cas_from_tas" then
                     A.Cas_From_Tas (Arg (0), Arg (1), Arg (2), R, Ok, E);
                  elsif Func = "tas_from_cas" then
                     A.Tas_From_Cas (Arg (0), Arg (1), Arg (2), R, Ok, E);
                  elsif Func = "eas_from_mach" then
                     A.Eas_From_Mach (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "eas_from_tas" then
                     A.Eas_From_Tas (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "tas_from_eas" then
                     A.Tas_From_Eas (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "eas_from_cas" then
                     A.Eas_From_Cas (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "dynamic_pressure" then
                     A.Dynamic_Pressure (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "dynamic_pressure_from_tas" then
                     A.Dynamic_Pressure_From_Tas (Arg (0), Arg (1), R, Ok, E);
                  elsif Func = "compressibility_ratio" then
                     A.Compressibility_Ratio (Arg (0), R, Ok, E);
                  elsif Func = "total_temperature" then
                     A.Total_Temperature (Arg (0), Arg (1), Arg (2), R, Ok, E);
                  elsif Func = "static_temperature" then
                     A.Static_Temperature (Arg (0), Arg (1), Arg (2), R, Ok, E);
                  elsif Func = "sutherland_viscosity" then
                     V.Sutherland_Viscosity
                       (Arg (0), Arg (1), Arg (2), Arg (3), R, Ok, E);
                  elsif Func = "reynolds_per_length" then
                     V.Reynolds_Per_Length
                       (Arg (0), Arg (1), Arg (2), Arg (3), R, Ok, E);
                  else
                     Done := False;
                  end if;
                  if Done then
                     Hits := Hits + 1;
                     --  A row whose value is outside the range of Float is
                     --  not tested in Float.
                     if abs Want <= Long_Float (Real'Last) / 4.0
                       and then (Want = 0.0
                                 or else abs Want >= 4.0 * Long_Float (Real'Model_Small))
                     then
                        Assert (Ok, Func & ": error on a valid row");
                        Assert
                          (abs (Long_Float (R) - Want) <= Rel * abs Want + 1.0E-300,
                           Func & ": " & Long_Float'Image (Long_Float (R)) & " /= " & Long_Float'Image (Want));
                     end if;
                  end if;
               end;
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (File);
      Assert (Hits > 1300, "rows replayed");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Invalid inputs and the round trips.
   procedure Errors (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);
      package V is new Ricemath_Aero_Basic.Viscosity (Long_Float);
      R  : Long_Float;
      M  : Long_Float;
      Ok : Boolean;
      E  : Error;
   begin
      A.Impact_Pressure (-0.1, 101325.0, R, Ok, E);
      Assert (not Ok and then E.Kind = Invalid_Input, "negative Mach");
      Assert (E.Name (1 .. E.Name_Length) = "mach", "name mach");
      A.Impact_Pressure_Gamma (0.5, 101325.0, 1.0, R, Ok, E);
      Assert (not Ok and then E.Name (1 .. E.Name_Length) = "gamma", "gamma");
      A.Total_Temperature (288.15, 0.5, 1.5, R, Ok, E);
      Assert (not Ok, "recovery factor above 1");
      A.Mach_From_Impact_Pressure (1.0E9, 101325.0, R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "qc", "Mach above 10");
      A.Mach_From_Cas (1.0E5, 101325.0, R, Ok, E);
      Assert
        (not Ok and then E.Name (1 .. E.Name_Length) = "cas", "CAS too high");
      V.Kinematic_Viscosity (1.0E-5, 0.0, R, Ok, E);
      Assert (not Ok and then E.Kind = Invalid_Input, "density 0");
      V.Sutherland_Viscosity (288.15, 1.0E-5, 288.15, -1.0, R, Ok, E);
      Assert (not Ok, "negative s");
      A.Feet_To_M (1.0, R, Ok, E);
      Assert (Ok and then abs (R - 0.3048) < 1.0E-15, "feet");
      A.Knots_To_Ms (1.0, R, Ok, E);
      Assert (Ok and then abs (R - 1852.0 / 3600.0) < 1.0E-15, "knots");
      A.Cas_From_Mach (0.8, 20000.0, R, Ok, E);
      Assert (Ok, "cas");
      A.Mach_From_Cas (R, 20000.0, M, Ok, E);
      Assert (Ok and then abs (M - 0.8) < 1.0E-12, "round trip");
   end Errors;

   --  An exception in a callback must not cross a call with convention C: the
   --  wrapper turns it into a status. The bisection callback below raises.
   package S is new Ricemath_Aero_Basic.Solve (Long_Float);
   function Bad (X : Long_Float) return Long_Float is
   begin
      if X > -1.0E300 then
         raise Constraint_Error with "callback failed";
      end if;
      return X;
   end Bad;
   procedure Find is new S.Bisect (Bad);

   function C_Call return Interfaces.C.int
   with Convention => C;
   function C_Call return Interfaces.C.int is
      Root : Long_Float;
      Ok   : Boolean;
      E    : Error;
   begin
      Find (-1.0, 1.0, Root, Ok, E);
      return (if Ok then 0 else 1);
   exception
      when others =>
         return 2;
   end C_Call;

   procedure Callback (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      use type Interfaces.C.int;
   begin
      Assert (C_Call = 2, "the exception stays inside the C call");
   end Callback;

   function Read_Page return String is
      File : Ada.Text_IO.File_Type;
      Text : Unbounded_String;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, "docs/ada.md");
      while not Ada.Text_IO.End_Of_File (File) loop
         Append (Text, Ada.Text_IO.Get_Line (File) & ASCII.LF);
      end loop;
      Ada.Text_IO.Close (File);
      return To_String (Text);
   end Read_Page;

   --  The examples of docs/ada.md: each printed value is checked.
   procedure Doc_Examples (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);
      package V is new Ricemath_Aero_Basic.Viscosity (Long_Float);
      Page : constant String := Read_Page;
      R : Long_Float;
      Ok : Boolean;
      E : Error;
      procedure Expect (Name : String) is
         Head : constant Natural := Ada.Strings.Fixed.Index (Page, "### " & Name & ASCII.LF);
         Tail : constant Natural := Ada.Strings.Fixed.Index (Page, "gives `", Head);
         Stop : constant Natural := Ada.Strings.Fixed.Index (Page, "`", Tail + 7);
         Want : constant Long_Float := Long_Float'Value (Page (Tail + 7 .. Stop - 1));
      begin
         Assert (Head > 0 and then Tail > Head, Name & " has an example");
         Assert (Ok, Name & ": the example gives a result");
         Assert (abs (R - Want) <= 1.0E-9 * abs Want, Name & ": the page value");
      end Expect;
   begin
      A.Impact_Pressure (0.8, 95000.0, R, Ok, E);
      Expect ("Impact_Pressure");
      A.Impact_Pressure_Gamma (0.8, 95000.0, 1.3, R, Ok, E);
      Expect ("Impact_Pressure_Gamma");
      A.Mach_From_Impact_Pressure (12000.0, 95000.0, R, Ok, E);
      Expect ("Mach_From_Impact_Pressure");
      A.Mach_From_Impact_Pressure_Gamma (12000.0, 95000.0, 1.3, R, Ok, E);
      Expect ("Mach_From_Impact_Pressure_Gamma");
      A.Cas_From_Mach (0.8, 95000.0, R, Ok, E);
      Expect ("Cas_From_Mach");
      A.Mach_From_Cas (200.0, 95000.0, R, Ok, E);
      Expect ("Mach_From_Cas");
      A.Tas_From_Mach (0.8, 260.0, R, Ok, E);
      Expect ("Tas_From_Mach");
      A.Mach_From_Tas (250.0, 260.0, R, Ok, E);
      Expect ("Mach_From_Tas");
      A.Cas_From_Tas (250.0, 95000.0, 260.0, R, Ok, E);
      Expect ("Cas_From_Tas");
      A.Tas_From_Cas (200.0, 95000.0, 260.0, R, Ok, E);
      Expect ("Tas_From_Cas");
      A.Eas_From_Mach (0.8, 95000.0, R, Ok, E);
      Expect ("Eas_From_Mach");
      A.Eas_From_Tas (250.0, 1.0, R, Ok, E);
      Expect ("Eas_From_Tas");
      A.Tas_From_Eas (200.0, 1.0, R, Ok, E);
      Expect ("Tas_From_Eas");
      A.Eas_From_Cas (200.0, 95000.0, R, Ok, E);
      Expect ("Eas_From_Cas");
      A.Dynamic_Pressure (0.8, 95000.0, R, Ok, E);
      Expect ("Dynamic_Pressure");
      A.Dynamic_Pressure_Gamma (0.8, 95000.0, 1.3, R, Ok, E);
      Expect ("Dynamic_Pressure_Gamma");
      A.Dynamic_Pressure_From_Tas (250.0, 1.0, R, Ok, E);
      Expect ("Dynamic_Pressure_From_Tas");
      A.Compressibility_Ratio (0.8, R, Ok, E);
      Expect ("Compressibility_Ratio");
      A.Total_Temperature (260.0, 0.8, 0.9, R, Ok, E);
      Expect ("Total_Temperature");
      A.Static_Temperature (280.0, 0.8, 0.9, R, Ok, E);
      Expect ("Static_Temperature");
      A.Knots_To_Ms (250.0, R, Ok, E);
      Expect ("Knots_To_Ms");
      A.Feet_To_M (30000.0, R, Ok, E);
      Expect ("Feet_To_M");
      V.Sutherland_Viscosity (288.15, 1.716E-05, 273.15, 110.4, R, Ok, E);
      Expect ("Sutherland_Viscosity");
      V.Kinematic_Viscosity (1.8E-05, 1.2, R, Ok, E);
      Expect ("Kinematic_Viscosity");
      V.Reynolds_Number (1.2, 50.0, 2.0, 1.8E-05, R, Ok, E);
      Expect ("Reynolds_Number");
      V.Reynolds_Per_Length (0.8, 95000.0, 260.0, 1.8E-05, R, Ok, E);
      Expect ("Reynolds_Per_Length");
   end Doc_Examples;

   overriding function Name (T : Airspeed_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Airspeed");
   end Name;
   overriding procedure Register_Tests (T : in out Airspeed_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "airspeed replay f64");
      Register_Routine (T, Replay_Float'Access, "airspeed replay f32");
      Register_Routine (T, Errors'Access, "airspeed errors");
      Register_Routine (T, Callback'Access, "airspeed C call callback");
      Register_Routine (T, Doc_Examples'Access, "airspeed page examples");
   end Register_Tests;
end Airspeed_Tests;
