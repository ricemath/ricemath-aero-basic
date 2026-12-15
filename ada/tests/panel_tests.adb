with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Nodes;
with Ricemath_Aero_Basic.Panel;

package body Panel_Tests is
   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input =>
           "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular => "Singular",
         when Not_Finite => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the naca4_nodes and hess_smith rows.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package Nd is new Ricemath_Aero_Basic.Nodes (Real);
      package Pn is new Ricemath_Aero_Basic.Panel (Real);
      Tab : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Nodes_Rows, Panel_Rows : Natural := 0;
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
            elsif F = "hess_smith" then
               declare
                  Pts  : constant Natural := (Natural (C.Args.Length) - 1) / 2;
                  N    : constant Natural := Natural'Max (Pts, 1) - 1;
                  Nds  : Pn.Real_Array (0 .. 2 * Pts - 1);
                  Work : Pn.Real_Array (0 .. (N + 1) * (N + 2) - 1) :=
                    [others => 0.0];
                  Cp   : Pn.Real_Array (0 .. N - 1) := [others => 0.0];
                  R    : Pn.Triple;
               begin
                  for K in Nds'Range loop
                     Nds (K) := A (K + 1);
                  end loop;
                  Pn.Hess_Smith (Nds, A (0), Work, Cp, R, Ok, E);
                  X :=
                    Long_Float
                      (if Idx < 3 then R (Idx)
                       elsif Idx - 3 < N then Cp (Idx - 3)
                       else 0.0);
                  Panel_Rows := Panel_Rows + 1;
               end;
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
            end if;
         end;
      end loop;
      Assert (Nodes_Rows = 52 and then Panel_Rows = 56, "row counts");
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Ports of the Rust tests of nodes.rs and panel.rs (f64).
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package Nd is new Ricemath_Aero_Basic.Nodes (Long_Float);
      package Pn is new Ricemath_Aero_Basic.Panel (Long_Float);
      Nan   : constant Long_Float := Floats ("nan").First_Element;
      Ok    : Boolean;
      E     : Error;
      procedure Want (Name : String) is
      begin
         Assert (not Ok and then Image (E) = "InvalidInput:" & Name, Name);
      end Want;
      N     : constant := 24;
      Out_N : Nd.Real_Array (0 .. 2 * (N + 1) - 1) := [others => 7.0];
      Empty : Pn.Real_Array (1 .. 0);
      Nds   : Pn.Real_Array (0 .. 2 * 41 - 1) := [others => 0.0];
      Work  : Pn.Real_Array (0 .. 41 * 42 - 1) := [others => 0.0];
      Cp    : Pn.Real_Array (0 .. 39) := [others => 0.0];
      R     : Pn.Triple;
      Short : Nd.Real_Array (0 .. 5) := [others => 0.0];
   begin
      --  Nodes: symmetric geometry, then the order of the checks.
      Nd.Naca4_Nodes (0.0, 0.0, 0.12, Open, Out_N, Ok, E);
      Assert
        (Ok and then Out_N (0) = 1.0 and then Out_N (2 * N) = 1.0
         and then Out_N (N) = 0.0 and then Out_N (N + 1) = 0.0,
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
      --  Panel: a symmetric section has no lift at zero alpha; input order.
      declare
         Flat : Nd.Real_Array (0 .. 81);
      begin
         Nd.Naca4_Nodes (0.0, 0.4, 0.12, Closed, Flat, Ok, E);
         Assert (Ok, "40 panels");
         for K in Flat'Range loop
            Nds (K) := Flat (K);
         end loop;
      end;
      Pn.Hess_Smith (Nds, 0.0, Work, Cp, R, Ok, E);
      Assert
        (Ok and then abs R (0) < 1.0E-12 and then abs R (1) < 1.0E-12,
         "no lift at zero alpha");
      Pn.Hess_Smith (Nds (0 .. 5), Nan, Work, Cp, R, Ok, E);
      Want ("nodes");
      Pn.Hess_Smith (Nds, Nan, Work, Cp, R, Ok, E);
      Want ("alpha");
      Pn.Hess_Smith (Nds, 0.0, Empty, Cp, R, Ok, E);
      Want ("work");
      Pn.Hess_Smith (Nds, 0.0, Work, Empty, R, Ok, E);
      Want ("cp");
   end Rust_Tests;

   overriding
   function Name (T : Panel_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Panel");
   end Name;

   overriding
   procedure Register_Tests (T : in out Panel_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "nodes panel replay f64");
      Register_Routine (T, Replay_Float'Access, "nodes panel replay f32");
      Register_Routine (T, Rust_Tests'Access, "nodes panel Rust tests");
   end Register_Tests;
end Panel_Tests;
