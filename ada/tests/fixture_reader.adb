with Ada.Text_IO;

package body Fixture_Reader is
   use Ada.Text_IO;
   use type Ada.Containers.Count_Type;

   Zero : Long_Float := 0.0
   with Volatile;

   function Split (Line : String; Sep : Character) return Field_Vectors.Vector
   is
      Result : Field_Vectors.Vector;
      First  : Positive := Line'First;
   begin
      for I in Line'Range loop
         if Line (I) = Sep then
            Result.Append (To_Unbounded_String (Line (First .. I - 1)));
            First := I + 1;
         end if;
      end loop;
      Result.Append (To_Unbounded_String (Line (First .. Line'Last)));
      return Result;
   end Split;

   function Read (Path : String) return Table is
      File   : File_Type;
      Result : Table;
      Number : Natural := 0;
   begin
      Open (File, In_File, Path);
      while not End_Of_File (File) loop
         declare
            Line   : constant String := Get_Line (File);
            Fields : Field_Vectors.Vector;
         begin
            Number := Number + 1;
            if Line'Length = 0 or else Line (Line'First) /= '#' then
               Fields := Split (Line, ASCII.HT);
               if Result.Columns.Is_Empty then
                  Result.Columns := Fields;
               elsif Fields.Length /= Result.Columns.Length then
                  raise Fixture_Error
                    with Path & " line" & Number'Image & ": bad field count";
               else
                  Result.Rows.Append (Fields);
                  Result.Lines.Append (Long_Float (Number));
               end if;
            end if;
         end;
      end loop;
      Close (File);
      return Result;
   exception
      when Name_Error =>
         raise Fixture_Error with Path & ": cannot open";
   end Read;

   procedure Parse_Float
     (Field : String; Value : out Long_Float; Present : out Boolean) is
   begin
      Present := Field /= "-";
      Value := 0.0;
      if Field = "nan" then
         Value := Zero / Zero;
      elsif Field = "inf" then
         Value := 1.0 / Zero;
      elsif Field = "-inf" then
         Value := -1.0 / Zero;
      elsif Present then
         Value := Long_Float'Value (Field);
      end if;
   exception
      when Constraint_Error =>
         raise Fixture_Error with "bad number """ & Field & """";
   end Parse_Float;

   function Floats (Field : String) return Float_Vectors.Vector is
      Result : Float_Vectors.Vector;
      V      : Long_Float;
      Ok     : Boolean;
   begin
      if Field /= "-" and then Field /= "" then
         for Part of Split (Field, ',') loop
            Parse_Float (To_String (Part), V, Ok);
            Result.Append (V);
         end loop;
      end if;
      return Result;
   end Floats;
begin
   Zero := 0.0;
end Fixture_Reader;
