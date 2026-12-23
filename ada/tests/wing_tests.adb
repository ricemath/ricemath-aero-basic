with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Lifting_Line;
with Ricemath_Aero_Basic.Naca5;

with General_Tests;

package body Wing_Tests is
   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input =>
           "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular => "Singular",
         when Not_Finite => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the lifting line and NACA 5 rows (naca5_surface waits
   --  for the NACA4 thickness).
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package L is new Ricemath_Aero_Basic.Lifting_Line (Real);
      package N5 is new Ricemath_Aero_Basic.Naca5 (Real);
      Tab  : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Hits : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C   : constant Row := To_Row (Tab, I);
            F   : constant String := To_String (C.Func);
            Idx : constant Natural :=
              Natural'Value (To_String (Tab.Rows (I) (4)));
            function A (K : Natural) return Real
            is (Real (C.Args.Element (K)));
            Ok  : Boolean := False;
            E   : Error;
            X   : Long_Float := 0.0;
            Hit : Boolean := True;
            P2  : N5.Pair;
            Q2  : L.Pair;
            Q3  : L.Triple;
         begin
            if F = "lifting_line" then
               declare
                  Method : constant String :=
                    To_String (Tab.Rows (I) (1));
                  Cnt    : constant Integer :=
                    Integer'Value (Method (Method'First + 2 .. Method'Last));
                  Work   : L.Lin.Real_Array (0 .. Cnt * (Cnt + 1) - 1) :=
                    [others => 0.0];
               begin
                  L.Lifting_Line
                    (A (0), A (1), A (2), A (3), A (4), Cnt, Work, Q3, Ok, E);
                  X := Long_Float (Q3 (Idx));
               end;
            elsif F = "elliptic_wing" then
               L.Elliptic_Wing (A (0), A (1), A (2), Q2, Ok, E);
               X := Long_Float (Q2 (Idx));
            elsif F = "naca5_constants" then
               N5.Naca5_Constants (A (0), A (1), P2, Ok, E);
               X := Long_Float (P2 (Idx));
            elsif F = "naca5_camber" then
               N5.Naca5_Camber (A (0), A (1), A (2), P2, Ok, E);
               X := Long_Float (P2 (Idx));
            else
               Hit := False;
            end if;
            if Hit then
               declare
                  Msg : constant String :=
                    Check
                      (C, X, (if Ok then "" else Image (E)),
                       Long_Float (Real'Epsilon));
               begin
                  Assert (Msg = "", Msg);
               end;
               Hits := Hits + 1;
            end if;
         end;
      end loop;
      Assert (Hits = 144, "row counts");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Ports of the Rust tests of the two modules.
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package L is new Ricemath_Aero_Basic.Lifting_Line (Long_Float);
      package N5 is new Ricemath_Aero_Basic.Naca5 (Long_Float);
      Two_Pi : constant Long_Float := 6.283185307179586;
      Ok     : Boolean;
      E      : Error;
      Q3, R3 : L.Triple;
      Q2     : L.Pair;
      P2     : N5.Pair;
      Work   : L.Lin.Real_Array (0 .. 419) := [others => 0.0];
      Few    : L.Lin.Real_Array (0 .. 3) := [others => 123.0];
      function Ar_Of (I : Positive) return Long_Float
      is (case I is
            when 1 => 2.0,
            when 2 => 8.0,
            when others => 20.0);
   begin
      --  Induced drag identity and span efficiency.
      for Ar_I in 1 .. 3 loop
         for Washout in 0 .. 1 loop
            L.Lifting_Line
              (Ar_Of (Ar_I), 0.4, 0.1, Long_Float (Washout) * 0.03,
               Two_Pi, 20, Work, Q3, Ok, E);
            Assert
              (Ok
               and then abs
                 (Q3 (1) - Q3 (0) * Q3 (0)
                           / (3.141592653589793 * Ar_Of (Ar_I)
                              * Q3 (2)))
                         <= 1.0E-14 * Q3 (1)
               and then Q3 (2) > 0.0
               and then Q3 (2) <= 1.0,
               "drag identity");
         end loop;
      end loop;
      --  Lift is linear in the angle without twist.
      L.Lifting_Line (8.0, 0.4, 0.05, 0.0, Two_Pi, 20, Work, Q3, Ok, E);
      L.Lifting_Line (8.0, 0.4, 0.1, 0.0, Two_Pi, 20, Work, R3, Ok, E);
      Assert (abs (R3 (0) - 2.0 * Q3 (0)) <= 8.0E-16 * R3 (0), "linear");
      --  The elliptic wing, with zero lift.
      L.Elliptic_Wing (8.0, Two_Pi, 0.0, Q2, Ok, E);
      Assert (Ok and then Q2 (0) = 0.0 and then Q2 (1) = 0.0, "zero lift");
      --  One term, and the extra workspace is not touched.
      L.Lifting_Line (8.0, 0.4, 0.1, 0.0, 6.0, 1, Few, Q3, Ok, E);
      Assert
        (Ok and then Q3 (0) > 0.0 and then abs (Q3 (2) - 1.0) < 1.0E-15
         and then Few (2) = 123.0 and then Few (3) = 123.0,
         "single term");
      --  Input order: the first failure wins; a short work buffer.
      L.Lifting_Line (0.0, -1.0, 0.1, 0.0, 6.0, 8, Work, Q3, Ok, E);
      Assert (not Ok and then Image (E) = "InvalidInput:aspect_ratio", "ar");
      L.Lifting_Line (8.0, 0.4, 0.1, 0.0, 6.0, 25, Work, Q3, Ok, E);
      Assert (not Ok and then Image (E) = "InvalidInput:work", "work");
      --  The 230 mean line, and the slope at the largest camber.
      N5.Naca5_Constants (0.3, 0.15, P2, Ok, E);
      Assert
        (Ok and then abs (P2 (0) - 0.202_682) < 1.0E-6
         and then abs (P2 (1) - 15.919_65) < 1.0E-4,
         "230 constants");
      N5.Naca5_Camber (0.3, 0.15, 0.15, P2, Ok, E);
      Assert (Ok and then abs P2 (1) < 1.0E-13, "slope at p");
      N5.Naca5_Constants (0.3, 0.049, P2, Ok, E);
      Assert (not Ok and then Image (E) = "InvalidInput:p", "p");
      N5.Naca5_Camber (0.0, 0.15, 0.5, P2, Ok, E);
      Assert (not Ok and then Image (E) = "InvalidInput:design_cl", "cl");
   end Rust_Tests;

   overriding
   function Name (T : Wing_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Wing");
   end Name;

   overriding
   procedure Register_Tests (T : in out Wing_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "wing replay f64");
      Register_Routine (T, Replay_Float'Access, "wing replay f32");
      Register_Routine (T, General_Tests.Run'Access, "expanded wing references");
      Register_Routine (T, Rust_Tests'Access, "wing Rust tests");
   end Register_Tests;
end Wing_Tests;
