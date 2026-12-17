package body Ricemath_Aero_Basic.Solve
  with SPARK_Mode => Off
is
   procedure Bisect
     (Lo, Hi : Real; Root : out Real; Ok : out Boolean; E : out Error)
   is
      A  : Real := Lo;
      B  : Real := Hi;
      FA : Real := F (A);
      FB : Real := F (B);
      M  : Real;
      FM : Real;
   begin
      Root := A;
      Ok := True;
      if FA = 0.0 then
         return;
      elsif FB = 0.0 then
         Root := B;
         return;
      end if;
      Ok := False;
      if not (FA < 0.0 and then FB > 0.0) then
         E := (Kind => Not_Converged, Steps => 0);
         return;
      end if;
      for Step in 0 .. Max_Steps - 1 loop
         M := A + (B - A) * 0.5;
         if M <= A or else M >= B then
            Root := (if abs FA <= abs FB then A else B);
            Ok := True;
            return;
         end if;
         FM := F (M);
         if FM < 0.0 then
            A := M;
            FA := FM;
         elsif FM > 0.0 then
            B := M;
            FB := FM;
         elsif FM = 0.0 then
            Root := M;
            Ok := True;
            return;
         else
            E := (Kind => Not_Converged, Steps => Step);
            return;
         end if;
      end loop;
      E := (Kind => Not_Converged, Steps => Max_Steps);
   end Bisect;
end Ricemath_Aero_Basic.Solve;
