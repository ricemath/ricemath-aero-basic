with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Naca4;

package body Ricemath_Aero_Basic.Nodes
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package N4 is new Ricemath_Aero_Basic.Naca4 (Real);
   Pi : constant Real := Real (Long_Float'(3.141592653589793));

   procedure Naca4_Nodes
     (M, P, T   : Real;
      Edge      : Trailing_Edge;
      Out_Nodes : in out Real_Array;
      Ok        : out Boolean;
      E         : out Error)
   is
      Count : constant Integer := Out_Nodes'Length / 2 - 1;
      Q     : N4.Quad;
      F     : constant Natural := Out_Nodes'First;
   begin
      N4.Check_Mp (M, P, Ok, E);
      if Ok then
         Ops.Check_Positive ("t", T, Ok, E);
      end if;
      if Ok and then T > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be at most 1");
      end if;
      if Ok
        and then (Out_Nodes'Length mod 2 /= 0
                  or else Count not in 4 .. 100_000
                  or else Count mod 2 /= 0)
      then
         Ok := False;
         E := Invalid ("out", "panel count must be even and in 4..=100000");
      end if;
      for I in 0 .. (if Ok then Count else -1) loop
         declare
            K : constant Integer := abs (I - Count / 2);
            S : constant Real := Ops.Sin (Pi * Real (K) / Real (Count));
         begin
            N4.Surface (M, P, T, S * S, Edge, Q, Ok, E);
            exit when not Ok;
            Out_Nodes (F + 2 * I) := (if I <= Count / 2 then Q (2) else Q (0));
            Out_Nodes (F + 2 * I + 1) :=
              (if I <= Count / 2 then Q (3) else Q (1));
         end;
      end loop;
   end Naca4_Nodes;
end Ricemath_Aero_Basic.Nodes;
