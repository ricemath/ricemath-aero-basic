with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Numerics.Long_Elementary_Functions;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Vlm;

package body Vlm_Tests is
   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input => "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular => "Singular",
         when Not_Finite => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the vlm rows in Float and Long_Float.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package V is new Ricemath_Aero_Basic.Vlm (Real);
      Tab  : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Hits : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C      : constant Row := To_Row (Tab, I);
            Method : constant String := To_String (Tab.Rows (I) (1));
            Idx    : constant Natural :=
              Natural'Value (To_String (Tab.Rows (I) (4)));
            function A (K : Natural) return Real
            is (Real (C.Args.Element (K)));
         begin
            if To_String (C.Func) = "vlm" then
               declare
                  Cnt  : constant Integer :=
                    Integer'Value (Method (Method'First + 2 .. Method'Last));
                  Work : V.Lin.Real_Array (0 .. Cnt * (Cnt + 1) - 1) :=
                    [others => 0.0];
                  Q    : V.Pair;
                  Ok   : Boolean;
                  E    : Error;
               begin
                  V.Vlm (A (0), A (1), A (2), A (3), Cnt, Work, Q, Ok, E);
                  declare
                     Msg : constant String :=
                       Check
                         (C, Long_Float (Q (Idx)),
                          (if Ok then "" else Image (E)),
                          Long_Float (Real'Epsilon));
                  begin
                     Assert (Msg = "", Msg);
                  end;
               end;
               Hits := Hits + 1;
            end if;
         end;
      end loop;
      Assert (Hits = 17, "row counts");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Ports of the Rust tests of src/vlm.rs and tests/vlm.rs.
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package V is new Ricemath_Aero_Basic.Vlm (Long_Float);
      package F renames Ada.Numerics.Long_Elementary_Functions;
      Ok : Boolean;
      E  : Error;

      function Run
        (Ar, Taper, Sweep, Alpha : Long_Float; N : Integer) return V.Pair
      is
         Work : V.Lin.Real_Array (0 .. N * (N + 1) - 1) := [others => 0.0];
         Q    : V.Pair;
      begin
         V.Vlm (Ar, Taper, Sweep, Alpha, N, Work, Q, Ok, E);
         Assert (Ok, "run");
         return Q;
      end Run;

      function Failed
        (Ar, Taper, Sweep, Alpha : Long_Float; N, Len : Integer)
         return String
      is
         Work : V.Lin.Real_Array (0 .. Len - 1) := [others => 0.0];
         Q    : V.Pair;
      begin
         V.Vlm (Ar, Taper, Sweep, Alpha, N, Work, Q, Ok, E);
         return (if Ok then "none" else Image (E));
      end Failed;

      Big          : Long_Float := Long_Float'Last;
      A, B, R1, R2 : Long_Float;
      P1, P2       : V.Pair;
   begin
      Big := Big * 2.0;  --  infinity, made at run time
      --  The work length limit: five fails, six and seven pass (n = 2).
      V.Check (6.0, 1.0, 0.0, 0.1, 2, 5, Ok, E);
      Assert (not Ok and then Image (E) = "InvalidInput:work", "five");
      V.Check (6.0, 1.0, 0.0, 0.1, 2, 6, Ok, E);
      Assert (Ok, "six");
      V.Check (6.0, 1.0, 0.0, 0.1, 2, 7, Ok, E);
      Assert (Ok, "seven");
      --  CL is linear in sin (alpha).
      P1 := Run (6.0, 0.5, 0.3, 0.05, 10);
      P2 := Run (6.0, 0.5, 0.3, 0.1, 10);
      A := P1 (0) / F.Sin (0.05);
      B := P2 (0) / F.Sin (0.1);
      Assert (abs ((A - B) / A) < 1.0E-13, "linear");
      --  CDi is proportional to CL squared.
      R1 := P1 (1) / (P1 (0) * P1 (0));
      R2 := P2 (1) / (P2 (0) * P2 (0));
      Assert (abs ((R1 - R2) / R1) < 1.0E-12, "square");
      --  A rectangular wing is near the lifting line slope.
      A := Run (20.0, 1.0, 0.0, 0.05, 40) (0) / F.Sin (0.05);
      B := 2.0 * 3.141592653589793 * 20.0 / 22.0;
      Assert (abs ((A - B) / B) < 0.1, "slope");
      --  Sweep reduces lift.
      Assert
        (Run (6.0, 0.5, 0.5, 0.05, 10) (0)
         < Run (6.0, 0.5, 0.0, 0.05, 10) (0),
         "sweep");
      --  The input errors, in order.
      Assert
        (Failed (0.0, 0.5, 0.1, 0.1, 10, 110) = "InvalidInput:aspect_ratio",
         "ar");
      Assert
        (Failed (6.0, -1.0, 0.1, 0.1, 10, 110) = "InvalidInput:taper",
         "taper");
      Assert
        (Failed (6.0, 0.5, 1.5, 0.1, 10, 110) = "InvalidInput:sweep",
         "sweep");
      Assert
        (Failed (6.0, 0.5, 0.1, Big, 10, 110)
         = "InvalidInput:alpha",
         "alpha");
      Assert
        (Failed (6.0, 0.5, 0.1, 0.1, 7, 110) = "InvalidInput:n", "n");
      Assert
        (Failed (6.0, 0.5, 0.1, 0.1, 10, 109) = "InvalidInput:work",
         "work");
   end Rust_Tests;

   overriding
   function Name (T : Vlm_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Vlm");
   end Name;

   overriding
   procedure Register_Tests (T : in out Vlm_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "vlm replay f64");
      Register_Routine (T, Replay_Float'Access, "vlm replay f32");
      Register_Routine (T, Rust_Tests'Access, "vlm Rust tests");
   end Register_Tests;
end Vlm_Tests;
