with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Linalg;

package body Linalg_Tests is
   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input =>
           "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular => "Singular",
         when Not_Finite => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the solve_dense rows; the f32 file has its own bounds.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package L is new Ricemath_Aero_Basic.Linalg (Real);
      Tab  : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Rows : Natural := 0;
      Errs : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C   : constant Row := To_Row (Tab, I);
            Len : constant Natural := Natural (C.Args.Length);
            N   : Natural := 0;
            Ok  : Boolean;
            E   : Error;
            Msg : Unbounded_String;
         begin
            if C.Func = "solve_dense" then
               for M in 1 .. Len loop
                  if M * (M + 1) = Len then
                     N := M;
                  end if;
               end loop;
               declare
                  A : L.Real_Array (0 .. Len - 1);
                  X : Long_Float := 0.0;
               begin
                  for J in A'Range loop
                     A (J) := Real (C.Args.Element (J));
                  end loop;
                  L.Solve_Dense (A, N, Ok, E);
                  if Ok then
                     X :=
                       Long_Float
                         (A
                            (Natural'Value (To_String (Tab.Rows (I) (4)))
                             * (N + 1)
                             + N));
                  end if;
                  Msg :=
                    To_Unbounded_String
                      (Check
                         (C, X, (if Ok then "" else Image (E)),
                          Long_Float (Real'Epsilon)));
               end;
               Assert (Msg = "", To_String (Msg));
               Rows := Rows + 1;
               Errs := Errs + (if C.Error /= "-" then 1 else 0);
            end if;
         end;
      end loop;
      Assert (Rows = 31 and then Errs = 4, "solve_dense row counts");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Ports of the Rust tests: a row swap, the error kinds and names.
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package L is new Ricemath_Aero_Basic.Linalg (Long_Float);
      package S is new Ricemath_Aero_Basic.Linalg (Float);
      A  : L.Real_Array := [0.0, 1.0, 3.0, 2.0, 1.0, 5.0];
      B  : S.Real_Array := [4.0, 2.0];
      Ok : Boolean;
      E  : Error;
      procedure Expect
        (V : in out L.Real_Array; N : Integer; Want : String) is
      begin
         L.Solve_Dense (V, N, Ok, E);
         Assert (not Ok and then Image (E) = Want, "error " & Want);
      end Expect;
      Short : L.Real_Array := [1.0, 2.0, 3.0];
      Sing  : L.Real_Array := [1.0, 2.0, 1.0, 2.0, 4.0, 1.0];
      Nan   : L.Real_Array := [Floats ("nan").First_Element, 1.0];
      Huge  : L.Real_Array := [1.0E-300, 1.0E300];
      None  : L.Real_Array (1 .. 0) := [];
   begin
      L.Solve_Dense (A, 2, Ok, E);
      Assert (Ok and then A (2) = 1.0 and then A (5) = 3.0, "row swap");
      S.Solve_Dense (B, 1, Ok, E);
      Assert (Ok and then B (1) = 0.5, "f32 one by one");
      Expect (Short, 2, "InvalidInput:a");
      Expect (Short, 0, "InvalidInput:n");
      Expect (None, -1, "InvalidInput:n");
      Expect (None, Integer'Last, "InvalidInput:n");
      Expect (None, Integer'Last - 1, "InvalidInput:a");
      Expect (Nan, 1, "InvalidInput:a");
      Expect (Sing, 2, "Singular");
      Expect (Huge, 1, "NotFinite");
   end Rust_Tests;

   overriding
   function Name (T : Linalg_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Linalg");
   end Name;

   overriding
   procedure Register_Tests (T : in out Linalg_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "solve_dense replay f64");
      Register_Routine (T, Replay_Float'Access, "solve_dense replay f32");
      Register_Routine (T, Rust_Tests'Access, "solve_dense Rust tests");
   end Register_Tests;
end Linalg_Tests;
