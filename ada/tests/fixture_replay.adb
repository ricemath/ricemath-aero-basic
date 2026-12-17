package body Fixture_Replay is
   use Fixture_Reader;
   function To_Row (T : Table; I : Natural) return Row is
      F : constant Field_Vectors.Vector := T.Rows (I);
      C : Row;
      P : Boolean;
   begin
      C.Line := Natural (T.Lines.Element (I));
      C.Func := F (0);
      C.Label := F (2);
      C.Args := Floats (To_String (F (3)));
      C.Error := F (5);
      Parse_Float (To_String (F (6)), C.O, P);
      Parse_Float (To_String (F (7)), C.Scale, P);
      Parse_Float (To_String (F (8)), C.K, P);
      Parse_Float (To_String (F (9)), C.X, C.Has_X);
      return C;
   exception
      when Fixture_Error =>
         raise Fixture_Error with "line" & C.Line'Image & ": bad row";
   end To_Row;
   function Check
     (C : Row; Value : Long_Float; Err : String; Eps : Long_Float)
      return String
   is
      At_Row : constant String :=
        To_String (C.Func) & " " & To_String (C.Label) & " line" & C.Line'Image;
      Bound  : constant Long_Float := C.K * Eps * C.Scale;
   begin
      if C.Error /= "-" then
         return
           (if Err = C.Error then ""
            else At_Row & ": expected " & To_String (C.Error));
      elsif Err /= "" then
         return At_Row & ": error " & Err;
      elsif not (abs (Value - C.O) <= Bound) then
         return At_Row & ": route O: got " & Value'Image;
      elsif C.Has_X and then not (abs (Value - C.X) <= Bound + abs (C.X - C.O))
      then
         return At_Row & ": route X: got " & Value'Image;
      end if;
      return "";
   end Check;
end Fixture_Replay;
