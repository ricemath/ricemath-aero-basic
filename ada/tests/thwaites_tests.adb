with AUnit.Assertions; use AUnit.Assertions;
with Ada.Text_IO;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Unchecked_Conversion;
with Interfaces;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Thwaites;

package body Thwaites_Tests is
   function Decode is new Ada.Unchecked_Conversion
     (Interfaces.Unsigned_64, Long_Float);

   --  Given native Rust results, both Ada types must match values and errors.
   --  Uses the gate's existing Rust replay output, never typed fixture values.
   generic
      type Real is digits <>;
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Replay (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package B is new Ricemath_Aero_Basic.Thwaites (Real);
      File : Ada.Text_IO.File_Type;
      Hits : array (18 .. 27) of Natural := [others => 0];
      type Fields is array (Natural range <>) of Unbounded_String;
      function Split (Text : String; Sep : Character) return Fields is
         Count : Natural := 1;
      begin
         for C of Text loop
            if C = Sep then
               Count := Count + 1;
            end if;
         end loop;
         declare
            Parts : Fields (0 .. Count - 1);
            K : Natural := 0;
         begin
            for C of Text loop
               if C = Sep then
                  K := K + 1;
               else
                  Append (Parts (K), C);
               end if;
            end loop;
            return Parts;
         end;
      end Split;
      function Value (Text : Unbounded_String) return Long_Float is
      begin
         return Decode
           (Interfaces.Unsigned_64'Value ("16#" & To_String (Text) & "#"));
      end Value;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File,
                        "target/perl/fixture_results.tsv");
      while not Ada.Text_IO.End_Of_File (File) loop
         declare
            F : constant Fields := Split (Ada.Text_IO.Get_Line (File), ASCII.HT);
         begin
            if F'Length = 8 and then F (0) = "R"
              and then F (1) = (if Real'Digits < 7 then "f32" else "f64")
            then
               declare
                  N : constant Natural := Natural'Value (To_String (F (2)));
               begin
                  if N in Hits'Range then
                     declare
                        Args : constant Fields := Split (To_String (F (4)), ',');
                        function A (K : Natural) return Real
                        is (Real (Value (Args (K))));
                        V : Real;
                        Ok : Boolean;
                        E : Error;
                        Status : constant Natural :=
                          Natural'Value (To_String (F (6)));
                     begin
                        case N is
                           when 18 =>
                              declare
                                 Count : constant Natural := (Args'Length - 1) / 2;
                                 X, U : B.Real_Array (1 .. Count);
                              begin
                                 for K in X'Range loop
                                    X (K) := A (K);
                                    U (K) := A (Count + K);
                                 end loop;
                                 B.Thwaites_Theta (X, U, A (0), V, Ok, E);
                              end;
                           when 19 => B.Thwaites_Lambda (A (0), A (1), A (2), V, Ok, E);
                           when 20 => B.Thwaites_L_Cb (A (0), V, Ok, E);
                           when 21 => B.Thwaites_H_Cb (A (0), V, Ok, E);
                           when 22 => B.Kp_Delta_Star_Ratio (A (0), V, Ok, E);
                           when 23 => B.Kp_Theta_Ratio (A (0), V, Ok, E);
                           when 24 => B.Kp_Wall_Shear_Parameter (A (0), V, Ok, E);
                           when 25 => B.Head_H1_Cb (A (0), V, Ok, E);
                           when 26 => B.Head_Entrainment_F_Cb (A (0), V, Ok, E);
                           when 27 => B.Ludwieg_Tillmann_Cf (A (0), A (1), V, Ok, E);
                           when others => null;
                        end case;
                        Assert (Ok = (Status = 0), "Rust status " & To_String (F (3)));
                        if Ok then
                           declare
                              Want : constant Long_Float := Value (F (5));
                           begin
                              Assert
                                (abs (Long_Float (V) - Want) <=
                                   64.0 * Long_Float (Real'Epsilon) * abs Want,
                                 "Rust value " & To_String (F (3)));
                           end;
                        elsif Status mod 256 = 1 then
                           Assert (E.Kind = Invalid_Input and then
                                     E.Name (1 .. E.Name_Length) = To_String (F (7)),
                                   "Rust invalid field");
                        else
                           Assert (E.Kind = Not_Finite, "Rust overflow");
                        end if;
                        Hits (N) := Hits (N) + 1;
                     end;
                  end if;
               end;
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (File);
      for H of Hits loop
         Assert (H >= 1, "each boundary-layer function replayed");
      end loop;
   end Replay;
   procedure Replay_Float is new Replay (Float);
   procedure Replay_Long is new Replay (Long_Float);

   overriding function Name (T : Thwaites_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Thwaites");
   end Name;
   overriding procedure Register_Tests (T : in out Thwaites_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Replay_Float'Access, "boundary layers Rust replay f32");
      Register_Routine (T, Replay_Long'Access, "boundary layers Rust replay f64");
   end Register_Tests;
end Thwaites_Tests;
