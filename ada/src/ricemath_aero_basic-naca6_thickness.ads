--  NACA 6-series thickness forms of the families 63, 64, 65 and 66, and
--  surface points (src/naca6_thickness.rs defines them; go/naca6_thickness.go
--  is the guide). Every procedure sets Ok; when Ok is False, E holds the
--  error. All lengths are in chord units.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca6_Thickness with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   type Family is (S63, S64, S65, S66);

   type Pair is array (0 .. 1) of Real;
   type Quad is array (0 .. 3) of Real;

   --  Naca6_Thickness: [y, slope], the half thickness y and its slope at X
   --  in [0, 1]. T is the full thickness over chord, in [0.06, 0.21]. At
   --  X = 0 the slope is Real'Last (it stands for infinity) and y is 0.
   --  Errors, in this order: Invalid_Input "t", "x"; Not_Finite.
   procedure Naca6_Thickness
     (F      : Family;
      T, X   : Real;
      Result : out Pair;
      Ok     : out Boolean;
      E      : out Error);

   --  Naca6_Thickness_Max: the chord place of the largest thickness of the
   --  family, found at T = 0.12.
   procedure Naca6_Thickness_Max
     (F : Family; Result : out Real; Ok : out Boolean; E : out Error);

   --  Naca6_Leading_Edge_Radius: the leading edge radius for T in
   --  [0.06, 0.21]. Errors: Invalid_Input "t"; Not_Finite.
   procedure Naca6_Leading_Edge_Radius
     (F      : Family;
      T      : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);

   --  Naca6_Surface: [xu, yu, xl, yl], the thickness at a right angle to the
   --  mean line of Naca6_Mean_Line. T in [0.06, 0.21], A in [0, 1],
   --  Design_Cl in (0, 2], X in (0, 1]. Errors, in this order: Invalid_Input
   --  "t", "a", "design_cl", "x"; Not_Finite.
   procedure Naca6_Surface
     (F                  : Family;
      T, A, Design_Cl, X : Real;
      Result             : out Quad;
      Ok                 : out Boolean;
      E                  : out Error);
end Ricemath_Aero_Basic.Naca6_Thickness;
