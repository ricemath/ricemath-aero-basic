--  Forward-mode numbers and the output rules of the measured forms with
--  more than one input slot (the Ada form of src/uncertain_multi.rs). A
--  plain call never uses this package.

with Ricemath_Aero_Basic.Uncertain;

generic
   with package U is new Ricemath_Aero_Basic.Uncertain (<>);
package Ricemath_Aero_Basic.Multi with
    SPARK_Mode => Off  --  Float arithmetic.
is
   subtype Real is U.Real;
   subtype Slot is Positive range 1 .. 4;
   type Slopes is array (Slot) of Long_Float;

   --  A value with its slopes for the input slots.
   type Dual is record
      V : Long_Float;
      G : Slopes;
   end record;

   type Dual_Row is array (Positive range <>) of Dual;

   Big : constant Long_Float := 1.0E300;  --  slope stand-in

   function Cn (V : Long_Float) return Dual;
   function Var (V : Long_Float; I : Slot) return Dual;
   function "+" (A, B : Dual) return Dual;
   function "-" (A, B : Dual) return Dual;
   function "-" (A : Dual) return Dual;
   function "*" (A, B : Dual) return Dual;
   function "/" (A, B : Dual) return Dual;
   function "*" (A : Dual; B : Long_Float) return Dual;
   function Root (A : Dual) return Dual;
   function Sin (A : Dual) return Dual;
   function Cos (A : Dual) return Dual;
   --  Arctan of Y / X with the quadrant of the pair.
   function Atan2 (Y, X : Dual) return Dual;

   --  The input slots of one call (the first Count are used).
   type Name_Text is new String (1 .. 12);
   type Name_List is array (Slot) of Name_Text;
   type Bound_List is array (Slot) of Long_Float;

   type Flag_List is array (Slot) of Boolean;

   type Inputs is record
      Count  : Slot;
      Names  : Name_List;
      Values : Slopes;
      Sds    : Slopes;
      Lo, Hi : Bound_List;
      --  True when the lower limit itself is not valid (an open range).
      Lo_Open : Flag_List := [others => False];
   end record;

   --  Name_Text of a plain string (padded with blanks).
   function Pad (S : String) return Name_Text;

   --  Square root of the sum over i, j of G(i) G(j) C(i,j) S(i) S(j); an
   --  input with no deviation adds nothing. Finite is False when a slope of
   --  an input with a deviation is not finite or the result overflows.
   procedure Deviation
     (G      : Slopes;
      Inp    : Inputs;
      C      : U.Matrix;
      Sd     : out Long_Float;
      Finite : out Boolean);

   --  The slopes of a Dual with the stand-in values mapped to infinity.
   function Clean (G : Slopes) return Slopes;

   --  The rule of one output. Nominal is the output on the side of the
   --  nominal input, Other the output on the other side of the seam, both
   --  with their values At_Nom and At_Other at the seam. Seam_G is the
   --  slope of the distance to the seam and Dist the distance. When Seam is
   --  False the seam is ignored. Value is the plain value (the same bits).
   --  The result has Note Unavailable (value 0) when the output has no slope
   --  or a jump; Available says so.
   procedure Output
     (Value             : Real;
      Nominal, Other    : Slopes;
      At_Nom, At_Other  : Long_Float;
      Seam              : Boolean;
      Dist              : Long_Float;
      Seam_G            : Slopes;
      Seam_Input        : String;
      Seam_Reason       : String;
      Inp               : Inputs;
      C                 : U.Matrix;
      Result            : out U.Measured_Result;
      Available         : out Boolean);

   --  The standard deviations and the correlation matrix are valid: else
   --  Ok is False and E holds the error.
   procedure Check
     (Inp : Inputs; C : U.Matrix; Ok : out Boolean; E : out Error);
end Ricemath_Aero_Basic.Multi;
