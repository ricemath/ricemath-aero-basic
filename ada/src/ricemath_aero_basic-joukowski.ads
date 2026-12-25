--  Joukowski airfoil (src/joukowski.rs defines it; go/joukowski.go guides).
--  The circle has the centre (-mux, muy) and passes through zeta = 1.
--  Every procedure sets Ok; when Ok is False, E holds the error.
--  Errors, in this order: Invalid_Input "mux", "muy" (not in [0, 0.5]),
--  then "alpha", then "theta" (not finite); Not_Finite for a result.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Joukowski with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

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

   --  Same-name overloads of Point, Lift and Cp for measured inputs. The
   --  value of each output has the bits of the plain call; the deviation
   --  uses the full gradient and Corr (the identity when it is left out).
   --  Result has one entry per output, in the order of the plain result:
   --  Point (x, y), Lift (cl, chord, gamma). The Note of an output is
   --  near_limit (mux, muy) or unavailable. The nominal errors of the plain
   --  call come back unchanged. Unavailable_Output is raised when no output
   --  is left. Cp has no slope near the trailing edge theta = -beta (within
   --  2 deviations of theta): Unavailable_Output is raised there.
   procedure Point
     (Mux, Muy, Theta : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);
   procedure Point
     (Mux, Muy, Theta : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);

   procedure Lift
     (Mux, Muy, Alpha : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);
   procedure Lift
     (Mux, Muy, Alpha : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);

   procedure Cp
     (Mux, Muy, Alpha, Theta : Measured;
      Corr                   : Correlation_Matrix;
      Result                 : out Measured_Result;
      Ok                     : out Boolean;
      E                      : out Error);
   procedure Cp
     (Mux, Muy, Alpha, Theta : Measured;
      Result                 : out Measured_Result;
      Ok                     : out Boolean;
      E                      : out Error);
end Ricemath_Aero_Basic.Joukowski;
