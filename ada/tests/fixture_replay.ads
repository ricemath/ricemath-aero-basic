with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader;

--  The replay helper, with the rules of tests/common/mod.rs.
--  Route O: |y - o| <= k * eps * scale. Route X, where the row has an x:
--  |y - x| <= k * eps * scale + |x - o|.
package Fixture_Replay is
   type Row is record
      Func, Label, Error : Unbounded_String;
      Args               : Fixture_Reader.Float_Vectors.Vector;
      O, Scale, K, X     : Long_Float := 0.0;
      Has_X              : Boolean := False;
      Line               : Natural := 0;
   end record;

   --  The row of a table made by Fixture_Reader.Read; the columns are
   --  function, method, case, args, index, error, o, scale, k, x.
   function To_Row
     (T : Fixture_Reader.Table; I : Natural) return Row;

   --  Returns "" when Value (or the error text Err) is inside the bound of
   --  the row. Else it returns the failure text.
   function Check
     (C : Row; Value : Long_Float; Err : String; Eps : Long_Float)
      return String;
end Fixture_Replay;
