with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader; use Fixture_Reader;
with Fixture_Replay; use Fixture_Replay;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Thin_Airfoil;

package body Thin_Tests is
   Pi : constant Long_Float := 3.141592653589793;

   function Image (E : Error) return String
   is (case E.Kind is
         when Invalid_Input => "InvalidInput:" & E.Name (1 .. E.Name_Length),
         when Singular => "Singular",
         when Not_Finite => "NotFinite",
         when Not_Converged => "NotConverged");

   --  The replay of the thin_naca4 and thin_naca4_fourier rows.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Thin_Airfoil (Real);
      Tab  : constant Table :=
        Read
          ("tests/fixtures/"
           & (if Real'Digits < 7 then "cases_f32.tsv" else "cases.tsv"));
      Four : Natural := 0;
      Sect : Natural := 0;
   begin
      for I in 0 .. Natural (Tab.Rows.Length) - 1 loop
         declare
            C   : constant Row := To_Row (Tab, I);
            F   : constant String := To_String (C.Func);
            Idx : constant Natural :=
              Natural'Value (To_String (Tab.Rows (I) (4)));
            function Arg (K : Natural) return Real
            is (Real (C.Args.Element (K)));
            Ok  : Boolean := False;
            E   : Error;
            X   : Long_Float := 0.0;
            Q   : A.Quad;
            V   : Real := 0.0;
            Hit : Boolean := True;
         begin
            if F = "thin_naca4" then
               A.Thin_Naca4 (Arg (0), Arg (1), Arg (2), Q, Ok, E);
               X := Long_Float (Q (Idx));
               Sect := Sect + 1;
            elsif F = "thin_naca4_fourier" then
               declare
                  Method : constant String := To_String (Tab.Rows (I) (1));
               begin
                  A.Thin_Naca4_Fourier
                    (Arg (0), Arg (1),
                     Natural'Value (Method (Method'First + 2 .. Method'Last)),
                     V, Ok, E);
               end;
               X := Long_Float (V);
               Four := Four + 1;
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
      Assert (Sect = 107 and Four = 29, "row counts" & Sect'Image & Four'Image);
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   --  Ports of the Rust tests of the module.
   procedure Rust_Tests (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package A is new Ricemath_Aero_Basic.Thin_Airfoil (Long_Float);
      Ok  : Boolean;
      E   : Error;
      Q   : A.Quad;
      Z   : A.Quad;
      Mid : A.Quad;
      Hi  : A.Quad;
      V   : Long_Float;
      Nan : constant Long_Float := Floats ("nan").First_Element;
      Tol : constant Long_Float := 8.0 * 2.0 ** (-52);
      Ps     : constant array (1 .. 3) of Long_Float := [0.0, 0.4, 0.95];
      Alphas : constant array (1 .. 4) of Long_Float :=
        [0.0, 0.05, -0.1, 0.4];
      Orders : constant array (1 .. 5) of Natural :=
        [1, 7, 64, 200, 100_000];
      procedure Want (Name : String) is
      begin
         Assert (not Ok and then Image (E) = "InvalidInput:" & Name, Name);
      end Want;
   begin
      --  Flat plate: no camber loading.
      for P of Ps loop
         for Al of Alphas loop
            A.Thin_Naca4 (0.0, P, Al, Q, Ok, E);
            Assert
              (Ok and Q (0) = 0.0 and Q (3) = 0.0
               and abs (Q (1) - (Pi + Pi) * Al) <= Tol,
               "flat plate");
         end loop;
         for N of Orders loop
            A.Thin_Naca4_Fourier (0.0, P, N, V, Ok, E);
            Assert (Ok and V = 0.0, "flat plate fourier");
         end loop;
      end loop;
      --  Lift is linear in alpha; the quarter-chord moment is fixed.
      A.Thin_Naca4 (0.02, 0.4, 0.0, Z, Ok, E);
      A.Thin_Naca4 (0.02, 0.4, 0.05, Mid, Ok, E);
      A.Thin_Naca4 (0.02, 0.4, 0.1, Hi, Ok, E);
      Assert
        (abs (Z (3) - Mid (3)) <= Tol and abs (Z (3) - Hi (3)) <= Tol
         and abs ((Hi (1) - Mid (1)) - (Mid (1) - Z (1))) <= Tol
         and abs ((Mid (1) - Z (1)) - (Pi + Pi) * 0.05) <= Tol,
         "linear lift");
      --  cm_le = cm_c4 - cl / 4.
      Assert (abs (Mid (2) - (Mid (3) - Mid (1) / 4.0)) <= 1.0E-14, "cm_le");
      --  NACA 2412: zero-lift angle about -2.077 degrees.
      Assert (abs (Z (0) * 180.0 / Pi + 2.077) <= 1.0E-3, "NACA 2412");
      --  The first bad argument is named.
      A.Thin_Naca4 (0.02, 0.0, 0.1, Q, Ok, E);
      Want ("p");
      A.Thin_Naca4 (0.02, 0.4, Nan, Q, Ok, E);
      Want ("alpha");
      A.Thin_Naca4_Fourier (0.02, 0.4, 0, V, Ok, E);
      Want ("n");
      A.Thin_Naca4 (Nan, 0.0, Nan, Q, Ok, E);
      Want ("m");
      A.Thin_Naca4_Fourier (0.02, 0.4, 100_001, V, Ok, E);
      Want ("n");
      A.Thin_Naca4_Fourier (0.02, 0.4, 100_000, V, Ok, E);
      Assert (Ok, "n = 100000");
      --  The gap uses the direct form at a break angle of exactly 1, and the
      --  series just below 1.
      Assert (A.Gap_Direct (1.0) /= A.Gap_Series (1.0), "forms differ");
      Assert (A.Gap (1.0) = A.Gap_Direct (1.0), "direct at 1");
      Assert
        (A.Gap (Long_Float'Pred (1.0)) = A.Gap_Series (Long_Float'Pred (1.0)),
         "series below 1");
   end Rust_Tests;

   --  The f32 Fourier value keeps its accuracy at high orders.
   procedure F32_Orders (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package AF is new Ricemath_Aero_Basic.Thin_Airfoil (Float);
      package AL is new Ricemath_Aero_Basic.Thin_Airfoil (Long_Float);
      Ok  : Boolean;
      E   : Error;
      G   : Float;
      Ref : Long_Float;
      Ms    : constant array (1 .. 3) of Float := [0.06, 0.09, 0.02];
      Ps32  : constant array (1 .. 3) of Float := [0.1, 0.9, 0.4];
      Highs : constant array (1 .. 3) of Natural := [37, 200, 100_000];
   begin
      for K in Ms'Range loop
         for N of Highs loop
            AL.Thin_Naca4_Fourier
              (Long_Float (Ms (K)), Long_Float (Ps32 (K)), N, Ref, Ok, E);
            AF.Thin_Naca4_Fourier (Ms (K), Ps32 (K), N, G, Ok, E);
            Assert
              (Ok and abs (Long_Float (G) - Ref)
                      <= 64.0 * 2.0 ** (-23) * abs (Ref),
               "f32 order" & N'Image);
         end loop;
      end loop;
   end F32_Orders;

   overriding
   function Name (T : Thin_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Thin airfoil");
   end Name;

   overriding
   procedure Register_Tests (T : in out Thin_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Long'Access, "thin replay f64");
      Register_Routine (T, Replay_Float'Access, "thin replay f32");
      Register_Routine (T, Rust_Tests'Access, "thin Rust tests");
      Register_Routine (T, F32_Orders'Access, "thin f32 high orders");
   end Register_Tests;
end Thin_Tests;
