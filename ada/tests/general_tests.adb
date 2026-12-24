with AUnit.Assertions; use AUnit.Assertions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader; use Fixture_Reader;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.General;
package body General_Tests is
   function Split (S : String; Sep : Character) return Field_Vectors.Vector is
      V : Field_Vectors.Vector;
      Start : Positive := S'First;
   begin
      for I in S'Range loop
         if S (I) = Sep then
            V.Append (To_Unbounded_String (S (Start .. I - 1))); Start := I + 1;
         end if;
      end loop;
      V.Append (To_Unbounded_String (S (Start .. S'Last))); return V;
   end Split;
   generic
      type Real is digits <>;
   procedure Replay;
   procedure Replay is
      package G is new Ricemath_Aero_Basic.General (Real);
      Tab : constant Table := Read ("tests/data/lifting_line_general.tsv");
      Vlm : constant Table := Read ("tests/data/vlm_general.tsv");
      Hits : Natural := 0;
   begin
      for Fields of Tab.Rows loop
         declare
            Args : constant Float_Vectors.Vector := Floats (To_String (Fields (3)));
            N : constant Natural := Natural (Args.Length) - 4;
            Alpha : G.Real_Array (0 .. N - 1);
            Work : G.Real_Array (0 .. N * (N + 1) + 1) := [others => 123.0];
            Result : G.Triple;
            Ok : Boolean;
            E : Error;
            Index : constant Natural := Natural'Value (To_String (Fields (4)));
            Want : constant Long_Float := Long_Float'Value (To_String (Fields (5)));
            K : constant Long_Float := Long_Float'Value (To_String (Fields (7)));
            function Curve (Station : Natural; Angle : Real) return Real is
               pragma Unreferenced (Station);
            begin
               return Real (Args.Element (2)) * Angle / (1.0 + Real (Args.Element (3)) * Angle * Angle);
            end Curve;
         begin
            for J in Alpha'Range loop Alpha (J) := Real (Args.Element (J + 4)); end loop;
            if To_String (Fields (0)) = "lifting_line_general" then
               G.Lifting_Line_General (Real (Args.Element (0)), Real (Args.Element (1)), Alpha, Real (Args.Element (2)), Work, Result, Ok, E);
            else
               G.Lifting_Line_Nonlinear (Real (Args.Element (0)), Real (Args.Element (1)), Alpha, Curve'Access,
                 [0.025, Real'Epsilon * 0.5], 20000, Work, Result, Ok, E);
            end if;
            Assert (Ok, Message (E));
            Assert (abs (Long_Float (Result (Index)) - Want) <= K * Long_Float (Real'Epsilon) * Long_Float'Max (0.01, abs Want), "lifting line reference");
            Assert (Work (Work'Last) = 123.0, "workspace tail"); Hits := Hits + 1;
         end;
      end loop;
      Assert (Hits = 63, "lifting line count"); Hits := 0;
      for Fields of Vlm.Rows loop
         if Real'Digits >= 7 or else To_String (Fields (1)) /= "converge_16" then
            declare
               Args : constant Field_Vectors.Vector := Split (To_String (Fields (2)), ',');
               function A (I : Natural) return Real is (Real'Value (To_String (Args.Element (I))));
               N : constant Natural := Natural'Value (To_String (Args.Element (5)));
               M : constant Natural := Natural'Value (To_String (Args.Element (6)));
               Slopes : constant Field_Vectors.Vector := Split (To_String (Args.Element (10)), ';');
               Count : constant Natural := (if To_String (Args.Element (10)) = "-" then 0 else Natural (Slopes.Length));
               Options : G.Vlm_Options (Count);
               Work : G.Real_Array (0 .. N * M * (N * M + 1) - 1) := [others => 0.0];
               Result : G.Triple;
               Ok : Boolean;
               E : Error;
               Index : constant Natural := Natural'Value (To_String (Fields (3)));
               Want : constant Long_Float := Long_Float'Value (To_String (Fields (4)));
               Tol : constant Long_Float := (if Real'Digits < 7 then 2.0E-3 else 1.0E-10);
            begin
               Options.Dihedral := A (4); Options.Moment_Ref := [A (8), A (9)];
               if To_String (Args.Element (7)) = "cosine" then Options.Strip_Spacing := G.Cosine; end if;
               for I in 1 .. Count loop Options.Camber_Slope (I) := Real'Value (To_String (Slopes (I - 1))); end loop;
               G.Vlm_General (A (0), A (1), A (2), A (3), N, M, Work, Result, Ok, E, Options);
               Assert (Ok, Message (E));
               Assert (abs (Long_Float (Result (Index)) - Want) < Tol * Long_Float'Max (1.0E-3, abs Want), "vlm reference"); Hits := Hits + 1;
            end;
         end if;
      end loop;
      Assert (Hits = (if Real'Digits < 7 then 27 else 30), "vlm count");
      declare
         Work : G.Real_Array (0 .. 11) := [others => 0.0];
         Result : G.Triple;
         Ok : Boolean;
         E : Error;
         function Curve (Station : Natural; Angle : Real) return Real is
            pragma Unreferenced (Station);
         begin return 6.0 * Angle; end Curve;
         function Broken (Station : Natural; Angle : Real) return Real is
            
         begin return Angle / Real (Station - Station); end Broken;
      begin
         G.Lifting_Line_General (0.0, 1.0, [0.1], 6.0, Work, Result, Ok, E);
         Assert (not Ok and E.Kind = Invalid_Input, "linear invalid");
         G.Vlm_General (8.0, 1.0, 0.0, 0.1, 3, 1, Work, Result, Ok, E);
         Assert (not Ok and E.Kind = Invalid_Input, "vlm invalid");
         G.Lifting_Line_Nonlinear (8.0, 1.0, [0.1], Curve'Access, [0.0, 1.0E-10], 100, Work, Result, Ok, E);
         Assert (not Ok and E.Kind = Invalid_Input, "nonlinear invalid");
         G.Lifting_Line_Nonlinear (8.0, 1.0, [0.1], Broken'Access, [0.1, 1.0E-10], 100, Work, Result, Ok, E);
         Assert (not Ok and E.Kind = Not_Finite, "callback exception");
      end;
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);
   procedure Run (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin Replay_Float; Replay_Long; end Run;
end General_Tests;
