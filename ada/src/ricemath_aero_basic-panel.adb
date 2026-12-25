with Ada.Numerics;
with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Panel
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Fn is new Ada.Numerics.Generic_Elementary_Functions (Real);

   Pi : constant Real := Real (Ada.Numerics.Pi);

   --  One panel from its start (X1, Y1) to its end (X2, Y2).
   type Panel_Data is record
      X1, Y1, X2, Y2 : Real;
      Tx, Ty         : Real;
      Nx, Ny         : Real;
      Mx, My         : Real;
      Len            : Real;
   end record;

   function Make (X1, Y1, X2, Y2 : Real) return Panel_Data is
      Dx  : constant Real := X2 - X1;
      Dy  : constant Real := Y2 - Y1;
      Len : constant Real := Fn.Sqrt (Dx * Dx + Dy * Dy);
      Tx  : constant Real := Dx / Len;
      Ty  : constant Real := Dy / Len;
   begin
      return
        (X1  => X1,
         Y1  => Y1,
         X2  => X2,
         Y2  => Y2,
         Tx  => Tx,
         Ty  => Ty,
         Nx  => -Ty,
         Ny  => Tx,
         Mx  => (X1 + X2) * 0.5,
         My  => (Y1 + Y2) * 0.5,
         Len => Len);
   end Make;

   --  Source and vortex influence of Other at the midpoint of Self, both
   --  projected on the direction (Dx, Dy).
   procedure Influence
     (Self, Other : Panel_Data;
      Same        : Boolean;
      Dx, Dy      : Real;
      Src, Vtx    : out Real)
   is
      Ax   : constant Real := Self.Mx - Other.X1;
      Ay   : constant Real := Self.My - Other.Y1;
      Bx   : constant Real := Self.Mx - Other.X2;
      By   : constant Real := Self.My - Other.Y2;
      Lr   : Real;
      Beta : Real;
      Us   : Real;
      Vs   : Real;
   begin
      if Same then
         Lr := 0.0;
         Beta := Pi;
      else
         Lr :=
           Fn.Log (Fn.Sqrt (Ax * Ax + Ay * Ay) / Fn.Sqrt (Bx * Bx + By * By));
         Beta := Fn.Arctan (Ax * By - Ay * Bx, Ax * Bx + Ay * By);
      end if;
      Us := Lr / (Pi + Pi);
      Vs := Beta / (Pi + Pi);
      Src :=
        (Us * Other.Tx + Vs * Other.Nx)
        * Dx
        + (Us * Other.Ty + Vs * Other.Ny) * Dy;
      Vtx :=
        (Vs * Other.Tx - Us * Other.Nx)
        * Dx
        + (Vs * Other.Ty - Us * Other.Ny) * Dy;
   end Influence;

   --  True when every value of A is finite. Moved out of Hess_Smith
   --  to keep its complexity low.
   function All_Finite (A : Real_Array) return Boolean is
   begin
      for V of A loop
         if not Ops.Is_Finite (V) then
            return False;
         end if;
      end loop;
      return True;
   end All_Finite;

   --  Longest distance from the first node to a later node. Moved out
   --  of Hess_Smith to keep its complexity low; N is the panel count.
   function Chord_Of (Nodes : Real_Array; N : Natural) return Real is
      F0    : constant Natural := Nodes'First;
      Chord : Real := 0.0;
      Dx    : Real;
      Dy    : Real;
   begin
      for J in 0 .. N loop
         Dx := Nodes (F0 + 2 * J) - Nodes (F0);
         Dy := Nodes (F0 + 2 * J + 1) - Nodes (F0 + 1);
         Chord := Real'Max (Chord, Fn.Sqrt (Dx * Dx + Dy * Dy));
      end loop;
      return Chord;
   end Chord_Of;

   --  Input checks of Hess_Smith, moved out to keep its complexity low.
   --  Good is True when every input is valid; E holds the error otherwise.
   procedure Check_Input
     (Nodes    : Real_Array;
      Alpha    : Real;
      Work_Len : Natural;
      Cp_Len   : Natural;
      E        : out Error;
      Good     : out Boolean)
   is
      Nn : constant Natural := Nodes'Length / 2;
      F0 : constant Natural := Nodes'First;

      function X (J : Natural) return Real
      is (Nodes (F0 + 2 * J));
      function Y (J : Natural) return Real
      is (Nodes (F0 + 2 * J + 1));
   begin
      Good := False;
      if Nodes'Length mod 2 /= 0 or else Nn < 4 then
         E := Invalid ("nodes", "must contain at least four points");
         return;
      end if;
      for K in Nodes'Range loop
         if not Ops.Is_Finite (Nodes (K)) then
            E := Invalid ("nodes", "every value must be finite");
            return;
         end if;
      end loop;
      for J in 0 .. Nn - 2 loop
         if not (Fn.Sqrt
                   ((X (J + 1) - X (J))
                    * (X (J + 1) - X (J))
                    + (Y (J + 1) - Y (J)) * (Y (J + 1) - Y (J)))
                 > 0.0)
         then
            E := Invalid ("nodes", "every panel length must be positive");
            return;
         end if;
      end loop;
      if not Ops.Is_Finite (Alpha) then
         E := Invalid ("alpha", "must be finite");
         return;
      end if;
      if Work_Len < Nn * (Nn + 1) then
         E := Invalid ("work", "buffer too short");
         return;
      end if;
      if Cp_Len /= Nn - 1 then
         E := Invalid ("cp", "length must equal the panel count");
         return;
      end if;
      Good := True;
   end Check_Input;

   --  Corner pair J of the node list, as one panel.
   function Pan_At (Nodes : Real_Array; J : Natural) return Panel_Data is
      F0 : constant Natural := Nodes'First;
   begin
      return
        Make
          (Nodes (F0 + 2 * J),
           Nodes (F0 + 2 * J + 1),
           Nodes (F0 + 2 * J + 2),
           Nodes (F0 + 2 * J + 3));
   end Pan_At;

   --  Fills the no-penetration rows and the Kutta row of the matrix.
   procedure Assemble
     (Nodes : Real_Array;
      N, W  : Natural;
      B     : Natural;
      Ux    : Real;
      Uy    : Real;
      Work  : in out Real_Array)
   is
      Gv         : Real;
      Src, Vtx   : Real;
      Src1, Vtx1 : Real;
      Pc         : Panel_Data;
   begin
      for I in 0 .. N - 1 loop
         Pc := Pan_At (Nodes, I);
         Gv := 0.0;
         for J in 0 .. N - 1 loop
            Influence (Pc, Pan_At (Nodes, J), I = J, Pc.Nx, Pc.Ny, Src, Vtx);
            Work (B + I * W + J) := Src;
            Gv := Gv + Vtx;
         end loop;
         Work (B + I * W + N) := Gv;
         Work (B + I * W + N + 1) := -(Ux * Pc.Nx + Uy * Pc.Ny);
      end loop;
      declare
         F : constant Panel_Data := Pan_At (Nodes, 0);
         L : constant Panel_Data := Pan_At (Nodes, N - 1);
      begin
         Gv := 0.0;
         for J in 0 .. N - 1 loop
            Influence (F, Pan_At (Nodes, J), J = 0, F.Tx, F.Ty, Src, Vtx);
            Influence
              (L, Pan_At (Nodes, J), J = N - 1, L.Tx, L.Ty, Src1, Vtx1);
            Work (B + N * W + J) := Src + Src1;
            Gv := Gv + (Vtx + Vtx1);
         end loop;
         Work (B + N * W + N) := Gv;
         Work (B + N * W + N + 1) :=
           -((Ux * F.Tx + Uy * F.Ty) + (Ux * L.Tx + Uy * L.Ty));
      end;
   end Assemble;

   --  Pressure coefficient of each panel, from the solved strengths.
   procedure Surface_Cp
     (Nodes : Real_Array;
      N, W  : Natural;
      B     : Natural;
      C     : Natural;
      Ux    : Real;
      Uy    : Real;
      Gv    : Real;
      Work  : Real_Array;
      Cp    : in out Real_Array;
      Ok    : out Boolean;
      E     : out Error)
   is
      Vt, Q, Src, Vtx : Real;
      Pc              : Panel_Data;
   begin
      Ok := False;
      for I in 0 .. N - 1 loop
         Pc := Pan_At (Nodes, I);
         Vt := Ux * Pc.Tx + Uy * Pc.Ty;
         for J in 0 .. N - 1 loop
            Q := Work (B + J * W + N + 1);
            Influence (Pc, Pan_At (Nodes, J), I = J, Pc.Tx, Pc.Ty, Src, Vtx);
            Vt := Vt + (Q * Src + Gv * Vtx);
         end loop;
         Q := 1.0 - Vt * Vt;
         if not Ops.Is_Finite (Q) then
            E := (Kind => Not_Finite);
            return;
         end if;
         Cp (C + I) := Q;
      end loop;
      Ok := True;
   end Surface_Cp;

   --  Lift and moment coefficients from the pressures on the panels.
   procedure Integrate
     (Nodes  : Real_Array;
      N      : Natural;
      Gv     : Real;
      Ux     : Real;
      Uy     : Real;
      C      : Natural;
      Cp     : Real_Array;
      Result : out Result_Array)
   is
      Chord, Total, Fx, Fy, Mz : Real := 0.0;
      Px, Py                   : Real;
      Pc                       : Panel_Data;
   begin
      Result := [others => 0.0];
      Chord := Chord_Of (Nodes, N);
      for J in 0 .. N - 1 loop
         Pc := Pan_At (Nodes, J);
         Total := Total + Pc.Len;
         Px := -Cp (C + J) * Pc.Nx * Pc.Len;
         Py := -Cp (C + J) * Pc.Ny * Pc.Len;
         Fx := Fx + Px;
         Fy := Fy + Py;
         Mz := Mz + (Pc.Mx * Py - Pc.My * Px);
      end loop;
      Result (0) := (Gv + Gv) * Total / Chord;
      Result (1) := (Ux * Fy - Uy * Fx) / Chord;
      Result (2) := -Mz / (Chord * Chord);
   end Integrate;

   procedure Hess_Smith
     (Nodes  : Real_Array;
      Alpha  : Real;
      Work   : in out Real_Array;
      Cp     : in out Real_Array;
      Result : out Result_Array;
      Ok     : out Boolean;
      E      : out Error)
   is
      Nn     : constant Natural := Nodes'Length / 2;
      N      : constant Natural := Nn - 1;
      W      : constant Natural := N + 2;
      Len    : constant Natural := (N + 1) * W;
      B      : constant Natural := Work'First;
      C      : constant Natural := Cp'First;
      Ux     : Real;
      Uy     : Real;
      Gv     : Real;
      Good   : Boolean;
      Sub_Ok : Boolean;
   begin
      Ok := False;
      Result := [others => 0.0];
      Check_Input (Nodes, Alpha, Work'Length, Cp'Length, E, Good);
      if not Good then
         return;
      end if;
      Ux := Fn.Cos (Alpha);
      Uy := Fn.Sin (Alpha);
      Assemble (Nodes, N, W, B, Ux, Uy, Work);
      if not All_Finite (Work (B .. B + Len - 1)) then
         E := (Kind => Not_Finite);
         return;
      end if;
      Lin.Solve_Dense (Work (B .. B + Len - 1), N + 1, Sub_Ok, E);
      if not Sub_Ok then
         return;
      end if;
      Gv := Work (B + Len - 1);
      Surface_Cp (Nodes, N, W, B, C, Ux, Uy, Gv, Work, Cp, Sub_Ok, E);
      if not Sub_Ok then
         return;
      end if;
      Integrate (Nodes, N, Gv, Ux, Uy, C, Cp, Result);
      for K in Result'Range loop
         if not Ops.Is_Finite (Result (K)) then
            Result := [others => 0.0];
            E := (Kind => Not_Finite);
            return;
         end if;
      end loop;
      Ok := True;
   end Hess_Smith;
end Ricemath_Aero_Basic.Panel;
