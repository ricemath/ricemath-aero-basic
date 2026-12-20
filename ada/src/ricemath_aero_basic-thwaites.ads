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
   procedure Thwaites_Theta
     (X, U   : Real_Array;
      Nu     : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);
   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Real;
      Result          : out Real;
      Ok              : out Boolean;
      E               : out Error);
   procedure Thwaites_L_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Thwaites_H_Cb
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Kp_Delta_Star_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Kp_Theta_Ratio
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Kp_Wall_Shear_Parameter
     (Lambda : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Head_H1_Cb
     (H : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Head_Entrainment_F_Cb
     (H1 : Real; Result : out Real; Ok : out Boolean; E : out Error);
   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Real; Result : out Real; Ok : out Boolean; E : out Error);
end Ricemath_Aero_Basic.Thwaites;
