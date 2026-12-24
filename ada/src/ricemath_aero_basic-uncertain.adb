with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Uncertain is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Elementary is new Ada.Numerics.Generic_Elementary_Functions (Real);

   function Text_Note (K : Note_Kind; T : String) return Note_Record is
      N : Note_Record;
      L : constant Natural := Natural'Min (T'Length, Max_Reason);
   begin
      N.Kind := K;
      N.Text_Length := L;
      N.Text (1 .. L) := T (T'First .. T'First + L - 1);
      return N;
   end Text_Note;

   function Near (Name : String) return Note_Record
   is (Text_Note (Near_Limit, Name));

   function Gone (Reason : String) return Note_Record
   is (Text_Note (Unavailable, Reason));

   function Image (N : Note_Record) return String
   is (case N.Kind is
         when None        => "none",
         when Near_Limit  => "near_limit: " & N.Text (1 .. N.Text_Length),
         when Unavailable => "unavailable: " & N.Text (1 .. N.Text_Length));

   function Get_Value (R : Measured_Result) return Real is
   begin
      if R.Note.Kind = Unavailable then
         raise Unavailable_Output with R.Note.Text (1 .. R.Note.Text_Length);
      end if;
      return R.Value;
   end Get_Value;

   function Get_Std_Dev (R : Measured_Result) return Real is
   begin
      if R.Note.Kind = Unavailable then
         raise Unavailable_Output with R.Note.Text (1 .. R.Note.Text_Length);
      end if;
      return R.Std_Dev;
   end Get_Std_Dev;

   function Identity (N : Positive) return Matrix is
      M : Matrix (1 .. N, 1 .. N) := [others => [others => 0.0]];
   begin
      for K in 1 .. N loop
         M (K, K) := 1.0;
      end loop;
      return M;
   end Identity;

   procedure Check_Std_Devs (S : Real_Array; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      E := (Kind => Not_Finite);
      for V of S loop
         if not Ops.Is_Finite (V) or else V < 0.0 then
            Ok := False;
            E := Invalid ("std_dev", "must be finite and not negative");
            return;
         end if;
      end loop;
   end Check_Std_Devs;

   procedure Check_Corr
     (C : Matrix; N : Positive; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      E := (Kind => Not_Finite);
      if C'Length (1) /= N or else C'Length (2) /= N then
         Ok := False;
         E := Invalid ("corr", "must be square with one row per input");
         return;
      end if;
      for I in C'Range (1) loop
         for J in C'Range (2) loop
            if not Ops.Is_Finite (C (I, J))
              or else abs C (I, J) > 1.0
              or else (I = J and then C (I, J) /= 1.0)
              or else C (I, J) /= C (J, I)
            then
               Ok := False;
               E := Invalid ("corr", "must be symmetric, unit diagonal");
               return;
            end if;
         end loop;
      end loop;
   end Check_Corr;

   function Deviation (G, S : Real_Array; C : Matrix) return Real is
      V : Real := 0.0;
   begin
      for I in G'Range loop
         for J in G'Range loop
            V :=
              V
              + G (I)
                * G (J)
                * C (C'First (1) + I - G'First, C'First (2) + J - G'First)
                * S (S'First + I - G'First)
                * S (S'First + J - G'First);
         end loop;
      end loop;
      return Elementary.Sqrt (Real'Max (V, 0.0));
   end Deviation;

   function Near_Limit_Of (X, S, Lo, Hi : Real) return Boolean
   is (S > 0.0 and then (X - 2.0 * S < Lo or else X + 2.0 * S > Hi));

   procedure Seam_One
     (X, Sd, At_X, Step, G_Lo, G_Hi : Real;
      Hit                           : out Boolean;
      Jump                          : out Boolean;
      Total, Grad                   : out Real)
   is
      U    : Real;
      Side : Real;
   begin
      Jump := False;
      Total := 0.0;
      Grad := 0.0;
      Hit := Sd > 0.0 and then abs (X - At_X) <= 2.0 * Sd;
      if not Hit then
         return;
      end if;
      U := Real'Max (abs G_Lo, abs G_Hi) * Sd;
      if Step > 0.01 * U then
         Jump := True;
         return;
      end if;
      Side := (if abs G_Lo >= abs G_Hi then G_Lo else G_Hi);
      if U > 0.0 then
         Total := U + Step;
         Grad := Side * (U + Step) / U;
      else
         Total := Step;
      end if;
   end Seam_One;
end Ricemath_Aero_Basic.Uncertain;
