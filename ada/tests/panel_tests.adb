with AUnit.Assertions;      use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader;        use Fixture_Reader;
with Fixture_Replay;        use Fixture_Replay;
with Ricemath_Aero_Basic;   use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Nodes;
with Ricemath_Aero_Basic.Panel;

package body Panel_Tests is
   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input => "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular      => "Singular",
         when Not_Finite    => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the naca4_nodes rows.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package Nd is new Ricemath_Aero_Basic.Nodes (Real);
      Tab        : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Nodes_Rows : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C      : constant Row := To_Row (Tab, I);
            F      : constant String := To_String (C.Func);
            Method : constant String := To_String (Tab.Rows (I) (1));
            Idx    : constant Natural :=
              Natural'Value (To_String (Tab.Rows (I) (4)));
            function A (K : Natural) return Real
            is (Real (C.Args.Element (K)));
            Ok     : Boolean := False;
            E      : Error;
            X      : Long_Float := 0.0;
            Hit    : Boolean := True;
         begin
            if F = "naca4_nodes" then
               declare
                  Colon : constant Natural :=
                    Ada.Strings.Unbounded.Index
                      (To_Unbounded_String (Method), ":");
                  Cnt   : constant Natural :=
                    Natural'Value (Method (Colon + 1 .. Method'Last));
                  Edge  : constant Trailing_Edge :=
                    (if Method (Method'First) = 'o' then Open else Closed);
                  Out_N : Nd.Real_Array (0 .. 2 * (Cnt + 1) - 1) :=
                    [others => 0.0];
               begin
                  Nd.Naca4_Nodes (A (0), A (1), A (2), Edge, Out_N, Ok, E);
                  X := Long_Float (Out_N (Idx));
                  Nodes_Rows := Nodes_Rows + 1;
               end;
            else
               Hit := False;
            end if;
            if Hit then
               declare
                  Msg : constant String :=
                    Check
                      (C,
                       X,
                       (if Ok then "" else Image (E)),
                       Long_Float (Real'Epsilon));
               begin
                  Assert (Msg = "", Msg);
               end;
            end if;
         end;
      end loop;
      Assert (Nodes_Rows = 52, "row counts");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  The replay of the hess_smith rows: the alpha, then the nodes; the
   --  index 0 to 2 are the three results, 3 + i is cp (i).
   generic
      type Real is digits <>;
   procedure Hess_Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Hess_Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package Pn is new Ricemath_Aero_Basic.Panel (Real);
      Tab  : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Hits : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C     : constant Row := To_Row (Tab, I);
            Idx   : constant Natural :=
              Natural'Value (To_String (Tab.Rows (I) (4)));
            Count : constant Natural := Natural (C.Args.Length) - 1;
            Pcnt  : constant Natural :=
              (if Count / 2 >= 1 then Count / 2 - 1 else 0);
            Pts   : Pn.Real_Array (0 .. Count - 1) := [others => 0.0];
            Wk    : Pn.Real_Array (0 .. (Pcnt + 1) * (Pcnt + 2) - 1) :=
              [others => 0.0];
            Cpv   : Pn.Real_Array (0 .. Pcnt - 1) := [others => 0.0];
            Res   : Pn.Result_Array;
            Ok    : Boolean := False;
            E     : Error;
            X     : Long_Float := 0.0;
         begin
            if To_String (C.Func) = "hess_smith" then
               Hits := Hits + 1;
               for K in Pts'Range loop
                  Pts (K) := Real (C.Args.Element (K + 1));
               end loop;
               Pn.Hess_Smith
                 (Pts, Real (C.Args.Element (0)), Wk, Cpv, Res, Ok, E);
               if Ok then
                  X :=
                    (if Idx <= 2
                     then Long_Float (Res (Idx))
                     else Long_Float (Cpv (Idx - 3)));
               end if;
               declare
                  Msg : constant String :=
                    Check
                      (C,
                       X,
                       (if Ok then "" else Image (E)),
                       Long_Float (Real'Epsilon));
               begin
                  Assert (Msg = "", Msg);
               end;
            end if;
         end;
      end loop;
      Assert (Hits = 56, "hess_smith rows:" & Hits'Image);
   end Hess_Replay;
   procedure Hess_Float is new Hess_Replay (Float);
   procedure Hess_Long is new Hess_Replay (Long_Float);

   --  The invalid inputs of Hess_Smith, each with the error of its name.
   procedure Hess_Invalid (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package Pn is new Ricemath_Aero_Basic.Panel (Long_Float);
      Square : constant Pn.Real_Array :=
        [1.0, 0.0, 0.5, -0.1, 0.0, 0.0, 0.5, 0.1, 1.0, 0.0];
      Wk     : Pn.Real_Array (0 .. 29) := [others => 0.0];
      Cpv    : Pn.Real_Array (0 .. 3) := [others => 0.0];
      Short  : constant Pn.Real_Array (0 .. 5) := [others => 0.0];
      Res    : Pn.Result_Array;
      Ok     : Boolean;
      E      : Error;
      procedure Want (Msg : String) is
      begin
         Assert (not Ok and then Image (E) = Msg, Msg);
      end Want;
   begin
      Pn.Hess_Smith (Short, 0.0, Wk, Cpv, Res, Ok, E);
      Want ("InvalidInput:nodes");
      Pn.Hess_Smith (Square, 0.0, Wk (0 .. 28), Cpv, Res, Ok, E);
      Want ("InvalidInput:work");
      Pn.Hess_Smith (Square, 0.0, Wk, Cpv (0 .. 2), Res, Ok, E);
      Want ("InvalidInput:cp");
      Pn.Hess_Smith (Square, 0.0, Wk, Cpv, Res, Ok, E);
      Assert (Ok, "valid 5-point square");
   end Hess_Invalid;

   --  Ports of the Rust tests of nodes.rs (f64).
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package Nd is new Ricemath_Aero_Basic.Nodes (Long_Float);
      Nan   : constant Long_Float := Floats ("nan").First_Element;
      Ok    : Boolean;
      E     : Error;
      procedure Want (Name : String) is
      begin
         Assert (not Ok and then Image (E) = "InvalidInput:" & Name, Name);
      end Want;
      N     : constant := 24;
      Out_N : Nd.Real_Array (0 .. 2 * (N + 1) - 1) := [others => 7.0];
      Short : Nd.Real_Array (0 .. 5) := [others => 0.0];
   begin
      --  Nodes: symmetric geometry, then the order of the checks.
      Nd.Naca4_Nodes (0.0, 0.0, 0.12, Open, Out_N, Ok, E);
      Assert
        (Ok
         and then Out_N (0) = 1.0
         and then Out_N (2 * N) = 1.0
         and then Out_N (N) = 0.0
         and then Out_N (N + 1) = 0.0,
         "symmetric nodes");
      for I in 0 .. N loop
         Assert
           (Out_N (2 * I) = Out_N (2 * (N - I))
            and then Out_N (2 * I + 1) = -Out_N (2 * (N - I) + 1),
            "symmetry");
      end loop;
      Nd.Naca4_Nodes (0.0, 0.0, 0.12, Open, Short, Ok, E);
      Want ("out");
      Nd.Naca4_Nodes (0.0, 0.0, 1.01, Open, Out_N, Ok, E);
      Want ("t");
      Nd.Naca4_Nodes (0.0, 1.0, 0.12, Open, Out_N, Ok, E);
      Want ("p");
      Nd.Naca4_Nodes (0.51, 0.0, 0.12, Open, Out_N, Ok, E);
      Want ("m");
      Nd.Naca4_Nodes (Nan, Nan, Nan, Open, Short, Ok, E);
      Want ("m");
   end Rust_Tests;

   overriding
   function Name (T : Panel_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Nodes");
   end Name;

   overriding
   procedure Register_Tests (T : in out Panel_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "nodes replay f64");
      Register_Routine (T, Replay_Float'Access, "nodes replay f32");
      Register_Routine (T, Rust_Tests'Access, "nodes Rust tests");
      Register_Routine (T, Hess_Long'Access, "hess_smith replay f64");
      Register_Routine (T, Hess_Float'Access, "hess_smith replay f32");
      Register_Routine (T, Hess_Invalid'Access, "hess_smith invalid input");
   end Register_Tests;
end Panel_Tests;
