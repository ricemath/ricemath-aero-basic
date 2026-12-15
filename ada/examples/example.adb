with Ada.Characters.Latin_1;
with Ada.Long_Float_Text_IO;
with Ada.Strings.Fixed;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Linalg;
with Ricemath_Aero_Basic.Naca4;

package body Example is
   package Naca4 is new Ricemath_Aero_Basic.Naca4 (Long_Float);
   package Linalg is new Ricemath_Aero_Basic.Linalg (Long_Float);

   function Fmt (X : Long_Float) return String is
      Text : String (1 .. 24);
   begin
      Ada.Long_Float_Text_IO.Put (Text, X, Aft => 6, Exp => 0);
      return Ada.Strings.Fixed.Trim (Text, Ada.Strings.Both);
   end Fmt;

   --  The surface points at x = 0.3 of a NACA 2412, or the error text.
   function Surface_Line (T : Long_Float) return String is
      Q  : Naca4.Quad;
      Ok : Boolean;
      E  : Error;
   begin
      Naca4.Surface (0.02, 0.4, T, 0.3, Open, Q, Ok, E);
      if not Ok then
         return Message (E);
      end if;
      return Fmt (Q (0)) & " " & Fmt (Q (1)) & " " & Fmt (Q (2)) & " " & Fmt (Q (3));
   end Surface_Line;

   --  Solves 2 x + y = 3 and x + 3 y = 5.
   function Solve_Line return String is
      A  : Linalg.Real_Array (0 .. 5) := [2.0, 1.0, 3.0, 1.0, 3.0, 5.0];
      Ok : Boolean;
      E  : Error;
   begin
      Linalg.Solve_Dense (A, 2, Ok, E);
      if not Ok then
         return Message (E);
      end if;
      return Fmt (A (2)) & " " & Fmt (A (5));
   end Solve_Line;

   function Output return String is
      Lf : constant Character := Ada.Characters.Latin_1.LF;
   begin
      return Surface_Line (0.12) & Lf & Solve_Line & Lf & Surface_Line (1.5);
   end Output;
end Example;
