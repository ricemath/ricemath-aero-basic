--  Measured inputs and results with a standard deviation (the Ada form of
--  src/uncertain.rs). A plain call never uses this package.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Uncertain with
    SPARK_Mode => Off  --  Float arithmetic.
is
   subtype Input_Count is Positive range 1 .. 8;
   type Real_Array is array (Positive range <>) of Real;
   type Matrix is array (Positive range <>, Positive range <>) of Real;

   --  A value with its standard deviation. Zero means exact.
   type Measured is record
      Value   : Real;
      Std_Dev : Real;
   end record;

   --  Raised on value access of an unavailable output, and by a call that
   --  leaves no available output.
   Unavailable_Output : exception;

   type Note_Kind is (None, Near_Limit, Unavailable);

   --  The note of one output. Text is the input name (Near_Limit) or the
   --  reason (Unavailable).
   type Note_Record is record
      Kind        : Note_Kind := None;
      Text_Length : Natural range 0 .. Max_Reason := 0;
      Text        : String (1 .. Max_Reason) := [others => ' '];
   end record;

   --  The note text: "none", "near_limit: <input>" or "unavailable: <why>".
   function Image (N : Note_Record) return String;

   --  One output with its gradient (one entry per input). Value and Std_Dev
   --  are 0.0 when the note says Unavailable; use Get_Value to check.
   type Measured_Result (Inputs : Input_Count := 1) is record
      Value    : Real := 0.0;
      Std_Dev  : Real := 0.0;
      Gradient : Real_Array (1 .. Inputs) := [others => 0.0];
      Note     : Note_Record;
   end record;

   --  The outputs of a function with more than one output, in the order of
   --  the C header.
   type Result_List is array (Positive range <>) of Measured_Result;

   --  The value, or Unavailable_Output when the output has no value.
   function Get_Value (R : Measured_Result) return Real;
   function Get_Std_Dev (R : Measured_Result) return Real;

   function Identity (N : Positive) return Matrix;

   --  Not-negative finite deviations: else Invalid ("std_dev", ...).
   procedure Check_Std_Devs (S : Real_Array; Ok : out Boolean; E : out Error);

   --  Square, unit diagonal, symmetric, entries in [-1, 1].
   procedure Check_Corr
     (C : Matrix; N : Positive; Ok : out Boolean; E : out Error);

   --  Square root of the sum over i, j of G(i) G(j) C(i,j) S(i) S(j).
   function Deviation (G, S : Real_Array; C : Matrix) return Real;

   --  True when X - 2 S or X + 2 S is outside Lo .. Hi (S > 0 only).
   function Near_Limit_Of (X, S, Lo, Hi : Real) return Boolean;

   function Near (Name : String) return Note_Record;
   function Gone (Reason : String) return Note_Record;

   --  A one-input seam: step Step at At_X, slopes G_Lo and G_Hi of both
   --  sides. Hit is True when the nominal X is within 2 deviations of At_X.
   --  A step above 0.01 U is a jump (Jump True), else a corner.
   procedure Seam_One
     (X, Sd, At_X, Step, G_Lo, G_Hi : Real;
      Hit                           : out Boolean;
      Jump                          : out Boolean;
      Total, Grad                   : out Real);
end Ricemath_Aero_Basic.Uncertain;
