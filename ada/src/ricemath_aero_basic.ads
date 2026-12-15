--  Ricemath_Aero_Basic: error values and shared types. src/ is the definition.
--  definition. An error is a value, not an exception.

package Ricemath_Aero_Basic
  with SPARK_Mode => On, Pure
is
   Version : constant String := "0.1.1";

   --  Why a function gave no result (the variants of the Rust Error).
   type Error_Kind is (Invalid_Input, Not_Finite, Not_Converged, Singular);

   Max_Name   : constant := 32;
   Max_Reason : constant := 64;

   --  Name and Reason are used only when Kind is Invalid_Input.
   type Error (Kind : Error_Kind := Not_Finite) is record
      case Kind is
         when Invalid_Input =>
            Name_Length   : Natural range 0 .. Max_Name := 0;
            Name          : String (1 .. Max_Name) := [others => ' '];
            Reason_Length : Natural range 0 .. Max_Reason := 0;
            Reason        : String (1 .. Max_Reason) := [others => ' '];

         when Not_Converged =>
            Steps : Natural := 0;

         when Not_Finite | Singular =>
            null;
      end case;
   end record;

   --  An invalid-input error. Name and Reason are cut to their maximum length.
   function Invalid (Name : String; Reason : String) return Error
   with
     Pre  => Name'Last < Positive'Last and Reason'Last < Positive'Last,
     Post => Invalid'Result.Kind = Invalid_Input;

   --  The Rust Display text of an error.
   function Message (E : Error) return String;

   --  The two trailing edge forms of the NACA 4-digit thickness.
   type Trailing_Edge is (Open, Closed);

   --  The public constants of the Rust crate, in the float type Real.
   generic
      type Real is digits <>;
   package Constants with
       SPARK_Mode => Off  --  Real constants are built from Long_Float values.
   is
      --  The coefficient of x^4 of the NACA 4-digit thickness polynomial.
      function A4 (Edge : Trailing_Edge) return Real;

      --  Four times A4.
      function D4 (Edge : Trailing_Edge) return Real;
   end Constants;
end Ricemath_Aero_Basic;
