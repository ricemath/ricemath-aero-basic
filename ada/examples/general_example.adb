with Ada.Text_IO;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.General;
procedure General_Example is
   package G is new Ricemath_Aero_Basic.General (Long_Float);
   package IO is new Ada.Text_IO.Float_IO (Long_Float);
   Work : G.Real_Array (0 .. 109) := [others => 0.0];
   Alpha : constant G.Real_Array := [0.06, 0.1, 0.12];
   Result : G.Triple;
   Ok : Boolean;
   E : Error;
   function Curve (Station : Natural; Angle : Long_Float) return Long_Float is
      pragma Unreferenced (Station);
   begin return 6.0 * Angle / (1.0 + Angle * Angle); end Curve;
   procedure Print is
   begin
      if not Ok then raise Program_Error with Message (E); end if;
      for I in Result'Range loop
         if I > 0 then Ada.Text_IO.Put (" "); end if;
         IO.Put (Result (I), Fore => 1, Aft => 6, Exp => 0);
      end loop;
      Ada.Text_IO.New_Line;
   end Print;
begin
   G.Lifting_Line_General (8.0, 0.4, Alpha, 6.0, Work, Result, Ok, E);
   Print;
   G.Lifting_Line_Nonlinear (8.0, 0.4, Alpha, Curve'Access,
     [0.1, 1.0E-10], 2000, Work, Result, Ok, E);
   Print;
   G.Vlm_General (6.0, 1.0, 0.0, 0.1, 10, 1, Work, Result, Ok, E);
   Print;
end General_Example;
