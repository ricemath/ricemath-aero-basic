with AUnit.Assertions; use AUnit.Assertions;
with Ada.Text_IO;
with Ada.Strings.Fixed;
with Ada.Unchecked_Conversion;
with Interfaces;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Thwaites;
with Ricemath_Aero_Basic.Float_Ops;
package body Thwaites_Tests is
   function Decode is new Ada.Unchecked_Conversion (Interfaces.Unsigned_64, Long_Float);
   function Field (S : String; N : Natural; Sep : Character := ASCII.HT) return String is
      First : Positive := S'First;
      Last : Natural;
   begin
      for K in 0 .. N loop
         Last := Ada.Strings.Fixed.Index (S, "" & Sep, First);
         if K = N then
            return S (First .. (if Last = 0 then S'Last else Last - 1));
         end if;
         First := Last + 1;
      end loop;
      raise Program_Error;
   end Field;
   function Value (S : String) return Long_Float is
     (Decode (Interfaces.Unsigned_64'Value ("16#" & S & "#")));
   --  Given Rust results and domain edges, both Ada types preserve the contract.
   generic
      type Real is digits <>;
   procedure Check (T : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Check (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      package B is new Ricemath_Aero_Basic.Thwaites (Real);
      package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
      File : Ada.Text_IO.File_Type;
      Hits : array (18 .. 27) of Boolean := [others => False];
      V : Real;
      Ok : Boolean;
      E : Error;
      Nan : constant Real := Ops.Ln (-1.0);
      Inf : constant Real := Ops.Ln (0.0);
      X : B.Real_Array (3 .. 5) := [0.0, 0.5, 1.0];
      U : B.Real_Array (7 .. 9) := [others => 2.0];
      procedure Scalar (N : Positive; A : Real) is
      begin
         case N is
            when 20 => B.Thwaites_L_Cb (A, V, Ok, E);
            when 21 => B.Thwaites_H_Cb (A, V, Ok, E);
            when 22 => B.Kp_Delta_Star_Ratio (A, V, Ok, E);
            when 23 => B.Kp_Theta_Ratio (A, V, Ok, E);
            when 24 => B.Kp_Wall_Shear_Parameter (A, V, Ok, E);
            when 25 => B.Head_H1_Cb (A, V, Ok, E);
            when others => B.Head_Entrainment_F_Cb (A, V, Ok, E);
         end case;
      end Scalar;
      procedure Invalid_Field (Name : String) is
      begin
         Assert (not Ok and then E.Kind = Invalid_Input and then
                   E.Name (1 .. E.Name_Length) = Name, "invalid " & Name);
      end Invalid_Field;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, "target/perl/fixture_results.tsv");
      while not Ada.Text_IO.End_Of_File (File) loop
         declare
            S : constant String := Ada.Text_IO.Get_Line (File);
            N : constant Natural := (if Field (S, 0) = "R" then Natural'Value (Field (S, 2)) else 0);
            function A (K : Natural) return Real is (Real (Value (Field (Field (S, 4), K, ','))));
         begin
            if Field (S, 0) = "R" and then N in Hits'Range and then
              Field (S, 1) = (if Real'Digits < 7 then "f32" else "f64") then
               case N is
                  when 18 =>
                     --  The Rust replay case supplies three stations and speeds.
                     B.Thwaites_Theta ([A (1), A (2), A (3)], [A (4), A (5), A (6)], A (0), V, Ok, E);
                  when 19 => B.Thwaites_Lambda (A (0), A (1), A (2), V, Ok, E);
                  when 27 => B.Ludwieg_Tillmann_Cf (A (0), A (1), V, Ok, E);
                  when others => Scalar (N, A (0));
               end case;
               Assert (Ok and then Field (S, 6) = "0", "Rust status");
               Assert (abs (Long_Float (V) - Value (Field (S, 5))) <=
                         64.0 * Long_Float (Real'Epsilon) * abs Value (Field (S, 5)), "Rust value");
               Hits (N) := True;
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (File);
      for H of Hits loop Assert (H, "each built function replayed"); end loop;
      B.Thwaites_Theta (X, U, 1.0E-5, V, Ok, E);
      Assert (Ok, "independent vector bounds");
      for N in 20 .. 26 loop
         Scalar (N, Nan); Assert (not Ok, "NaN rejected");
         Scalar (N, Inf); Assert (not Ok, "infinity rejected");
         if N <= 24 then
            Scalar (N, (if N <= 21 then -0.09 else -12.0)); Assert (Ok, "lower edge");
            Scalar (N, (if N <= 21 then 0.1 else 12.0)); Assert (Ok, "upper edge");
            Scalar (N, -13.0); Invalid_Field ("lambda");
            Scalar (N, 13.0); Invalid_Field ("lambda");
         else
            Scalar (N, (if N = 25 then 1.1 else 3.0));
            Invalid_Field ((if N = 25 then "h" else "h1"));
         end if;
      end loop;
      B.Thwaites_Theta (X, U (7 .. 8), 0.0, V, Ok, E); Invalid_Field ("nu");
      B.Thwaites_Theta (X, U (7 .. 8), 1.0E-5, V, Ok, E); Invalid_Field ("x");
      X := [0.0, 0.5, 0.5];
      B.Thwaites_Theta (X, U, 1.0E-5, V, Ok, E); Invalid_Field ("x");
      X := [0.0, 0.5, 1.0]; U (7) := 0.0;
      B.Thwaites_Theta (X, U, 1.0E-5, V, Ok, E); Invalid_Field ("u");
      U := [others => Real'Last];
      B.Thwaites_Theta (X, U, 1.0E-5, V, Ok, E);
      Assert (not Ok and then E.Kind = Not_Finite, "theta overflow");
      B.Thwaites_Lambda (-1.0, 0.0, Nan, V, Ok, E); Invalid_Field ("theta");
      B.Thwaites_Lambda (0.0, 0.0, Nan, V, Ok, E); Invalid_Field ("nu");
      B.Thwaites_Lambda (0.0, 1.0, Nan, V, Ok, E); Invalid_Field ("dudx");
      B.Thwaites_Lambda (Real'Last, 1.0, 1.0, V, Ok, E);
      Assert (not Ok and then E.Kind = Not_Finite, "lambda overflow");
      B.Head_H1_Cb (1.6, V, Ok, E); Assert (Ok, "head join");
      B.Head_H1_Cb (1.7, V, Ok, E); Assert (Ok, "head upper piece");
      B.Ludwieg_Tillmann_Cf (Nan, Inf, V, Ok, E); Invalid_Field ("h");
      B.Ludwieg_Tillmann_Cf (1.0, 0.0, V, Ok, E); Invalid_Field ("h");
      B.Ludwieg_Tillmann_Cf (1.4, 0.0, V, Ok, E); Invalid_Field ("re_theta");
   end Check;
   procedure Check_Float is new Check (Float);
   procedure Check_Long is new Check (Long_Float);
   overriding function Name (T : Thwaites_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin return AUnit.Format ("Thwaites"); end Name;
   overriding procedure Register_Tests (T : in out Thwaites_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Check_Float'Access, "boundary layers Rust replay and edges f32");
      Register_Routine (T, Check_Long'Access, "boundary layers Rust replay and edges f64");
   end Register_Tests;
end Thwaites_Tests;
