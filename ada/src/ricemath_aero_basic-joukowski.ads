--  Joukowski airfoil (src/joukowski.rs defines it; go/joukowski.go guides).
--  The circle has the centre (-mux, muy) and passes through zeta = 1.
--  Every procedure sets Ok; when Ok is False, E holds the error.
--  Errors, in this order: Invalid_Input "mux", "muy" (not in [0, 0.5]),
--  then "alpha", then "theta" (not finite); Not_Finite for a result.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Joukowski with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   type Pair is array (0 .. 1) of Real;
   type Lift_Result is array (0 .. 2) of Real;

   --  Point: the surface point [x, y] at the circle angle Theta (radians).
   --  Formula: zeta = (r cos th - mux, muy + r sin th), z = zeta + 1/zeta,
   --  r = hypot (1 + mux, muy). Units: chord is about 4 (trailing edge at 2).
   procedure Point
     (Mux, Muy, Theta : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error);

   --  Lift: [cl, chord, gamma] for the free stream at Alpha (radians).
   --  Formula: gamma = 4 pi r sin (alpha + beta), beta = atan2 (muy, 1 + mux),
   --  chord = 2 - x_le (x_le by bisection of dx/dtheta in [pi/2, 3 pi/2]),
   --  cl = 2 gamma / chord. Errors: also Not_Converged from the bisection.
   procedure Lift
     (Mux, Muy, Alpha : Real;
      Result          : out Lift_Result;
      Ok              : out Boolean;
      E               : out Error);

   --  Cp: the pressure coefficient on the surface at Theta.
   --  Formula: q = 2 (sin (th - alpha) + sin (alpha + beta)),
   --  v = q / (|1 - 1/zeta^2| form of the map), cp = 1 - v^2.
   procedure Cp
     (Mux, Muy, Alpha, Theta : Real;
      Result                 : out Real;
      Ok                     : out Boolean;
      E                      : out Error);
end Ricemath_Aero_Basic.Joukowski;
