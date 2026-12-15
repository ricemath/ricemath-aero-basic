with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Joukowski;

package body Airfoil_Tests is
   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input =>
           "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular => "Singular",
         when Not_Finite => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the joukowski rows; the f32 file has its own
   --  bounds.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package J is new Ricemath_Aero_Basic.Joukowski (Real);
      Tab : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Jouk : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C    : constant Row := To_Row (Tab, I);
            F    : constant String := To_String (C.Func);
            Idx  : constant Natural :=
              Natural'Value (To_String (Tab.Rows (I) (4)));
            function A (K : Natural) return Real
            is (Real (C.Args.Element (K)));
            Ok   : Boolean := False;
            E    : Error;
            X    : Long_Float := 0.0;
            Q    : J.Pair;
            L    : J.Lift_Result;
            V    : Real := 0.0;
            Msg  : Unbounded_String;
            Hit  : Boolean := True;
         begin
            if F = "joukowski_point" then
               J.Point (A (0), A (1), A (2), Q, Ok, E);
               X := Long_Float (Q (Idx));
            elsif F = "joukowski_lift" then
               J.Lift (A (0), A (1), A (2), L, Ok, E);
               X := Long_Float (L (Idx));
            elsif F = "joukowski_cp" then
               J.Cp (A (0), A (1), A (2), A (3), V, Ok, E);
               X := Long_Float (V);
            else
               Hit := False;
            end if;
            if Hit then
               Msg :=
                 To_Unbounded_String
                   (Check
                      (C, X, (if Ok then "" else Image (E)),
                       Long_Float (Real'Epsilon)));
               Assert (Msg = "", To_String (Msg));
               Jouk := Jouk + 1;
            end if;
         end;
      end loop;
      Assert (Jouk = 249, "row counts");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Ports of the Rust tests of the module.
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package J is new Ricemath_Aero_Basic.Joukowski (Long_Float);
      Ok  : Boolean;
      E   : Error;
      Jp  : J.Pair;
      Jl  : J.Lift_Result;
      Nan : constant Long_Float := Floats ("nan").First_Element;
      procedure Want (Name : String) is
      begin
         Assert (not Ok and then Image (E) = "InvalidInput:" & Name, Name);
      end Want;
   begin
      --  Joukowski: trailing edge, flat plate, argument order.
      J.Point (0.1, 0.2, -0.17, Jp, Ok, E);
      J.Lift (0.0, 0.0, 0.7, Jl, Ok, E);
      Assert
        (Ok and then abs (Jl (1) - 4.0) <= 1.0E-15
         and then abs (Jl (0) - 6.283185307179586 * 0.644217687237691)
                  <= 1.0E-14,
         "flat plate");
      J.Point (Nan, Nan, Nan, Jp, Ok, E);
      Want ("mux");
      J.Point (0.1, 0.6, Nan, Jp, Ok, E);
      Want ("muy");
      J.Point (0.1, 0.1, Nan, Jp, Ok, E);
      Want ("theta");
      J.Lift (0.1, 0.1, Nan, Jl, Ok, E);
      Want ("alpha");
   end Rust_Tests;

   overriding
   function Name (T : Airfoil_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Airfoil");
   end Name;

   overriding
   procedure Register_Tests (T : in out Airfoil_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "joukowski replay f64");
      Register_Routine (T, Replay_Float'Access, "joukowski replay f32");
      Register_Routine (T, Rust_Tests'Access, "joukowski Rust tests");
   end Register_Tests;
end Airfoil_Tests;
