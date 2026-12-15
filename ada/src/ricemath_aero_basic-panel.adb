with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Panel
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   Pi : constant Real := Real (Long_Float'(3.141592653589793));

   type Pair is array (0 .. 1) of Real;
   type Geom is record
      Start, Stop, Tangent, Normal, Mid : Pair;
      Length                            : Real;
   end record;

   function Dot (A, B : Pair) return Real
   is (A (0) * B (0) + A (1) * B (1));

   --  The panel from node I to node I + 1.
   function Make (Nodes : Real_Array; I : Natural) return Geom is
      F      : constant Natural := Nodes'First + 2 * I;
      X1     : constant Real := Nodes (F);
      Y1     : constant Real := Nodes (F + 1);
      X2     : constant Real := Nodes (F + 2);
      Y2     : constant Real := Nodes (F + 3);
      Dx     : constant Real := X2 - X1;
      Dy     : constant Real := Y2 - Y1;
      Length : constant Real := Ops.Hypot (Dx, Dy);
      Tx     : constant Real := Dx / Length;
      Ty     : constant Real := Dy / Length;
   begin
      return
        (Start   => [X1, Y1],
         Stop    => [X2, Y2],
         Tangent => [Tx, Ty],
         Normal  => [-Ty, Tx],
         Mid     => [(X1 + X2) * 0.5, (Y1 + Y2) * 0.5],
         Length  => Length);
   end Make;

   --  [source, vortex] influence of Other on the midpoint of Self along Dir.
   function Influence
     (Self, Other : Geom; Same : Boolean; Dir : Pair) return Pair
   is
      Ax   : constant Real := Self.Mid (0) - Other.Start (0);
      Ay   : constant Real := Self.Mid (1) - Other.Start (1);
      Bx   : constant Real := Self.Mid (0) - Other.Stop (0);
      By   : constant Real := Self.Mid (1) - Other.Stop (1);
      Lr   : constant Real :=
        (if Same
         then 0.0
         else Ops.Ln (Ops.Hypot (Ax, Ay) / Ops.Hypot (Bx, By)));
      Beta : constant Real :=
        (if Same
         then Pi
         else Ops.Atan2 (Ax * By - Ay * Bx, Ax * Bx + Ay * By));
      Us   : constant Real := Lr / (Pi + Pi);
      Vs   : constant Real := Beta / (Pi + Pi);
      T    : Pair renames Other.Tangent;
      N    : Pair renames Other.Normal;
   begin
      return
        [Dot ([Us * T (0) + Vs * N (0), Us * T (1) + Vs * N (1)], Dir),
         Dot ([Vs * T (0) - Us * N (0), Vs * T (1) - Us * N (1)], Dir)];
   end Influence;

   procedure Check_Nodes (Nodes : Real_Array; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := Nodes'Length >= 8 and then Nodes'Length mod 2 = 0;
      if not Ok then
         E := Invalid ("nodes", "must contain at least four points");
         return;
      end if;
      for V of Nodes loop
         if Ok then
            Ops.Check_Finite ("nodes", V, Ok, E);
         end if;
      end loop;
      for I in 0 .. Nodes'Length / 2 - 2 loop
         if Ok then
            Ops.Check_Positive ("nodes", Make (Nodes, I).Length, Ok, E);
         end if;
      end loop;
   end Check_Nodes;

   procedure Assemble (Nodes : Real_Array; U : Pair; Work : in out Real_Array)
   is
      N     : constant Natural := Nodes'Length / 2 - 1;
      W     : constant Natural := N + 2;
      F     : constant Natural := Work'First;
      First : constant Geom := Make (Nodes, 0);
      Last  : constant Geom := Make (Nodes, N - 1);
      G     : Real;
      R     : Natural;
      Inf   : Pair;
   begin
      for I in 0 .. N - 1 loop
         declare
            P : constant Geom := Make (Nodes, I);
         begin
            R := F + I * W;
            G := 0.0;
            for J in 0 .. N - 1 loop
               Inf := Influence (P, Make (Nodes, J), I = J, P.Normal);
               Work (R + J) := Inf (0);
               G := G + Inf (1);
            end loop;
            Work (R + N) := G;
            Work (R + N + 1) := -Dot (U, P.Normal);
         end;
      end loop;
      R := F + N * W;
      G := 0.0;
      for J in 0 .. N - 1 loop
         declare
            O  : constant Geom := Make (Nodes, J);
            I0 : constant Pair := Influence (First, O, J = 0, First.Tangent);
            I1 : constant Pair := Influence (Last, O, J = N - 1, Last.Tangent);
         begin
            Work (R + J) := I0 (0) + I1 (0);
            G := G + (I0 (1) + I1 (1));
         end;
      end loop;
      Work (R + N) := G;
      Work (R + N + 1) := -(Dot (U, First.Tangent) + Dot (U, Last.Tangent));
   end Assemble;

   --  Fills Cp from the solved Work; G is the vortex strength.
   procedure Pressures
     (Nodes : Real_Array;
      U     : Pair;
      Work  : Real_Array;
      Cp    : in out Real_Array;
      G     : out Real;
      Ok    : out Boolean;
      E     : out Error)
   is
      N : constant Natural := Nodes'Length / 2 - 1;
      W : constant Natural := N + 2;
   begin
      G := Work (Work'First + (N + 1) * W - 1);
      Ok := True;
      for I in 0 .. N - 1 loop
         declare
            P    : constant Geom := Make (Nodes, I);
            Vt   : Real := Dot (U, P.Tangent);
            Q    : Real;
            In_J : Pair;
         begin
            for J in 0 .. N - 1 loop
               Q := Work (Work'First + J * W + W - 1);
               In_J := Influence (P, Make (Nodes, J), I = J, P.Tangent);
               Vt := Vt + (Q * In_J (0) + G * In_J (1));
            end loop;
            Cp (Cp'First + I) := 1.0 - Vt * Vt;
            if Ok then
               Ops.Finite (Cp (Cp'First + I), Ok, E);
            end if;
         end;
      end loop;
   end Pressures;

   procedure Coefficients
     (Nodes  : Real_Array;
      U      : Pair;
      G      : Real;
      Cp     : Real_Array;
      Result : out Triple;
      Ok     : out Boolean;
      E      : out Error)
   is
      N                 : constant Natural := Nodes'Length / 2 - 1;
      F                 : constant Natural := Nodes'First;
      Chord             : Real := 0.0;
      Total, Fx, Fy, Mz : Real := 0.0;
   begin
      for I in 0 .. N loop
         Chord :=
           Ops.Fmax
             (Chord,
              Ops.Hypot
                (Nodes (F + 2 * I) - Nodes (F),
                 Nodes (F + 2 * I + 1) - Nodes (F + 1)));
      end loop;
      for I in 0 .. N - 1 loop
         declare
            P  : constant Geom := Make (Nodes, I);
            V  : constant Real := Cp (Cp'First + I);
            Px : constant Real := -V * P.Normal (0) * P.Length;
            Py : constant Real := -V * P.Normal (1) * P.Length;
         begin
            Total := Total + P.Length;
            Fx := Fx + Px;
            Fy := Fy + Py;
            Mz := Mz + (P.Mid (0) * Py - P.Mid (1) * Px);
         end;
      end loop;
      Result :=
        [(G + G) * Total / Chord,
         (U (0) * Fy - U (1) * Fx) / Chord,
         -Mz / (Chord * Chord)];
      Ok := True;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Coefficients;

   procedure Hess_Smith
     (Nodes  : Real_Array;
      Alpha  : Real;
      Work   : in out Real_Array;
      Cp     : in out Real_Array;
      Result : out Triple;
      Ok     : out Boolean;
      E      : out Error)
   is
      N      : constant Natural := Nodes'Length / 2 - 1;
      Length : constant Natural := (N + 1) * (N + 2);
      U      : Pair;
      G      : Real;
   begin
      Result := [others => 0.0];
      Check_Nodes (Nodes, Ok, E);
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if Ok and then Work'Length < Length then
         Ok := False;
         E := Invalid ("work", "buffer too short");
      end if;
      if Ok and then Cp'Length /= N then
         Ok := False;
         E := Invalid ("cp", "length must equal the panel count");
      end if;
      if not Ok then
         return;
      end if;
      U := [Ops.Cos (Alpha), Ops.Sin (Alpha)];
      declare
         Used : Real_Array renames
           Work (Work'First .. Work'First + Length - 1);
      begin
         Assemble (Nodes, U, Used);
         for V of Used loop
            if Ok then
               Ops.Finite (V, Ok, E);
            end if;
         end loop;
         if not Ok then
            return;
         end if;
         Lin.Solve_Dense (Used, N + 1, Ok, E);
         if not Ok then
            return;
         end if;
         Pressures (Nodes, U, Used, Cp, G, Ok, E);
         if Ok then
            Coefficients (Nodes, U, G, Cp, Result, Ok, E);
         end if;
      end;
   end Hess_Smith;
end Ricemath_Aero_Basic.Panel;
