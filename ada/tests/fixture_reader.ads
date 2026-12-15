with Ada.Containers.Vectors;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

--  The reader of the tab separated fixture files of tests/fixtures/.
--  A line that starts with # is a comment. The first other line holds the
--  column names. A bad row raises Fixture_Error with the file and the line.
package Fixture_Reader is
   Fixture_Error : exception;

   package Field_Vectors is new
     Ada.Containers.Vectors (Natural, Unbounded_String);
   package Row_Vectors is new
     Ada.Containers.Vectors (Natural, Field_Vectors.Vector, Field_Vectors."=");
   package Float_Vectors is new Ada.Containers.Vectors (Natural, Long_Float);

   package Line_Vectors is new Ada.Containers.Vectors (Natural, Natural);

   type Table is record
      Lines   : Line_Vectors.Vector;  --  the file line of each row
      Columns : Field_Vectors.Vector;
      Rows    : Row_Vectors.Vector;
   end record;

   function Read (Path : String) return Table;

   --  The row count that the comment header states ("<n> rows"), or -1.
   function Header_Rows (Path : String) return Integer;

   --  A number field: nan, inf, -inf or a decimal. "-" gives Present False.
   procedure Parse_Float
     (Field : String; Value : out Long_Float; Present : out Boolean);

   --  A list field with the separator ','; "-" or "" gives no value.
   function Floats (Field : String) return Float_Vectors.Vector;
end Fixture_Reader;
