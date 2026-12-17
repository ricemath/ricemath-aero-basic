with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader;
package Fixture_Replay is
   type Row is record
      Func, Label, Error : Unbounded_String;
      Args               : Fixture_Reader.Float_Vectors.Vector;
      O, Scale, K, X     : Long_Float := 0.0;
      Has_X              : Boolean := False;
      Line               : Natural := 0;
   end record;
   function To_Row
     (T : Fixture_Reader.Table; I : Natural) return Row;
   function Check
     (C : Row; Value : Long_Float; Err : String; Eps : Long_Float)
      return String;
end Fixture_Replay;
