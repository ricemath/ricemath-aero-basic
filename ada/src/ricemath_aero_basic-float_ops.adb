with Ada.Numerics.Generic_Elementary_Functions;

package body Ricemath_Aero_Basic.Float_Ops
  with SPARK_Mode => Off
is

   package Elementary is new Ada.Numerics.Generic_Elementary_Functions (Real);

   --  The special values are made at run time,
   --  so no compile time check stops them.
   Zero : Real := 0.0
   with Volatile;
   One  : Real := 1.0
   with Volatile;

   function Inf return Real
   is (One / Zero);

   function NaN return Real
   is (Inf - Inf);

   function Epsilon return Real
   is (Real'Epsilon);

   function From_F64 (V : Long_Float) return Real
   is (Real (V));

   function To_F64 (V : Real) return Long_Float
   is (Long_Float (V));

   function Is_NaN (X : Real) return Boolean
   is (X /= X);

   function Is_Finite (X : Real) return Boolean
   is (not Is_NaN (X) and then abs X <= Real'Last);

   function Fmin (X, Y : Real) return Real
   is (if X < Y then X else Y);

   function Fmax (X, Y : Real) return Real
   is (if X > Y then X else Y);

   function Hypot (X, Y : Real) return Real is
      AX : constant Real := abs X;
      AY : constant Real := abs Y;
      M  : constant Real := Fmax (AX, AY);
   begin
      if Is_NaN (X) or else Is_NaN (Y) then
         return (if AX > Real'Last or else AY > Real'Last then Inf else NaN);
      elsif M = 0.0 or else M > Real'Last then
         return M;
      end if;
      return M * Elementary.Sqrt ((AX / M) * (AX / M) + (AY / M) * (AY / M));
   end Hypot;

   function Sin (X : Real) return Real
   is (if Is_Finite (X) then Elementary.Sin (X) else NaN);

   function Cos (X : Real) return Real
   is (if Is_Finite (X) then Elementary.Cos (X) else NaN);

   function Tan (X : Real) return Real
   is (if Is_Finite (X) then Elementary.Tan (X) else NaN);

   function Atan2 (Y, X : Real) return Real is
   begin
      if Is_NaN (X) or else Is_NaN (Y) then
         return NaN;
      elsif X = 0.0 and then Y = 0.0 then
         return 0.0;
      end if;
      return Elementary.Arctan (Y, X);
   end Atan2;

   function Ln (X : Real) return Real is
   begin
      if Is_NaN (X) or else X < 0.0 then
         return NaN;
      elsif X = 0.0 then
         return -Inf;
      elsif X > Real'Last then
         return X;
      end if;
      return Elementary.Log (X);
   end Ln;

   procedure Check_Finite
     (Name : String; V : Real; Ok : out Boolean; E : out Error) is
   begin
      Ok := Is_Finite (V);
      if not Ok then
         E := Invalid (Name, "must be finite");
      end if;
   end Check_Finite;

   procedure Check_Positive
     (Name : String; V : Real; Ok : out Boolean; E : out Error) is
   begin
      Check_Finite (Name, V, Ok, E);
      if Ok and then V <= 0.0 then
         Ok := False;
         E := Invalid (Name, "must be finite and greater than 0");
      end if;
   end Check_Positive;

   procedure Check_In
     (Name : String; V, Lo, Hi : Real; Ok : out Boolean; E : out Error) is
   begin
      Check_Finite (Name, V, Ok, E);
      if Ok and then not (V >= Lo and then V <= Hi) then
         Ok := False;
         E := Invalid (Name, "is outside its stated range");
      end if;
   end Check_In;

begin
   Zero := 0.0;
   One := 1.0;
end Ricemath_Aero_Basic.Float_Ops;
