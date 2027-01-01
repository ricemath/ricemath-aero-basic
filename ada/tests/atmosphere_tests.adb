with AUnit.Assertions;      use AUnit.Assertions;
with Ada.Characters.Handling;
with Ada.Strings.Fixed;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Directories;
with Ada.Text_IO;
with Fixture_Reader;
with Ricemath_Aero_Basic;   use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Airspeed;
with Ricemath_Aero_Basic.Atmosphere;

package body Atmosphere_Tests is
   --  The reference file of the Rust tests, read in place.
   Path : constant String := "tests/fixtures/atmosphere.tsv";

   function Close (Got, Want, Rel : Long_Float) return Boolean
   is (abs (Got - Want) <= Rel * abs Want + 1.0E-300);

   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Atmosphere (Real);
      Single : constant Boolean := Real'Digits < 7;
      Tab    : constant Fixture_Reader.Table := Fixture_Reader.Read (Path);
      Hits   : Natural := 0;
   begin
      for Row of Tab.Rows loop
         declare
            Func : constant String := To_String (Row (0));
            Kind : constant String := To_String (Row (1));
            Arg  : constant Fixture_Reader.Float_Vectors.Vector :=
              Fixture_Reader.Floats (To_String (Row (2)));
            Want : Long_Float;
            Pres : Boolean;
            R    : Real;
            S    : A.State;
            Ok   : Boolean;
            E    : Error;
            Got  : Long_Float;
         begin
            Fixture_Reader.Parse_Float (To_String (Row (3)), Want, Pres);
            if Func = "standard_atmosphere" then
               A.Standard_Atmosphere (Real (Arg.Element (0)), S, Ok, E);
               Assert (Ok, Func & ": error on a valid row");
               Got :=
                 Long_Float
                   (S
                      (if Kind = "T"
                       then 0
                       elsif Kind = "P"
                       then 1
                       elsif Kind = "rho"
                       then 2
                       else 3));
               Assert
                 (Close (Got, Want, (if Single then 1.0E-5 else 1.0E-12)),
                  Func & " " & Kind);
               Hits := Hits + 1;
            elsif not Single then
               if Func = "geopotential_altitude" then
                  A.Geopotential_Altitude
                    (Real (Arg.Element (0)), Real (Arg.Element (1)), R, Ok, E);
                  Got := Long_Float (R);
                  Assert (Ok, Func & ": error on a valid row");
                  Assert
                    (Close (Got, Want, 1.0E-14)
                     or else abs (Got - Want) < 1.0E-9,
                     Func);
               elsif Func = "geometric_altitude" then
                  A.Geometric_Altitude
                    (Real (Arg.Element (0)), Real (Arg.Element (1)), R, Ok, E);
                  Got := Long_Float (R);
                  Assert (Ok, Func & ": error on a valid row");
                  Assert
                    (Close (Got, Want, 1.0E-14)
                     or else abs (Got - Want) < 1.0E-9,
                     Func);
               elsif Func = "pressure_altitude" then
                  A.Pressure_Altitude (Real (Arg.Element (0)), R, Ok, E);
                  Got := Long_Float (R);
                  Assert (Ok, Func & ": error on a valid row");
                  Assert (abs (Got - Want) < 1.0E-7, Func);
               elsif Func = "density_altitude" then
                  A.Density_Altitude (Real (Arg.Element (0)), R, Ok, E);
                  Got := Long_Float (R);
                  Assert (Ok, Func & ": error on a valid row");
                  Assert (abs (Got - Want) < 1.0E-7, Func);
               elsif Func = "prandtl_glauert" then
                  A.Prandtl_Glauert
                    (Real (Arg.Element (0)), Real (Arg.Element (1)), R, Ok, E);
                  Got := Long_Float (R);
                  Assert (Ok, Func & ": error on a valid row");
                  Assert (Close (Got, Want, 1.0E-14), Func);
               else
                  Assert (False, "unknown function " & Func);
               end if;
               Hits := Hits + 1;
            end if;
         end;
      end loop;
      Assert (Hits > 60, "rows replayed");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  The _at_altitude forms equal the plain forms at the standard T and P
   --  (the Rust test at_altitude_forms_use_the_atmosphere).
   procedure At_Altitude (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);
      package M is new Ricemath_Aero_Basic.Atmosphere (Long_Float);
      H   : constant Long_Float := 11_000.0;
      S   : M.State;
      R   : Long_Float;
      Cas : Long_Float;
      Tas : Long_Float;
      W   : Long_Float;
      Ok  : Boolean;
      E   : Error;
      function Same (G, X : Long_Float) return Boolean
      is (Close (G, X, 1.0E-12));
   begin
      M.Standard_Atmosphere (H, S, Ok, E);
      Assert (Ok, "atmosphere");
      A.Cas_From_Mach_At_Altitude (0.8, H, Cas, Ok, E);
      A.Cas_From_Mach (0.8, S (1), W, Ok, E);
      Assert (Ok and then Same (Cas, W), "cas_from_mach");
      A.Impact_Pressure_At_Altitude (0.8, H, R, Ok, E);
      A.Impact_Pressure (0.8, S (1), W, Ok, E);
      Assert (Ok and then Same (R, W), "impact_pressure");
      A.Dynamic_Pressure_At_Altitude (0.8, H, R, Ok, E);
      A.Dynamic_Pressure (0.8, S (1), W, Ok, E);
      Assert (Ok and then Same (R, W), "dynamic_pressure");
      A.Tas_From_Mach_At_Altitude (0.8, H, Tas, Ok, E);
      A.Tas_From_Mach (0.8, S (0), W, Ok, E);
      Assert (Ok and then Same (Tas, W), "tas_from_mach");
      A.Mach_From_Cas_At_Altitude (Cas, H, R, Ok, E);
      Assert (Ok and then Close (R, 0.8, 1.0E-12), "mach_from_cas");
      A.Tas_From_Cas_At_Altitude (Cas, H, R, Ok, E);
      Assert (Ok and then Same (R, Tas), "tas_from_cas");
      A.Cas_From_Tas_At_Altitude (Tas, H, R, Ok, E);
      Assert (Ok and then Close (R, Cas, 1.0E-12), "cas_from_tas");
      A.Eas_From_Cas_At_Altitude (Cas, H, R, Ok, E);
      A.Eas_From_Cas (Cas, S (1), W, Ok, E);
      Assert (Ok and then Same (R, W), "eas_from_cas");
   end At_Altitude;

   --  One invalid input for each new function.
   procedure Errors (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);
      package M is new Ricemath_Aero_Basic.Atmosphere (Long_Float);
      S  : M.State;
      R  : Long_Float;
      Ok : Boolean;
      E  : Error;
      function Is_Name (N : String) return Boolean
      is (not Ok
          and then E.Kind = Invalid_Input
          and then E.Name (1 .. E.Name_Length) = N);
   begin
      M.Standard_Atmosphere (90_000.0, S, Ok, E);
      Assert (Is_Name ("h"), "altitude above the model");
      M.Geopotential_Altitude (1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("r0"), "r0 0");
      M.Geometric_Altitude (7.0E6, 6_356_766.0, R, Ok, E);
      Assert (Is_Name ("h"), "h above r0");
      M.Pressure_Altitude (-1.0, R, Ok, E);
      Assert (Is_Name ("p"), "negative pressure");
      M.Density_Altitude (1.0E-9, R, Ok, E);
      Assert (Is_Name ("rho"), "density below the model");
      M.Prandtl_Glauert (-0.6, 1.0, R, Ok, E);
      Assert (Is_Name ("mach"), "Mach 1");
      A.Cas_From_Mach_At_Altitude (-0.1, 0.0, R, Ok, E);
      Assert (Is_Name ("mach"), "cas_from_mach negative Mach");
      A.Cas_From_Mach_At_Altitude (0.5, 90_000.0, R, Ok, E);
      Assert (Is_Name ("h"), "cas_from_mach altitude");
      A.Mach_From_Cas_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("cas"), "mach_from_cas");
      A.Tas_From_Mach_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("mach"), "tas_from_mach");
      A.Tas_From_Cas_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("cas"), "tas_from_cas");
      A.Cas_From_Tas_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("tas"), "cas_from_tas");
      A.Eas_From_Cas_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("cas"), "eas_from_cas");
      A.Dynamic_Pressure_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("mach"), "dynamic_pressure");
      A.Impact_Pressure_At_Altitude (-1.0, 0.0, R, Ok, E);
      Assert (Is_Name ("mach"), "impact_pressure");
   end Errors;

   function Read_File (Name : String) return String is
      File : Ada.Text_IO.File_Type;
      Text : Unbounded_String;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Name);
      while not Ada.Text_IO.End_Of_File (File) loop
         Append (Text, Ada.Text_IO.Get_Line (File) & ASCII.LF);
      end loop;
      Ada.Text_IO.Close (File);
      return To_String (Text);
   end Read_File;

   --  The Ada text that every C function of the header must have: the C name
   --  as a procedure or function of the package specifications, or the name
   --  that the C function has in Ada. Each exception has a reason.
   function Has (Specs, Name : String) return Boolean
   is (Ada.Strings.Fixed.Index (Specs, "procedure " & Name & " ") > 0
       or else Ada.Strings.Fixed.Index (Specs, "procedure " & Name & ASCII.LF)
               > 0
       or else Ada.Strings.Fixed.Index (Specs, "function " & Name & " ") > 0
       or else Ada.Strings.Fixed.Index (Specs, "function " & Name & ASCII.LF)
               > 0);

   --  Gives the Ada name of a C function that has another name, else "".
   function Other_Name (C : String) return String is
   begin
      if C = "joukowski_point" then
         return "point";
      elsif C = "joukowski_lift" then
         return "lift";
      elsif C = "joukowski_cp" then
         return "cp";
      elsif C = "naca4_thickness"
        or else C = "naca4_camber"
        or else C = "naca4_surface"
        or else C = "naca4_thickness_max"
      then
         return C (C'First + 6 .. C'Last);
      end if;
      return "";
   end Other_Name;

   --  The C functions that the Ada packages do not offer, each with a reason.
   function Reason_Of (C, Header : String) return String is
      function Deferred (Suffix : String) return Boolean
      is (C'Length > Suffix'Length
          and then C (C'Last - Suffix'Length + 1 .. C'Last) = Suffix
          and then Ada.Strings.Fixed.Index
            (Header, " rm_aerobasic_"
             & C (C'First .. C'Last - Suffix'Length) & "(") > 0);
   begin
      if C = "error_kind" or else C = "error_kind_name" then
         return "the C error code is a C detail; Ada has the Error record";
      elsif C = "version" then
         return "Ada has the constant Version";
      end if;
      if Deferred ("_ratio") or else Deferred ("_i64") then
         return "the forms of this language come with its own task";
      end if;
      return "";
   end Reason_Of;

   --  The test of each folder reads the C header and fails with the name of
   --  each function that ada/src does not have.
   procedure Header_Coverage (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Header : constant String :=
        Read_File ("capi/include/ricemath_aerobasic.h");
      Specs  : Unbounded_String;
      Search : Ada.Directories.Search_Type;
      Item   : Ada.Directories.Directory_Entry_Type;
      Seen   : Natural := 0;
      Miss   : Unbounded_String;
      From   : Positive := Header'First;
      Prefix : constant String := "rm_aerobasic_";
   begin
      Assert
        (Reason_Of ("naca4_thickness_ratio", Header) =
           "the forms of this language come with its own task",
         "ratio forms have a reason when their plain function exists");
      Assert
        (Reason_Of ("naca4_thickness_i64", Header) =
           "the forms of this language come with its own task",
         "integer forms have a reason when their plain function exists");
      Assert
        (Reason_Of ("missing_plain_ratio", Header) = ""
         and then Reason_Of ("missing_plain_i64", Header) = "",
         "a suffix alone must not exempt an unknown function");
      Assert
        (Reason_Of ("compressibility_ratio", Header) = "",
         "a plain function with a ratio suffix still needs an Ada function");
      Ada.Directories.Start_Search (Search, "ada/src", "*.ads");
      while Ada.Directories.More_Entries (Search) loop
         Ada.Directories.Get_Next_Entry (Search, Item);
         Append (Specs, Read_File (Ada.Directories.Full_Name (Item)));
      end loop;
      Ada.Directories.End_Search (Search);
      declare
         Low : constant String :=
           Ada.Characters.Handling.To_Lower (To_String (Specs));
      begin
         loop
            declare
               K    : constant Natural :=
                 Ada.Strings.Fixed.Index (Header, Prefix, From);
               Stop : Natural;
            begin
               exit when K = 0;
               Stop := K + Prefix'Length;
               while Stop <= Header'Last
                 and then Header (Stop) in 'a' .. 'z' | '0' .. '9' | '_'
               loop
                  Stop := Stop + 1;
               end loop;
               From := Stop;
               declare
                  C     : constant String :=
                    Header (K + Prefix'Length .. Stop - 1);
                  Found : constant Boolean :=
                    Stop <= Header'Last and then Header (Stop) = '(';
               begin
                  if Found
                    and then not (C'Length > 4
                                  and then C (C'Last - 3 .. C'Last) = "_f32")
                  then
                     Seen := Seen + 1;
                     if Reason_Of (C, Header) = ""
                       and then not Has (Low, C)
                       and then (Other_Name (C) = ""
                                 or else not Has (Low, Other_Name (C)))
                     then
                        Append (Miss, " " & C);
                     end if;
                  end if;
               end;
            end;
         end loop;
      end;
      Assert
        (Seen > 70, "only" & Seen'Image & " functions read from the header");
      Assert
        (Length (Miss) = 0, "ada/src has no function for:" & To_String (Miss));
   end Header_Coverage;

   --  The examples of docs/ada.md: each printed value is checked.
   procedure Doc_Examples (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);
      package M is new Ricemath_Aero_Basic.Atmosphere (Long_Float);
      Page : constant String := Read_File ("docs/ada.md");
      S    : M.State;
      R    : Long_Float := 0.0;
      Ok   : Boolean;
      E    : Error;
      procedure Expect (Name : String; Got : Long_Float) is
         Head : constant Natural :=
           Ada.Strings.Fixed.Index (Page, "### " & Name & ASCII.LF);
         Tail : constant Natural :=
           Ada.Strings.Fixed.Index (Page, "gives `", Head);
         Stop : constant Natural :=
           Ada.Strings.Fixed.Index (Page, "`", Tail + 7);
         Want : constant Long_Float :=
           Long_Float'Value (Page (Tail + 7 .. Stop - 1));
      begin
         Assert (Head > 0 and then Tail > Head, Name & " has an example");
         Assert (Ok, Name & ": the example gives a result");
         Assert (abs (Got - Want) <= 1.0E-9 * abs Want, Name & ": page value");
      end Expect;
   begin
      A.Impact_Pressure_At_Altitude (0.8, 5000.0, R, Ok, E);
      Expect ("Impact_Pressure_At_Altitude", R);
      A.Cas_From_Mach_At_Altitude (0.8, 5000.0, R, Ok, E);
      Expect ("Cas_From_Mach_At_Altitude", R);
      A.Mach_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);
      Expect ("Mach_From_Cas_At_Altitude", R);
      A.Tas_From_Mach_At_Altitude (0.8, 5000.0, R, Ok, E);
      Expect ("Tas_From_Mach_At_Altitude", R);
      A.Tas_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);
      Expect ("Tas_From_Cas_At_Altitude", R);
      A.Cas_From_Tas_At_Altitude (250.0, 5000.0, R, Ok, E);
      Expect ("Cas_From_Tas_At_Altitude", R);
      A.Eas_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);
      Expect ("Eas_From_Cas_At_Altitude", R);
      A.Dynamic_Pressure_At_Altitude (0.8, 5000.0, R, Ok, E);
      Expect ("Dynamic_Pressure_At_Altitude", R);
      M.Standard_Atmosphere (5000.0, S, Ok, E);
      Expect ("Standard_Atmosphere", S (1));
      M.Geopotential_Altitude (10000.0, 6356766.0, R, Ok, E);
      Expect ("Geopotential_Altitude", R);
      M.Geometric_Altitude (9984.3, 6356766.0, R, Ok, E);
      Expect ("Geometric_Altitude", R);
      M.Pressure_Altitude (54048.0, R, Ok, E);
      Expect ("Pressure_Altitude", R);
      M.Density_Altitude (0.7364, R, Ok, E);
      Expect ("Density_Altitude", R);
      M.Prandtl_Glauert (-0.6, 0.6, R, Ok, E);
      Expect ("Prandtl_Glauert", R);
   end Doc_Examples;

   overriding
   function Name (T : Atmosphere_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Atmosphere");
   end Name;

   overriding
   procedure Register_Tests (T : in out Atmosphere_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "atmosphere replay f64");
      Register_Routine (T, Replay_Float'Access, "atmosphere replay f32");
      Register_Routine
        (T, At_Altitude'Access, "at_altitude forms use the atmosphere");
      Register_Routine (T, Errors'Access, "atmosphere and at_altitude errors");
      Register_Routine (T, Doc_Examples'Access, "atmosphere page examples");
      Register_Routine
        (T, Header_Coverage'Access, "every header function is in ada");
   end Register_Tests;
end Atmosphere_Tests;
