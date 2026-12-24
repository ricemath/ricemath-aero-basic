--  Native equations: src/thwaites.rs; contracts: X38 expansion page.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Thwaites with
    SPARK_Mode => Off  --  Float arithmetic and elementary functions.
is
   type Real_Array is array (Natural range <>) of Real;

   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain procedures below do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;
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

   --  Same-name overloads for measured inputs, in the plain argument order.
   --  Each fills Result with value, standard deviation, gradient and Note.
   --  Corr (optional) is the correlation matrix; the overload without it
   --  uses the identity. Unavailable_Output is raised when no output remains.
   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Measured;
      Result          : out Measured_Result;
      Ok              : out Boolean;
      E               : out Error);
   procedure Thwaites_Lambda
     (Theta, Nu, Dudx : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Measured_Result;
      Ok              : out Boolean;
      E               : out Error);
   procedure Thwaites_L_Cb
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Thwaites_H_Cb
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Kp_Delta_Star_Ratio
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Kp_Theta_Ratio
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Kp_Wall_Shear_Parameter
     (Lambda : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Head_H1_Cb
     (H      : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Head_Entrainment_F_Cb
     (H1     : Measured;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Measured;
      Result      : out Measured_Result;
      Ok          : out Boolean;
      E           : out Error);
   procedure Ludwieg_Tillmann_Cf
     (H, Re_Theta : Measured;
      Corr        : Correlation_Matrix;
      Result      : out Measured_Result;
      Ok          : out Boolean;
      E           : out Error);
end Ricemath_Aero_Basic.Thwaites;
