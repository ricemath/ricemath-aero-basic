--  Native port of the equations defined in src/thwaites.rs.
--  Attributions and source reading status are recorded in
--  docs/expansion/x38-boundary-layers-thwaites-int.md.
--  Every scalar input must be finite. Errors follow the Rust argument order.
--  Ok is False for Invalid_Input or Not_Finite (overflow); results have no
--  unit except Thwaites_Theta. No external source text or table is used.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Thwaites with
    SPARK_Mode => Off  --  Float arithmetic and elementary functions.
is
   type Real_Array is array (Natural range <>) of Real;

   --  Thwaites (1949): theta at the last station, by trapezoids of U**5.
   --  X starts at zero and increases; equal lengths >= 2; U and Nu > 0.
   --  Length, speed and kinematic viscosity use consistent caller units.
   procedure Thwaites_Theta
     (X, U   : Real_Array;
      Nu     : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);

   --  Thwaites parameter Theta**2 / Nu * Dudx; Theta >= 0 and Nu > 0.
   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Real;
      Result          : out Real;
      Ok              : out Boolean;
      E               : out Error);

   --  Cebeci and Bradshaw shear fit; Lambda in [-0.09, 0.1].
   procedure Thwaites_L_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Cebeci and Bradshaw shape fit; Lambda in [-0.09, 0.1].
   procedure Thwaites_H_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Pohlhausen quartic displacement ratio; Lambda in [-12, 12].
   procedure Kp_Delta_Star_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Pohlhausen quartic momentum ratio; Lambda in [-12, 12].
   procedure Kp_Theta_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Pohlhausen quartic wall shear; Lambda in [-12, 12].
   procedure Kp_Wall_Shear_Parameter
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Head entrainment shape fit of Cebeci and Bradshaw; H > 1.1.
   procedure Head_H1_Cb
     (H : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Head entrainment function; H1 > 3.
   procedure Head_Entrainment_F_Cb
     (H1 : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  Ludwieg-Tillmann skin friction; H > 1 and Re_Theta > 0.
   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Real; Result : out Real; Ok : out Boolean; E : out Error);

end Ricemath_Aero_Basic.Thwaites;
