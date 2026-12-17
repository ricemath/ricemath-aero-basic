--  The float helpers that the public functions use (go/float.go is the guide).

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Float_Ops with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   function Is_NaN (X : Real) return Boolean;
   function Is_Finite (X : Real) return Boolean;
   function Fmax (X, Y : Real) return Real;
   --  Math functions, from Ada.Numerics.Generic_Elementary_Functions.
   function Hypot (X, Y : Real) return Real;
   function Sin (X : Real) return Real;
   function Cos (X : Real) return Real;
   function Atan2 (Y, X : Real) return Real;
   function Ln (X : Real) return Real;
   --  The input checks. Ok is True when there is no error.
   procedure Check_Finite
     (Name : String; V : Real; Ok : out Boolean; E : out Error);
   procedure Check_Positive
     (Name : String; V : Real; Ok : out Boolean; E : out Error);
   --  Not_Finite error when V is not finite (the Rust finite check).
   procedure Finite (V : Real; Ok : out Boolean; E : out Error);
   procedure Check_In
     (Name : String; V, Lo, Hi : Real; Ok : out Boolean; E : out Error);
end Ricemath_Aero_Basic.Float_Ops;
