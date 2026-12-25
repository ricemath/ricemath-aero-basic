with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Airspeed;
with Ricemath_Aero_Basic.Viscosity;

package body Airspeed_Tests is
   package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);
   package V is new Ricemath_Aero_Basic.Viscosity (Long_Float);
   package AF is new Ricemath_Aero_Basic.Airspeed (Float);

   --  Replay of the reference file of the Rust tests, read in place.
   --  The tolerance is the one of tests/airspeed.rs: relative 1e-12.
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      use Fixture_Reader;
      Tab    : constant Table := Read ("tests/fixtures/airspeed.tsv");
      Seen   : Natural := 0;
      Got    : Long_Float;
      Ok     : Boolean;
      Err    : Error;
      Failed : Natural := 0;
   begin
      for Row of Tab.Rows loop
         declare
            Name : constant String := To_String (Row (0));
            X    : constant Float_Vectors.Vector :=
              Floats (To_String (Row (2)));
            Want : constant Float_Vectors.Vector :=
              Floats (To_String (Row (3)));
            P    : constant Boolean := True;
         begin
            Ok := False;
            Got := 0.0;
            if Name = "impact_pressure" then
               A.Impact_Pressure (X (0), X (1), Got, Ok, Err);
            elsif Name = "mach_from_impact_pressure" then
               A.Mach_From_Impact_Pressure (X (0), X (1), Got, Ok, Err);
            elsif Name = "cas_from_mach" then
               A.Cas_From_Mach (X (0), X (1), Got, Ok, Err);
            elsif Name = "mach_from_cas" then
               A.Mach_From_Cas (X (0), X (1), Got, Ok, Err);
            elsif Name = "tas_from_mach" then
               A.Tas_From_Mach (X (0), X (1), Got, Ok, Err);
            elsif Name = "mach_from_tas" then
               A.Mach_From_Tas (X (0), X (1), Got, Ok, Err);
            elsif Name = "cas_from_tas" then
               A.Cas_From_Tas (X (0), X (1), X (2), Got, Ok, Err);
            elsif Name = "tas_from_cas" then
               A.Tas_From_Cas (X (0), X (1), X (2), Got, Ok, Err);
            elsif Name = "eas_from_mach" then
               A.Eas_From_Mach (X (0), X (1), Got, Ok, Err);
            elsif Name = "eas_from_tas" then
               A.Eas_From_Tas (X (0), X (1), Got, Ok, Err);
            elsif Name = "tas_from_eas" then
               A.Tas_From_Eas (X (0), X (1), Got, Ok, Err);
            elsif Name = "eas_from_cas" then
               A.Eas_From_Cas (X (0), X (1), Got, Ok, Err);
            elsif Name = "dynamic_pressure" then
               A.Dynamic_Pressure (X (0), X (1), Got, Ok, Err);
            elsif Name = "dynamic_pressure_from_tas" then
               A.Dynamic_Pressure_From_Tas (X (0), X (1), Got, Ok, Err);
            elsif Name = "compressibility_ratio" then
               A.Compressibility_Ratio (X (0), Got, Ok, Err);
            elsif Name = "total_temperature" then
               A.Total_Temperature (X (0), X (1), X (2), Got, Ok, Err);
            elsif Name = "static_temperature" then
               A.Static_Temperature (X (0), X (1), X (2), Got, Ok, Err);
            elsif Name = "sutherland_viscosity" then
               V.Sutherland_Viscosity (X (0), X (1), X (2), X (3), Got, Ok, Err);
            elsif Name = "kinematic_viscosity" then
               V.Kinematic_Viscosity (X (0), X (1), Got, Ok, Err);
            elsif Name = "reynolds_number" then
               V.Reynolds_Number (X (0), X (1), X (2), X (3), Got, Ok, Err);
            elsif Name = "reynolds_per_length" then
               V.Reynolds_Per_Length (X (0), X (1), X (2), X (3), Got, Ok, Err);
            else
               Assert (not P, "unknown function " & Name);
            end if;
            Seen := Seen + 1;
            if not Ok
              or else abs (Got - Want (0)) > 1.0E-12 * abs (Want (0)) + 1.0E-300
            then
               Failed := Failed + 1;
            end if;
         end;
      end loop;
      Assert (Seen > 1000, "rows read");
      Assert (Failed = 0, "rows outside 1e-12:" & Failed'Image);
   end Replay;

   function Is_Invalid (Ok : Boolean; E : Error; Name : String) return Boolean
   is (not Ok
       and then E.Kind = Invalid_Input
       and then E.Name (1 .. E.Name_Length) = Name);

   procedure Invalid_Inputs (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      R  : Long_Float;
      Ok : Boolean;
      E  : Error;
   begin
      A.Cas_From_Mach (-1.0, 101_325.0, R, Ok, E);
      Assert (Is_Invalid (Ok, E, "mach"), "negative Mach");
      A.Mach_From_Impact_Pressure (1.0E9, 101_325.0, R, Ok, E);
      Assert (Is_Invalid (Ok, E, "qc"), "Mach above 10");
      A.Impact_Pressure_Gamma (1.0, 101_325.0, 1.0, R, Ok, E);
      Assert (Is_Invalid (Ok, E, "gamma"), "gamma 1");
      A.Total_Temperature (288.15, 1.0, 1.5, R, Ok, E);
      Assert (Is_Invalid (Ok, E, "recovery_factor"), "recovery factor");
      V.Sutherland_Viscosity (-1.0, 1.7E-5, 273.15, 110.4, R, Ok, E);
      Assert (Is_Invalid (Ok, E, "t"), "negative temperature");
      V.Reynolds_Number (1.2, -1.0, 1.0, 1.8E-5, R, Ok, E);
      Assert (Is_Invalid (Ok, E, "speed"), "negative speed");
   end Invalid_Inputs;

   procedure Other_Values (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      R, M : Long_Float;
      F    : Float;
      Ok   : Boolean;
      E    : Error;
   begin
      A.Knots_To_Ms (3600.0, R, Ok, E);
      Assert (Ok and then abs (R - 1852.0) < 1.0E-9, "knots");
      A.Feet_To_M (1.0, R, Ok, E);
      Assert (Ok and then abs (R - 0.3048) < 1.0E-15, "feet");
      A.Cas_From_Mach (1.5, 50_000.0, R, Ok, E);
      A.Mach_From_Cas (R, 50_000.0, M, Ok, E);
      Assert (Ok and then abs (M - 1.5) < 1.0E-12, "round trip above Mach 1");
      A.Dynamic_Pressure_Gamma (2.0, 1_000.0, 1.4, R, Ok, E);
      Assert (Ok and then abs (R - 2_800.0) < 1.0E-9, "dynamic pressure");
      AF.Impact_Pressure (0.5, 101_325.0, F, Ok, E);
      A.Impact_Pressure (0.5, 101_325.0, R, Ok, E);
      Assert (Ok and then abs (Long_Float (F) - R) < 1.0E-5 * R, "float");
   end Other_Values;

   overriding
   function Name (T : Airspeed_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("airspeed and viscosity");
   end Name;

   overriding
   procedure Register_Tests (T : in out Airspeed_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay'Access, "airspeed reference file replay");
      Register_Routine (T, Invalid_Inputs'Access, "airspeed invalid inputs");
      Register_Routine (T, Other_Values'Access, "airspeed other values");
   end Register_Tests;
end Airspeed_Tests;
