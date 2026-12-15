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
                    with
                      Path
                      & " line"
                      & Number'Image
                      & ":"
                      & Fields.Length'Image
                      & " fields, want"
                      & Result.Columns.Length'Image;
               else
                  Result.Rows.Append (Fields);
                  Result.Lines.Append (Number);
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

   function Header_Rows (Path : String) return Integer is
      File : File_Type;
   begin
      Open (File, In_File, Path);
      while not End_Of_File (File) loop
         declare
            Line : constant String := Get_Line (File);
         begin
            for I in Line'Range loop
               if I + 5 <= Line'Last
                 and then Line (I .. I + 5) = " rows;"
                 and then Line'First < I
                 and then Line (1) = '#'
               then
                  declare
                     First : Positive := I;
                  begin
                     while First > Line'First
                       and then Line (First - 1) in '0' .. '9'
                     loop
                        First := First - 1;
                     end loop;
                     Close (File);
                     return Integer'Value (Line (First .. I - 1));
                  end;
               end if;
            end loop;
         end;
      end loop;
      Close (File);
      return -1;
   end Header_Rows;

   procedure Parse_Float
     (Field : String; Value : out Long_Float; Present : out Boolean) is
   begin
      Present := Field /= "-";
      Value := 0.0;
      if not Present then
         return;
      elsif Field = "nan" then
         Value := Zero / Zero;
      elsif Field = "inf" then
         Value := 1.0 / Zero;
      elsif Field = "-inf" then
         Value := -1.0 / Zero;
      else
         Value := Long_Float'Value (Field);
      end if;
   exception
      when Constraint_Error =>
         raise Fixture_Error with "bad number """ & Field & """";
   end Parse_Float;

   function Floats (Field : String) return Float_Vectors.Vector is
      Result : Float_Vectors.Vector;
   begin
      if Field /= "-" and then Field /= "" then
         for Part of Split (Field, ',') loop
            declare
               V  : Long_Float;
               Ok : Boolean;
            begin
               Parse_Float (To_String (Part), V, Ok);
               Result.Append (V);
            end;
         end loop;
      end if;
      return Result;
   end Floats;
begin
   Zero := 0.0;
end Fixture_Reader;
