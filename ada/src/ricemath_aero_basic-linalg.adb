with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Linalg
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);

   --  One elimination step on column K: pivot search, swap, elimination.
   procedure Eliminate
     (A : in out Real_Array; W, K : Natural; Ok : out Boolean)
   is
      F0   : constant Natural := A'First;
      Rows : constant Natural := A'Length / W;
      Piv  : Natural := K;
      Best : Real := 0.0;
      T    : Real;
      F    : Real;
   begin
      for R in K .. Rows - 1 loop
         if abs A (F0 + R * W + K) > Best then
            Best := abs A (F0 + R * W + K);
            Piv := R;
         end if;
      end loop;
      Ok := not (Best <= 0.0 or else Ops.Is_NaN (Best));
      if not Ok then
         return;
      end if;
      if Piv /= K then
         for J in 0 .. W - 1 loop
            T := A (F0 + K * W + J);
            A (F0 + K * W + J) := A (F0 + Piv * W + J);
            A (F0 + Piv * W + J) := T;
         end loop;
      end if;
      for R in K + 1 .. Rows - 1 loop
         F := A (F0 + R * W + K) / A (F0 + K * W + K);
         for J in K .. W - 1 loop
            A (F0 + R * W + J) := A (F0 + R * W + J) - F * A (F0 + K * W + J);
         end loop;
      end loop;
   end Eliminate;

   procedure Solve_Dense
     (A : in out Real_Array; N : Integer; Ok : out Boolean; E : out Error)
   is
      F0 : constant Natural := A'First;
      S  : Real;
      X  : Real;
   begin
      Ok := False;
      if N < 1 then
         E := Invalid ("n", "must be at least 1");
         return;
      elsif N = Integer'Last then
         E := Invalid ("n", "n + 1 must fit in usize");
         return;
      elsif Long_Long_Integer (A'Length)
        /= Long_Long_Integer (N) * Long_Long_Integer (N + 1)
      then
         E := Invalid ("a", "length must be n * (n + 1)");
         return;
      end if;
      for V of A loop
         if not Ops.Is_Finite (V) then
            E := Invalid ("a", "must be finite");
            return;
         end if;
      end loop;
      for K in 0 .. N - 1 loop
         Eliminate (A, N + 1, K, Ok);
         if not Ok then
            E := (Kind => Singular);
            return;
         end if;
      end loop;
      for K in reverse 0 .. N - 1 loop
         S := A (F0 + K * (N + 1) + N);
         for J in K + 1 .. N - 1 loop
            S := S - A (F0 + K * (N + 1) + J) * A (F0 + J * (N + 1) + N);
         end loop;
         X := S / A (F0 + K * (N + 1) + K);
         if not Ops.Is_Finite (X) then
            Ok := False;
            E := (Kind => Not_Finite);
            return;
         end if;
         A (F0 + K * (N + 1) + N) := X;
      end loop;
      Ok := True;
   end Solve_Dense;
end Ricemath_Aero_Basic.Linalg;
