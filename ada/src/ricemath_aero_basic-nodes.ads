--  Cosine-spaced NACA 4-digit panel nodes (src/nodes.rs defines it;
--  go/nodes.go guides).

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Nodes with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Flat nodes: X of node i at Out_Nodes'First + 2 i, its Y one after.
   type Real_Array is array (Natural range <>) of Real;

   --  Naca4_Nodes: N + 1 nodes for N panels (Out_Nodes'Length = 2 (N + 1)).
   --  Formula: node i <= N/2 is the lower point, else the upper point, of
   --  Naca4 Surface at x = sin (pi k / N)^2, k = |i - N/2|. Units: chord
   --  fractions. Errors, in this order: Invalid_Input "m", "p", "t", "out"
   --  (N odd, below 4 or above 100000); Not_Finite.
   procedure Naca4_Nodes
     (M, P, T   : Real;
      Edge      : Trailing_Edge;
      Out_Nodes : in out Real_Array;
      Ok        : out Boolean;
      E         : out Error);
end Ricemath_Aero_Basic.Nodes;
