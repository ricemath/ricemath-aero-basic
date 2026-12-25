with Ada.Numerics.Long_Elementary_Functions;
with Ada.Strings.Fixed;

package body Ricemath_Aero_Basic.Multi is
   package Fn renames Ada.Numerics.Long_Elementary_Functions;

   function Cn (V : Long_Float) return Dual
   is (V, [others => 0.0]);

   function Var (V : Long_Float; I : Slot) return Dual
   is (V, [for K in Slot => (if K = I then 1.0 else 0.0)]);

   function "+" (A, B : Dual) return Dual
   is (A.V + B.V, [for K in Slot => A.G (K) + B.G (K)]);

   function "-" (A, B : Dual) return Dual
   is (A.V - B.V, [for K in Slot => A.G (K) - B.G (K)]);

   function "-" (A : Dual) return Dual
   is (-A.V, [for K in Slot => -A.G (K)]);

   function "*" (A, B : Dual) return Dual
   is (A.V * B.V, [for K in Slot => A.G (K) * B.V + A.V * B.G (K)]);

   function "*" (A : Dual; B : Long_Float) return Dual
   is (A.V * B, [for K in Slot => A.G (K) * B]);

   function "/" (A, B : Dual) return Dual is
      Q : constant Long_Float := A.V / B.V;
   begin
      return (Q, [for K in Slot => (A.G (K) - Q * B.G (K)) / B.V]);
   end "/";

   function Root (A : Dual) return Dual is
      R : constant Long_Float := Fn.Sqrt (A.V);
   begin
      return (R, [for K in Slot => A.G (K) / (R + R)]);
   end Root;

   function Sin (A : Dual) return Dual
   is (Fn.Sin (A.V), [for K in Slot => A.G (K) * Fn.Cos (A.V)]);

   function Cos (A : Dual) return Dual
   is (Fn.Cos (A.V), [for K in Slot => -A.G (K) * Fn.Sin (A.V)]);

   function Atan2 (Y, X : Dual) return Dual is
      D : constant Long_Float := X.V * X.V + Y.V * Y.V;
   begin
      return
        (Fn.Arctan (Y.V, X.V),
         [for K in Slot => (X.V * Y.G (K) - Y.V * X.G (K)) / D]);
   end Atan2;

   function Pad (S : String) return Name_Text is
      R : String (1 .. 12) := [others => ' '];
   begin
      R (1 .. S'Length) := S;
      return Name_Text (R);
   end Pad;

   function Image_Of (N : Name_Text) return String
   is (Ada.Strings.Fixed.Trim (String (N), Ada.Strings.Right));

   function Clean (G : Slopes) return Slopes is
      R : Slopes := G;
   begin
      for V of R loop
         if abs V >= 1.0E150 then
            V := (if V > 0.0 then Long_Float'Last else -Long_Float'Last);
         end if;
      end loop;
      return R;
   end Clean;

   function Is_Big (V : Long_Float) return Boolean
   is (abs V >= 1.0E150);

   procedure Deviation
     (G      : Slopes;
      Inp    : Inputs;
      C      : U.Matrix;
      Sd     : out Long_Float;
      Finite : out Boolean)
   is
      V : Long_Float := 0.0;
   begin
      Sd := 0.0;
      Finite := True;
      for I in 1 .. Inp.Count loop
         if Inp.Sds (I) > 0.0 and then Is_Big (G (I)) then
            Finite := False;
            return;
         end if;
      end loop;
      for I in 1 .. Inp.Count loop
         for J in 1 .. Inp.Count loop
            if Inp.Sds (I) > 0.0 and then Inp.Sds (J) > 0.0 then
               V :=
                 V
                 + G (I)
                   * G (J)
                   * Inp.Sds (I)
                   * Inp.Sds (J)
                   * Long_Float (C (C'First (1) + I - 1, C'First (2) + J - 1));
            end if;
         end loop;
      end loop;
      if V > 0.0 then
         Sd := Fn.Sqrt (V);
      end if;
      Finite := Sd <= Long_Float'Last;
   end Deviation;

   --  The first input within 2 deviations of a limit, or 0.
   function Near_Input (Inp : Inputs) return Natural is
   begin
      for I in 1 .. Inp.Count loop
         if Inp.Sds (I) > 0.0
           and then (Inp.Values (I) - 2.0 * Inp.Sds (I) < Inp.Lo (I)
                     or else (Inp.Lo_Open (I)
                              and then Inp.Values (I) - 2.0 * Inp.Sds (I)
                                       <= Inp.Lo (I))
                     or else Inp.Values (I) + 2.0 * Inp.Sds (I) > Inp.Hi (I))
         then
            return I;
         end if;
      end loop;
      return 0;
   end Near_Input;

   procedure Output
     (Value            : Real;
      Nominal, Other   : Slopes;
      At_Nom, At_Other : Long_Float;
      Seam             : Boolean;
      Dist             : Long_Float;
      Seam_G           : Slopes;
      Seam_Input       : String;
      Seam_Reason      : String;
      Inp              : Inputs;
      C                : U.Matrix;
      Result           : out U.Measured_Result;
      Available        : out Boolean)
   is
      G      : Slopes := Nominal;
      Ua, Ub : Long_Float;
      Sd     : Long_Float;
      Sd_S   : Long_Float;
      Fin    : Boolean;
      Near   : Boolean := False;
      Warn   : Boolean := False;
      N      : constant Natural := Near_Input (Inp);

      procedure Gone (Why : String) is
      begin
         Result := (Inputs => Inp.Count, others => <>);
         Result.Note := U.Gone (Why);
         Available := False;
      end Gone;
   begin
      Available := True;
      if Seam then
         Deviation (Seam_G, Inp, C, Sd_S, Fin);
         Near := Fin and then Sd_S > 0.0 and then abs Dist <= 2.0 * Sd_S;
      end if;
      if Near then
         Deviation (Nominal, Inp, C, Ua, Fin);
         if not Fin then
            Gone ("no finite slope for input " & Seam_Input);
            return;
         end if;
         Deviation (Other, Inp, C, Ub, Fin);
         if not Fin then
            Gone ("no finite slope for input " & Seam_Input);
            return;
         end if;
         declare
            Big_U : constant Long_Float := Long_Float'Max (Ua, Ub);
            Step  : constant Long_Float := abs (At_Nom - At_Other);
         begin
            if Step
              > 0.01
                * Big_U
                + 1.0E-12 * Long_Float'Max (abs At_Nom, abs At_Other)
            then
               Gone (Seam_Reason);
               return;
            end if;
            if Big_U > 0.0 then
               if Ub > Ua then
                  G := Other;
               end if;
               for K in Slot loop
                  G (K) := G (K) * ((Big_U + Step) / Big_U);
               end loop;
            end if;
            Warn := True;
         end;
      end if;
      Deviation (G, Inp, C, Sd, Fin);
      if not Fin then
         for I in 1 .. Inp.Count loop
            if Inp.Sds (I) > 0.0 and then Is_Big (G (I)) then
               Gone ("no finite slope for input " & Image_Of (Inp.Names (I)));
               return;
            end if;
         end loop;
         Gone ("no finite slope");
         return;
      end if;
      Result := (Inputs => Inp.Count, others => <>);
      Result.Value := Value;
      Result.Std_Dev := Real (Sd);
      for I in 1 .. Inp.Count loop
         Result.Gradient (I) := Real (G (I));
      end loop;
      if N > 0 then
         Result.Note := U.Near (Image_Of (Inp.Names (N)));
      elsif Warn then
         Result.Note := U.Near (Seam_Input);
      end if;
   exception
      when Constraint_Error =>
         Gone ("no finite slope");
   end Output;

   procedure Check
     (Inp : Inputs; C : U.Matrix; Ok : out Boolean; E : out Error)
   is
      S : U.Real_Array (1 .. Inp.Count);
   begin
      for I in S'Range loop
         S (I) := Real (Inp.Sds (I));
      end loop;
      U.Check_Std_Devs (S, Ok, E);
      if Ok then
         U.Check_Corr (C, Inp.Count, Ok, E);
      end if;
   end Check;
end Ricemath_Aero_Basic.Multi;
