with Ada.Containers.Vectors;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
package Fixture_Reader is
   Fixture_Error : exception;
   package Field_Vectors is new
     Ada.Containers.Vectors (Natural, Unbounded_String);
   package Row_Vectors is new
     Ada.Containers.Vectors (Natural, Field_Vectors.Vector, Field_Vectors."=");
   package Float_Vectors is new Ada.Containers.Vectors (Natural, Long_Float);
   type Table is record
      Lines   : Float_Vectors.Vector;  --  the file line of each row
      Columns : Field_Vectors.Vector;
      Rows    : Row_Vectors.Vector;
   end record;
   function Read (Path : String) return Table;
   procedure Parse_Float
     (Field : String; Value : out Long_Float; Present : out Boolean);
   function Floats (Field : String) return Float_Vectors.Vector;
end Fixture_Reader;
